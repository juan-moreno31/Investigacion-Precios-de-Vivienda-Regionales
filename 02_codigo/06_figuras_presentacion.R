# =============================================================================
# 06 · Mapas y figuras de la presentación ACIUR 2026
# Usa las salidas de los scripts 01 a 05 (los .rds de 01_datos/procesados y
# 03_resultados, no los Excel) y escribe los PDF en 05_presentacion/mapas.
# Paleta: navy / teal / amber. Mapas base del MGN (DANE) en 05_presentacion/datos_mapa.
# =============================================================================

library(tidyverse)
library(sf)
library(patchwork)
library(scales)

sf_use_s2(FALSE)

NAVY  <- "#1A3C6E"
TEAL  <- "#2E8B8B"
AMBER <- "#E0792E"
GRIS  <- "#9AA3AD"

escala_teal <- c("#DDEFEF", "#5FB3B3", TEAL, NAVY)
escala_div  <- c(AMBER, "#F5D2B5", "#F4F4F4", "#9CCFCF", TEAL, NAVY)
# En las escalas divergentes el blanco queda en 0: los seis colores se ubican en
# (mín, 0,6 mín, 0,2 mín, 0,2 máx, 0,6 máx, máx)

# Números con coma decimal y signo menos tipográfico
coma0 <- label_number(accuracy = 1, decimal.mark = ",", style_negative = "minus")
coma1 <- label_number(accuracy = 0.1, decimal.mark = ",", style_negative = "minus")
coma2 <- label_number(accuracy = 0.01, decimal.mark = ",", style_negative = "minus")

salida      <- "05_presentacion/mapas/"
dir.create(salida, showWarnings = FALSE)

theme_set(theme_minimal(base_family = "serif", base_size = 10) +
            theme(panel.grid.minor = element_blank(), plot.title = element_text(color = NAVY, size = 10)))

tema_mapa <- theme_void(base_family = "serif", base_size = 9) +
  theme(panel.background = element_rect(fill = "#E9EEF2", color = NA),
        legend.position = "bottom", legend.title.position = "bottom",
        legend.title = element_text(size = 8.2, hjust = 0.5), legend.text = element_text(size = 7.5),
        legend.key.width = unit(1.6, "cm"), legend.key.height = unit(0.25, "cm"))


# -----------------------------------------------------------------------------
# Datos
# -----------------------------------------------------------------------------
ciudades   <- read_rds("01_datos/procesados/ciudades.rds")
distancias <- read_rds("01_datos/procesados/distancias.rds")

C <- ciudades |>
  left_join(filter(distancias, centro == "Bogotá") |> select(ciudad, km), by = "ciudad") |>
  mutate(cercania = -log(km),
         z = (cercania - mean(cercania, na.rm = TRUE)) / sqrt(mean((cercania - mean(cercania, na.rm = TRUE))^2, na.rm = TRUE)))
bogota <- filter(C, ciudad == "Bogotá")

# Posición de cada etiqueta respecto al punto (grados) y alineación
etiquetas <- tribble(
  ~ciudad,         ~dx,   ~dy,   ~hjust,
  "Barranquilla",   0.35,  0.15, 0,    "Cartagena",    -0.35, -0.05, 1,    "Cúcuta",        0.35,  0.10, 0,
  "Bucaramanga",    0.35, -0.05, 0,    "Medellín",     -0.35,  0.10, 1,    "Manizales",    -0.50,  0.42, 1,
  "Pereira",       -0.50,  0.08, 1,    "Armenia",      -0.50, -0.28, 1,    "Ibagué",        0.05, -0.50, 0.5,
  "Bogotá",         0.40,  0.15, 0,    "Villavicencio", 0.35, -0.30, 0,    "Cali",         -0.35,  0.00, 1,
  "Neiva",          0.35, -0.05, 0,    "Popayán",      -0.35,  0.05, 1,    "Pasto",         0.35, -0.12, 0
) |>
  left_join(select(C, ciudad, lat, lon), by = "ciudad")

departamentos <- st_read("05_presentacion/datos_mapa/mapa_departamentos_MGN.json", quiet = TRUE) |> st_set_crs(4326)
municipios    <- st_read("05_presentacion/datos_mapa/cundinamarca_bogota_mpios.json", quiet = TRUE) |>
  st_set_crs(4326) |>
  st_cast("LINESTRING") |>
  st_cast("POLYGON")

