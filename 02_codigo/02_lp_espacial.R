# =============================================================================
# 02 · Proyecciones locales con matriz W (versión exploratoria) y sin matriz
#
# Alternativa al SpVAR de "Datos y Estimaciones_SpVAR.xlsx". Para cada ciudad
# i distinta del centro (Bogotá):
#
#   A1 arrastre bruto:  y_{i,t+h} - y_{i,t-1} = a_i + s_q + b_h g_{c,t} + rezagos propios,
#                       del centro y del promedio del resto
#   A2 arrastre neto:   A1 + promedio contemporáneo del resto (cota inferior)
#   B  exposición:      y_{i,t+h} - y_{i,t-1} = a_i + d_t + b_h (z_i g_{c,t}) + rezagos
#                       z_i = peso del centro en la fila i de W, estandarizado
#   Sin matriz:         B con z_i = -ln(km a Bogotá); por ciudad; carreras de caballos;
#                       dejar una ciudad fuera; placebo con cada ciudad como centro.
#
# Errores Driscoll-Kraay con h+1 rezagos (Newey-West en las de serie de tiempo).
# =============================================================================

library(tidyverse)
library(fixest)
library(writexl)
library(patchwork)

setFixest_notes(FALSE)
theme_set(theme_minimal(base_size = 10) + theme(legend.position = "bottom"))

panel      <- read_rds("01_datos/procesados/panel.rds")
matrices_w <- read_rds("01_datos/procesados/matrices_w.rds")
ciudades   <- read_rds("01_datos/procesados/ciudades.rds")
distancias <- read_rds("01_datos/procesados/distancias.rds")

todas     <- sort(unique(panel$ciudad))
respuesta <- setdiff(todas, "Bogotá")

# Errores Driscoll-Kraay como en la versión original: (n-1)/(n-k) * T/(T-1)
# (se usa dentro de map2: .x = modelo, .y = horizonte)
error_dk <- ~ se(.x, vcov = DK(.y + 1) ~ periodo, ssc = ssc(adj = TRUE, fixef.K = "full"))

# -----------------------------------------------------------------------------
# 1. Medidas de exposición: matrices W (peso del centro en la fila de cada
#    ciudad) y cercanía sin matriz, -ln(km)
# -----------------------------------------------------------------------------
cercanias <- bind_rows(
  matrices_w,
  transmute(distancias, centro, ciudad, medida = "log_km", cercania = -log(km))
)

# -----------------------------------------------------------------------------
# 2. Escenarios y bases (nominal y real)
# -----------------------------------------------------------------------------
escenarios <- bind_rows(
  tibble(escenario = "invd",             medida = "inv_distancia"),
  tibble(escenario = "knn5",             medida = "knn5"),
  tibble(escenario = "dist_economica",   medida = "dist_economica_original"),
  tibble(escenario = "invd_sin_Villavicencio", medida = "inv_distancia", fuera = "Villavicencio"),
  tibble(escenario = paste0("invd_sin_", respuesta), medida = "inv_distancia", fuera = respuesta),
  tibble(escenario = paste0("invd_centro_", todas), medida = "inv_distancia", centro = todas),
  tibble(escenario = paste0("knn5_centro_", todas), medida = "knn5", centro = todas),
  tibble(escenario = "prox"),
  tibble(escenario = "prox_sin_Villavicencio", fuera = "Villavicencio"),
  tibble(escenario = "prox_sin_Caribe", fuera = "Barranquilla|Cartagena"),
  tibble(escenario = paste0("prox_sin_", respuesta), fuera = respuesta),
  tibble(escenario = paste0("prox_centro_", todas), centro = todas)
) |>
  replace_na(list(centro = "Bogotá", fuera = "ninguna", medida = "log_km")) |>
  distinct(escenario, .keep_all = TRUE)

source("02_codigo/receta_lp.R")
lp_nominal <- lp

