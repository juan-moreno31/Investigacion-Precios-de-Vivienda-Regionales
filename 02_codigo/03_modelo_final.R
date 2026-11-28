# =============================================================================
# 03 · Modelo final: proyecciones locales en panel, sin matriz W
#
# Para cada horizonte h = 0..8 y cada ciudad i distinta de Bogotá:
#
#   y_{i,t+h} - y_{i,t-1} = beta_h (z_i * g_{B,t}) + rezagos + controles + efectos fijos
#
#   y  = 100 * ln IPVN nominal;  g = crecimiento trimestral (pp)
#   z  = cercanía a Bogotá = -ln(km), estandarizada entre las 14 ciudades
#   beta_h = pp adicionales de crecimiento acumulado en una ciudad 1 d.e. más
#            cerca de Bogotá, por cada 1 pp de crecimiento de Bogotá en t.
#
#   M1 ciudad + tiempo
#   M2 M1 + ciudad x trimestre del año
#   M3 M2 + tendencia por ciudad
#   M4 M3 + z x inflación + z x rezagos del ciclo nacional      <- PREFERIDA
#   M5 M4 con región x tiempo en vez de tiempo
#   M6 M4 + rezagos del crédito hipotecario propio
#   M7 M6 + z x cambio de la tasa de política (t, t-1, t-2)
#
# Inferencia: Driscoll-Kraay (h+1 rezagos), cluster por ciudad, wild cluster
# bootstrap por ciudad (Webb) y por bloques de 4 trimestres (Rademacher),
# aleatorización de z entre ciudades y placebo con cada ciudad como centro.
# =============================================================================

library(tidyverse)
library(fixest)
library(fwildclusterboot)
library(writexl)
library(patchwork)

setFixest_notes(FALSE)
theme_set(theme_minimal(base_size = 10))
B_BOOT <- 9999
R_PERM <- 5000
set.seed(20261103)
dqrng::dqset.seed(20261103)

panel     <- read_rds("01_datos/procesados/panel.rds")
cercanias <- read_rds("01_datos/procesados/cercanias.rds")

todas     <- sort(unique(panel$ciudad))
respuesta <- setdiff(todas, "Bogotá")

# -----------------------------------------------------------------------------
# 1. Escenarios de datos: cambian qué ciudades responden o cómo se mide z
# -----------------------------------------------------------------------------
escenarios <- bind_rows(
  tibble(escenario = "base"),
  tibble(escenario = "sin_Caribe", fuera = "Barranquilla|Cartagena"),
  tibble(escenario = "km_lineal", medida = "km_lineal"),
  tibble(escenario = "rango", medida = "rango"),
  tibble(escenario = paste0("sin_", respuesta), fuera = respuesta),   # dejar una ciudad fuera
  tibble(escenario = paste0("centro_", todas), centro = todas)        # placebo
) |>
  replace_na(list(centro = "Bogotá", fuera = "ninguna", medida = "log_km"))

source("02_codigo/receta_lp.R")

# -----------------------------------------------------------------------------
# 2. Especificaciones (lo de la derecha de | son efectos fijos)
# -----------------------------------------------------------------------------
rezagos_1  <- "z:g_centro_l1 + g_l1"
rezagos_2  <- "z:g_centro_l1 + z:g_centro_l2 + g_l1 + g_l2"
rezagos_4  <- "z:g_centro_l1 + z:g_centro_l2 + z:g_centro_l3 + z:g_centro_l4 + g_l1 + g_l2 + g_l3 + g_l4"
nacional_1 <- "z:inflacion + z:g_resto_l1"
nacional_2 <- "z:inflacion + z:g_resto_l1 + z:g_resto_l2"
nacional_4 <- "z:inflacion + z:g_resto_l1 + z:g_resto_l2 + z:g_resto_l3 + z:g_resto_l4"
tendencia  <- "ciudad:periodo"
credito    <- "g_credito_l1 + g_credito_l2"
tasa       <- "z:d_tpm + z:d_tpm_l1 + z:d_tpm_l2"

