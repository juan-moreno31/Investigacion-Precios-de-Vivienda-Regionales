# =============================================================================
# 05 · Pruebas con los datos nuevos (carpeta 01_datos/datos_nuevos) sobre M4
#
#  1. Sabana (dominio Cundinamarca/Sabana del IPVN, 12 municipios) como ciudad extra.
#  2. Exposiciones alternativas a Bogotá: km por carretera (SICE-TAC), pasajeros
#     aéreos (Aerocivil 2022-2025), migración desde Bogotá (CNPV 2018). Solas y en
#     carrera de caballos con la cercanía en línea recta.
#  3. Deflactor propio: IPVN real con el IPC de cada ciudad.
#  4. Controles locales: cambio en el desempleo (GEIH) y crecimiento de las
#     licencias propias (ELIC).
#  5. Variable instrumental: choque de licencias de Bogotá frente al resto de
#     capitales (promedio de los rezagos 1 a 4), con F efectivo y Anderson-Rubin.
#  6. Licencias -> inicios de obra en Bogotá, y selección de rezagos de control.
# =============================================================================

library(tidyverse)
library(fixest)
library(fwildclusterboot)
library(geosphere)
library(writexl)

setFixest_notes(FALSE)
B_BOOT  <- 9999
SEMILLA <- 20261103
set.seed(SEMILLA)
dqrng::dqset.seed(SEMILLA)

nuevos    <- "01_datos/datos_nuevos/"
panel     <- read_rds("01_datos/procesados/panel.rds")
ciudades  <- read_rds("01_datos/procesados/ciudades.rds")
cercanias <- read_rds("01_datos/procesados/cercanias.rds")
distancias <- read_rds("01_datos/procesados/distancias.rds")

codigos <- tribble(
  ~divipola, ~ciudad,
  "05001", "Medellín",  "08001", "Barranquilla", "11001", "Bogotá",   "13001", "Cartagena",
  "17001", "Manizales", "19001", "Popayán",      "41001", "Neiva",    "50001", "Villavicencio",
  "52001", "Pasto",     "54001", "Cúcuta",       "63001", "Armenia",  "66001", "Pereira",
  "68001", "Bucaramanga", "73001", "Ibagué",     "76001", "Cali",     "25000", "Sabana"
)

unidades <- read_csv(paste0(nuevos, "00_divipola/unidades_A_y_B.csv"), col_types = cols(divipola = "c"))
municipios_sabana <- filter(unidades, grupo_B_estricto, area_ipvn == "Cundinamarca/Sabana")

# Municipio -> área IPVN (grupo A estricto + Sabana)
areas <- unidades |>
  filter(grupo_A_estricto | grupo_B_estricto) |>
  transmute(divipola, ciudad = str_replace(area_ipvn, "Cundinamarca/Sabana", "Sabana"))

# -----------------------------------------------------------------------------
# 1. Panel con la Sabana (16 áreas) y distancias
# -----------------------------------------------------------------------------
ipvn_sabana <- read_csv(paste0(nuevos, "02_sabana_precios/ipvn_dane_2015_2026_trimestral.csv"), col_types = cols(divipola = "c")) |>
  filter(variable == "ipvn_dane_indice_base2020q4_cundinamarca_sabana_total", between(fecha, "2016Q1", "2026Q2")) |>
  transmute(ciudad = "Sabana", fecha, ipvn_nominal = valor)

panel16 <- panel |>
  select(ciudad, fecha, ipvn_nominal, ipc_nacional, periodo, trimestre, inflacion) |>
  bind_rows(ipvn_sabana |> left_join(distinct(panel, fecha, ipc_nacional, periodo, trimestre, inflacion), by = "fecha")) |>
  arrange(ciudad, fecha) |>
  group_by(ciudad) |>
  mutate(y = 100 * log(ipvn_nominal), g = y - lag(y), region = "sin_region") |>
  ungroup()

coordenadas <- ciudades |>
  select(ciudad, lat, lon) |>
  add_row(ciudad = "Sabana", lat = mean(municipios_sabana$latitud), lon = mean(municipios_sabana$longitud))