# La versión real (A1/A2 reales) solo necesita el escenario con Bogotá como centro
panel      <- panel |> group_by(ciudad) |> mutate(y = 100 * ln_ipvn_real, g = y - lag(y)) |> ungroup()
escenarios <- tibble(escenario = "real", centro = "Bogotá", fuera = "ninguna", medida = "log_km")
source("02_codigo/receta_lp.R")
lp_real <- lp

# Exposiciones adicionales para las carreras de caballos (Caribe y log población)
otras_exposiciones <- ciudades |>
  transmute(ciudad, caribe = as.numeric(ciudad %in% c("Barranquilla", "Cartagena")),
            logpob = log(poblacion_2025)) |>
  pivot_longer(-ciudad, names_to = "exposicion", values_to = "valor")

# -----------------------------------------------------------------------------
# 3. Especificaciones
# -----------------------------------------------------------------------------
formulas <- tribble(
  ~spec,        ~formula,                                                                            ~parametro,
  "A1",         "y_lp ~ g_centro + g_l1 + g_l2 + g_centro_l1 + g_centro_l2 + g_resto_l1 + g_resto_l2 | ciudad + trimestre",           "g_centro",
  "A2",         "y_lp ~ g_centro + g_l1 + g_l2 + g_centro_l1 + g_centro_l2 + g_resto_l1 + g_resto_l2 + g_resto | ciudad + trimestre", "g_centro",
  "B",          "y_lp ~ z:g_centro + g_l1 + g_l2 + z:g_centro_l1 + z:g_centro_l2 | ciudad + fecha",                                    "z:g_centro",
  "B_4rezagos", "y_lp ~ z:g_centro + g_l1 + g_l2 + g_l3 + g_l4 + z:g_centro_l1 + z:g_centro_l2 + z:g_centro_l3 + z:g_centro_l4 | ciudad + fecha", "z:g_centro"
)

corridas <- tribble(
  ~corrida,                        ~base,      ~escenario,               ~spec,
  "A1_bruto_nominal",              "nominal",  "prox",                   "A1",
  "A2_neto_nominal",               "nominal",  "prox",                   "A2",
  "A1_bruto_real",                 "real",     "real",                   "A1",
  "A2_neto_real",                  "real",     "real",                   "A2",
  "B_exp_inv_distancia",           "nominal",  "invd",                   "B",
  "B_exp_knn5",                    "nominal",  "knn5",                   "B",
  "B_exp_dist_economica_original", "nominal",  "dist_economica",         "B",
  "B_inv_dist_sin_Villavicencio",  "nominal",  "invd_sin_Villavicencio", "B",
  "B_inv_dist_4rezagos",           "nominal",  "invd",                   "B_4rezagos",
  "sm_prox_bogota",                "nominal",  "prox",                   "B",
  "sm_prox_sin_Villavicencio",     "nominal",  "prox_sin_Villavicencio", "B",
  "sm_prox_sin_Caribe",            "nominal",  "prox_sin_Caribe",        "B"
) |>
  bind_rows(
    tibble(corrida = paste0("loo_invd_", respuesta), base = "nominal", escenario = paste0("invd_sin_", respuesta), spec = "B"),
    tibble(corrida = paste0("loo_prox_", respuesta), base = "nominal", escenario = paste0("prox_sin_", respuesta), spec = "B"),
    tibble(corrida = paste0("plac_A1_", todas),   base = "nominal", escenario = paste0("prox_centro_", todas), spec = "A1"),
    tibble(corrida = paste0("plac_invd_", todas), base = "nominal", escenario = paste0("invd_centro_", todas), spec = "B"),
    tibble(corrida = paste0("plac_knn5_", todas), base = "nominal", escenario = paste0("knn5_centro_", todas), spec = "B"),
    tibble(corrida = paste0("plac_prox_", todas), base = "nominal", escenario = paste0("prox_centro_", todas), spec = "B")
  )