anillos <- expand_grid(km = c(100, 250, 500), angulo = seq(0, 2 * pi, length.out = 200)) |>
  mutate(lon = bogota$lon + km / (111 * cos(bogota$lat * pi / 180)) * cos(angulo),
         lat = bogota$lat + km / 111 * sin(angulo))

# Capas que se repiten en los mapas del país
mapa_base <- list(
  geom_sf(data = departamentos, fill = "#FAFAF8", color = "#C5CACF", linewidth = 0.2),
  coord_sf(xlim = c(-79.6, -66.6), ylim = c(-4.4, 12.7), expand = FALSE),
  tema_mapa
)
con_anillos <- list(
  geom_path(data = anillos, aes(lon, lat, group = km), color = "#7A8590", linewidth = 0.3, linetype = "dashed"),
  geom_text(data = distinct(anillos, km), aes(x = bogota$lon - 0.12, y = bogota$lat + km / 111 + 0.05,
                                              label = paste(km, "km")),
            family = "serif", fontface = "italic", size = 2.4, color = "#5E6873", hjust = 1, vjust = 0)
)
con_etiquetas <- list(
  geom_text(data = etiquetas, aes(lon + dx, lat + dy, label = ciudad, hjust = hjust,
                                  fontface = c("plain", "bold")[(ciudad == "Bogotá") + 1]),
            family = "serif", size = 2.8, color = "#1b1b1b"),
  geom_text(data = bogota, aes(lon, lat), label = "★", size = 6, color = NAVY)
)

# Salidas de los scripts 02 a 05
espacial     <- read_rds("03_resultados/lp_espacial.rds")
modelo_final <- read_rds("03_resultados/modelo_final.rds")
pruebas      <- read_rds("03_resultados/pruebas_adicionales.rds")
nuevos       <- read_rds("03_resultados/datos_nuevos.rds")

het   <- espacial$sm_por_ciudad |> left_join(C, by = "ciudad")
supt  <- pruebas$supt_ciudad
adel  <- pruebas$adelantos
plac  <- modelo_final$placebo_centros_M4
m4    <- modelo_final$M4
iv    <- nuevos$IV_licencias_ventana_1a4
etapa <- nuevos$IV_primera_etapa_serie
expo  <- nuevos$medidas_exposicion |> left_join(select(C, ciudad, lat, lon), by = "ciudad")

# -----------------------------------------------------------------------------
# Mapas del modelo
# -----------------------------------------------------------------------------
cercania <- ggplot() + mapa_base + con_anillos +
  geom_point(data = filter(C, ciudad != "Bogotá"), aes(lon, lat, fill = z), shape = 21, size = 3.4, color = "#222222", stroke = 0.3) +
  con_etiquetas +
  annotate("text", x = -79.4, y = -4.1, label = "Anillos: distancia en línea recta a Bogotá", hjust = 0,
           family = "serif", fontface = "italic", size = 2.4) +
  scale_fill_gradientn(colours = escala_teal, oob = squish, limits = c(-1.7, 2.1),
                       name = expression("Cercanía a Bogotá " * z[i] == -ln(km) * ", estandarizada"))
ggsave(paste0(salida, "map5_cercania.pdf"), cercania, width = 4.1, height = 5.3, device = cairo_pdf)

gradiente <- ggplot() + mapa_base + con_anillos +
  geom_segment(data = het, aes(x = bogota$lon, y = bogota$lat, xend = lon, yend = lat), color = "#B8C0C8", linewidth = 0.25) +
  geom_point(data = het, aes(lon, lat, fill = prom_h0_4), shape = 21, size = 3.3, color = "#222222", stroke = 0.3) +
  con_etiquetas +
  annotate("text", x = -79.4, y = -4.1, label = "Regresión por ciudad, sin matriz W", hjust = 0,
           family = "serif", fontface = "italic", size = 2.4) +
  scale_fill_gradientn(colours = escala_div, oob = squish, values = rescale(c(-1.8, -1.08, -0.36, 0.38, 1.14, 1.9)), limits = c(-1.8, 1.9),
                       breaks = seq(-1.5, 1.5, 0.5), name = expression("Respuesta a +1 pp en Bogotá (" * beta * " promedio, h = 0-4)"))
ggsave(paste0(salida, "map6_gradiente.pdf"), gradiente, width = 4.1, height = 5.3, device = cairo_pdf)

