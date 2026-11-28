# =============================================================================
# 04 · Pruebas adicionales sobre el modelo preferido M4
#
#  1. Prueba conjunta beta_0 = ... = beta_8 = 0 y bandas simultáneas sup-t,
#     con wild bootstrap por ciudad (Webb) y por bloques de 4 trimestres. Los
#     pesos se comparten entre horizontes (misma semilla en cada horizonte).
#  2. Errores CR2 (Bell-McCaffrey) y cluster en dos vías (ciudad y trimestre).
#  3. Falsificación con adelantos: (a) crecimiento pasado sobre el choque de hoy;
#     (b) crecimiento de hoy sobre choques futuros.
#  4. Choque idiosincrático de Bogotá: z (g_B - promedio del resto).
#  5. Dirección: brecha cercanas - lejanas frente a Bogotá (series de tiempo).
#  6. LP suavizada (Barnichon y Brownlees): penalización de segundas diferencias
#     de beta_h, lambda por validación cruzada dejando una ciudad fuera.
# =============================================================================

library(tidyverse)
library(fixest)
library(fwildclusterboot)
library(clubSandwich)
library(sandwich)
library(writexl)
library(patchwork)

setFixest_notes(FALSE)
theme_set(theme_minimal(base_size = 10) + theme(legend.position = "bottom"))
B_BOOT <- 9999
B_SUAVE <- 1999
SEMILLA <- 20261103
set.seed(SEMILLA)

panel      <- read_rds("01_datos/procesados/panel.rds")
cercanias  <- read_rds("01_datos/procesados/cercanias.rds")
distancias <- read_rds("01_datos/procesados/distancias.rds")

escenarios <- tibble(escenario = "base", centro = "Bogotá", fuera = "ninguna", medida = "log_km")
source("02_codigo/receta_lp.R")

controles_m4 <- "z:g_centro_l1 + z:g_centro_l2 + g_l1 + g_l2 + z:inflacion + z:g_resto_l1 + z:g_resto_l2 + ciudad:periodo"
fe_m4        <- "ciudad + fecha + ciudad_trim"

# Muestra de M4 (con todos los rezagos disponibles) y bloques de 4 trimestres
base <- lp |>
  filter(!is.na(y_lp), !is.na(g_l2)) |>
  mutate(horizonte = factor(h), bloque = (periodo - 3) %/% 4, z_g_centro = z * g_centro)

# -----------------------------------------------------------------------------
# 1. Prueba conjunta y bandas sup-t
#    Se estiman los 9 horizontes en una sola regresión apilada (todo interactuado
#    con el horizonte), que da los mismos beta_h. Así cada boottest ve todos los
#    bloques y, con la misma semilla, usa los mismos pesos en todos los h.
# -----------------------------------------------------------------------------
apilada <- lm(as.formula(paste("y_lp ~ horizonte / (z:g_centro +", controles_m4, "+", fe_m4, ")")), data = base)

wild <- expand_grid(tipo = c("ciudad", "bloques"), h = 0:8, h0_impuesta = c(TRUE, FALSE)) |>
  mutate(
    cluster = recode(tipo, ciudad = "ciudad", bloques = "bloque"),
    pesos   = recode(tipo, ciudad = "webb", bloques = "rademacher"),
    parametro = paste0("horizonte", h, ":z:g_centro"),
    # ..1 = parámetro, ..2 = H0 impuesta o no, ..3 = variable de cluster, ..4 = tipo de pesos.
    # La semilla se fija en cada llamada para que todos los horizontes usen los mismos pesos.
    prueba  = pmap(list(parametro, h0_impuesta, cluster, pesos), ~ {
      set.seed(SEMILLA)
      dqrng::dqset.seed(SEMILLA)
      boottest(apilada, param = ..1, impose_null = ..2, clustid = ..3, type = ..4,
               B = B_BOOT, conf_int = FALSE, ssc = boot_ssc(adj = FALSE))
    }),
    beta    = map_dbl(prueba, "point_estimate"),
    t       = map_dbl(prueba, "t_stat"),
    t_boot  = map(prueba, "t_boot")
  )

