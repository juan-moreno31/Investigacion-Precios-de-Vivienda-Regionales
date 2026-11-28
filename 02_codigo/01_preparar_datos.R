# =============================================================================
# 01 · Preparar datos
# Arma el panel trimestral de precios de vivienda nueva (IPVN DANE, 15 áreas
# urbanas, 2016Q1-2026Q2), las distancias entre ciudades y las matrices W.
# Es el único script que abre "Datos y Estimaciones_SpVAR.xlsx": los demás
# leen lo que se guarda aquí, en 01_datos/procesados.
# Se corre desde la carpeta del proyecto (organizar_todo.bat ya lo hace).
# =============================================================================

library(tidyverse)
library(readxl)
library(geosphere)

base_excel <- "01_datos/Datos y Estimaciones_SpVAR.xlsx"
dir.create("01_datos/procesados", showWarnings = FALSE)

# Regiones (solo se usan en M5, región x tiempo)
regiones <- tribble(
  ~ciudad,         ~region,
  "Barranquilla",  "Norte",        "Cartagena",     "Norte",
  "Bucaramanga",   "Norte",        "Cúcuta",        "Norte",
  "Medellín",      "Noroccidente", "Manizales",     "Noroccidente",
  "Pereira",       "Noroccidente", "Armenia",       "Noroccidente",
  "Cali",          "Suroccidente", "Popayán",       "Suroccidente",
  "Pasto",         "Suroccidente", "Ibagué",        "Centro",
  "Neiva",         "Centro",       "Villavicencio", "Centro",
  "Bogotá",        "Centro"
)

ciudades <- read_excel(base_excel, sheet = "ciudades") |>
  left_join(regiones, by = "ciudad")

# Panel: y = 100 * ln IPVN nominal, g = crecimiento trimestral en pp,
# inflacion = 100 * cambio en ln IPC nacional
panel <- read_excel(base_excel, sheet = "panel_largo") |>
  select(ciudad, fecha, ipvn_nominal, ipc_nacional, ipvn_real = ipvn_real_base_2016Q1, ln_ipvn_real) |>
  arrange(ciudad, fecha) |>
  group_by(ciudad) |>
  mutate(
    periodo   = row_number() - 1,          # 0 = 2016Q1
    trimestre = str_sub(fecha, -1),
    y         = 100 * log(ipvn_nominal),
    g         = y - lag(y),
    inflacion = 100 * (log(ipc_nacional) - log(lag(ipc_nacional)))
  ) |>
  ungroup() |>
  left_join(select(ciudades, ciudad, region, lat, lon), by = "ciudad")

# Distancia en línea recta (haversine, radio 6.371 km) entre todos los pares
distancias <- expand_grid(centro = ciudades$ciudad, ciudad = ciudades$ciudad) |>
  filter(centro != ciudad) |>
  left_join(select(ciudades, centro = ciudad, lat_c = lat, lon_c = lon), by = "centro") |>
  left_join(select(ciudades, ciudad, lat, lon), by = "ciudad") |>
  mutate(km = distHaversine(cbind(lon, lat), cbind(lon_c, lat_c), r = 6371)) |>
  select(centro, ciudad, km)

# Crédito hipotecario: saldo de cartera de vivienda por área urbana
# (Superfinanciera, suma de los municipios de cada área). Crecimiento en pp.
credito <- read_csv("01_datos/externos/credito_vivienda_AM.csv", show_col_types = FALSE) |>
  pivot_longer(-q, names_to = "ciudad", values_to = "saldo_vivienda") |>
  rename(fecha = q) |>
  arrange(ciudad, fecha) |>
  group_by(ciudad) |>
  mutate(g_credito = 100 * (log(saldo_vivienda) - log(lag(saldo_vivienda)))) |>
  ungroup()

# Tasa de política BanRep (BIS, mensual): promedio trimestral y su cambio.
# organizar_todo.bat la copia desde ..\Aciur\datos; si no aparece, M7 se omite.
archivo_tasa <- list.files("01_datos/externos", pattern = "^tasa_politica_BanRep_mensual_BIS\\.csv$",
                           recursive = TRUE, full.names = TRUE)

tasa <- archivo_tasa |>
  map(read_csv, show_col_types = FALSE) |>
  bind_rows(tibble(mes = character(), tpm = double())) |>
  mutate(fecha = paste0(str_sub(mes, 1, 4), "Q", ceiling(as.numeric(str_sub(mes, 6, 7)) / 3))) |>
  group_by(fecha) |>
  summarise(tpm = mean(tpm)) |>
  mutate(d_tpm = tpm - lag(tpm))

panel <- panel |>
  left_join(select(credito, ciudad, fecha, g_credito), by = c("ciudad", "fecha")) |>
  left_join(select(tasa, fecha, d_tpm), by = "fecha")

# Cercanía de cada ciudad a cada posible centro, con las tres medidas que se usan:
# -ln(km) (la principal), -km (lineal) y -rango de la distancia
cercanias <- distancias |>
  group_by(centro) |>
  mutate(log_km = -log(km), km_lineal = -km, rango = -rank(km)) |>
  ungroup() |>
  pivot_longer(c(log_km, km_lineal, rango), names_to = "medida", values_to = "cercania")

# Matrices W del SpVAR: peso de cada centro (columna) en la fila de cada ciudad
matrices_w <- tibble(hoja = c("W_inv_distancia", "W_knn5", "W_dist_economica"),
                     medida = c("inv_distancia", "knn5", "dist_economica_original")) |>
  mutate(w = map(hoja, ~ read_excel(base_excel, sheet = .x) |> rename(ciudad = 1))) |>
  unnest(w) |>
  pivot_longer(all_of(ciudades$ciudad), names_to = "centro", values_to = "cercania") |>
  filter(ciudad != centro) |>
  select(centro, ciudad, medida, cercania)

write_rds(panel, "01_datos/procesados/panel.rds")
write_rds(matrices_w, "01_datos/procesados/matrices_w.rds")
write_rds(cercanias, "01_datos/procesados/cercanias.rds")
write_rds(distancias, "01_datos/procesados/distancias.rds")
write_rds(ciudades, "01_datos/procesados/ciudades.rds")
write_csv(panel, "01_datos/procesados/panel.csv")

message("Panel listo: ", n_distinct(panel$ciudad), " ciudades, ", n_distinct(panel$fecha), " trimestres")