canales <- ggplot() + mapa_base +
  geom_segment(data = expo, aes(x = bogota$lon, y = bogota$lat, xend = lon, yend = lat,
                                linewidth = 0.15 + 2 * pasajeros_anuales / max(pasajeros_anuales)),
               color = AMBER, alpha = 0.75, lineend = "round", show.legend = FALSE) +
  scale_linewidth_identity() +
  geom_point(data = expo, aes(lon, lat, fill = migr_por_mil), shape = 21, size = 3.4, color = "#222222", stroke = 0.3) +
  con_etiquetas +
  annotate("text", x = -79.4, y = c(-3.55, -4.1), hjust = 0, family = "serif", fontface = "italic", size = 2.4,
           label = c("Grosor: pasajeros aéreos anuales con Bogotá", "(Aerocivil, promedio 2022–2025; máx. 3,9 M Medellín)")) +
  scale_fill_gradientn(colours = escala_teal, oob = squish, limits = c(0, 27), name = "Migrantes desde Bogotá por mil hab. del depto. (CNPV 2018)")
ggsave(paste0(salida, "map7_canales.pdf"), canales, width = 4.1, height = 5.3, device = cairo_pdf)

# Zoom a la Sabana con polígonos municipales
unidades <- read_csv("01_datos/datos_nuevos/00_divipola/unidades_A_y_B.csv", col_types = cols(divipola = "c"))
sabana   <- filter(unidades, grupo_B_estricto, area_ipvn == "Cundinamarca/Sabana")
soacha   <- filter(unidades, divipola == "25754")
centro_sabana <- summarise(sabana, lon = mean(longitud), lat = mean(latitud))

desplazamientos <- tribble(
  ~municipio,   ~dx,    ~dy,    ~hjust,
  "Madrid",     -0.02,  0.025,  1,   "Mosquera",  -0.02, -0.03,  1,   "Funza",      0.015,  0.02, 0,
  "Cota",        0.015, -0.012, 0,   "Chía",       0.015, 0,     0,   "Cajicá",     0.015,  0.012, 0,
  "Tabio",      -0.015,  0.015, 1,   "Tenjo",     -0.015, -0.01,  1,   "Zipaquirá",  0.015,  0, 0,
  "Facatativá",  0,      0.03,  0.5, "La Calera",  0.015, 0,     0,   "Sibaté",     0.015, -0.015, 0
)

municipios <- municipios |>
  mutate(tipo = case_match(divipola, "11001" ~ "Bogotá", "25754" ~ "Soacha", sabana$divipola ~ "Sabana", .default = "otro"))

anillo_25 <- tibble(angulo = seq(0, 2 * pi, length.out = 200)) |>
  mutate(lon = bogota$lon + 25 / (111 * cos(bogota$lat * pi / 180)) * cos(angulo), lat = bogota$lat + 25 / 111 * sin(angulo))

mapa_sabana <- ggplot() +
  geom_sf(data = municipios, aes(fill = tipo, alpha = tipo, color = tipo), linewidth = 0.3) +
  scale_fill_manual(values = c(Bogotá = NAVY, Soacha = NAVY, Sabana = TEAL, otro = "#FAFAF8")) +
  scale_color_manual(values = c(Bogotá = NAVY, Soacha = NAVY, Sabana = "#2B5F5F", otro = "#BFC5CB")) +
  scale_alpha_manual(values = c(Bogotá = 0.16, Soacha = 0.10, Sabana = 0.30, otro = 1)) +
  geom_path(data = anillo_25, aes(lon, lat), color = "#7A8590", linewidth = 0.3, linetype = "dashed") +
  annotate("text", x = bogota$lon - 0.03, y = bogota$lat + 25 / 111 + 0.01, label = "25 km", family = "serif",
           fontface = "italic", size = 2.4, color = "#5E6873") +
  geom_point(data = sabana, aes(longitud, latitud), shape = 21, fill = TEAL, color = "#1b1b1b", size = 1.3, stroke = 0.3) +
  geom_text(data = left_join(sabana, desplazamientos, by = "municipio"),
            aes(longitud + dx, latitud + dy, label = municipio, hjust = hjust), family = "serif", size = 2.4) +
  annotate("text", x = soacha$longitud + 0.01, y = soacha$latitud - 0.02, label = "Soacha", hjust = 0,
           family = "serif", size = 2.4, color = "#3c4a5e") +
  geom_point(data = centro_sabana, aes(lon, lat), shape = 4, size = 2.5, stroke = 1.2, color = AMBER) +
  annotate("text", x = centro_sabana$lon - 0.01, y = centro_sabana$lat + 0.03, label = "centroide Sabana",
           hjust = 1, family = "serif", fontface = "bold", size = 2.5, color = AMBER) +
  geom_text(data = bogota, aes(lon, lat), label = "★", size = 5.5, color = NAVY) +
  annotate("text", x = bogota$lon + 0.02, y = bogota$lat - 0.035, label = "Bogotá", hjust = 0,
           family = "serif", fontface = "bold", size = 3, color = NAVY) +
  coord_sf(xlim = c(-74.56, -73.80), ylim = c(4.36, 5.12), expand = FALSE) +
  labs(caption = "Verde: los 12 municipios del dominio Sabana del IPVN.\nAzul: Bogotá y Soacha (IPVN de Bogotá). Polígonos: MGN, DANE.") +
  theme_void(base_family = "serif") +
  theme(panel.background = element_rect(fill = "#F4F4F1", color = NA), legend.position = "none",
        plot.caption = element_text(hjust = 0, face = "italic", size = 7))
