# 07. Pasajeros Aéreos y Carga/Correo en Rutas Nacionales con Bogotá (Aerocivil)

## 1. Fuentes Oficiales y URLs Exactas

- **Fuente primaria oficial (2020-01 a 2026-06):**
  - **Entidad:** Unidad Administrativa Especial de Aeronáutica Civil (AEROCIVIL) – Oficina de Analítica / Estudios Sectoriales.
  - **Dataset en Datos Abiertos Colombia (`datos.gov.co`):** *Transporte Aéreo - Origen - Destino* (`gb6w-ynu4`).
  - **URL del portal oficial:** https://www.datos.gov.co/d/gb6w-ynu4
  - **URL del endpoint API Socrata:** `https://www.datos.gov.co/resource/gb6w-ynu4.csv`
  - **Fecha de consulta y descarga:** 2026-11-03.

- **Fuente histórica complementaria (2017-01 a 2019-12):**
  - **Entidad:** Aeropuerto Internacional Matecaña / Estadísticas Operacionales consolidadas de Aerocivil (*Origen - Destino*).
  - **Dataset en Datos Abiertos Colombia (`datos.gov.co`):** *Operaciones Aéreas por Ruta* (`w9ei-uhm3`).
  - **URL del portal oficial:** https://www.datos.gov.co/d/w9ei-uhm3
  - **URL del endpoint API Socrata:** `https://www.datos.gov.co/resource/w9ei-uhm3.csv`
  - **Fecha de consulta y descarga:** 2026-11-03.
  - **Validación cruzada (2020–2025):** Se verificó la coincidencia exacta de pasajeros movilizados entre `gb6w-ynu4` y `w9ei-uhm3` en los años de traslape (p. ej., 2020: `4,719,255` en ambos; 2022: `14,598,572` en ambos; 2023: `14,992,344` en ambos; 2025: `16,439,260` en ambos).
  - **Nota técnica sobre el portal web `aerocivil.gov.co`:** Las páginas históricas de boletines Excel en `https://www.aerocivil.gov.co/documentos/1173/transporte-aereo-origen-destino/` y `https://www.aerocivil.gov.co/documentos/613/origen-destino/` redirigen sus enlaces `loader.php?lServicio=Tools2&lTipo=descargas&lFuncion=descargar&idFile=...` a un validador interactivo protegido por Google reCAPTCHA v3 (`lFuncion=validarProcess`). Por ello, la extracción programática reproducible se realizó íntegramente desde los repositorios oficiales en `www.datos.gov.co`.

---

## 2. Mapeo de Aeropuertos a las Ciudades de A (15 Áreas IPVN)

Varios aeropuertos principales que sirven a las 15 capitales/áreas del IPVN están físicamente localizados en municipios vecinos de su núcleo metropolitano. Siguiendo las instrucciones del proyecto, los flujos se asignaron al código DIVIPOLA de la ciudad principal de A y se documenta explícitamente la correspondencia aeroportuaria:

| DIVIPOLA (Ciudad A) | Municipio (Ciudad A) | IATA | OACI | Nombre del Aeropuerto | Municipio Físico del Aeropuerto (DIVIPOLA) |
|---|---|---|---|---|---|
| `05001` | Medellín | `MDE` + `EOH` | `SKRG` + `SKMD` | José María Córdova (`MDE`) + Olaya Herrera (`EOH`) | Rionegro (`05615`) y Medellín (`05001`) |
| `08001` | Barranquilla | `BAQ` | `SKBQ` | Ernesto Cortissoz | Soledad (`08758`) |
| `11001` | Bogotá, D.C. | `BOG` | `SKBO` | Internacional El Dorado | Bogotá, D.C. (`11001`) |
| `13001` | Cartagena de Indias | `CTG` | `SKCG` | Internacional Rafael Núñez | Cartagena de Indias (`13001`) |
| `17001` | Manizales | `MZL` | `SKMZ` | La Nubia | Manizales (`17001`) |
| `19001` | Popayán | `PPN` | `SKPP` | Guillermo León Valencia | Popayán (`19001`) |
| `41001` | Neiva | `NVA` | `SKNV` | Benito Salas | Neiva (`41001`) |
| `50001` | Villavicencio | `VVC` | `SKVV` | Vanguardia | Villavicencio (`50001`) |
| `52001` | Pasto | `PSO` | `SKPS` | Antonio Nariño | Chachagüí (`52140`) |
| `54001` | Cúcuta | `CUC` | `SKUC` | Internacional Camilo Daza | Cúcuta (`54001`) |
| `63001` | Armenia | `AXM` | `SKAR` | Internacional El Edén | Armenia (`63001`) / La Tebaida (`63401`) |
| `66001` | Pereira | `PEI` | `SKPE` | Internacional Matecaña | Pereira (`66001`) |
| `68001` | Bucaramanga | `BGA` | `SKBG` | Internacional Palonegro | Lebrija (`68406`) |
| `73001` | Ibagué | `IBE` | `SKIB` | Perales | Ibagué (`73001`) |
| `76001` | Cali | `CLO` | `SKCL` | Internacional Alfonso Bonilla Aragón | Palmira (`76520`) |

> **Caso Medellín (`05001`):** Además de las variables agregadas del área metropolitana (`pasajeros_desde_bogota`, `pasajeros_hacia_bogota`, `pasajeros_total_bogota_ruta`, que suman `MDE` + `EOH`), se incluyen series desagregadas por aeropuerto (`_mde_rionegro` y `_eoh_olaya`).