# Máximo |t| entre horizontes, sorteo por sorteo
maximos <- wild |>
  select(tipo, h, h0_impuesta, t_boot) |>
  unnest(t_boot) |>
  mutate(sorteo = row_number(), .by = c(tipo, h, h0_impuesta)) |>
  summarise(max_t = max(abs(t_boot)), .by = c(tipo, h0_impuesta, sorteo))

supt <- wild |>
  filter(h0_impuesta) |>
  transmute(tipo, h, beta, ee = beta / t, t) |>
  left_join(maximos |> filter(!h0_impuesta) |>
              summarise(c90 = quantile(max_t, 0.90), c95 = quantile(max_t, 0.95), .by = tipo), by = "tipo") |>
  mutate(banda90_puntual_inf = beta - 1.645 * ee, banda90_puntual_sup = beta + 1.645 * ee,
         banda90_supt_inf = beta - c90 * ee, banda90_supt_sup = beta + c90 * ee,
         banda95_supt_inf = beta - c95 * ee, banda95_supt_sup = beta + c95 * ee)

# Promedio de beta_0..beta_8: una sola hipótesis sobre la regresión apilada
promedio <- tibble(tipo = c("ciudad", "bloques"), cluster = c("ciudad", "bloque"), pesos = c("webb", "rademacher")) |>
  mutate(prueba = map2(cluster, pesos, ~ {
    set.seed(SEMILLA)
    dqrng::dqset.seed(SEMILLA)
    boottest(apilada, param = paste0("horizonte", 0:8, ":z:g_centro"), R = rep(1 / 9, 9), clustid = .x,
             type = .y, B = B_BOOT, conf_int = FALSE)
  }),
  p_promedio = map_dbl(prueba, "p_val"))

prueba_conjunta <- maximos |>
  filter(h0_impuesta) |>
  left_join(supt |> summarise(max_t_obs = max(abs(t)), .by = tipo), by = "tipo") |>
  summarise(p_conjunta_sup_t = mean(max_t >= max_t_obs), .by = tipo) |>
  left_join(distinct(supt, tipo, valor_critico_90 = c90, valor_critico_95 = c95), by = "tipo") |>
  left_join(supt |> summarise(beta_promedio_h0_8 = mean(beta), .by = tipo), by = "tipo") |>
  left_join(select(promedio, tipo, p_promedio), by = "tipo") |>
  rename(bootstrap = tipo)
message("sup-t listo")

# -----------------------------------------------------------------------------
# 2. CR2 (Bell-McCaffrey) y cluster en dos vías
# -----------------------------------------------------------------------------
cr2 <- base |>
  nest(.by = h) |>
  mutate(
    mco    = map(data, ~ lm(as.formula(paste("y_lp ~ z:g_centro +", controles_m4, "+", fe_m4)), data = .x)),
    cr2    = map2(mco, data, ~ coef_test(.x, vcov = "CR2", cluster = .y$ciudad, test = "Satterthwaite",
                                         coefs = "z:g_centro")),
    beta   = map_dbl(cr2, "beta"),
    ee_CR2 = map_dbl(cr2, "SE"),
    t_CR2  = beta / ee_CR2,
    gl_BM  = map_dbl(cr2, "df_Satt"),
    p_CR2_BM  = map_dbl(cr2, "p_Satt"),
    p_CR2_t13 = 2 * pt(-abs(t_CR2), df = 13),
    # dos vías (Cameron, Gelbach y Miller): V_ciudad + V_trimestre - V_hc0; si sale negativa, la mayor de las dos
    v_ciudad    = map_dbl(mco, ~ vcovCL(.x, cluster = ~ ciudad, type = "HC0")["z:g_centro", "z:g_centro"]),
    v_trimestre = map_dbl(mco, ~ vcovCL(.x, cluster = ~ fecha, type = "HC0")["z:g_centro", "z:g_centro"]),
    v_hc0       = map_dbl(mco, ~ vcovHC(.x, type = "HC0")["z:g_centro", "z:g_centro"]),
    v_dos_vias  = v_ciudad + v_trimestre - v_hc0,
    ee_dos_vias = sqrt(pmax(v_dos_vias, pmax(v_ciudad, v_trimestre) * (v_dos_vias <= 0))),
    t_dos_vias  = beta / ee_dos_vias,
    p_dos_vias_t13 = 2 * pt(-abs(t_dos_vias), df = 13)
  ) |>
  select(h, beta, ee_CR2, t_CR2, gl_BM, p_CR2_BM, p_CR2_t13, ee_dos_vias, t_dos_vias, p_dos_vias_t13)