ggsave(paste0(salida, "map8_sabana.pdf"), mapa_sabana, width = 4.6, height = 4.6, device = cairo_pdf)

turismo <- ggplot() + mapa_base +
  geom_point(data = C |> mutate(vocacion = case_match(vocacion_turistica_evi,
                                                      c("alta", "media-alta") ~ "alta / media-alta",
                                                      c("media", "media-baja", "media-baja (sesgo frontera)") ~ "media / media-baja",
                                                      "media (referencia/dominante)" ~ "referencia (Bogotá)",
                                                      .default = "sin dato EVI (baja, inferida)")),
             aes(lon, lat, fill = vocacion, size = 30 + replace_na(gasto_diario_usd_evi, 0) * 1.1),
             shape = 21, color = "#222222", stroke = 0.3) +
  scale_size_area(max_size = 7, guide = "none") +
  scale_fill_manual(values = c("alta / media-alta" = AMBER, "media / media-baja" = TEAL,
                               "referencia (Bogotá)" = NAVY, "sin dato EVI (baja, inferida)" = "#D9DDE1"),
                    name = "Vocación turística (EVI)") +
  geom_text(data = etiquetas, aes(lon + dx, lat + dy, label = ciudad, hjust = hjust,
                                  fontface = c("plain", "bold")[(ciudad %in% c("Cartagena", "Medellín")) + 1]),
            family = "serif", size = 2.8) +
  labs(caption = "Tamaño: gasto diario del visitante (USD), EVI DANE-FONTUR,\nI trimestre 2025; solo 6 ciudades reportadas") +
  theme(legend.position = "inside", legend.position.inside = c(0.22, 0.12), legend.key.width = unit(0.3, "cm"),
        legend.title.position = "top", legend.background = element_rect(fill = "white", color = "#cccccc"),
        plot.caption = element_text(hjust = 0, face = "italic", size = 7)) +
  guides(fill = guide_legend(override.aes = list(size = 3), ncol = 1))
ggsave(paste0(salida, "map3_turismo.pdf"), turismo, width = 4.1, height = 5.3, device = cairo_pdf)

# -----------------------------------------------------------------------------
# Figuras del modelo
# -----------------------------------------------------------------------------
pico <- slice_max(supt, beta)

irf <- supt |>
  left_join(select(m4, h, ee_cluster), by = "h") |>
  ggplot(aes(h, beta)) +
  geom_ribbon(aes(ymin = banda90_supt_inf, ymax = banda90_supt_sup, fill = "banda simultánea 90 % (sup-t)"), alpha = 0.10) +
  geom_linerange(aes(ymin = beta - 1.645 * ee_cluster, ymax = beta + 1.645 * ee_cluster,
                     color = "intervalo 90 % por horizonte"), linewidth = 1.1) +
  geom_line(color = NAVY, linewidth = 0.9) +
  geom_point(color = NAVY, size = 2) +
  geom_hline(yintercept = 0, color = "#333333", linewidth = 0.4) +
  annotate("text", x = pico$h, y = pico$beta, label = coma2(pico$beta), vjust = -1.2, fontface = "bold",
           color = NAVY, family = "serif") +
  scale_fill_manual(values = NAVY, name = NULL) +
  scale_color_manual(values = TEAL, name = NULL) +
  scale_x_continuous(breaks = 0:8) +
  labs(x = "trimestres después del choque (h)", y = "pp adicionales por +1 d.e. de cercanía") +
  theme(legend.position = "inside", legend.position.inside = c(0.2, 0.88), legend.spacing.y = unit(0, "pt"),
        panel.grid.major.x = element_blank())
ggsave(paste0(salida, "lp_fig1_irf.pdf"), irf, width = 6.2, height = 3.5, device = cairo_pdf)