cercanias16 <- expand_grid(centro = coordenadas$ciudad, ciudad = coordenadas$ciudad) |>
  filter(centro != ciudad) |>
  left_join(rename(coordenadas, centro = ciudad, lat_c = lat, lon_c = lon), by = "centro") |>
  left_join(coordenadas, by = "ciudad") |>
  mutate(km = distHaversine(cbind(lon, lat), cbind(lon_c, lat_c), r = 6371)) |>
  group_by(centro) |>
  mutate(log_km = -log(km), rango = -rank(km)) |>
  ungroup() |>
  pivot_longer(c(log_km, rango), names_to = "medida", values_to = "cercania") |>
  select(centro, ciudad, medida, cercania)

# -----------------------------------------------------------------------------
# 2. Exposiciones alternativas a Bogotá
# -----------------------------------------------------------------------------
carretera <- read_csv(paste0(nuevos, "08_tiempos_viaje/tiempos_distancia_carretera_bogota.csv"), col_types = cols(divipola = "c")) |>
  filter(variable == "distancia_carretera_sicetac_km") |>
  summarise(km_carretera = median(valor), .by = divipola)

pasajeros <- read_csv(paste0(nuevos, "07_pasajeros_aereos/pasajeros_aereos_trimestral.csv"), col_types = cols(divipola = "c")) |>
  filter(variable == "pasajeros_total_bogota_ruta", between(fecha, "2022Q1", "2025Q4")) |>
  summarise(pasajeros_anuales = 4 * mean(valor), .by = divipola)

migrantes <- read_csv(paste0(nuevos, "06_migracion_censo2018/migracion_cnpv2018_flujos_bogota_departamentos.csv"), col_types = cols(divipola = "c")) |>
  filter(variable == "inmigrantes_desde_bogota_5a_depto") |>
  summarise(migrantes_desde_bogota_5a = first(valor), .by = divipola)

poblacion <- read_csv(paste0(nuevos, "06_migracion_censo2018/migracion_cnpv2018_municipal.csv"), col_types = cols(divipola = "c")) |>
  filter(variable == "poblacion_5a_y_mas_censada") |>
  mutate(depto = str_sub(divipola, 1, 2)) |>
  summarise(poblacion_5a_depto = sum(valor), .by = depto)

medidas_exposicion <- codigos |>
  filter(!ciudad %in% c("Bogotá", "Sabana")) |>
  left_join(filter(distancias, centro == "Bogotá") |> select(ciudad, km_recta = km), by = "ciudad") |>
  left_join(carretera, by = "divipola") |>
  left_join(pasajeros, by = "divipola") |>
  left_join(migrantes, by = "divipola") |>
  mutate(depto = str_sub(divipola, 1, 2)) |>
  left_join(poblacion, by = "depto") |>
  mutate(migr_por_mil = 1000 * migrantes_desde_bogota_5a / poblacion_5a_depto) |>
  select(ciudad, km_recta, km_carretera, pasajeros_anuales, migrantes_desde_bogota_5a, poblacion_5a_depto, migr_por_mil) |>
  arrange(ciudad)

exposiciones <- medidas_exposicion |>
  transmute(centro = "Bogotá", ciudad, carretera = -log(km_carretera), pasajeros = log(pasajeros_anuales),
            migracion = log(migr_por_mil)) |>
  pivot_longer(c(carretera, pasajeros, migracion), names_to = "medida", values_to = "cercania")

# -----------------------------------------------------------------------------
# 3. IPC por ciudad, desempleo y licencias
# -----------------------------------------------------------------------------
ipc_ciudad <- read_csv(paste0(nuevos, "04_ipc_ciudades/ipc_ciudades_trimestral.csv"), col_types = cols(divipola = "c")) |>
  filter(variable == "ipc_base2018") |>
  inner_join(codigos, by = "divipola") |>
  select(ciudad, fecha, ipc_ciudad = valor)

desempleo <- read_csv(paste0(nuevos, "05_mercado_laboral/geih_ciudades_trimestral.csv"), col_types = cols(divipola = "c")) |>
  filter(variable == "tasa_desempleo") |>
  inner_join(codigos, by = "divipola") |>
  arrange(ciudad, fecha) |>
  group_by(ciudad) |>
  mutate(d_desempleo = valor - lag(valor)) |>
  ungroup() |>
  select(ciudad, fecha, d_desempleo)