modelos <- tribble(
  ~modelo,  ~regresores,                                                       ~efectos_fijos,
  "M1",     paste("z:g_centro +", rezagos_2),                                  "ciudad + fecha",
  "M2",     paste("z:g_centro +", rezagos_2),                                  "ciudad + fecha + ciudad_trim",
  "M3",     paste("z:g_centro +", rezagos_2, "+", tendencia),                  "ciudad + fecha + ciudad_trim",
  "M4",     paste("z:g_centro +", rezagos_2, "+", nacional_2, "+", tendencia), "ciudad + fecha + ciudad_trim",
  "M5",     paste("z:g_centro +", rezagos_2, "+", nacional_2, "+", tendencia), "ciudad + region_fecha + ciudad_trim",
  "M6",     paste("z:g_centro +", rezagos_2, "+", nacional_2, "+", tendencia, "+", credito),
                                                                               "ciudad + fecha + ciudad_trim",
  "M7",     paste("z:g_centro +", rezagos_2, "+", nacional_2, "+", tendencia, "+", credito, "+", tasa),
                                                                               "ciudad + fecha + ciudad_trim",
  "M4_P1",  paste("z:g_centro +", rezagos_1, "+", nacional_1, "+", tendencia), "ciudad + fecha + ciudad_trim",
  "M4_P4",  paste("z:g_centro +", rezagos_4, "+", nacional_4, "+", tendencia), "ciudad + fecha + ciudad_trim",
  "M6_c0",  paste("z:g_centro +", rezagos_2, "+", nacional_2, "+", tendencia, "+", credito, "+ g_credito"),
                                                                               "ciudad + fecha + ciudad_trim"
)

# Qué se corre: modelo x escenario, y si lleva bootstrap
corridas <- tribble(
  ~corrida,                       ~modelo,  ~escenario,           ~sin_2020, ~rezagos,
  "M1",                           "M1",     "base",               FALSE,     2,
  "M2",                           "M2",     "base",               FALSE,     2,
  "M3",                           "M3",     "base",               FALSE,     2,
  "M4",                           "M4",     "base",               FALSE,     2,
  "M5",                           "M5",     "base",               FALSE,     2,
  "M6",                           "M6",     "base",               FALSE,     2,
  "M7",                           "M7",     "base",               FALSE,     2,
  "R1_1_rezago",                  "M4_P1",  "base",               FALSE,     1,
  "R2_4_rezagos",                 "M4_P4",  "base",               FALSE,     4,
  "R3_sin_2020",                  "M4",     "base",               TRUE,      2,
  "R4_sin_Villavicencio",         "M4",     "sin_Villavicencio",  FALSE,     2,
  "R5_sin_Caribe",                "M4",     "sin_Caribe",         FALSE,     2,
  "R6_dist_km_lineal",            "M4",     "km_lineal",          FALSE,     2,
  "R7_dist_rango",                "M4",     "rango",              FALSE,     2,
  "R8_M6_credito_contemporaneo",  "M6_c0",  "base",               FALSE,     2
) |>
  mutate(bootstrap = TRUE) |>
  bind_rows(
    tibble(corrida = paste0("sin_", respuesta), modelo = "M4", escenario = paste0("sin_", respuesta)),
    tibble(corrida = paste0("centro_", todas), modelo = "M4", escenario = paste0("centro_", todas))
  ) |>
  replace_na(list(sin_2020 = FALSE, rezagos = 2, bootstrap = FALSE)) |>
  filter(!(modelo == "M7" & all(is.na(panel$d_tpm))))   # M7 solo si está el archivo de la tasa BanRep

# -----------------------------------------------------------------------------
# 3. Estimación: una regresión por corrida y horizonte
# -----------------------------------------------------------------------------
estimaciones <- corridas |>
  left_join(modelos, by = "modelo") |>
  inner_join(nest(lp, .by = c(escenario, h), .key = "datos"), by = "escenario",
             relationship = "many-to-many") |>
  mutate(
    datos      = map2(datos, sin_2020, ~ filter(.x, !(.y & str_starts(fecha, "2020")))),
    datos      = map2(datos, rezagos, ~ mutate(.x, bloque = (periodo - .y - 1) %/% 4)),
    formula    = paste("y_lp ~", regresores, "|", efectos_fijos),
    mco        = map2(formula, datos, ~ feols(as.formula(.x), data = .y, panel.id = ~ ciudad + periodo)),
    beta       = map_dbl(mco, ~ coef(.x)["z:g_centro"]),
    ee_DK      = map2_dbl(mco, h, ~ se(.x, vcov = DK(.y + 1) ~ periodo, ssc = ssc(adj = FALSE))["z:g_centro"]),
    ee_cluster = map_dbl(mco, ~ se(.x, cluster = ~ ciudad, ssc = ssc(fixef.K = "full"))["z:g_centro"]),
    t_DK       = beta / ee_DK,
    t_cluster  = beta / ee_cluster,
    n_obs      = map_int(mco, nobs),
    # número de parámetros sin contar los redundantes (rango de la matriz de regresores)
    n_param    = map2_int(str_replace(formula, fixed("|"), "+"), datos, ~ lm(as.formula(.x), data = .y)$rank)
  )