gradiente_fig <- het |>
  ggplot(aes(dist_bogota_km, prom_h0_4)) +
  geom_smooth(method = "lm", formula = y ~ log(x), se = FALSE, fullrange = TRUE, color = AMBER, linetype = "dashed", linewidth = 0.7) +
  geom_hline(yintercept = 0, color = "#333333", linewidth = 0.3) +
  geom_point(shape = 21, fill = TEAL, color = "#222222", size = 2.2) +
  geom_text(aes(label = ciudad), hjust = -0.12, vjust = -0.3, size = 2.6, family = "serif") +
  annotate("text", x = Inf, y = Inf, hjust = 1.1, vjust = 1.5, color = NAVY, family = "serif",
           label = paste("Spearman =", coma2(cor(het$dist_bogota_km, het$prom_h0_4, method = "spearman")))) +
  scale_x_log10(breaks = c(80, 150, 300, 600), limits = c(70, 900)) +
  labs(x = "km a Bogotá (escala log)", y = expression(beta * " por ciudad (promedio h = 0-4)"))
ggsave(paste0(salida, "lp_fig2_gradiente.pdf"), gradiente_fig, width = 4.6, height = 3.6, device = cairo_pdf)

adelantos_fig <- adel |>
  mutate(etiqueta = c("pasado, 1 trim.", "pasado, 2 trim.", "pasado, 3 trim.", "pasado, 4 trim.",
                      "choque t+1", "choque t+2", "choque t (referencia)"),
         etiqueta = fct_rev(fct_inorder(etiqueta)), referencia = str_detect(prueba, "referencia")) |>
  ggplot(aes(beta, etiqueta, color = referencia)) +
  geom_vline(xintercept = 0, color = "#333333", linewidth = 0.4) +
  geom_errorbar(aes(xmin = beta - 1.645 * ee_cluster, xmax = beta + 1.645 * ee_cluster), width = 0.25, orientation = "y") +
  geom_point(size = 2) +
  scale_color_manual(values = c(GRIS, NAVY), guide = "none") +
  labs(title = "Adelantos: el choque no anticipa", x = "coeficiente (IC 90 %)", y = NULL)

placebo_fig <- plac |>
  ggplot(aes(prom_h0_4, fct_reorder(centro, prom_h0_4), fill = centro == "Bogotá")) +
  geom_col(show.legend = FALSE) +
  geom_vline(xintercept = 0, color = "#333333", linewidth = 0.4) +
  scale_fill_manual(values = c("#C9CED4", NAVY)) +
  labs(title = "Placebo: cada ciudad como centro", x = expression(beta * " promedio h = 0-4"), y = NULL)

ggsave(paste0(salida, "lp_fig3_falsificacion.pdf"), adelantos_fig + placebo_fig + plot_layout(widths = c(1.05, 1)),
       width = 8.4, height = 3.5, device = cairo_pdf)

primera_fig <- etapa |>
  filter(rezago != "ventana 1-4") |>
  mutate(rezago = as.integer(rezago), ventana = between(rezago, 1, 4)) |>
  ggplot(aes(rezago, t_NW, fill = ventana)) +
  annotate("rect", xmin = 0.5, xmax = 4.5, ymin = -Inf, ymax = Inf, fill = NAVY, alpha = 0.07) +
  geom_col(width = 0.62, show.legend = FALSE) +
  geom_text(aes(label = coma1(t_NW), vjust = 1.4 - 1.8 * (t_NW > 0)), size = 2.8, family = "serif") +
  geom_hline(yintercept = 0, color = "#333333", linewidth = 0.4) +
  geom_hline(yintercept = c(-2, 2), color = "#8C949C", linewidth = 0.3, linetype = "dashed") +
  annotate("text", x = 2.5, y = 4.3, label = "ventana usada (1–4)", fontface = "bold", color = NAVY, family = "serif", size = 3) +
  annotate("text", x = 7, y = -1.2, label = "signo invertido:\nlicencias tras\nprecios altos", color = "#555555",
           family = "serif", size = 2.6) +
  scale_fill_manual(values = c("#C9CED4", NAVY)) +
  scale_x_continuous(breaks = 0:8) +
  coord_cartesian(ylim = c(-4.6, 4.9)) +
  labs(x = "rezago del choque de licencias (trimestres)", y = "t de la primera etapa (F = t²)")
ggsave(paste0(salida, "lp_fig4_primera_etapa.pdf"), primera_fig, width = 5.2, height = 3.4, device = cairo_pdf)