---

## 3. Archivos Generados y Estructura

### Crudos (`crudo/`)
1. `aerocivil_origen_destino_2020_2026_gb6w_ynu4.csv` (13,788 filas): Todos los registros mensuales de rutas con origen o destino `BOG` entre `2020-01` y `2026-06` descargados de `gb6w-ynu4`.
2. `aerocivil_operaciones_ruta_2017_2026_w9ei_uhm3.csv` (15,600 filas): Todos los registros mensuales de rutas con origen o destino `BOG` entre `2017-01` y `2026-02` descargados de `w9ei-uhm3`.

### Limpios
1. `pasajeros_aereos_mensual.csv` (**10,560 filas**, 110 meses entre `2017-01` y `2026-06`).
2. `pasajeros_aereos_trimestral.csv` (**3,360 filas**, 35 trimestres completos entre `2017Q1` y `2026Q2`).

Ambos archivos cumplen el formato estándar (`divipola,municipio,fecha,variable,valor,unidad,fuente_url`), codificación UTF-8 sin BOM y separador coma.

### Variables Incluidas
- **Para cada una de las 14 ciudades de A conectadas con Bogotá (`05001`, `08001`, `13001`, `17001`, `19001`, `41001`, `50001`, `52001`, `54001`, `63001`, `66001`, `68001`, `73001`, `76001`):**
  - `pasajeros_desde_bogota` (`personas`): Pasajeros en vuelos con origen `BOG` y destino el aeropuerto de la ciudad.
  - `pasajeros_hacia_bogota` (`personas`): Pasajeros en vuelos con origen el aeropuerto de la ciudad y destino `BOG`.
  - `pasajeros_total_bogota_ruta` (`personas`): Suma bidireccional `BOG ↔ Ciudad`.
  - `carga_correo_desde_bogota_kg` (`kilogramos`): Carga + correo enviados desde `BOG` hacia la ciudad.
  - `carga_correo_hacia_bogota_kg` (`kilogramos`): Carga + correo enviados desde la ciudad hacia `BOG`.
  - `carga_correo_total_bogota_ruta_kg` (`kilogramos`): Suma bidireccional de carga + correo `BOG ↔ Ciudad`.
- **Desagregación adicional para Medellín (`05001`):**
  - `pasajeros_desde_bogota_mde_rionegro`, `pasajeros_hacia_bogota_mde_rionegro`, `pasajeros_total_bogota_mde_rionegro` (`personas`).
  - `pasajeros_desde_bogota_eoh_olaya`, `pasajeros_hacia_bogota_eoh_olaya`, `pasajeros_total_bogota_eoh_olaya` (`personas`).
- **Consolidado en Bogotá (`11001`):**
  - `pasajeros_desde_bogota_14_ciudades_ipvn`, `pasajeros_hacia_bogota_14_ciudades_ipvn`, `pasajeros_total_bogota_14_ciudades_ipvn` (`personas`).
  - `carga_correo_desde_bogota_14_ciudades_ipvn_kg`, `carga_correo_hacia_bogota_14_ciudades_ipvn_kg`, `carga_correo_total_bogota_14_ciudades_ipvn_kg` (`kilogramos`).

---

## 4. Cobertura Temporal, Espacial y Brechas Documentadas

- **Cobertura espacial en las 15 áreas IPVN:** **15/15 (100.0%, 0% faltante)**. Las 14 ciudades tienen vuelos comerciales directos con Bogotá (`11001`). En los demás municipios de `grupo_A_estricto` (39) y `grupo_A_ampliado` (54), el servicio aeroportuario corresponde al aeropuerto de su respectivo núcleo metropolitano (como Rionegro `05615`, Palmira `76520`, Soledad `08758`, Lebrija `68406` o Chachagüí `52140`). Los municipios de Cundinamarca (`grupo_B_estricto` y `grupo_B_cundinamarca`) no tienen rutas aéreas comerciales con Bogotá por compartir el aeropuerto El Dorado (`BOG`).
- **Cobertura temporal:**
  - `2020-01` a `2026-06`: **100% completa** (78 meses continuos, 26 trimestres completos `2020Q1`–`2026Q2`) desde `gb6w-ynu4`.
  - `2017-01` a `2018-12`: **100% completa** (24 meses continuos, 8 trimestres completos `2017Q1`–`2018Q4`) desde `w9ei-uhm3`.
  - `2019`: El dataset `w9ei-uhm3` contiene 8 meses (`01, 02, 03, 04, 06, 08, 10, 12`) y no reporta los meses `2019-05`, `2019-07`, `2019-09` y `2019-11`. Siguiendo la regla estricta de no imputar ni interpolar datos, en `pasajeros_aereos_mensual.csv` solo se incluyen los 8 meses observados de 2019, y en `pasajeros_aereos_trimestral.csv` solo se incluye `2019Q1` (único trimestre de 2019 con los 3 meses completos).
  - **Meses de pandemia COVID-19 (`2020-04` a `2020-08`):** Los valores bajos o iguales a cero en pasajeros corresponden al cierre oficial del transporte aéreo comercial doméstico de pasajeros durante la emergencia sanitaria (mientras continuaban vuelos de carga y humanitarios).
