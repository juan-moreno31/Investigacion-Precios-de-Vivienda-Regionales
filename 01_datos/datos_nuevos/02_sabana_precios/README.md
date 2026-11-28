# 02_sabana_precios — Precios de Vivienda y Actividad Edificadora Residencial en Sabana de Bogotá y Municipios de Colombia

## 1. Descripción General

Este directorio consolida todas las series públicas oficiales y abiertas sobre **precios de vivienda nueva y usada**, **iniciaciones de vivienda por rangos de precios (SMMLV)**, **censo de edificaciones residenciales (`m²`)** y **mercado inmobiliario residencial (lanzamientos, iniciaciones, oferta, ventas, vivienda licenciada y precios por `m²`)** para **Bogotá, la Sabana de Bogotá / Cundinamarca (Grupo B)** y los **principales municipios y áreas urbanas de Colombia (Grupo A)**.

Además de las bases de datos descargadas y estandarizadas del **DANE**, el **Banco de la República (SUAMECA)** y la **Secretaría Distrital del Hábitat de Bogotá (SDHT — Observatorio de Hábitat / Datos Abiertos Bogotá)**, este documento incluye la **ficha técnica exhaustiva de las fuentes privadas/gremiales** (**Coordenada Urbana de Camacol** y **Galería Inmobiliaria**) con su diccionario exacto de variables, cobertura municipal y mecanismos de acceso académico, sin haber incurrido en pagos ni registros con datos personales.

---

## 2. Estructura de Archivos Entregados

### 2.1. Archivos Limpios y Estandarizados (`02_sabana_precios/`)

Todos los archivos CSV cumplen estrictamente el esquema estándar del proyecto:
- **Codificación**: `UTF-8`
- **Separador**: coma (`,`), punto decimal (`.`)
- **Código geográfico**: `divipola` de 5 dígitos (`str`, con ceros a la izquierda; `25000` para agregados departamentales/Sabana de Cundinamarca y `00000` para el agregado nacional/total áreas)
- **Columnas estándar**: `divipola,municipio,fecha,variable,valor,unidad,fuente_url`