iv_fig <- bind_rows(
  "MCO (M4)" = transmute(m4, h, beta, ee = ee_DK),
  "VI: licencias de Bogotá (ventana 1–4)" = transmute(iv, h, beta = beta_IV, ee = ee_DK),
  .id = "estimador"
) |>
  ggplot(aes(h, beta, color = estimador, shape = estimador)) +
  geom_hline(yintercept = 0, color = "#333333", linewidth = 0.4) +
  geom_errorbar(aes(ymin = beta - 1.645 * ee, ymax = beta + 1.645 * ee), width = 0.2, position = position_dodge(0.24)) +
  geom_line(position = position_dodge(0.24)) +
  geom_point(size = 2, position = position_dodge(0.24)) +
  scale_color_manual(values = c(NAVY, AMBER), name = NULL) +
  scale_shape_manual(values = c(16, 15), name = NULL) +
  scale_x_continuous(breaks = 0:8) +
  labs(x = "trimestres después del choque (h)", y = "pp por +1 d.e. de cercanía") +
  theme(legend.position = "inside", legend.position.inside = c(0.25, 0.9))
ggsave(paste0(salida, "lp_fig5_iv.pdf"), iv_fig, width = 6, height = 3.5, device = cairo_pdf)

# -----------------------------------------------------------------------------
# Hechos estilizados
# -----------------------------------------------------------------------------
real <- read_rds("01_datos/procesados/panel.rds") |>
  select(fecha, ciudad, ipvn_real)

periodos <- real |>
  filter(fecha %in% c("2016Q1", "2019Q4", "2026Q2")) |>
  pivot_wider(names_from = fecha, values_from = ipvn_real) |>
  transmute(ciudad,
            `2016–2019` = ((`2019Q4` / `2016Q1`)^(4 / 15) - 1) * 100,
            `2020–2026` = ((`2026Q2` / `2019Q4`)^(4 / 26) - 1) * 100) |>
  pivot_longer(-ciudad, names_to = "periodo", values_to = "crecimiento") |>
  left_join(C, by = "ciudad")

mapa_periodos <- ggplot() + mapa_base +
  geom_point(data = periodos, aes(lon, lat, fill = crecimiento, color = ciudad == "Bogotá", stroke = 0.3 + 0.9 * (ciudad == "Bogotá")),
             shape = 21, size = 3.2) +
  scale_color_manual(values = c("#222222", NAVY), guide = "none") +
  geom_text(data = etiquetas, aes(lon + dx, lat + dy, label = ciudad, hjust = hjust), family = "serif", size = 2.5) +
  geom_text(data = filter(periodos, ciudad == "Bogotá"),
            aes(x = -79.4, y = -4, label = paste0("Bogotá: ", coma1(crecimiento), " % al año")),
            hjust = 0, fontface = "bold", color = NAVY, family = "serif", size = 3) +
  facet_wrap(~ periodo) +
  scale_fill_gradientn(colours = escala_div, oob = squish, values = rescale(c(-2, -1.2, -0.4, 1.6, 4.8, 8)), limits = c(-2, 8),
                       breaks = seq(-2, 8, 2), name = "Crecimiento real anual promedio del IPVN (%)") +
  theme(strip.text = element_text(color = NAVY, face = "bold", size = 12))
ggsave(paste0(salida, "map9_periodos.pdf"), mapa_periodos, width = 8.2, height = 5.3, device = cairo_pdf)

cercanas <- distancias |> filter(centro == "Bogotá") |> slice_min(km, n = 7) |> pull(ciudad)

grupos <- real |>
  group_by(ciudad) |>
  mutate(indice = ipvn_real / ipvn_real[fecha == "2016Q1"] * 100) |>
  ungroup() |>
  mutate(grupo = case_match(ciudad, "Bogotá" ~ "Bogotá", cercanas ~ "Cercanas (7, 80–240 km)", .default = "Lejanas (7, 290–700 km)")) |>
  summarise(indice = mean(indice), .by = c(grupo, fecha)) |>
  mutate(x = as.integer(factor(fecha)))

