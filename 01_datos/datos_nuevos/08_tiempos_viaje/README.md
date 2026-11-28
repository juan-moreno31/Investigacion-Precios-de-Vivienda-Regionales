# 08. Tiempos de Viaje, Distancias y Peajes por Carretera desde Bogotá (SICE-TAC y RNDC – Ministerio de Transporte)

## 1. Fuentes Oficiales y URLs Exactas

De acuerdo con los lineamientos del proyecto, **no se utilizaron APIs comerciales ni de ruteo externo** (Google Maps, OSRM, OpenRouteService, HERE, etc.), ni se inventaron o interpolaron valores. La totalidad de la información proviene de fuentes oficiales descargables del **Ministerio de Transporte de Colombia** (Portal Logístico de Colombia `plc.mintransporte.gov.co` y Datos Abiertos Colombia `www.datos.gov.co`):

1. **Matriz Oficial de Distancias por Tipo de Terreno SICE-TAC (Ministerio de Transporte):**
   - **Archivo:** `DISTANCIAS_TIPO_DE_TERRENO_RUTAS_SICETAC-2026-11-01.xlsx` (10,045 rutas nacionalmente parametrizadas, 484 con origen/destino Bogotá `11001000`).
   - **URL de descarga directa:** `https://plc.mintransporte.gov.co/Download.ashx?file=DISTANCIAS_TIPO_DE_TERRENO_RUTAS_SICETAC-2026-11-01.xlsx`
   - **Portal institucional:** https://plc.mintransporte.gov.co/Publicaciones/SICE-TAC
   - **Fecha de corte oficial:** `2026-11-01` (consultado y descargado el `2026-11-03`).

2. **Matriz Oficial de Peajes y Tarifas por Ruta SICE-TAC (Ministerio de Transporte / INVIAS / ANI):**
   - **Archivo:** `PeajesPorRutasConTarifas_SICETAC_2026-11-01.xlsx` (49,172 registros de peajes por ruta y categoría vehicular).
   - **URL de descarga directa:** `https://plc.mintransporte.gov.co/Download.ashx?file=PeajesPorRutasConTarifas_SICETAC_2026-11-01.xlsx`
   - **Fecha de corte oficial:** `2026-11-01` (consultado y descargado el `2026-11-03`).

3. **Resoluciones Metodológicas Oficiales del SICE-TAC (Ministerio de Transporte):**
   - `Resolucion_20263040018445_14-05-2026_SICE-TAC.pdf`: `https://plc.mintransporte.gov.co/Download.ashx?file=Resolucion_20263040018445_14-05-2026_SICE-TAC.pdf`
   - `ANEXO_TECNICO_RESOLUCION_57465_26-11-2024_SICETAC.pdf`: `https://plc.mintransporte.gov.co/Download.ashx?file=ANEXO_TECNICO_RESOLUCION_57465_26-11-2024_SICETAC.pdf`
   - `Anexo_Resolucion_20243040057465.pdf`: `https://plc.mintransporte.gov.co/Download.ashx?file=Anexo_Resolucion_20243040057465.pdf`
   - `RutasActualizadas202506.xlsx`: `https://plc.mintransporte.gov.co/Download.ashx?file=RutasActualizadas202506.xlsx`

4. **Registro Nacional de Despachos de Carga (RNDC) – Tiempos Logísticos de Viaje (`tfrd-amb4`):**
   - **Dataset en Datos Abiertos Colombia (`datos.gov.co`):** *Tiempos Logísticos* (`tfrd-amb4`), publicado por el Ministerio de Transporte a partir de manifiestos electrónicos de carga cumplidos en el RNDC (corte `2021-01`).
   - **URL del portal oficial:** https://www.datos.gov.co/d/tfrd-amb4
   - **URL del endpoint API Socrata:** `https://www.datos.gov.co/resource/tfrd-amb4.csv`
   - **Fecha de consulta y descarga:** `2026-11-03`.