elic <- read_csv(paste0(nuevos, "01_licencias/elic_municipios_trimestral.csv"), col_types = cols(divipola = "c"))

# m2 de vivienda licenciados por área, suma móvil de 4 trimestres y su crecimiento anual
licencias <- elic |>
  filter(variable == "area_aprobada_vivienda") |>
  inner_join(areas, by = "divipola") |>
  summarise(m2 = sum(valor), .by = c(ciudad, fecha)) |>
  complete(ciudad, fecha) |>                 # Cali, Neiva y Pasto tienen un trimestre faltante
  arrange(ciudad, fecha) |>
  group_by(ciudad) |>
  mutate(m2_4t = m2 + lag(m2) + lag(m2, 2) + lag(m2, 3),
         g_licencias = 100 * (log(m2_4t) - log(lag(m2_4t, 4)))) |>
  ungroup()

# Instrumento: crecimiento anual de las licencias de Bogotá menos el del resto de capitales.
# Como en la versión original, el resto suma las capitales con dato en cada trimestre.
choque_licencias <- licencias |>
  filter(ciudad != "Sabana") |>
  summarise(bogota = sum(m2_4t[ciudad == "Bogotá"]), resto = sum(m2_4t[ciudad != "Bogotá"], na.rm = TRUE),
            .by = fecha) |>
  arrange(fecha) |>
  mutate(choque = 100 * (log(bogota) - log(lag(bogota, 4))) - 100 * (log(resto) - log(lag(resto, 4))),
         inst_r0 = choque, inst_r1 = lag(choque, 1), inst_r2 = lag(choque, 2), inst_r3 = lag(choque, 3),
         inst_r4 = lag(choque, 4), inst_r5 = lag(choque, 5), inst_r6 = lag(choque, 6), inst_r7 = lag(choque, 7),
         inst_r8 = lag(choque, 8), inst_ventana = (inst_r1 + inst_r2 + inst_r3 + inst_r4) / 4)

panel_nuevo <- panel |>
  left_join(ipc_ciudad, by = c("ciudad", "fecha")) |>
  left_join(desempleo, by = c("ciudad", "fecha")) |>
  left_join(select(licencias, ciudad, fecha, g_licencias), by = c("ciudad", "fecha")) |>
  left_join(select(choque_licencias, fecha, starts_with("inst_")), by = "fecha")

# -----------------------------------------------------------------------------
# 4. Bases de proyecciones locales (misma receta, tres paneles)
# -----------------------------------------------------------------------------
panel      <- panel_nuevo |> mutate(control = g_licencias)
cercanias  <- bind_rows(cercanias, exposiciones)
escenarios <- tibble(escenario = c("base", "carretera", "pasajeros", "migracion"), centro = "Bogotá",
                     fuera = "ninguna", medida = c("log_km", "carretera", "pasajeros", "migracion"))
source("02_codigo/receta_lp.R")
lp_14 <- lp |>
  group_by(escenario, ciudad, h) |>
  arrange(periodo, .by_group = TRUE) |>
  mutate(d_desempleo_l1 = lag(d_desempleo), d_desempleo_l2 = lag(d_desempleo, 2)) |>
  ungroup() |>
  mutate(z_g_centro = z * g_centro, across(starts_with("inst_"), ~ z * .x, .names = "z_{.col}"))

panel      <- panel_nuevo |> group_by(ciudad) |> mutate(y = y - 100 * log(ipc_ciudad), g = y - lag(y)) |> ungroup()
escenarios <- tibble(escenario = "real", centro = "Bogotá", fuera = "ninguna", medida = "log_km")
source("02_codigo/receta_lp.R")
lp_real <- lp

panel      <- panel16
cercanias  <- cercanias16
escenarios <- tibble(escenario = c("sabana", "sabana_sin_Villavicencio", "sabana_rango"), centro = "Bogotá",
                     fuera = c("ninguna", "Villavicencio", "ninguna"), medida = c("log_km", "log_km", "rango"))
source("02_codigo/receta_lp.R")
lp_16 <- lp

todas_las_bases <- bind_rows(lp_14, lp_real, lp_16)