grupos_fig <- grupos |>
  ggplot(aes(x, indice, color = grupo, linewidth = grupo)) +
  annotate("rect", xmin = 16.5, xmax = 20.5, ymin = -Inf, ymax = Inf, fill = "#E9EEF2") +
  annotate("text", x = 18.5, y = 101, label = "COVID", size = 2.8, color = "#6B7480", family = "serif") +
  geom_line() +
  geom_text(data = slice_max(grupos, x, by = grupo), aes(x = x + 0.6, label = coma0(indice)), hjust = 0,
            fontface = "bold", size = 3, family = "serif", show.legend = FALSE) +
  scale_color_manual(values = c(NAVY, TEAL, AMBER), name = NULL) +
  scale_linewidth_manual(values = c(1.1, 0.7, 0.7), name = NULL) +
  scale_x_continuous(breaks = seq(1, 41, 8), labels = seq(2016, 2026, 2), limits = c(0, 45)) +
  labs(x = NULL, y = "IPVN real, 2016Q1 = 100") +
  theme(legend.position = "inside", legend.position.inside = c(0.2, 0.85), panel.grid.major.x = element_blank())
ggsave(paste0(salida, "de_fig1_grupos.pdf"), grupos_fig, width = 6.4, height = 3.6, device = cairo_pdf)

# Bogotá arriba y luego las demás de la más cercana a la más lejana
orden <- C |>
  arrange(replace_na(km, 0)) |>
  mutate(etiqueta = str_remove(str_glue("{ciudad} ({round(km)} km)"), " \\(NA km\\)"))

calendario <- real |>
  group_by(ciudad) |>
  arrange(fecha, .by_group = TRUE) |>
  mutate(crecimiento = (ipvn_real / lag(ipvn_real, 4) - 1) * 100) |>   # doce meses
  ungroup() |>
  filter(str_ends(fecha, "Q4") & fecha >= "2017" | fecha == "2026Q2") |>
  mutate(anio = str_replace(str_sub(fecha, 1, 4), "2026", "2026*")) |>
  left_join(orden, by = "ciudad") |>
  mutate(etiqueta = fct_rev(factor(etiqueta, levels = orden$etiqueta)))

calendario_fig <- calendario |>
  ggplot(aes(anio, etiqueta, fill = crecimiento)) +
  geom_tile() +
  geom_text(aes(label = coma0(crecimiento), color = abs(crecimiento) > 8), size = 2.4, family = "serif", show.legend = FALSE) +
  geom_hline(yintercept = 14.5, color = "white", linewidth = 1.5) +
  scale_color_manual(values = c("#1b1b1b", "white")) +
  scale_fill_gradientn(colours = escala_div, oob = squish, values = rescale(c(-10, -6, -2, 2.4, 7.2, 12)), limits = c(-10, 12), guide = "none") +
  labs(title = "Crecimiento real anual del IPVN (%), cuarto trimestre a cuarto trimestre", x = NULL, y = NULL,
       caption = "* 2026: doce meses a junio") +
  theme(panel.grid = element_blank(),
        plot.caption = element_text(face = "italic", size = 7))
ggsave(paste0(salida, "de_fig2_calendario.pdf"), calendario_fig, width = 6.6, height = 4.6, device = cairo_pdf)

# Licencias (ELIC) por área urbana
areas <- unidades |>
  filter(grupo_A_estricto | grupo_B_estricto) |>
  transmute(divipola, ciudad = str_replace(area_ipvn, "Cundinamarca/Sabana", "Sabana"))

elic <- read_csv("01_datos/datos_nuevos/01_licencias/elic_municipios_trimestral.csv", col_types = cols(divipola = "c")) |>
  inner_join(areas, by = "divipola") |>
  mutate(anio = as.integer(str_sub(fecha, 1, 4)))

vis <- elic |>
  filter(between(anio, 2016, 2025), variable %in% c("area_aprobada_vis", "area_aprobada_vivienda")) |>
  summarise(valor = sum(valor), .by = c(ciudad, variable)) |>
  pivot_wider(names_from = variable, values_from = valor) |>
  mutate(vis = area_aprobada_vis / area_aprobada_vivienda * 100, m2 = area_aprobada_vivienda / 1e6) |>
  left_join(bind_rows(select(C, ciudad, lat, lon), transmute(centro_sabana, ciudad = "Sabana", lat, lon)), by = "ciudad")