message("Estimaciones listas")

# Wild bootstrap con H0 impuesta (beta_h = 0). boottest trabaja sobre lm, así
# que los efectos fijos entran como dummies.
bootstrap <- estimaciones |>
  filter(bootstrap) |>
  mutate(
    lineal         = map2(str_replace(formula, fixed("|"), "+"), datos, ~ lm(as.formula(.x), data = .y)),
    p_wild_ciudad  = map_dbl(lineal, ~ pval(boottest(.x, param = "z:g_centro", clustid = "ciudad",
                                                     B = B_BOOT, type = "webb"))),
    p_wild_bloques = map_dbl(lineal, ~ pval(boottest(.x, param = "z:g_centro", clustid = "bloque",
                                                     B = B_BOOT, type = "rademacher")))
  ) |>
  select(corrida, h, p_wild_ciudad, p_wild_bloques)
message("Bootstrap listo")

resultados <- estimaciones |>
  select(corrida, h, beta, ee_DK, t_DK, ee_cluster, t_cluster, n_obs, n_param) |>
  left_join(bootstrap, by = c("corrida", "h"))

# -----------------------------------------------------------------------------
# 4. Aleatorización: se permuta z entre las 14 ciudades (la misma permutación
#    para todos los horizontes) y se reestima M4
# -----------------------------------------------------------------------------
base_m4    <- filter(lp, escenario == "base")
z_obs      <- distinct(base_m4, ciudad, z)
formula_m4 <- as.formula(paste("y_lp ~", modelos$regresores[4], "|", modelos$efectos_fijos[4]))

permutaciones <- tibble(permutacion = 1:R_PERM) |>
  mutate(beta = map(permutacion, ~ base_m4 |>
                      select(-z) |>
                      left_join(mutate(z_obs, z = sample(z)), by = "ciudad") |>
                      feols(formula_m4, data = _, split = ~ h) |>
                      coef(keep = "^z:g_centro$") |>
                      as_tibble(rownames = "h"))) |>
  unnest(beta) |>
  transmute(permutacion, h = as.integer(str_extract(sample, "\\d+")), beta_perm = `z:g_centro`)

m4 <- filter(resultados, corrida == "M4")

aleatorizacion <- permutaciones |>
  left_join(select(m4, h, beta), by = "h") |>
  group_by(h) |>
  summarise(beta = first(beta), p_aleatorizacion = mean(abs(beta_perm) >= abs(beta))) |>
  mutate(h = as.character(h)) |>
  bind_rows(
    permutaciones |>
      filter(h <= 4) |>
      group_by(permutacion) |>
      summarise(prom_perm = mean(beta_perm)) |>
      summarise(h = "prom_h0_4",
                beta = mean(m4$beta[m4$h <= 4]),
                p_aleatorizacion = mean(abs(prom_perm) >= abs(beta)))
  )
message("Aleatorización lista")

# -----------------------------------------------------------------------------
# 5. Tablas resumen
# -----------------------------------------------------------------------------
resumen_modelos <- resultados |>
  filter(corrida %in% paste0("M", 1:7), h %in% c(0, 2, 4, 6, 8)) |>
  arrange(corrida, h) |>
  select(modelo = corrida, h, beta, t_DK, t_cluster, p_wild_ciudad, p_wild_bloques)

resumen_robustez <- resultados |>
  filter(str_starts(corrida, "R") & h %in% c(0, 4, 8) | str_starts(corrida, "sin_") & h == 4) |>
  select(prueba = corrida, h, beta, t_DK, t_cluster, p_wild_ciudad, p_wild_bloques)

placebo <- resultados |>
  filter(str_starts(corrida, "centro_")) |>
  group_by(centro = str_remove(corrida, "centro_")) |>
  summarise(prom_h0_4    = mean(beta[h <= 4]),
            beta_h4      = beta[h == 4],
            t_DK_h4      = t_DK[h == 4],
            t_cluster_h4 = t_cluster[h == 4]) |>
  arrange(desc(prom_h0_4)) |>
  mutate(rank = row_number())