# -----------------------------------------------------------------------------
# 5. M4 en cada variante, con wild bootstrap
# -----------------------------------------------------------------------------
m4 <- "z:g_centro + z:g_centro_l1 + z:g_centro_l2 + g_l1 + g_l2 + z:inflacion + z:g_resto_l1 + z:g_resto_l2 + ciudad:periodo"
fe <- "ciudad + fecha + ciudad_trim"

corridas <- tribble(
  ~hoja,                       ~escenario,                 ~regresores,
  "base_M4_14",                "base",                     m4,
  "M4_con_Sabana",             "sabana",                   m4,
  "M4_con_Sabana_sin_Villav",  "sabana_sin_Villavicencio", m4,
  "M4_con_Sabana_dist_rango",  "sabana_rango",             m4,
  "exp_carretera",             "carretera",                m4,
  "exp_pasajeros",             "pasajeros",                m4,
  "exp_migracion",             "migracion",                m4,
  "M4_real_IPC_propio",        "real",                     m4,
  "M4_mas_desempleo",          "base",                     paste(m4, "+ d_desempleo_l1 + d_desempleo_l2"),
  "M4_mas_licencias",          "base",                     paste(m4, "+ control_l1 + control_l2")
)

variantes <- corridas |>
  inner_join(nest(todas_las_bases, .by = c(escenario, h), .key = "datos"), by = "escenario",
             relationship = "many-to-many") |>
  mutate(
    datos      = map(datos, ~ mutate(.x, bloque = (periodo - 3) %/% 4)),
    formula    = paste("y_lp ~", regresores, "|", fe),
    mco        = map2(formula, datos, ~ feols(as.formula(.x), data = .y, panel.id = ~ ciudad + periodo)),
    beta       = map_dbl(mco, ~ coef(.x)["z:g_centro"]),
    ee_DK      = map2_dbl(mco, h, ~ se(.x, vcov = DK(.y + 1) ~ periodo, ssc = ssc(adj = FALSE))["z:g_centro"]),
    ee_cluster = map_dbl(mco, ~ se(.x, cluster = ~ ciudad, ssc = ssc(fixef.K = "full"))["z:g_centro"]),
    t_DK       = beta / ee_DK,
    t_cluster  = beta / ee_cluster,
    n_obs      = map_int(mco, nobs),
    lineal     = map2(str_replace(formula, fixed("|"), "+"), datos, ~ lm(as.formula(.x), data = .y)),
    n_param    = map_int(lineal, "rank"),
    p_wild_ciudad  = map_dbl(lineal, ~ pval(boottest(.x, param = "z:g_centro", clustid = "ciudad",
                                                     B = B_BOOT, type = "webb"))),
    p_wild_bloques = map_dbl(lineal, ~ pval(boottest(.x, param = "z:g_centro", clustid = "bloque",
                                                     B = B_BOOT, type = "rademacher")))
  ) |>
  select(hoja, h, beta, ee_DK, t_DK, ee_cluster, t_cluster, n_obs, n_param, p_wild_ciudad, p_wild_bloques)
message("Variantes de M4 listas")

# Carreras de caballos: cercanía en línea recta (z) frente a la medida alternativa (z2)
carreras <- lp_14 |>
  filter(escenario == "base") |>
  cross_join(tibble(alternativa = c("carretera", "pasajeros", "migracion"))) |>
  left_join(select(exposiciones, ciudad, alternativa = medida, valor = cercania), by = c("ciudad", "alternativa")) |>
  group_by(alternativa, h) |>
  mutate(z2 = (valor - mean(valor)) / sqrt(mean((valor - mean(valor))^2))) |>
  nest() |>
  ungroup() |>
  mutate(
    mco = map(data, ~ feols(as.formula(paste("y_lp ~", m4, "+ g_centro:z2 + g_centro_l1:z2 + g_centro_l2:z2 +",
                                             "inflacion:z2 + g_resto_l1:z2 + g_resto_l2:z2 |", fe)),
                            data = .x, panel.id = ~ ciudad + periodo)),
    dk  = map2(mco, h, ~ se(.x, vcov = DK(.y + 1) ~ periodo, ssc = ssc(adj = FALSE))),
    cl  = map(mco, ~ se(.x, cluster = ~ ciudad, ssc = ssc(adj = FALSE))),
    beta_prox = map_dbl(mco, ~ coef(.x)["z:g_centro"]),
    t_DK_prox = beta_prox / map_dbl(dk, "z:g_centro"),
    t_cl_prox = beta_prox / map_dbl(cl, "z:g_centro"),
    beta_alt  = map_dbl(mco, ~ coef(.x)["g_centro:z2"]),
    t_DK_alt  = beta_alt / map_dbl(dk, "g_centro:z2"),
    t_cl_alt  = beta_alt / map_dbl(cl, "g_centro:z2")
  ) |>
  select(alternativa, h, beta_prox:t_cl_alt)