# -----------------------------------------------------------------------------
# 4. Estimación en panel
# -----------------------------------------------------------------------------
bases <- bind_rows(nominal = lp_nominal, real = lp_real, .id = "base") |>
  nest(.by = c(base, escenario, h), .key = "datos")

panel_lp <- corridas |>
  left_join(formulas, by = "spec") |>
  inner_join(bases, by = c("base", "escenario"), relationship = "many-to-many") |>
  mutate(
    mco    = map2(formula, datos, ~ feols(as.formula(.x), data = .y, panel.id = ~ ciudad + periodo)),
    beta   = map2_dbl(mco, parametro, ~ coef(.x)[.y]),
    ee     = map2(mco, h, error_dk) |> map2_dbl(parametro, ~ .x[.y]),
    t      = beta / ee,
    n_obs  = map_int(mco, nobs),
    n_trim = map2_int(mco, datos, ~ n_distinct(.y$periodo[obs(.x)]))
  ) |>
  select(corrida, h, beta, ee, t, n_obs, n_trim)

# Carreras de caballos: proximidad frente a una segunda exposición (z2)
carreras <- lp_nominal |>
  filter(escenario == "prox") |>
  cross_join(tibble(exposicion = c("caribe", "logpob"))) |>
  left_join(otras_exposiciones, by = c("ciudad", "exposicion")) |>
  group_by(exposicion, h) |>
  mutate(z2 = (valor - mean(valor)) / sqrt(mean((valor - mean(valor))^2))) |>
  nest() |>
  ungroup() |>
  mutate(
    mco = map(data, ~ feols(y_lp ~ z:g_centro + g_centro:z2 + g_l1 + g_l2 + z:g_centro_l1 + z:g_centro_l2 +
                              z2:g_centro_l1 + z2:g_centro_l2 | ciudad + fecha,
                            data = .x, panel.id = ~ ciudad + periodo)),
    ee  = map2(mco, h, error_dk),
    beta_prox = map_dbl(mco, ~ coef(.x)["z:g_centro"]),
    ee_prox   = map_dbl(ee, "z:g_centro"),
    t_prox    = beta_prox / ee_prox,
    beta_otra = map_dbl(mco, ~ coef(.x)["g_centro:z2"]),
    ee_otra   = map_dbl(ee, "g_centro:z2"),
    t_otra    = beta_otra / ee_otra
  ) |>
  select(exposicion, h, beta_prox:t_otra)

# -----------------------------------------------------------------------------
# 5. Series de tiempo: por ciudad y bilateral
# -----------------------------------------------------------------------------
# Por ciudad: coeficiente propio de Bogotá, neto del promedio del resto
por_ciudad <- lp_nominal |>
  filter(escenario == "prox") |>
  nest(.by = c(ciudad, h)) |>
  mutate(
    mco  = map(data, ~ feols(y_lp ~ g_centro + g_l1 + g_l2 + g_centro_l1 + g_centro_l2 + g_resto_l1 + g_resto_l2 +
                               g_resto | trimestre, data = .x, panel.id = ~ escenario + periodo)),
    beta = map_dbl(mco, ~ coef(.x)["g_centro"]),
    ee   = map2(mco, h, error_dk) |> map_dbl("g_centro"),
    t    = beta / ee
  )

sm_por_ciudad <- por_ciudad |>
  select(ciudad, h, beta, t) |>
  pivot_wider(names_from = h, values_from = c(beta, t), names_glue = "{.value}_h{h}") |>
  left_join(por_ciudad |> filter(h <= 4) |> summarise(prom_h0_4 = mean(beta), .by = ciudad), by = "ciudad") |>
  left_join(distancias |> filter(centro == "Bogotá") |> select(ciudad, dist_bogota_km = km), by = "ciudad") |>
  arrange(desc(prom_h0_4))