message("CR2 listo")

# -----------------------------------------------------------------------------
# 3. Adelantos (los rezagos y adelantos los arma fixest con l() y f())
# -----------------------------------------------------------------------------
serie <- lp |>
  filter(h == 0) |>
  mutate(z_g_centro = z * g_centro, z_inflacion = z * inflacion, z_g_resto = z * g_resto)

# (a) crecimiento pasado de la ciudad, y_{t-1} - y_{t-1-k}, sobre el choque de hoy
adelantos_a <- serie |>
  cross_join(tibble(k = 1:4)) |>
  group_by(k, ciudad) |>
  arrange(periodo, .by_group = TRUE) |>
  mutate(crec_pasado = lag(y) - lag(y, 1 + first(k))) |>
  ungroup() |>
  nest(.by = k) |>
  mutate(
    formula = str_glue("crec_pasado ~ z_g_centro + l(z_g_centro, 1:{k + 2}) + l(g, {k + 2}:{k + 3}) + ",
                       "l(z_inflacion, 0:{k}) + l(z_g_resto, {k + 2}:{k + 3}) + ciudad:periodo | {fe_m4}"),
    mco = map2(formula, data, ~ feols(as.formula(.x), data = .y, panel.id = ~ ciudad + periodo)),
    prueba = str_glue("(a) crecimiento pasado y(t-1)-y(t-1-{k}) sobre z*gB(t)"),
    beta = map_dbl(mco, ~ coef(.x)["z_g_centro"]),
    ee_DK = map2_dbl(mco, k, ~ se(.x, vcov = DK(.y + 1) ~ periodo, ssc = ssc(adj = FALSE))["z_g_centro"]),
    ee_cluster = map_dbl(mco, ~ se(.x, cluster = ~ ciudad, ssc = ssc(adj = FALSE))["z_g_centro"]),
    n = map_int(mco, nobs)
  )

# (b) crecimiento de hoy sobre los choques de Bogotá de t+1 y t+2
modelo_b <- feols(as.formula(paste("g ~ f(z_g_centro, 1:2) + z_g_centro + l(z_g_centro, 1:2) + l(g, 1:2) +",
                                   "z_inflacion + l(z_g_resto, 1:2) + ciudad:periodo |", fe_m4)),
                  data = serie, panel.id = ~ ciudad + periodo)

adelantos_b <- tibble(
  prueba = c("(b) g_i(t) sobre z*gB(t+1)", "(b) g_i(t) sobre z*gB(t+2)", "(b) referencia: g_i(t) sobre z*gB(t)"),
  coeficiente = c("f(z_g_centro, 1)", "f(z_g_centro, 2)", "z_g_centro"),
  beta = coef(modelo_b)[coeficiente],
  ee_DK = se(modelo_b, vcov = DK(1) ~ periodo, ssc = ssc(adj = FALSE))[coeficiente],
  ee_cluster = se(modelo_b, cluster = ~ ciudad, ssc = ssc(adj = FALSE))[coeficiente],
  n = nobs(modelo_b)
)