| Archivo CSV | Filas | Códigos `divipola` | Variables únicas | Rango temporal | Frecuencia | Contenido principal |
|---|---:|---:|---:|---|---|---|
| [`precios_vivienda_sabana_y_municipios.csv`](file:///C:/Users/diego/Documents/ACIUR_Jacobo/datos_nuevos/02_sabana_precios/precios_vivienda_sabana_y_municipios.csv) | **100,752** | **188** | **211** | `1988` – `2026Q3` | Trimestral, Mensual y Anual | **Base maestra consolidada** (unión estandarizada de los 5 archivos temáticos siguientes). |
| [`ipvn_dane_2015_2026_trimestral.csv`](file:///C:/Users/diego/Documents/ACIUR_Jacobo/datos_nuevos/02_sabana_precios/ipvn_dane_2015_2026_trimestral.csv) | **14,467** | **17** | **54** | `2015Q1` – `2026Q2` | Trimestral | **DANE — IPVN** (Base IV-2020 = 100): índices (`2016Q1–2026Q2`) y variaciones trimestrales, anuales y año corrido (`2015Q1–2026Q2`) por áreas urbanas, municipios capitales, **Cundinamarca (12 municipios Sabana)**, **Bogotá + Cundinamarca (13 mpios)** y **Bogotá + Soacha**, por tipo de vivienda (`Apartamentos`, `Casas`) y estrato socioeconómico (`Bajo`, `Medio`, `Alto`). |
| [`banrep_ipvnbr_ipvu_sabana_ciudades.csv`](file:///C:/Users/diego/Documents/ACIUR_Jacobo/datos_nuevos/02_sabana_precios/banrep_ipvnbr_ipvu_sabana_ciudades.csv) | **5,390** | **5** | **18** | `1988` – `2026Q3` | Mensual, Trimestral y Anual | **Banco de la República (SUAMECA)**: (1) **IPVNBR** (Base dic-2006 = 100, calculado con microdatos de **Galería Inmobiliaria**) mensual (`2004-01` a `2026-09`) y trimestral (`2004Q1–2026Q3`) nominal y real para `Bogotá, D.C.`, **`Alrededores de Bogotá, D.C.` (Sabana: 13 municipios + Ciudad Verde)**, `Medellín`, `Cali` y `Agregado`; (2) **IPVU** (Base 1990 = 100) trimestral (`1988Q1–2026Q2`) y anual (`1988–2025`) nominal y real por ciudad y `VIS`/`No VIS`. |
| [`dane_vis_novis_rangos_precios_municipios_trimestral.csv`](file:///C:/Users/diego/Documents/ACIUR_Jacobo/datos_nuevos/02_sabana_precios/dane_vis_novis_rangos_precios_municipios_trimestral.csv) | **65,264** | **91** | **18** | `2001Q2` – `2024Q4` | Trimestral | **DANE — Vivienda VIS y No VIS (Desagregación Municipal)**: unidades y área (`m²`) de vivienda nueva iniciada por trimestre para **91 municipios individuales** (incluyendo **19 municipios de Cundinamarca/Sabana** + Bogotá), desagregados por `VIS`, `No VIS`, `VIP` y **6 rangos de precio de venta en SMMLV** (`0-50`, `51-90`, `91-110`, `111-135`, `136-350`, `>350 SMMLV`). |
| [`dane_ceed_edificaciones_areas_trimestral.csv`](file:///C:/Users/diego/Documents/ACIUR_Jacobo/datos_nuevos/02_sabana_precios/dane_ceed_edificaciones_areas_trimestral.csv) | **12,015** | **20** | **19** | `2012Q2` – `2026Q2` | Trimestral | **DANE — CEED (Censo de Edificaciones)**: área causada (`m²`) en vivienda total, apartamentos y casas por **estrato socioeconómico (1 a 6)** y área en `Obras nuevas`, `En proceso`, `Culminadas` y `Paralizadas` para 19 áreas urbanas/metropolitanas + **`Cundinamarca`** (`25000`). |
| [`sdht_indicadores_y_precios_sabana_bogota.csv`](file:///C:/Users/diego/Documents/ACIUR_Jacobo/datos_nuevos/02_sabana_precios/sdht_indicadores_y_precios_sabana_bogota.csv) | **3,616** | **117** | **102** | `2005` – `2023` | Anual | **SDHT (Observatorio de Hábitat de Bogotá — Datos Abiertos)**: (1) `Lanzamientos`, `Iniciaciones`, `Oferta`, `Ventas` y `Vivienda licenciada` (`VIP`, `VIS`, `No VIS`, `Total` en unidades y `m²`), `Inversión en vivienda` y `Captura de valor del suelo` para **Bogotá y los 115/116 municipios de Cundinamarca/Sabana** (`2005–2023`, con fuente primaria Coordenada Urbana / Galería Inmobiliaria / DANE); (2) Precio promedio de vivienda nueva en **`millones_COP_m2`** por subzona urbana en Bogotá y Ciudad Verde (Soacha). |

### 2.2. Archivos Originales Sin Modificar (`02_sabana_precios/crudo/`)

Se conservan **34 archivos originales intactos** en [`02_sabana_precios/crudo/`](file:///C:/Users/diego/Documents/ACIUR_Jacobo/datos_nuevos/02_sabana_precios/crudo):
- **DANE IPVN (14 archivos, corte II trimestre 2026)**: `anex-IPVN-IItrim2026.xlsx`, `bol-IPVN-IItrim2026.pdf`, `Indices.xlsx`, `IndicesxEstrato.xlsx`, `IndicesxMunicipios.xlsx`, `VarTrim.xlsx`, `VarTrimxEstrato.xlsx`, `VarTrimxMunicipio.xlsx`, `VarAnual.xlsx`, `VarAnualxEstrato.xlsx`, `VarAnualxMunicipio.xlsx`, `VarAnoCorr.xlsx`, `VarAnoCorrxEstrato.xlsx`, `VarAnoCorrxMunicipio.xlsx`.
- **DANE CEED (5 archivos, corte II trimestre 2026)**: `anex-CEED-IItrim2026.xlsx`, `bol-CEED-IItrim2026.pdf`, `AreaCausada.xlsx`, `AreaCulminada.xlsx`, `AreaNueva.xlsx`.
- **DANE Vivienda VIS y No VIS (2 archivos, corte IV trimestre 2024)**: `anex-VISNoVIS-DesagregacionMun-IVtrim2024.xlsx` (desagregación municipal de 91 municipios por rangos de precio en SMMLV), `anex-Vivienda-VIS-NoVIS-IVtrim2024.xlsx`.
- **Banco de la República — SUAMECA (3 archivos, corte 2026)**: `indice_de_precios_vivienda_nueva_banco_republica_ipvnbr_iqy.xlsx` (Serie 15254 — IPVNBR mensual 2004–2026), `indice_de_precios_vivienda_usada_ipvu_periodicidad_trimestral_base_1990_iqy.xlsx` (Serie 15252 — IPVU trimestral 1988–2026), `indice_de_precios_vivienda_usada_ipvu_periodicidad_anual_base_1990_iqy.xlsx` (Serie 15253 — IPVU anual 1988–2025 por ciudades y VIS/No VIS).
- **SDHT / Observatorio de Hábitat de Bogotá (4 archivos)**: `SDHT_bateria_indicadores_regionales.xlsx`, `SDHT_carac_pre_viv_nueva.xlsx`, `SDHT_dinam_inmob_bog.xlsx`, `SDHT_dinam_inmob_cund.xlsx`.
- **Camacol — Coordenada Urbana (6 documentos técnicos y boletines)**: `Camacol_Diccionario_Variables_BD_CU_Clientes_V4.pdf` (diccionario oficial de variables de Coordenada Urbana), `Camacol_Coordenada_Urbana_Brochure.pdf`, `Camacol_Anuario_Estadistico_Vivienda_Nueva_2022_Cundinamarca.pdf`, `Camacol_BYC_Informe_Economico_116_Anuario_2020_Sabana.pdf`, `Camacol_Tablero_Indicadores_Viv_Abr2025.pdf`, `Camacol_Informe_Actividad_Edificadora_Jul2024.pdf`.

---

## 3. Cobertura Geográfica y Porcentaje de Completitud (Grupos A y B)

Tomando como referencia el archivo maestro [`00_divipola/unidades_A_y_B.csv`](file:///C:/Users/diego/Documents/ACIUR_Jacobo/datos_nuevos/00_divipola/unidades_A_y_B.csv):
- **`grupo_A_estricto`**: **39 municipios** (38 municipios principales + Bogotá `11001`).
- **`grupo_A_ampliado`**: **54 municipios**.
- **`grupo_B_estricto` (Sabana de Bogotá núcleo)**: **14 municipios** (`11001` Bogotá + 13 municipios de Sabana: *Bojacá, Cajicá, Chía, Cota, Facatativá, Funza, Gachancipá, La Calera, Madrid, Mosquera, Soacha, Sopó, Tocancipá, Zipaquirá* — según definición del proyecto).
- **`grupo_B_cundinamarca` (Bogotá + todos los municipios de Cundinamarca)**: **117 municipios** (`11001` Bogotá + 116 municipios de Cundinamarca).

### 3.1. Resumen de Cobertura Municipal por Archivo CSV

| Archivo CSV | `grupo_A_estricto` (39 mpios) | `grupo_A_ampliado` (54 mpios) | `grupo_B_estricto` (14 mpios) | `grupo_B_cundinamarca` (117 mpios) | Observación sobre agregados regionales |
|---|---|---|---|---|---|
| **`precios_vivienda_sabana_y_municipios.csv`** *(Consolidado)* | **39 / 39 (100.0%)**<br>*(0.0% faltantes)* | **44 / 54 (81.5%)**<br>*(18.5% faltantes)* | **14 / 14 (100.0%)**<br>*(0.0% faltantes)* | **117 / 117 (100.0%)**<br>*(0.0% faltantes)* | Cubre el **100%** de `grupo_A_estricto`, `grupo_B_estricto` y `grupo_B_cundinamarca`. |
| `ipvn_dane_2015_2026_trimestral.csv` | **15 / 39 (38.5%)** individual + **38/39** vía Áreas Metropolitanas | **17 / 54 (31.5%)** individual + **53/54** vía Áreas Metropolitanas | **1 / 14 (7.1%)** individual (`11001`) + **12 mpios Sabana** en `25000` | **1 / 117** individual (`11001`) + **12 mpios Sabana** en `25000` | El DANE publica los 12 municipios de la Sabana y los municipios metropolitanos agrupados en `Cundinamarca (12 mpios)` (`25000`), `Bogotá + Cundinamarca (13 mpios)` (`25000`), `Bogotá + Soacha` (`11001`) y 15 áreas metropolitanas. (Ver desagregación histórica municipal en `03_ipvn_historico`). |
| `banrep_ipvnbr_ipvu_sabana_ciudades.csv` | **3 / 39 (7.7%)** individual + 9 ciudades en `IPVU` | **3 / 54 (5.6%)** individual + 9 ciudades en `IPVU` | **1 / 14** (`11001`) + **13 mpios Sabana** en `25000` (`Alrededores de Bogotá`) | **1 / 117** (`11001`) + **13 mpios Sabana** en `25000` | `Alrededores de Bogotá, D.C.` (`25000`) de Galería Inmobiliaria / BanRep cubre exactamente los 13 municipios de la Sabana de Bogotá. |
| `dane_vis_novis_rangos_precios_municipios_trimestral.csv` | **39 / 39 (100.0%)**<br>*(0.0% faltantes)* | **44 / 54 (81.5%)**<br>*(18.5% faltantes)* | **14 / 14 (100.0%)**<br>*(0.0% faltantes)* | **20 / 117 (17.1%)**<br>*(19 Cundinamarca + Bogotá)* | **Cobertura municipal individual del 100%** en `grupo_A_estricto` (39/39) y `grupo_B_estricto` (14/14), trimestre a trimestre desde `2001Q2` hasta `2024Q4`. |
| `dane_ceed_edificaciones_areas_trimestral.csv` | **16 / 39 (41.0%)** cabeceras de área + `25000` | **18 / 54 (33.3%)** cabeceras de área + `25000` | **1 / 14** (`11001`) + Sabana en `25000` | **1 / 117** (`11001`) + Sabana en `25000` | Reporta el área censada por área urbana/metropolitana y el agregado `Cundinamarca` (`25000`). |
| `sdht_indicadores_y_precios_sabana_bogota.csv` | **1 / 39 (2.6%)** (`11001`) | **1 / 54 (1.9%)** (`11001`) | **14 / 14 (100.0%)**<br>*(0.0% faltantes)* | **117 / 117 (100.0%)**<br>*(0.0% faltantes)* | Cubre individualmente **Bogotá (`11001`) y los 116 municipios de Cundinamarca (`25001`–`25899`)**. |

> **Nota sobre los 10 municipios de `grupo_A_ampliado` sin desagregación individual en DANE VIS/NoVIS (18.5%)**: Corresponden a municipios pequeños de áreas metropolitanas (`05079` Barbosa, `08296` Galapa, `08573` Puerto Colombia, `13836` Turbaco, `15476` Motavita, `47605` Remolino, `47745` Sitio Nuevo, `54261` El Zulia, `54673` San Cayetano y `76130` Candelaria), los cuales están incluidos dentro de los índices y áreas metropolitanas agregadas del DANE (`IPVN` y `CEED`), pero no se publican como filas separadas en el anexo municipal de `VIS/No VIS`.

---

## 4. Detalle Metodológico por Fuente Pública Descargada

### 4.1. DANE — Índice de Precios de Vivienda Nueva (IPVN, Base IV-2020 = 100)
- **URL oficial**: https://www.dane.gov.co/index.php/estadisticas-por-tema/precios-y-costos/indice-de-precios-de-vivienda-nueva-ipvn
- **Metodología y fuente primaria**: Índice superlativo de **Fisher** encadenado trimestralmente (`Base IV trimestre de 2020 = 100`), calculado a partir del **Censo de Edificaciones (CEED)** sobre proyectos residenciales en construcción con destino a la venta en **53 municipios** (17 áreas urbanas/metropolitanas + Cundinamarca). Captura el **precio promedio por metro cuadrado (`COP/m²`) de las unidades de vivienda en proceso de construcción disponibles para la venta**, ponderando por área construida según tipo de vivienda y estrato socioeconómico.
- **Cobertura exacta en Cundinamarca / Sabana de Bogotá**:
  1. **`Cundinamarca (12 municipios Sabana)` (`divipola = 25000`)**: *Cajicá (`25126`), Chía (`25175`), Cota (`25214`), Facatativá (`25269`), Funza (`25286`), Fusagasugá (`25290`), La Calera (`25377`), Madrid (`25430`), Mosquera (`25473`), Soacha (`25754`), Sopó (`25758`) y Zipaquirá (`25899`)*.
  2. **`Bogotá + Cundinamarca (13 municipios)` (`divipola = 25000`)**: Bogotá D.C. + los 12 municipios de Cundinamarca anteriores.
  3. **`Bogotá + Soacha` (`divipola = 11001`)**: Agregado urbano Bogotá D.C. (`11001`) + Soacha (`25754`).
  4. **15 municipios capitales individuales**: *Armenia (`63001`), Barranquilla (`08001`), Bogotá D.C. (`11001`), Bucaramanga (`68001`), Cali (`76001`), Cartagena (`13001`), Cúcuta (`54001`), Ibagué (`73001`), Manizales (`17001`), Medellín (`05001`), Neiva (`41001`), Pasto (`52001`), Pereira (`66001`), Popayán (`19001`) y Villavicencio (`50001`)*.
- **Variables en [`ipvn_dane_2015_2026_trimestral.csv`](file:///C:/Users/diego/Documents/ACIUR_Jacobo/datos_nuevos/02_sabana_precios/ipvn_dane_2015_2026_trimestral.csv)**:
  - Niveles del índice (`2016Q1–2026Q2`, unidad `Indice_Base_2020Q4_100`): `IPVN_INDICE_AREA_TOTAL`, `IPVN_INDICE_AREA_APARTAMENTOS`, `IPVN_INDICE_AREA_CASAS`, `IPVN_INDICE_MPIO_TOTAL`, `IPVN_INDICE_MPIO_APARTAMENTOS`, `IPVN_INDICE_MPIO_CASAS`, `IPVN_INDICE_CUND12_TOTAL`, `IPVN_INDICE_CUND12_APARTAMENTOS`, `IPVN_INDICE_CUND12_CASAS`, `IPVN_INDICE_BOG_CUND13_*`, `IPVN_INDICE_BOG_SOACHA_*`, y por estrato socioeconómico (`ESTRATO_BAJO`, `ESTRATO_MEDIO`, `ESTRATO_ALTO`).
  - Variaciones porcentuales (`2015Q1–2026Q2`, unidad `porcentaje`): trimestral (`IPVN_VAR_TRIM_*`), anual (`IPVN_VAR_ANUAL_*`) y año corrido (`IPVN_VAR_ANOCORR_*`) para todas las desagregaciones anteriores.

### 4.2. DANE — Vivienda VIS y No VIS por Rangos de Precio en SMMLV (`2001Q2–2024Q4`) y CEED (`2012Q2–2026Q2`)
- **URL oficial**: https://www.dane.gov.co/index.php/estadisticas-por-tema/construccion/censo-de-edificaciones
- **Hallazgo técnico clave**:
  - Los anexos estándar del **CEED** ([`anex-CEED-IItrim2026.xlsx`](file:///C:/Users/diego/Documents/ACIUR_Jacobo/datos_nuevos/02_sabana_precios/crudo/anex-CEED-IItrim2026.xlsx)) publican el área censada (`m²`) por estado de obra (`Obras nuevas`, `En proceso`, `Culminadas`, `Paralizadas`), tipo de vivienda (`Apartamentos`, `Casas`) y estrato socioeconómico (`Estratos 1 a 6`) para 19 áreas urbanas y el agregado `Cundinamarca` (`25000`), pero **no publican precios en COP/m²** (los microdatos de precios del CEED son el insumo con el que el DANE calcula el IPVN).
  - Sin embargo, el anexo oficial **Vivienda VIS y No VIS — Desagregación Municipal** ([`anex-VISNoVIS-DesagregacionMun-IVtrim2024.xlsx`](file:///C:/Users/diego/Documents/ACIUR_Jacobo/datos_nuevos/02_sabana_precios/crudo/anex-VISNoVIS-DesagregacionMun-IVtrim2024.xlsx)) publica trimestralmente desde `2001Q2` hasta `2024Q4` las **unidades y el área (`m²`) de vivienda nueva iniciada clasificadas por 6 rangos de precio de venta en Salarios Mínimos Mensuales Legales Vigentes (SMMLV)** para **91 municipios individuales**:
    - `RANGO1_0_50_SMMLV` (0 a 50 SMMLV)
    - `RANGO2_51_90_SMMLV` (más de 50 y hasta 90 SMMLV — rango VIP)
    - `RANGO3_91_110_SMMLV` (más de 90 y hasta 110 SMMLV)
    - `RANGO4_111_135_SMMLV` (más de 110 y hasta 135 SMMLV — tope VIS estándar)
    - `RANGO5_136_350_SMMLV` (más de 135 y hasta 350 SMMLV — incluye VIS renovación/aglomeraciones hasta 150/175 SMMLV y No VIS medio)
    - `RANGO6_MAS_350_SMMLV` (más de 350 SMMLV — No VIS alto)
  - **19 municipios de Cundinamarca/Sabana incluidos individualmente en [`dane_vis_novis_rangos_precios_municipios_trimestral.csv`](file:///C:/Users/diego/Documents/ACIUR_Jacobo/datos_nuevos/02_sabana_precios/dane_vis_novis_rangos_precios_municipios_trimestral.csv)**: *Bojacá (`25099`), Cajicá (`25126`), Chía (`25175`), Cota (`25214`), El Rosal (`25260`), Facatativá (`25269`), Funza (`25286`), Fusagasugá (`25290`), Gachancipá (`25295`), Girardot (`25307`), La Calera (`25377`), Madrid (`25430`), Mosquera (`25473`), Ricaurte (`25612`), Sibaté (`25740`), Soacha (`25754`), Sopó (`25758`), Tocancipá (`25817`) y Zipaquirá (`25899`)*, además de *Bogotá D.C. (`11001`)*.

### 4.3. Banco de la República (SUAMECA) — IPVNBR (Galería Inmobiliaria) e IPVU
- **URL oficial**: https://suameca.banrep.gov.co/estadisticas-economicas/informacionSerie/15254/indice_precios_vivienda_nueva_banco_republica_ipvnbr y https://suameca.banrep.gov.co/estadisticas-economicas/informacionSerie/15252/indice_precios_vivienda_usada_ipvu_periodicidad_trimestral_base_1990
- **IPVNBR (Índice de Precios de la Vivienda Nueva del Banco de la República, Base diciembre 2006 = 100)**:
  - **Fuente primaria**: Microdatos mensuales por proyecto de **Galería Inmobiliaria**, procesados por el Departamento de Estabilidad Financiera del Banco de la República (metodología de emparejamiento de proyectos repetidos ponderada por área disponible para la venta).
  - **Frecuencia y rango**: Mensual (`2004-01` a `2026-09`) y convertido a trimestral promedio (`2004Q1` a `2026Q3`), tanto en términos **nominales** como **reales (deflactados por IPC)**.
  - **Cobertura geográfica**:
    - `Bogotá, D.C.` (`11001`)
    - **`Alrededores de Bogotá, D.C. (Sabana de Bogotá)` (`25000`)**: incluye explícitamente **Chía, Cota, Cajicá, Tabio, Tenjo, La Calera, Sopó, Guaymaral, Funza, Madrid, Mosquera, Facatativá, Soacha y Ciudad Verde**.
    - `Medellín` (`05001`), `Cali` (`76001`) y `Agregado` (`00000`).
- **IPVU (Índice de Precios de la Vivienda Usada, Base 1990 = 100)**:
  - **Metodología**: Ventas repetidas (*Case-Shiller*) sobre avalúos comerciales de vivienda usada financiada con crédito hipotecario reportados por bancos comerciales (Asobancaria / Davivienda / BBVA / Bancolombia).
  - **Series**: Trimestral (`1988Q1–2026Q2`, Total 3 ciudades y municipios aledaños, nominal y real) y Anual (`1988–2025`, nominal y real, desagregado para `Bogotá, D.C. [incluye Soacha]`, `Medellín [incluye Bello, Envigado e Itagüí]`, `Cali`, `Otras ciudades [Barranquilla, Bucaramanga, Cúcuta, Manizales, Neiva y Villavicencio]`, `Total Nacional`, `VIS` y `No VIS`).

### 4.4. Secretaría Distrital del Hábitat de Bogotá (SDHT) — Observatorio de Hábitat / Datos Abiertos
- **URLs oficiales de descarga directa**:
  - Batería de indicadores regionales (Bogotá y 115/116 municipios de Cundinamarca): https://datosabiertos.bogota.gov.co/dataset/6b9c871e-34c8-4c5c-96f9-89378a7f9020/resource/c8f73f33-9f9b-4f87-8049-18908e1b698c/download/bateria_indicadores_regionales.xlsx
  - Precio promedio por `m²` de vivienda nueva por subzona (Bogotá y Ciudad Verde/Soacha): https://datosabiertos.bogota.gov.co/dataset/ba1c3b0e-7b2f-4e89-80ef-189b527b0f47/resource/e04016b1-7176-4847-8c04-28931a1588f8/download/carac_pre_viv_nueva.xlsx
- **Contenido en [`sdht_indicadores_y_precios_sabana_bogota.csv`](file:///C:/Users/diego/Documents/ACIUR_Jacobo/datos_nuevos/02_sabana_precios/sdht_indicadores_y_precios_sabana_bogota.csv)**:
  - **Series anuales (`2005–2023`) para los 117 municipios (`11001` Bogotá + 116 municipios de Cundinamarca)**: `Lanzamientos`, `Iniciaciones`, `Oferta`, `Ventas` y `Vivienda licenciada` desagregados en `VIP`, `VIS`, `No VIS` y `Total` (en unidades y `m²`, cuya fuente original es **Coordenada Urbana — Camacol B&C** y DANE ELIC), además de `Inversión en vivienda` y `Captura de valor del suelo` (recaudo predial, delineación urbana y plusvalía en millones de COP corrientes y constantes).
  - **Precios promedio de vivienda nueva en `millones_COP_m2`**: para 37 subzonas inmobiliarias de Bogotá y **Ciudad Verde (Soacha, `25754`)** (`SDHT_PRECIO_M2_VIV_NUEVA_SUBZONA_*`).

---

## 5. Documentación Técnica de Fuentes Privadas / Gremiales (Sin Pago ni Registro Personal)

### 5.1. Coordenada Urbana — Sistema de Información Georreferenciada de Camacol
- **Portal oficial**: https://camacol.co/productividad-sectorial/coordenada-urbana
- **Naturaleza del acceso**: Suscripción comercial para afiliados y clientes corporativos, con **modalidad de convenio o solicitud académica institucional** a través de la Dirección de Estudios Económicos de Camacol Nacional o Camacol Bogotá y Cundinamarca (B&C).
- **Contacto directo oficial documentado en el Diccionario de Datos**:
  - **Coordinación Nacional de Estudios Económicos y Coordenada Urbana**: `ppenuela@camacol.org.co` / `contactenos@camacol.org.co` (PBX: `+57 (601) 743 0265`, Carrera 19 # 90-10, Piso 2 y 3, Bogotá D.C.).
  - **Camacol Bogotá y Cundinamarca (Estudios Económicos)**: Calle 70A # 11-43, Bogotá D.C., PBX `+57 (601) 313 0400`.
- **Cobertura geográfica y temporal**:
  - **Periodicidad**: **Mensual** (censo continuo de oferta edificadora desde **2007/2008 hasta la fecha**).
  - **Cobertura nacional**: **127 municipios** distribuidos en **19 regionales** de Camacol (representan más del 85% de la actividad edificadora formal del país).
  - **Cobertura en la Regional Bogotá y Cundinamarca (24 municipios censados mensualmente)**: *Bogotá D.C., Bojacá, Cajicá, Chía, Chocontá, Cogua, Cota, El Rosal, Facatativá, Funza, Fusagasugá, Gachancipá, Girardot, La Calera, Madrid, Mosquera, Nemocón, Ricaurte, Sibaté, Soacha, Sopó, Tabio, Tenjo, Tocancipá y Zipaquirá*.
- **Diccionario exacto de variables del microdato por proyecto/etapa ([`Camacol_Diccionario_Variables_BD_CU_Clientes_V4.pdf`](file:///C:/Users/diego/Documents/ACIUR_Jacobo/datos_nuevos/02_sabana_precios/crudo/Camacol_Diccionario_Variables_BD_CU_Clientes_V4.pdf))**:
  1. **Identificación y localización geográfica**: `Cod_Proyecto`, `Cod_Etapa`, `Nombre_Proyecto`, `Constructora`, `Regional`, `Departamento`, `Municipio`, `Localidad`, `Zona_CU`, `Barrio`, `Direccion_Proyecto`, `Estrato` (1 a 6), `Coordenada_Latitud`, `Coordenada_Longitud`.
  2. **Características físicas del proyecto/tipo de unidad**: `Destino` (Vivienda, Comercio, Oficinas, etc.), `Tipo_Vivienda` (`Apartamento`, `Casa`), `Segmento_Vivienda` (`VIP`, `VIS`, `No VIS`), `Rango_Precio_SMMLV`, `Area_Privada_Tipo_m2`, `Area_Construida_Tipo_m2`, `Num_Alcobas`, `Num_Banos`, `Num_Garajes`, `Estado_Obra` (`Sobre planos`, `En construcción` [Cimentación/Estructura, Obra negra, Acabados], `Terminada`), `Sistema_Constructivo`.
  3. **Variables de precios (mensuales)**:
     - `Precio_Unidad_Miles_COP`: Precio comercial de lista de la unidad tipo (en miles de pesos corrientes).
     - `Precio_m2_COP`: Precio comercial por metro cuadrado de área privada/construida (`COP/m²`).
     - `Precio_SMMLV`: Precio de la unidad expresado en Salarios Mínimos Mensuales Legales Vigentes del año de corte.
  4. **Variables de actividad comercial y edificadora (mensuales, en unidades y `m²`)**:
     - `Unidades_Totales_Etapa`: Total de unidades planeadas en la etapa.
     - `Unidades_Lanzadas_Mes`: Unidades que salen al mercado por primera vez en el mes de referencia.
     - `Unidades_Vendidas_Mes`: Unidades netas comercializadas en el mes.
     - `Unidades_Disponibles_Oferta`: Stock de unidades disponibles para la venta al cierre del mes (en planos, en construcción o terminadas).
     - `Unidades_Renuncias_Desistimientos`: Unidades cuyos compradores desistieron del negocio en el mes.
     - `Unidades_Iniciadas_Mes`: Unidades que inician fase constructiva física (excavación/cimentación) en el mes.
     - `Unidades_Terminadas_Mes`: Unidades que culminan obra física en el mes.
     - `Fecha_Lanzamiento`, `Fecha_Inicio_Obra`, `Fecha_Terminacion_Obra`, `Fecha_Entrega`.

### 5.2. Galería Inmobiliaria — Censo Mensual de Oferta de Vivienda Nueva y Usada
- **Portal oficial**: https://www.galeriainmobiliaria.com/
- **Naturaleza del acceso**: Consultora privada con suscripción comercial (plataformas *SIMI / Informe de Coyuntura*). Sus series agregadas de índices de precios de vivienda nueva para **Bogotá**, **Alrededores de Bogotá (Sabana: 13 municipios + Ciudad Verde)**, **Medellín** y **Cali** son públicas y gratuitas a través de la serie **IPVNBR del Banco de la República (SUAMECA Serie 15254)**, ya incluida en [`banrep_ipvnbr_ipvu_sabana_ciudades.csv`](file:///C:/Users/diego/Documents/ACIUR_Jacobo/datos_nuevos/02_sabana_precios/banrep_ipvnbr_ipvu_sabana_ciudades.csv).
- **Cobertura geográfica**:
  - **Bogotá D.C.** (desagregada en 7 zonas y 45 subzonas inmobiliarias; los precios promedio en `millones_COP_m2` por subzona están incluidos en [`sdht_indicadores_y_precios_sabana_bogota.csv`](file:///C:/Users/diego/Documents/ACIUR_Jacobo/datos_nuevos/02_sabana_precios/sdht_indicadores_y_precios_sabana_bogota.csv)).
  - **Sabana de Bogotá (13 municipios)**: *Chía, Cota, Cajicá, Tabio, Tenjo, La Calera, Sopó, Funza, Madrid, Mosquera, Facatativá, Soacha (incl. Ciudad Verde) y Zipaquirá* (más la subzona de *Guaymaral*).
  - **Otras ciudades**: Medellín y Valle de Aburrá, Cali y área de influencia, Barranquilla y Cartagena, Bucaramanga y área metropolitana, Santa Marta y Eje Cafetero.
- **Variables relevadas mensualmente**: Precio por `m²` de área privada vendible (`COP/m²`), precio total por unidad, área por unidad (`m²`), estrato socioeconómico, rango de precios (`VIP`, `VIS`, `No VIS` por tramos), ventas mensuales (unidades y pesos), oferta disponible (sobre planos, en construcción, terminada), lanzamientos, desistimientos, velocidad de ventas (meses para agotar inventario) y tasa de absorción mensual.

---

## 6. Reproducibilidad

El script de procesamiento y auditoría que genera todos los archivos CSV limpios a partir de `crudo/` se encuentra en:
- [`sub2_build_02_sabana_precios.py`](file:///C:/Users/diego/.gemini/antigravity/brain/d9a4df1e-9a45-4682-874d-10bef8a5415c/scratch/sub2_build_02_sabana_precios.py)
- [`sub2_audit_datasets.py`](file:///C:/Users/diego/.gemini/antigravity/brain/d9a4df1e-9a45-4682-874d-10bef8a5415c/scratch/sub2_audit_datasets.py)