mapa_licencias <- ggplot() + mapa_base +
  geom_point(data = vis, aes(lon, lat, fill = vis, size = 25 + m2 * 22, color = ciudad == "Bogotá"), shape = 21, stroke = 0.4) +
  scale_size_area(max_size = 9, guide = "none") +
  scale_color_manual(values = c("#222222", NAVY), guide = "none") +
  geom_text(data = etiquetas, aes(lon + dx, lat + dy, label = ciudad, hjust = hjust), family = "serif", size = 2.5) +
  annotate("segment", x = -72.6, y = 6.05, xend = centro_sabana$lon, yend = centro_sabana$lat, color = "#555555", linewidth = 0.2) +
  annotate("text", x = -72.5, y = 6.05, label = "Sabana", hjust = 1, family = "serif", size = 2.5) +
  annotate("text", x = -79.4, y = c(-3.55, -4.1), hjust = 0, family = "serif", fontface = "italic", size = 2.4,
           label = c("Tamaño: m² de vivienda licenciados, 2016–2025",
                     paste0("(Bogotá: ", coma1(vis$m2[vis$ciudad == "Bogotá"]), " millones; Medellín: ",
                            coma1(vis$m2[vis$ciudad == "Medellín"]), ")"))) +
  scale_fill_gradientn(colours = escala_teal, limits = c(10, 60), oob = squish, name = "Participación VIS en los m² licenciados (%)")
ggsave(paste0(salida, "map10_licencias.pdf"), mapa_licencias, width = 4.1, height = 5.3, device = cairo_pdf)

licencias_fig <- elic |>
  filter(variable == "area_aprobada_vivienda", between(anio, 2012, 2025)) |>
  mutate(grupo = case_match(ciudad, "Bogotá" ~ "Bogotá", "Sabana" ~ "Sabana", .default = "Resto (14 ciudades)")) |>
  summarise(m2 = sum(valor) / 1e6, .by = c(grupo, anio)) |>
  ggplot(aes(anio, m2, color = grupo, linewidth = grupo)) +
  annotate("rect", xmin = 2015.5, xmax = 2025.5, ymin = -Inf, ymax = Inf, fill = "#F3F5F7") +
  annotate("text", x = 2016, y = 11.6, label = "periodo del modelo", hjust = 0, fontface = "italic", size = 2.6,
           color = "#6B7480", family = "serif") +
  geom_line() +
  geom_point(size = 1) +
  scale_color_manual(values = c(NAVY, AMBER, TEAL), name = NULL) +
  scale_linewidth_manual(values = c(1.1, 0.7, 0.7), name = NULL) +
  scale_x_continuous(breaks = seq(2012, 2024, 2)) +
  coord_cartesian(ylim = c(0, 12.5)) +
  labs(x = NULL, y = "millones de m² de vivienda licenciados") +
  theme(legend.position = "inside", legend.position.inside = c(0.8, 0.8), panel.grid.major.x = element_blank())
ggsave(paste0(salida, "de_fig3_licencias.pdf"), licencias_fig, width = 4.8, height = 3.4, device = cairo_pdf)

# Crédito hipotecario real (deflactado con el IPC nacional)
ipc <- read_rds("01_datos/procesados/panel.rds") |> distinct(fecha, ipc_nacional)

credito <- read_csv("01_datos/externos/credito_vivienda_AM.csv", show_col_types = FALSE) |>
  pivot_longer(-q, names_to = "ciudad", values_to = "saldo") |>
  rename(fecha = q) |>
  filter(fecha %in% c("2016Q1", "2026Q1")) |>
  left_join(ipc, by = "fecha") |>
  mutate(real = saldo / ipc_nacional) |>
  summarise(crecimiento = (real[fecha == "2026Q1"] / real[fecha == "2016Q1"] - 1) * 100,
            saldo_2026 = saldo[fecha == "2026Q1"] / 1e12, .by = ciudad) |>
  left_join(C, by = "ciudad")

mapa_credito <- ggplot() + mapa_base +
  geom_point(data = credito, aes(lon, lat, fill = crecimiento, size = 30 + saldo_2026 * 9, color = ciudad == "Bogotá"),
             shape = 21, stroke = 0.4) +
  scale_size_area(max_size = 9, guide = "none") +
  scale_color_manual(values = c("#222222", NAVY), guide = "none") +
  geom_text(data = etiquetas, aes(lon + dx, lat + dy, label = ciudad, hjust = hjust), family = "serif", size = 2.5) +
  annotate("text", x = -79.4, y = c(-3.55, -4.1), hjust = 0, family = "serif", fontface = "italic", size = 2.4,
           label = c("Tamaño: saldo de cartera de vivienda, I-2026",
                     paste0("(Bogotá: ", coma1(credito$saldo_2026[credito$ciudad == "Bogotá"]), " billones de pesos)"))) +
  scale_fill_gradientn(colours = escala_teal, limits = c(0, 170), oob = squish,
                       name = "Crecimiento real del crédito hipotecario, 2016–2026 (%)")
ggsave(paste0(salida, "map11_credito.pdf"), mapa_credito, width = 4.1, height = 5.3, device = cairo_pdf)

message("Figuras de la presentación listas")