adelantos <- bind_rows(adelantos_a, adelantos_b) |>
  transmute(prueba, beta, ee_DK, t_DK = beta / ee_DK, ee_cluster, t_cluster = beta / ee_cluster, n)

# -----------------------------------------------------------------------------
# 4. Choque idiosincrático de Bogotá
# -----------------------------------------------------------------------------
choque_idiosincratico <- base |>
  mutate(idio = g_centro - g_resto, idio_l1 = g_centro_l1 - g_resto_l1, idio_l2 = g_centro_l2 - g_resto_l2) |>
  cross_join(tibble(modo = c("idiosincratico", "neto_contemporaneo"),
                    choque = c("z:idio + z:idio_l1 + z:idio_l2",
                               "z:g_centro + z:g_resto + z:g_centro_l1 + z:g_centro_l2"),
                    parametro = c("z:idio", "z:g_centro"))) |>
  nest(.by = c(modo, choque, parametro, h)) |>
  mutate(
    mco = map2(choque, data, ~ feols(as.formula(paste("y_lp ~", .x, "+ g_l1 + g_l2 + z:inflacion + z:g_resto_l1 +",
                                                      "z:g_resto_l2 + ciudad:periodo |", fe_m4)), data = .y,
                                     panel.id = ~ ciudad + periodo)),
    beta = map2_dbl(mco, parametro, ~ coef(.x)[.y]),
    ee_DK = pmap_dbl(list(mco, h, parametro), ~ se(..1, vcov = DK(..2 + 1) ~ periodo, ssc = ssc(adj = FALSE))[..3]),
    ee_cluster = map2_dbl(mco, parametro, ~ se(.x, cluster = ~ ciudad, ssc = ssc(adj = FALSE))[.y]),
    t_DK = beta / ee_DK,
    t_cluster = beta / ee_cluster
  ) |>
  select(modo, h, beta, ee_DK, t_DK, ee_cluster, t_cluster)
message("adelantos e idiosincrático listos")

# -----------------------------------------------------------------------------
# 5. Dirección: 7 ciudades más cercanas frente a 7 más lejanas
# -----------------------------------------------------------------------------
grupos <- distancias |>
  filter(centro == "Bogotá") |>
  arrange(km) |>
  mutate(grupo = rep(c("cerca", "lejos"), each = 7))

brechas <- panel |>
  inner_join(select(grupos, ciudad, grupo), by = "ciudad") |>
  group_by(fecha, periodo, trimestre, grupo) |>
  summarise(y = mean(y), g = mean(g), .groups = "drop") |>
  pivot_wider(names_from = grupo, values_from = c(y, g)) |>
  left_join(panel |> filter(ciudad == "Bogotá") |> select(fecha, y_bog = y, g_bog = g), by = "fecha") |>
  mutate(brecha_y = y_cerca - y_lejos, brecha_g = g_cerca - g_lejos, serie = "pais")

direccion <- bind_rows(
  "ida: brecha cerca-lejos responde a Bogota" = mutate(brechas, nivel = brecha_y, choque = g_bog),
  "vuelta: Bogota responde a la brecha"       = mutate(brechas, nivel = y_bog, choque = brecha_g),
  .id = "sentido"
) |>
  cross_join(tibble(h = 0:8)) |>
  group_by(sentido, h) |>
  arrange(periodo, .by_group = TRUE) |>
  mutate(y_lp = lead(nivel, first(h)) - lag(nivel)) |>
  nest() |>
  ungroup() |>
  mutate(
    mco   = map(data, ~ feols(y_lp ~ choque + l(g_bog, 1:2) + l(brecha_g, 1:2) | trimestre, data = .x,
                              panel.id = ~ serie + periodo)),
    beta  = map_dbl(mco, ~ coef(.x)["choque"]),
    ee_NW = map2_dbl(mco, h, ~ se(.x, vcov = DK(.y + 1) ~ periodo, ssc = ssc(adj = FALSE))["choque"]),
    t_NW  = beta / ee_NW
  ) |>
  select(sentido, h, beta, ee_NW, t_NW)