# Bilateral: Sabana relativa al resto frente a Bogotá relativa al resto
bilateral_sabana <- panel16 |>
  group_by(fecha, periodo, trimestre) |>
  summarise(y_rel = y[ciudad == "Sabana"] - mean(y[!ciudad %in% c("Bogotá", "Sabana")]),
            g_rel = g[ciudad == "Sabana"] - mean(g[!ciudad %in% c("Bogotá", "Sabana")]),
            g_bog = g[ciudad == "Bogotá"] - mean(g[!ciudad %in% c("Bogotá", "Sabana")]), .groups = "drop") |>
  mutate(serie = "bilateral") |>
  cross_join(tibble(h = 0:8)) |>
  group_by(h) |>
  arrange(periodo, .by_group = TRUE) |>
  mutate(y_lp = lead(y_rel, first(h)) - lag(y_rel)) |>
  nest() |>
  ungroup() |>
  mutate(
    mco    = map(data, ~ feols(y_lp ~ g_bog + l(g_rel, 1:2) + l(g_bog, 1:2) | trimestre, data = .x,
                               panel.id = ~ serie + periodo)),
    beta   = map_dbl(mco, ~ coef(.x)["g_bog"]),
    ee     = map2_dbl(mco, h, ~ se(.x, vcov = DK(.y + 1) ~ periodo, ssc = ssc(adj = TRUE, fixef.K = "full"))["g_bog"]),
    t      = beta / ee,
    n_trim = map_int(mco, nobs)
  ) |>
  select(h, beta, ee, t, n_trim)

# -----------------------------------------------------------------------------
# 6. LP-IV: z*g_B instrumentada con z*(choque de licencias de Bogotá)
#    El instrumento es una sola serie de tiempo, así que la inferencia es
#    Driscoll-Kraay; el cluster por ciudad se reporta solo como referencia.
# -----------------------------------------------------------------------------
controles <- "z:g_centro_l1 + z:g_centro_l2 + g_l1 + g_l2 + z:inflacion + z:g_resto_l1 + z:g_resto_l2 + ciudad:periodo"