# Bilateral: Villavicencio relativo al resto frente a Bogotá relativo al resto
bilateral <- read_rds("01_datos/procesados/panel.rds") |>
  group_by(fecha, periodo, trimestre) |>
  summarise(y_rel  = y[ciudad == "Villavicencio"] - mean(y[!ciudad %in% c("Bogotá", "Villavicencio")]),
            g_rel  = g[ciudad == "Villavicencio"] - mean(g[!ciudad %in% c("Bogotá", "Villavicencio")]),
            g_bog  = g[ciudad == "Bogotá"] - mean(g[!ciudad %in% c("Bogotá", "Villavicencio")]),
            .groups = "drop") |>
  arrange(periodo) |>
  mutate(across(c(g_rel, g_bog), list(l1 = ~ lag(.x, 1), l2 = ~ lag(.x, 2))), serie = "bilateral") |>
  cross_join(tibble(h = 0:8)) |>
  group_by(h) |>
  mutate(y_lp = lead(y_rel, first(h)) - lag(y_rel)) |>
  nest() |>
  ungroup() |>
  mutate(
    mco    = map(data, ~ feols(y_lp ~ g_bog + g_rel_l1 + g_rel_l2 + g_bog_l1 + g_bog_l2 | trimestre,
                               data = .x, panel.id = ~ serie + periodo)),
    beta   = map_dbl(mco, ~ coef(.x)["g_bog"]),
    ee     = map2(mco, h, error_dk) |> map_dbl("g_bog"),
    t      = beta / ee,
    n_trim = map_int(mco, nobs)
  ) |>
  select(h, beta, ee, t, n_trim)

# -----------------------------------------------------------------------------
# 6. Dejar una ciudad fuera y placebos
# -----------------------------------------------------------------------------
dejar_uno_fuera <- panel_lp |>
  filter(str_starts(corrida, "loo_invd_")) |>
  group_by(ciudad_excluida = str_remove(corrida, "loo_invd_")) |>
  summarise(prom_h0_4 = mean(beta[h <= 4]), beta_h4 = beta[h == 4], t_h4 = t[h == 4],
            beta_h6 = beta[h == 6], t_h6 = t[h == 6])

sm_dejar_uno_fuera <- panel_lp |>
  filter(str_starts(corrida, "loo_prox_")) |>
  group_by(ciudad_excluida = str_remove(corrida, "loo_prox_")) |>
  summarise(beta_h4 = beta[h == 4], t_h4 = t[h == 4], prom_h0_4 = mean(beta[h <= 4]))

placebos <- panel_lp |>
  filter(str_starts(corrida, "plac_")) |>
  separate_wider_delim(corrida, "_", names = c(NA, "tipo", "centro"), too_many = "merge") |>
  group_by(tipo, centro) |>
  summarise(prom_h0_4 = mean(beta[h <= 4]), beta_h4 = beta[h == 4], t_h4 = t[h == 4], .groups = "drop")

placebo_centros <- placebos |>
  filter(tipo != "prox") |>
  select(tipo, centro, prom_h0_4) |>
  pivot_wider(names_from = tipo, values_from = prom_h0_4) |>
  left_join(placebos |> filter(tipo == "invd") |> select(centro, B_invd_h4 = beta_h4), by = "centro") |>
  transmute(centro, A1_prom_h0_4 = A1, B_invd_prom_h0_4 = invd, B_invd_h4, B_knn5_prom_h0_4 = knn5) |>
  mutate(across(ends_with("prom_h0_4"), ~ rank(-.x), .names = "rank_{.col}"))

sm_placebo_centros <- placebos |>
  filter(tipo == "prox") |>
  select(centro, prom_h0_4, beta_h4, t_h4) |>
  arrange(desc(prom_h0_4)) |>
  mutate(rank = row_number())

exposicion_a_bogota <- matrices_w |>
  filter(centro == "Bogotá") |>
  pivot_wider(id_cols = ciudad, names_from = medida, values_from = cercania)