# -----------------------------------------------------------------------------
# 6. LP suavizada (Barnichon-Brownlees)
#    a) Frisch-Waugh: se limpian y_lp y z*g_B de controles y efectos fijos.
#    b) Ridge generalizado: mínimos cuadrados sobre los 9 horizontes a la vez
#       con 7 filas extra que penalizan las segundas diferencias de beta_h
#       (sqrt(lambda) * D2). lambda = 0 es la LP normal.
# -----------------------------------------------------------------------------
limpias <- base |>
  nest(.by = h) |>
  mutate(
    fwl = map(data, ~ feols(as.formula(paste("c(y_lp, z_g_centro) ~", controles_m4, "|", fe_m4)), data = .x)),
    data = map2(data, fwl, ~ mutate(.x, y_limpia = resid(.y[[1]]), x_limpia = resid(.y[[2]]))),
    completo = map(data, ~ feols(as.formula(paste("y_lp ~ z:g_centro +", controles_m4, "|", fe_m4)), data = .x)),
    data = map2(data, completo, ~ mutate(.x, e = resid(.y), beta_lp = coef(.y)[["z:g_centro"]]))
  ) |>
  select(h, data) |>
  unnest(data) |>
  select(h, ciudad, periodo, y_limpia, x_limpia, e, beta_lp)

# Una columna x_h por horizonte (x_limpia en las filas de ese h, 0 en el resto)
diseno <- limpias |>
  mutate(columna = paste0("x", h), valor = x_limpia) |>
  pivot_wider(names_from = columna, values_from = valor, values_fill = 0)

# Filas de penalización: (1, -2, 1) sobre tres horizontes consecutivos, por sqrt(lambda)
penalizacion <- tibble(fila = 0:6) |>
  reframe(h = fila + 0:2, valor = c(1, -2, 1), .by = fila) |>
  mutate(columna = paste0("x", h)) |>
  select(-h) |>
  pivot_wider(names_from = columna, values_from = valor, values_fill = 0)

penalizaciones <- penalizacion |>
  cross_join(tibble(lambda = c(0, 10^seq(0, 5, length.out = 26)))) |>
  mutate(across(starts_with("x"), ~ .x * sqrt(lambda)), y_limpia = 0) |>
  nest(.by = lambda, .key = "filas_penalizacion")

formula_suave <- y_limpia ~ 0 + x0 + x1 + x2 + x3 + x4 + x5 + x6 + x7 + x8

# Validación cruzada: se deja fuera una ciudad, se ajusta con las demás y se mide el error en ella
LP_suavizada_cv <- penalizaciones |>
  cross_join(tibble(ciudad_fuera = unique(diseno$ciudad))) |>
  mutate(
    ajuste = map2(filas_penalizacion, ciudad_fuera,
                  ~ lm(formula_suave, data = bind_rows(filter(diseno, ciudad != .y), .x))),
    ecm = map2_dbl(ajuste, ciudad_fuera,
                   ~ sum((filter(diseno, ciudad == .y)$y_limpia - predict(.x, filter(diseno, ciudad == .y)))^2))
  ) |>
  summarise(ecm_cv = sum(ecm), .by = lambda)

lambda_opt   <- LP_suavizada_cv$lambda[which.min(LP_suavizada_cv$ecm_cv)]
filas_optimo <- penalizaciones$filas_penalizacion[[which(penalizaciones$lambda == lambda_opt)]]
suave        <- lm(formula_suave, data = bind_rows(diseno, filas_optimo))

# Bandas: wild bootstrap por ciudad (Webb), mismos pesos en todos los horizontes.
#   y* = beta_h x + e w  ->  se limpia de controles (FWL)  ->  se reestima la LP suave
pesos <- expand_grid(ciudad = unique(diseno$ciudad), sorteo = 1:B_SUAVE) |>
  mutate(w = sample(c(-sqrt(1.5), -1, -sqrt(0.5), sqrt(0.5), 1, sqrt(1.5)), n(), replace = TRUE)) |>
  pivot_wider(names_from = sorteo, values_from = w, names_prefix = "w_")