vi <- tribble(
  ~hoja,                              ~instrumento,     ~extra,
  "IV_licencias_ventana_1a4",         "inst_ventana",   "",
  "IV_ventana_con_licencias_propias", "inst_ventana",   "+ control_l1 + control_l2",
  "IV_licencias_rezago1",             "inst_r1",        "",
  "IV_licencias_rezago2",             "inst_r2",        "",
  "IV_licencias_rezago3",             "inst_r3",        "",
  "IV_licencias_rezago4",             "inst_r4",        ""
) |>
  cross_join(nest(filter(lp_14, escenario == "base"), .by = h, .key = "datos")) |>
  mutate(
    formula_vi = str_glue("y_lp ~ {controles} {extra} | {fe} | z_g_centro ~ z_{instrumento}"),
    formula_fr = str_glue("y_lp ~ z_{instrumento} + {controles} {extra} | {fe}"),
    vi_mco = map2(formula_vi, datos, ~ feols(as.formula(.x), data = .y, panel.id = ~ ciudad + periodo)),
    fr_mco = map2(formula_fr, datos, ~ feols(as.formula(.x), data = .y, panel.id = ~ ciudad + periodo)),
    param_inst = paste0("z_", instrumento),
    beta_IV = map_dbl(vi_mco, ~ coef(.x)["fit_z_g_centro"]),
    ee_DK   = map2_dbl(vi_mco, h, ~ se(.x, vcov = DK(.y + 1) ~ periodo, ssc = ssc(adj = FALSE))["fit_z_g_centro"]),
    t_DK    = beta_IV / ee_DK,
    t_cluster_ref = beta_IV / map_dbl(vi_mco, ~ se(.x, cluster = ~ ciudad, ssc = ssc(adj = FALSE))["fit_z_g_centro"]),
    primera = map(vi_mco, ~ .x$iv_first_stage[[1]]),
    coef_primera_etapa = map2_dbl(primera, param_inst, ~ coef(.x)[.y]),
    F_primera_etapa_DK = pmap_dbl(list(primera, h, param_inst),
                                  ~ (coef(..1)[..3] / se(..1, vcov = DK(..2 + 1) ~ periodo, ssc = ssc(adj = FALSE))[..3])^2),
    F_primera_etapa_cluster_ref = map2_dbl(primera, param_inst,
                                           ~ (coef(.x)[.y] / se(.x, cluster = ~ ciudad, ssc = ssc(adj = FALSE))[.y])^2),
    forma_reducida = map2_dbl(fr_mco, param_inst, ~ coef(.x)[.y]),
    t_Anderson_Rubin_DK = pmap_dbl(list(fr_mco, h, param_inst),
                                   ~ coef(..1)[..3] / se(..1, vcov = DK(..2 + 1) ~ periodo, ssc = ssc(adj = FALSE))[..3]),
    n = map_int(vi_mco, nobs)
  ) |>
  select(hoja, h, beta_IV, ee_DK, t_DK, t_cluster_ref, F_primera_etapa_DK, F_primera_etapa_cluster_ref,
         coef_primera_etapa, forma_reducida, t_Anderson_Rubin_DK, n)

# Primera etapa en serie de tiempo: crecimiento de Bogotá sobre el choque rezagado
primera_etapa <- panel_nuevo |>
  filter(ciudad == "Bogotá") |>
  select(fecha, periodo, g) |>
  left_join(choque_licencias, by = "fecha") |>
  mutate(serie = "bogota")

IV_primera_etapa_serie <- tibble(rezago = c(as.character(0:8), "ventana 1-4"),
                                 variable = c(paste0("inst_r", 0:8), "inst_ventana")) |>
  mutate(
    mco  = map(variable, ~ feols(as.formula(paste("g ~", .x, "+ l(g, 1:2)")), data = primera_etapa,
                                 panel.id = ~ serie + periodo)),
    coef = map2_dbl(mco, variable, ~ coef(.x)[.y]),
    t_NW = map2_dbl(mco, variable, ~ coef(.x)[.y] / se(.x, vcov = DK(2) ~ periodo, ssc = ssc(adj = FALSE))[.y]),
    F    = t_NW^2,
    T    = map_int(mco, nobs)
  ) |>
  select(rezago, coef, t_NW, F, T)

# -----------------------------------------------------------------------------
# 7. Licencias -> inicios de obra en Bogotá (ELIC vs CEED)
# -----------------------------------------------------------------------------
inicios <- read_csv(paste0(nuevos, "02_sabana_precios/dane_ceed_edificaciones_areas_trimestral.csv"), col_types = cols(divipola = "c")) |>
  filter(divipola == "11001", variable == "ceed_dane_obras_nuevas_iniciadas_53mpios") |>
  select(fecha, inicios = valor)

series_licencias <- elic |>
  filter(divipola == "11001", variable %in% c("area_aprobada_total", "area_aprobada_vivienda")) |>
  select(licencias = variable, fecha, lic = valor) |>
  inner_join(inicios, by = "fecha") |>
  arrange(licencias, fecha) |>
  group_by(licencias) |>
  mutate(serie = licencias, periodo = row_number(), trimestre = str_sub(fecha, -1),
         d_ini = log(inicios) - log(lag(inicios)), d_lic = log(lic) - log(lag(lic)),
         a_ini = log(inicios) - log(lag(inicios, 4)), a_lic = log(lic) - log(lag(lic, 4))) |>
  ungroup()