notas <- tibble(contenido = c(
  "LP en panel sin matriz W. LHS 100*(ln IPVN_{i,t+h} - ln IPVN_{i,t-1}) nominal; regresor z_i*g_{Bogota,t}; z = -ln(km a Bogota) estandarizada.",
  "beta_h = pp adicionales de crecimiento acumulado en una ciudad 1 d.e. mas cerca de Bogota por 1 pp de crecimiento trimestral de Bogota.",
  "M1 ciudad+tiempo; M2 +ciudad x trimestre; M3 +tendencia por ciudad; M4 (preferida) +z*inflacion +z*rezagos del ciclo nacional; M5 M4 con region x tiempo.",
  "M6 = M4 + rezagos del credito hipotecario propio (Superfinanciera). M7 = M6 + z*cambio de la tasa de politica BanRep (t, t-1, t-2). R8 = M6 con credito contemporaneo.",
  "Rezagos de control P=2. Errores: Driscoll-Kraay (h+1), cluster por ciudad CR1 (14 clusters).",
  str_glue("p_wild_ciudad: wild cluster bootstrap restringido (fwildclusterboot), pesos de Webb, {B_BOOT} rep. p_wild_bloques: bloques de 4 trimestres, Rademacher (con 10 bloques se enumeran todas las combinaciones)."),
  str_glue("aleatorizacion_M4: {R_PERM} permutaciones de z entre ciudades; p bilateral. placebo_centros_M4: cada ciudad como centro."),
  "Semilla 20261103. Estimado en R con fixest y fwildclusterboot (02_codigo/03_modelo_final.R)."
))

hojas <- c(
  list(Notas = notas, resumen_modelos = resumen_modelos, resumen_robustez = resumen_robustez,
       aleatorizacion_M4 = aleatorizacion, placebo_centros_M4 = placebo),
  resultados |>
    filter(!str_starts(corrida, "sin_|centro_")) |>
    split(~ corrida) |>
    map(~ select(.x, -corrida))
) |>
  map(~ mutate(.x, across(where(is.numeric), ~ round(.x, 5))))

write_xlsx(hojas, "03_resultados/Resultados_LP_modelo_final.xlsx")
write_rds(hojas, "03_resultados/modelo_final.rds")      # lo usa 06_figuras_presentacion.R

# -----------------------------------------------------------------------------
# 6. Gráfico
# -----------------------------------------------------------------------------
colores <- c(M1 = "#94a3b8", M2 = "#64748b", M3 = "#0891b2", M4 = "#2563eb",
             M5 = "#d97706", M6 = "#059669", M7 = "#7c3aed")

g1 <- ggplot(m4, aes(h, beta)) +
  geom_ribbon(aes(ymin = beta - 1.645 * ee_cluster, ymax = beta + 1.645 * ee_cluster), fill = "#2563eb", alpha = 0.10) +
  geom_ribbon(aes(ymin = beta - 1.645 * ee_DK, ymax = beta + 1.645 * ee_DK), fill = "#2563eb", alpha = 0.22) +
  geom_line(color = "#2563eb", linewidth = 1) +
  geom_point(color = "#2563eb") +
  geom_hline(yintercept = 0, color = "grey50") +
  labs(title = "Modelo preferido M4", x = "trimestres", y = "pp adicionales por +1 d.e. de proximidad")

g2 <- resultados |>
  filter(corrida %in% names(colores)) |>
  ggplot(aes(h, beta, color = corrida)) +
  geom_line() +
  geom_point(size = 1) +
  geom_hline(yintercept = 0, color = "grey50") +
  scale_color_manual(values = colores) +
  labs(title = "Especificaciones M1 a M7", x = "trimestres", y = NULL, color = NULL)

g3 <- permutaciones |>
  filter(h <= 4) |>
  group_by(permutacion) |>
  summarise(prom = mean(beta_perm)) |>
  ggplot(aes(prom)) +
  geom_histogram(bins = 50, fill = "#cbd5e1") +
  geom_vline(xintercept = mean(m4$beta[m4$h <= 4]), color = "#2563eb", linewidth = 1) +
  labs(title = "Aleatorización: proximidad permutada", x = "beta promedio h 0-4", y = "permutaciones")

(g1 | g2 | g3) +
  plot_annotation(caption = "IPVN nominal DANE 2016Q1-2026Q2, 14 ciudades. Línea azul a la derecha = estimación observada.")

ggsave("04_figuras/LP_modelo_final.png", width = 14, height = 4.2, dpi = 150, bg = "white")

message("Modelo final listo")
