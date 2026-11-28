# =============================================================================
# Receta: base de proyecciones locales
# No se corre sola. Cada script la llama con source() después de definir:
#   panel       ciudad, fecha, periodo, trimestre, region, y, g, inflacion (+ controles)
#   cercanias   centro, ciudad, medida, cercania
#   escenarios  escenario, centro, fuera, medida
# y deja en memoria `lp`: una fila por escenario x horizonte x ciudad x trimestre.
#
#   y_lp      = y_{i,t+h} - y_{i,t-1}  (crecimiento acumulado, pp)
#   g_centro  = crecimiento del centro (Bogotá) en t
#   g_resto   = crecimiento promedio de las demás ciudades respuesta (sin i ni el centro)
#   z         = cercanía al centro, estandarizada entre las ciudades respuesta
#   *_l1..l4  = rezagos
# =============================================================================

lp <- escenarios |>
  cross_join(panel) |>
  group_by(escenario, fecha) |>
  mutate(g_centro = g[ciudad == centro]) |>
  filter(ciudad != centro, !str_detect(fuera, fixed(ciudad))) |>
  mutate(g_resto = (sum(g) - g) / (n() - 1)) |>
  ungroup() |>
  left_join(cercanias, by = c("centro", "ciudad", "medida")) |>
  group_by(escenario) |>
  # desviación estándar poblacional 
  mutate(z = (cercania - mean(cercania)) / sqrt(mean((cercania - mean(cercania))^2))) |>
  group_by(escenario, ciudad) |>
  arrange(periodo, .by_group = TRUE) |>
  mutate(across(c(g, g_centro, g_resto, inflacion, any_of(c("g_credito", "d_tpm", "control"))),
                list(l1 = ~ lag(.x, 1), l2 = ~ lag(.x, 2), l3 = ~ lag(.x, 3), l4 = ~ lag(.x, 4)))) |>
  ungroup() |>
  mutate(ciudad_trim = paste(ciudad, trimestre), region_fecha = paste(region, fecha)) |>
  cross_join(tibble(h = 0:8)) |>
  group_by(escenario, h, ciudad) |>
  arrange(periodo, .by_group = TRUE) |>
  mutate(y_lp = lead(y, first(h)) - lag(y)) |>
  ungroup()