5. **Registro Nacional de Despachos de Carga (RNDC) – Distancias Declaradas en Despachos (`vn9u-yhwq`):**
   - **Dataset en Datos Abiertos Colombia (`datos.gov.co`):** *Transporte de Carga por Carretera* (`vn9u-yhwq`), publicado por el Ministerio de Transporte (corte `2015`).
   - **URL del portal oficial:** https://www.datos.gov.co/d/vn9u-yhwq
   - **URL del endpoint API Socrata:** `https://www.datos.gov.co/resource/vn9u-yhwq.csv`
   - **Fecha de consulta y descarga:** `2026-11-03`.

---

## 2. Metodología de Procesamiento y Variables

### Selección de ruta principal en SICE-TAC
En SICE-TAC existen en ocasiones múltiples corredores alternos entre Bogotá (`11001000`) y un mismo municipio destino (por ejemplo, `BOGOTA - MEDELLIN R1 POR HONDA` con `424.10 km` vs. variantes por Manizales o Ibagué). Siguiendo el protocolo del Anexo Técnico SICE-TAC (numeral 4.1.1 literal f: *"Se considerará la ruta más eficiente que se determine para el recorrido"*), para cada municipio conectado con Bogotá se seleccionó el corredor parametrizado de **menor distancia total en kilómetros (`DISTANCIA(KM)`)** y se vinculó por su `ID` de ruta con la tabla de peajes (`RUTA_ID`).

### Estadísticos de tiempos de viaje en el RNDC (`tfrd-amb4`)
El conjunto `tfrd-amb4` reporta las horas transcurridas de viaje (`horas_viaje`) entre el municipio de cargue (`codigo_cargue`) y el municipio de descargue (`codigo_descargue`) en cada manifiesto electrónico de carga. Dado que en el transporte de carga pesada este tiempo incluye paradas operativas y descansos del conductor en ruta, se filtraron los registros válidos (`0 < horas_viaje <= 240`) y se calcularon tres estadísticos complementarios ponderados por el número exacto de viajes observados:
- **Percentil 25 (`tiempo_viaje_carga_p25_rndc`):** Representa los despachos directos/ágiles con mínimas detenciones intermedias.
- **Mediana (`tiempo_viaje_carga_mediana_rndc`):** Tiempo típico de viaje de carga pesada resistente a valores extremos.
- **Promedio (`tiempo_viaje_carga_promedio_rndc`):** Media aritmética ponderada sobre el total de viajes (`viajes_observados_tiempos_rndc`).

### Variables en `tiempos_distancia_carretera_bogota.csv` (1,417 filas, 161 municipios únicos)
| Variable | Unidad | Periodo (`fecha`) | Fuente | Descripción |
|---|---|---|---|---|
| `distancia_carretera_sicetac_km` | `kilometros` | `2026-11` | SICE-TAC | Distancia vial total en la ruta principal parametrizada desde Bogotá (`11001`). |
| `distancia_plano_sicetac_km` | `kilometros` | `2026-11` | SICE-TAC | Kilómetros en terreno plano (`PLANO(KM)`). |
| `distancia_ondulado_sicetac_km` | `kilometros` | `2026-11` | SICE-TAC | Kilómetros en terreno ondulado (`ONDULADO(KM)`). |
| `distancia_montana_sicetac_km` | `kilometros` | `2026-11` | SICE-TAC | Kilómetros en terreno montañoso (`MONTANA(KM)`). |
| `distancia_urbano_sicetac_km` | `kilometros` | `2026-11` | SICE-TAC | Kilómetros de recorrido urbano (`RECORRIDOURBANO(KM)`). |
| `distancia_despavimentado_sicetac_km` | `kilometros` | `2026-11` | SICE-TAC | Kilómetros en terreno afirmado/despavimentado (`DESPAVIMENTADO(KM)`). |
| `numero_peajes_ruta_sicetac` | `peajes` | `2026-11` | SICE-TAC | Número de estaciones de peaje en la ruta principal desde Bogotá. |
| `costo_peajes_cat1_autos_sicetac` | `COP` | `2026-11` | SICE-TAC | Suma de tarifas de peaje Categoría I (`VALOR1`, automóviles/camperos/camionetas). |
| `costo_peajes_cat2_buses_camiones2ejes_sicetac` | `COP` | `2026-11` | SICE-TAC | Suma de tarifas de peaje Categoría II (`VALOR2`, buses y camiones de 2 ejes `C2`). |
| `distancia_carretera_rndc_km` | `kilometros` | `2015` | RNDC (`vn9u-yhwq`) | Distancia media en km registrada en manifiestos del RNDC con Bogotá. |
| `tiempo_viaje_carga_p25_rndc` | `horas` | `2021-01` | RNDC (`tfrd-amb4`) | Percentil 25 del tiempo de viaje en horas en despachos de carga con Bogotá. |
| `tiempo_viaje_carga_mediana_rndc` | `horas` | `2021-01` | RNDC (`tfrd-amb4`) | Mediana del tiempo de viaje en horas en despachos de carga con Bogotá. |
| `tiempo_viaje_carga_promedio_rndc` | `horas` | `2021-01` | RNDC (`tfrd-amb4`) | Promedio del tiempo de viaje en horas en despachos de carga con Bogotá. |
| `viajes_observados_tiempos_rndc` | `viajes` | `2021-01` | RNDC (`tfrd-amb4`) | Número de despachos válidos observados para el cálculo de tiempos en `tfrd-amb4`. |