# -----------------------------------------------------------------------------
# 7. Excel
# -----------------------------------------------------------------------------
notas <- tribble(
  ~hoja, ~contenido,
  "A1_*", "A1 arrastre bruto de Bogota (FE ciudad + dummies trimestrales, sin FE tiempo). Real: contaminado por el deflactor comun; solo referencia.",
  "A2_*", "A2 arrastre neto: A1 + promedio contemporaneo del resto (cota inferior).",
  "B_*", "B exposicion a Bogota con FE ciudad + tiempo, nominal. z = peso de Bogota en la fila de cada ciudad de W, estandarizado.",
  "bilateral_Villavicencio", "LP bilateral nominal: Villavicencio relativo al resto vs Bogota relativo al resto (dummies trimestrales).",
  "dejar_uno_fuera", "B nominal (W inversa distancia) quitando una ciudad respuesta a la vez.",
  "placebo_centros", "Cada ciudad como centro (nominal). Promedio de beta h=0..4 y ranking (1 = mayor arrastre).",
  "exposicion_a_bogota", "Peso de Bogota en la fila de cada ciudad, por matriz W.",
  "sm_*", "Sin matriz: exposicion = proximidad a Bogota (-log km), FE ciudad + tiempo, nominal. sm_por_ciudad: LP por ciudad, neto del promedio del resto, Newey-West.",
  "sm_prox_vs_*", "Carrera de caballos: proximidad vs dummy Caribe / log poblacion (poblaciones a verificar).",
  "", "Horizontes 0..8, 2 rezagos de control. LHS = 100*(ln y_(i,t+h) - ln y_(i,t-1)). Errores Driscoll-Kraay con h+1 rezagos. Estimado en R con fixest (02_codigo/02_lp_espacial.R)."
)

hojas <- c(
  list(Notas = notas),
  panel_lp |>
    filter(!str_starts(corrida, "loo_|plac_|sm_")) |>
    split(~ corrida) |>
    map(~ select(.x, -corrida)),
  list(bilateral_Villavicencio = bilateral,
       dejar_uno_fuera = dejar_uno_fuera,
       placebo_centros = placebo_centros,
       exposicion_a_bogota = exposicion_a_bogota,
       sm_por_ciudad = sm_por_ciudad),
  panel_lp |>
    filter(str_starts(corrida, "sm_")) |>
    rename(beta_prox = beta, ee_prox = ee, t_prox = t) |>
    split(~ corrida) |>
    map(~ select(.x, h, beta_prox, ee_prox, t_prox)),
  carreras |>
    split(~ exposicion) |>
    map(~ select(.x, -exposicion)) |>
    set_names(~ paste0("sm_prox_vs_", str_replace(.x, "caribe", "Caribe"))),
  list(sm_dejar_uno_fuera = sm_dejar_uno_fuera, sm_placebo_centros = sm_placebo_centros)
) |>
  map(~ mutate(.x, across(where(is.numeric), ~ round(.x, 5))))

write_xlsx(hojas, "03_resultados/Resultados_LP_espacial.xlsx")
write_rds(hojas, "03_resultados/lp_espacial.rds")       # lo usa 06_figuras_presentacion.R

# -----------------------------------------------------------------------------
# 8. Gráficos
# -----------------------------------------------------------------------------
bandas <- list(
  geom_hline(yintercept = 0, color = "grey50"),
  geom_ribbon(aes(ymin = beta - 1.645 * ee, ymax = beta + 1.645 * ee, fill = serie), alpha = 0.15, color = NA),
  geom_line(linewidth = 0.9),
  geom_point(size = 1.2),
  scale_color_manual(values = c("#2563eb", "#d97706", "#059669"), aesthetics = c("color", "fill")),
  labs(x = "trimestres", color = NULL, fill = NULL)
)