# Correlación entre cambios anuales, con las licencias rezagadas k trimestres
correlaciones <- series_licencias |>
  cross_join(tibble(rezago = 0:8)) |>
  group_by(licencias, rezago) |>
  mutate(a_lic_rezagada = lag(a_lic, first(rezago))) |>
  summarise(corr_cambio_anual = cor(a_ini, a_lic_rezagada, use = "complete.obs"), .groups = "drop")

# Rezagos distribuidos trimestrales: cambio en inicios sobre licencias de t a t-6
rezagos_distribuidos <- series_licencias |>
  nest(.by = licencias) |>
  mutate(mco = map(data, ~ feols(d_ini ~ l(d_lic, 0:6) | trimestre, data = .x, panel.id = ~ serie + periodo)),
         tabla = map(mco, ~ tibble(rezago = 0:6, elasticidad_rezago_distribuido = coef(.x),
                                   t_NW = coef(.x) / se(.x, vcov = DK(4) ~ periodo, ssc = ssc(adj = FALSE))))) |>
  select(licencias, tabla) |>
  unnest(tabla)

licencias_a_iniciaciones <- left_join(correlaciones, rezagos_distribuidos, by = c("licencias", "rezago"))

# -----------------------------------------------------------------------------
# 8. Rezagos de control: BIC y AIC de M4 con 1 a 4 rezagos (muestra común)
# -----------------------------------------------------------------------------
rezagos_texto <- c(
  "1" = "z:g_centro_l1 + g_l1 + z:g_resto_l1",
  "2" = "z:g_centro_l1 + z:g_centro_l2 + g_l1 + g_l2 + z:g_resto_l1 + z:g_resto_l2",
  "3" = "z:g_centro_l1 + z:g_centro_l2 + z:g_centro_l3 + g_l1 + g_l2 + g_l3 + z:g_resto_l1 + z:g_resto_l2 + z:g_resto_l3",
  "4" = "z:g_centro_l1 + z:g_centro_l2 + z:g_centro_l3 + z:g_centro_l4 + g_l1 + g_l2 + g_l3 + g_l4 + z:g_resto_l1 + z:g_resto_l2 + z:g_resto_l3 + z:g_resto_l4"
)

seleccion_rezagos_control <- expand_grid(h = c(0, 4), rezagos = 1:4) |>
  mutate(
    mco = map2(h, rezagos, ~ lm(as.formula(paste("y_lp ~ z:g_centro + z:inflacion + ciudad:periodo +", rezagos_texto[.y], "+", fe)),
                                data = filter(lp_14, escenario == "base", h == .x, periodo >= 5))),
    n = map_int(mco, nobs),
    parametros = map_int(mco, "rank"),
    log_ecm = n * log(map_dbl(mco, deviance) / n),
    BIC = log_ecm + parametros * log(n),
    AIC = log_ecm + 2 * parametros
  ) |>
  select(h, rezagos, n, parametros, BIC, AIC)

# -----------------------------------------------------------------------------
# 9. Excel y gráfico
# -----------------------------------------------------------------------------
notas <- tibble(contenido = c(
  "Pruebas con datos_nuevos sobre M4 (efectos fijos de ciudad, tiempo, ciudad x trimestre, tendencia por ciudad; z*inflacion; z*rezagos del ciclo nacional).",
  str_glue("p_wild_*: wild bootstrap con {B_BOOT} repeticiones (fwildclusterboot), igual que el modelo final."),
  "M4_con_Sabana: agrega el dominio Cundinamarca/Sabana del IPVN DANE (12 municipios; centroide para la distancia).",
  "exp_*: exposicion = -ln km por carretera (SICE-TAC), ln pasajeros anuales de la ruta con Bogota (Aerocivil, promedio 2022-2025), ln migrantes desde Bogota por mil hab. del departamento (CNPV 2018, 5 anos).",
  "carrera_prox_vs_*: proximidad en linea recta (prox) y medida alternativa (alt) en la misma regresion.",
  "M4_real_IPC_propio: IPVN deflactado con el IPC de cada ciudad (base 2018). M4_mas_desempleo / M4_mas_licencias: rezagos 1-2 del cambio en el desempleo GEIH / del crecimiento anual de m2 licenciados de vivienda (ELIC).",
  "IV_licencias_ventana_1a4 (PREFERIDA): instrumento = promedio de los rezagos 1 a 4 del choque de licencias (Bogota - resto de capitales, crecimiento anual de m2 de vivienda). Valor critico F efectivo Montiel Olea-Pflueger (10%): 23,1.",
  "IV_*: F de primera etapa y Anderson-Rubin con errores Driscoll-Kraay (el instrumento es una serie de tiempo; el F por cluster es solo referencia).",
  str_glue("Semilla {SEMILLA}. Estimado en R con fixest (02_codigo/05_datos_nuevos.R).")
))