remuestras <- base |>
  left_join(select(limpias, h, ciudad, periodo, e, x_limpia, beta_lp), by = c("h", "ciudad", "periodo")) |>
  left_join(pesos, by = "ciudad") |>
  mutate(across(starts_with("w_"), ~ .x * e)) |>
  nest(.by = h) |>
  mutate(limpias = map(data, ~ feols(as.formula(paste("..('^w_') ~", controles_m4, "|", fe_m4)), data = .x) |>
                         resid() |>
                         as_tibble(.name_repair = "minimal") |>
                         set_names(paste0("w_", 1:B_SUAVE)) |>
                         bind_cols(select(.x, x_limpia, beta_lp)))) |>
  select(h, limpias) |>
  unnest(limpias) |>
  mutate(across(starts_with("w_"), ~ .x + beta_lp * x_limpia))

y_boot <- bind_rows(select(remuestras, starts_with("w_")),
                    tibble(.rows = nrow(filas_optimo))) |>
  mutate(across(everything(), ~ replace_na(.x, 0))) |>
  as.matrix()

sorteos_suaves <- lm(y_boot ~ 0 + x0 + x1 + x2 + x3 + x4 + x5 + x6 + x7 + x8,
                     data = bind_rows(diseno, filas_optimo)) |>
  coef() |>
  as_tibble(rownames = "x") |>
  pivot_longer(-x, names_to = "sorteo", values_to = "beta_boot")

LP_suavizada <- tibble(x = names(coef(suave)), h = 0:8, beta_LP = unique(limpias$beta_lp), beta_suavizada = coef(suave)) |>
  left_join(sorteos_suaves, by = "x") |>
  summarise(q05 = quantile(beta_boot - beta_suavizada, 0.05), q95 = quantile(beta_boot - beta_suavizada, 0.95),
            .by = c(h, beta_LP, beta_suavizada)) |>
  transmute(h, beta_LP, beta_suavizada, banda90_inf = beta_suavizada - q95, banda90_sup = beta_suavizada - q05)
message("LP suavizada lista, lambda = ", lambda_opt)

# -----------------------------------------------------------------------------
# 7. Excel y gráfico
# -----------------------------------------------------------------------------
notas <- tibble(contenido = c(
  "Pruebas sobre M4 (efectos fijos de ciudad, tiempo, ciudad x trimestre, tendencia por ciudad; z*inflacion; z*rezagos del ciclo nacional).",
  str_glue("supt_*: bandas puntuales y simultaneas (sup-t) con wild bootstrap ({B_BOOT} rep., fwildclusterboot) por ciudad (Webb) o por bloques de 4 trimestres (Rademacher, 1.024 combinaciones: enumeracion completa). Los 9 horizontes se estiman en una regresion apilada; misma semilla en todos los h, asi que los pesos se comparten. prueba_conjunta: H0 beta_0=...=beta_8=0 (estadistico max|t|) y promedio h0-8."),
  "CR2_dos_vias: errores CR2 (Bell-McCaffrey) con gl de Satterthwaite (clubSandwich); y cluster en dos vias ciudad y trimestre (sandwich) con t de 13 gl.",
  "adelantos: (a) crecimiento pasado de la ciudad sobre el choque de hoy, controlando por el crecimiento de Bogota en y antes de la ventana; (b) crecimiento de hoy sobre choques futuros. Bajo la hipotesis, ~0.",
  "choque_idiosincratico: z*(gB - promedio del resto) y version neta que controla z*promedio del resto contemporaneo.",
  str_glue("direccion: series de tiempo. Cercanas = {paste(grupos$ciudad[1:7], collapse = ', ')}. Lejanas = {paste(grupos$ciudad[8:14], collapse = ', ')}. Errores Newey-West."),
  str_glue("LP_suavizada: penalizacion de segundas diferencias (Barnichon-Brownlees), lambda = {lambda_opt} por validacion cruzada dejando una ciudad fuera; bandas 90% por wild bootstrap por ciudad ({B_SUAVE} rep.)."),
  str_glue("Semilla {SEMILLA}. Estimado en R (02_codigo/04_pruebas_adicionales.R).")
))