panel_a <- panel_lp |>
  filter(corrida %in% c("A1_bruto_nominal", "A2_neto_nominal")) |>
  mutate(serie = recode(corrida, A1_bruto_nominal = "A1 bruto", A2_neto_nominal = "A2 neto (+ promedio nacional)")) |>
  ggplot(aes(h, beta, color = serie)) + bandas +
  labs(title = "Respuesta acumulada a +1 pp en Bogotá", y = "pp (IPVN nominal)")

panel_b <- panel_lp |>
  filter(corrida %in% c("B_exp_inv_distancia", "B_inv_dist_sin_Villavicencio", "B_exp_knn5")) |>
  mutate(serie = recode(corrida, B_exp_inv_distancia = "W inversa distancia",
                        B_inv_dist_sin_Villavicencio = "inv. distancia sin Villavicencio", B_exp_knn5 = "W k=5 vecinos")) |>
  ggplot(aes(h, beta, color = serie)) + bandas +
  labs(title = "Exposición a Bogotá, con efectos de tiempo", y = "pp adicionales por +1 d.e. de exposición")

panel_c <- placebo_centros |>
  ggplot(aes(B_invd_prom_h0_4, fct_reorder(centro, B_invd_prom_h0_4), fill = centro == "Bogotá")) +
  geom_col(show.legend = FALSE) +
  geom_vline(xintercept = 0, color = "grey50") +
  scale_fill_manual(values = c("#cbd5e1", "#2563eb")) +
  labs(title = "Placebo: cada ciudad como centro (B, h 0-4)", x = "beta promedio", y = NULL)

(panel_a | panel_b | panel_c) +
  plot_annotation(caption = "Bandas al 90% con errores Driscoll-Kraay. IPVN DANE 2016Q1-2026Q2, 14 ciudades respondiendo.")
ggsave("04_figuras/LP_irf_bogota.png", width = 14, height = 4.6, dpi = 150, bg = "white")

panel_d <- sm_por_ciudad |>
  ggplot(aes(dist_bogota_km, prom_h0_4, label = ciudad)) +
  geom_hline(yintercept = 0, color = "grey50") +
  geom_point(color = "#2563eb", size = 2) +
  geom_text(hjust = -0.1, vjust = -0.3, size = 2.6, color = "grey40") +
  labs(title = "Respuesta por ciudad vs distancia a Bogotá", x = "km a Bogotá", y = "beta promedio h 0-4 (pp por 1 pp)")

panel_e <- panel_lp |>
  filter(corrida %in% c("sm_prox_bogota", "sm_prox_sin_Villavicencio", "sm_prox_sin_Caribe")) |>
  mutate(serie = recode(corrida, sm_prox_bogota = "todas", sm_prox_sin_Villavicencio = "sin Villavicencio",
                        sm_prox_sin_Caribe = "sin Barranquilla y Cartagena")) |>
  ggplot(aes(h, beta, color = serie)) + bandas +
  labs(title = "Proximidad a Bogotá x choque, efectos de tiempo", y = "pp adicionales por +1 d.e. de proximidad")

panel_f <- sm_placebo_centros |>
  ggplot(aes(prom_h0_4, fct_reorder(centro, prom_h0_4), fill = centro == "Bogotá")) +
  geom_col(show.legend = FALSE) +
  geom_vline(xintercept = 0, color = "grey50") +
  scale_fill_manual(values = c("#cbd5e1", "#2563eb")) +
  labs(title = "Placebo: cada ciudad como centro", x = "beta promedio h 0-4", y = NULL)

(panel_d | panel_e | panel_f) +
  plot_annotation(caption = "Sin matriz W. IPVN nominal DANE 2016Q1-2026Q2. Bandas al 90%, Driscoll-Kraay.")
ggsave("04_figuras/LP_sin_matriz.png", width = 14, height = 4.6, dpi = 150, bg = "white")

message("LP espacial listo")