hojas <- c(
  list(Notas = notas),
  variantes |> filter(str_detect(hoja, "^base|Sabana")) |> split(~ hoja) |> map(~ select(.x, -hoja)),
  list(bilateral_Sabana = bilateral_sabana, medidas_exposicion = medidas_exposicion),
  variantes |> filter(str_starts(hoja, "exp_|M4_real|M4_mas")) |> split(~ hoja) |> map(~ select(.x, -hoja)),
  carreras |> split(~ alternativa) |> map(~ select(.x, -alternativa)) |> set_names(~ paste0("carrera_prox_vs_", .x)),
  vi |> split(~ hoja) |> map(~ select(.x, -hoja)),
  list(IV_primera_etapa_serie = IV_primera_etapa_serie,
       licencias_a_iniciaciones = licencias_a_iniciaciones,
       seleccion_rezagos_control = seleccion_rezagos_control)
) |>
  map(~ mutate(.x, across(where(is.numeric), ~ round(.x, 5))))

write_xlsx(hojas, "03_resultados/Resultados_datos_nuevos.xlsx")
write_rds(hojas, "03_resultados/datos_nuevos.rds")      # lo usa 06_figuras_presentacion.R

etiquetas <- tribble(
  ~hoja,                       ~etiqueta,                                  ~color,
  "base_M4_14",                "M4 base (14 ciudades)",                    "#2563eb",
  "M4_real_IPC_propio",        "Real, IPC de cada ciudad",                 "#2563eb",
  "M4_mas_desempleo",          "+ desempleo GEIH",                         "#2563eb",
  "M4_mas_licencias",          "+ licencias propias ELIC",                 "#2563eb",
  "exp_carretera",             "Exposición: km carretera",                 "#2563eb",
  "exp_migracion",             "Exposición: migración",                    "#2563eb",
  "exp_pasajeros",             "Exposición: pasajeros aéreos",             "#94a3b8",
  "M4_con_Sabana",             "+ Sabana (-ln km)",                        "#d97706",
  "M4_con_Sabana_dist_rango",  "+ Sabana (rango de distancia)",            "#d97706",
  "IV_licencias_ventana_1a4",  "IV licencias Bogotá (ventana 1-4 trim.)",  "#7c3aed"
)

bind_rows(
  variantes |> filter(h == 4) |> transmute(hoja, beta, ee = ee_cluster),
  vi |> filter(h == 4, hoja == "IV_licencias_ventana_1a4") |> transmute(hoja, beta = beta_IV, ee = ee_DK)
) |>
  inner_join(etiquetas, by = "hoja") |>
  mutate(etiqueta = fct_rev(factor(etiqueta, levels = etiquetas$etiqueta))) |>
  ggplot(aes(beta, etiqueta, color = color)) +
  geom_vline(xintercept = 0, color = "grey50") +
  geom_vline(xintercept = variantes$beta[variantes$hoja == "base_M4_14" & variantes$h == 4], color = "#2563eb", linetype = "dotted") +
  geom_errorbar(aes(xmin = beta - 1.645 * ee, xmax = beta + 1.645 * ee), width = 0, orientation = "y", linewidth = 1) +
  geom_point(size = 2.5) +
  scale_color_identity() +
  labs(title = "Datos nuevos: efecto a 4 trimestres, intervalos al 90%",
       x = "beta a 4 trimestres (pp por +1 d.e. de exposición, por 1 pp de Bogotá)", y = NULL,
       caption = "Errores por cluster de ciudad; IV con Driscoll-Kraay.") +
  theme_minimal(base_size = 10)
ggsave("04_figuras/LP_datos_nuevos.png", width = 9, height = 5.2, dpi = 150, bg = "white")

message("Datos nuevos listos")