hojas <- list(
  Notas = notas,
  supt_ciudad = supt |> filter(tipo == "ciudad") |> select(-tipo, -c90, -c95),
  supt_bloques = supt |> filter(tipo == "bloques") |> select(-tipo, -c90, -c95),
  prueba_conjunta = prueba_conjunta,
  CR2_dos_vias = cr2,
  adelantos = adelantos,
  choque_idiosincratico = choque_idiosincratico,
  direccion = direccion,
  LP_suavizada = LP_suavizada,
  LP_suavizada_cv = LP_suavizada_cv
) |>
  map(~ mutate(.x, across(where(is.numeric), ~ round(.x, 5))))

write_xlsx(hojas, "03_resultados/Resultados_pruebas_adicionales.xlsx")
write_rds(hojas, "03_resultados/pruebas_adicionales.rds")   # lo usa 06_figuras_presentacion.R

g1 <- hojas$supt_ciudad |>
  ggplot(aes(h, beta)) +
  geom_ribbon(aes(ymin = banda90_supt_inf, ymax = banda90_supt_sup, fill = "90% simultánea (sup-t)"), alpha = 0.12) +
  geom_ribbon(aes(ymin = banda90_puntual_inf, ymax = banda90_puntual_sup, fill = "90% puntual"), alpha = 0.25) +
  geom_line(color = "#2563eb", linewidth = 1) +
  geom_point(color = "#2563eb") +
  geom_hline(yintercept = 0, color = "grey50") +
  scale_fill_manual(values = c("#2563eb", "#2563eb")) +
  labs(title = "Bandas simultáneas (bootstrap por ciudad)", x = "trimestres",
       y = "pp adicionales por +1 d.e. de proximidad", fill = NULL)

g2 <- LP_suavizada |>
  ggplot(aes(h)) +
  geom_ribbon(aes(ymin = banda90_inf, ymax = banda90_sup), fill = "#059669", alpha = 0.18) +
  geom_line(aes(y = beta_LP), color = "grey50") +
  geom_point(aes(y = beta_LP), color = "grey50", size = 1) +
  geom_line(aes(y = beta_suavizada), color = "#059669", linewidth = 1) +
  geom_point(aes(y = beta_suavizada), color = "#059669") +
  geom_hline(yintercept = 0, color = "grey50") +
  labs(title = str_glue("LP suavizada (lambda = {lambda_opt})"), subtitle = "gris: LP sin suavizar", x = "trimestres", y = NULL)

g3 <- adelantos |>
  mutate(etiqueta = c("pasado 1T", "pasado 2T", "pasado 3T", "pasado 4T", "choque t+1", "choque t+2", "choque t (ref.)"),
         etiqueta = fct_rev(fct_inorder(etiqueta))) |>
  ggplot(aes(beta, etiqueta)) +
  geom_vline(xintercept = 0, color = "grey50") +
  geom_errorbar(aes(xmin = beta - 1.645 * ee_cluster, xmax = beta + 1.645 * ee_cluster), width = 0.2, orientation = "y", color = "#d97706") +
  geom_point(color = "#d97706", size = 2) +
  labs(title = "Falsificación con adelantos (90%)", x = "coeficiente", y = NULL)

(g1 | g2 | g3) +
  plot_annotation(caption = "Modelo M4. IPVN nominal DANE 2016Q1-2026Q2, 14 ciudades.")
ggsave("04_figuras/LP_pruebas_adicionales.png", width = 14, height = 4.6, dpi = 150, bg = "white")

message("Pruebas adicionales listas")