---

## 3. Cobertura y Porcentaje de Datos Faltantes por Grupo (`A` y `B`)

De las **169 unidades geográficas** de `unidades_A_y_B.csv`, **161 (95.3%)** cuentan con información oficial descargada (4.7% faltante global):

| Grupo | Total Municipios | Con Dato Oficial (SICE-TAC o RNDC) | % Faltante Total | Con Distancia SICE-TAC (`2026-11`) | Con Cualquier Distancia Oficial (SICE-TAC o RNDC) | Con Tiempo de Viaje RNDC (`tfrd-amb4`) |
|---|---:|---:|---:|---:|---:|---:|
| **`es_capital_15_ipvn`** | **15** | **15 / 15 (100.0%)** | **0.0%** | 15 / 15 (100.0%) | 15 / 15 (100.0%) | 15 / 15 (100.0%) |
| **`grupo_A_estricto`** | **39** | **39 / 39 (100.0%)** | **0.0%** | 35 / 39 (89.7%) | 35 / 39 (89.7%) | 39 / 39 (100.0%) |
| **`grupo_A_ampliado`** | **54** | **53 / 54 (98.1%)** | **1.9%** | 42 / 54 (77.8%) | 45 / 54 (83.3%) | 53 / 54 (98.1%) |
| **`grupo_B_estricto`** (Sabana) | **14** | **14 / 14 (100.0%)** | **0.0%** | 14 / 14 (100.0%) | 14 / 14 (100.0%) | 14 / 14 (100.0%) |
| **`grupo_B_cundinamarca`** | **117** | **110 / 117 (94.0%)** | **6.0%** | 39 / 117 (33.3%) | 53 / 117 (45.3%) | 109 / 117 (93.2%) |

### Detalle de Municipios Sin Registro en las Fuentes Oficiales
- **En `grupo_A_ampliado` (1 de 54 sin ningún dato, 1.9%):**
  - `54673` San Cayetano (Norte de Santander).
  - *Sin ruta propia en SICE-TAC pero CON tiempos en RNDC (`tfrd-amb4`):* `08573` Puerto Colombia, `17486` Neira, `17524` Palestina, `17873` Villamaría, `54261` El Zulia, `54553` Puerto Santander, `54874` Villa del Rosario, `63130` Calarcá (tiene distancia en RNDC `vn9u-yhwq`), `63190` Circasia, `63470` Montenegro (tiene distancia en RNDC `vn9u-yhwq`), `66682` Santa Rosa de Cabal (tiene distancia en RNDC `vn9u-yhwq`).
- **En `grupo_B_estricto` (0 de 14 sin dato, 0.0%):**
  - Los **14/14 municipios** de la Sabana de Bogotá están 100% cubiertos tanto en SICE-TAC (distancias por tipo de terreno y peajes) como en RNDC (tiempos logísticos).
- **En `grupo_B_cundinamarca` (7 de 117 sin ningún dato, 6.0%):**
  - `25086` Beltrán, `25095` Bituima, `25324` Guataquí, `25368` Jerusalén, `25483` Nariño, `25807` Tibirita y `25898` Zipacón (municipios pequeños de Cundinamarca sin despachos directos reportados con Bogotá en los cortes del RNDC ni rutas parametrizadas en SICE-TAC).
