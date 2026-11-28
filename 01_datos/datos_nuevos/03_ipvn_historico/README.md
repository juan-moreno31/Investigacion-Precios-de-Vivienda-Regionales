# 03_ipvn_historico — Series Históricas del Índice de Precios de Vivienda Nueva (IPVN / IPEN / IPVNBR) desde 1997

## 1. Descripción General

Este directorio contiene la reconstrucción y consolidación de todas las **series históricas trimestrales del Índice de Precios de Vivienda Nueva en Colombia anteriores a 2016** (y extendidas hasta el último trimestre disponible de cada metodología en `2026Q2`/`2026Q3`), provenientes del **DANE** y del **Banco de la República (SUAMECA / Galería Inmobiliaria)**.

Siguiendo estrictamente las instrucciones metodológicas del proyecto, **las series históricas con distinta base o metodología NO han sido empalmadas artificialmente (`sin empalmar`)**. Cada familia metodológica conserva sus valores originales exactos y está claramente identificada en el nombre de la variable (`variable`), en la columna `unidad` (que especifica la base exacta del índice o el tipo de variación) y en `fuente_url`.

---

## 2. Archivo Principal Entregado

### [`ipvn_historico_trimestral.csv`](file:///C:/Users/diego/Documents/ACIUR_Jacobo/datos_nuevos/03_ipvn_historico/ipvn_historico_trimestral.csv)

- **Filas totales**: **28,184**
- **Rango temporal**: **`1997Q1` a `2026Q3`** (30 años de historia trimestral)
- **Unidades geográficas únicas (`divipola`)**: **33 códigos de 5 dígitos** (incluyendo **31 municipios individuales**, además de `25000` para Sabana de Bogotá / Cundinamarca y `00000` para el Total Nacional / Agregado de Áreas).
- **Variables únicas (`variable`)**: **99 series** agrupadas en **4 familias metodológicas históricas sin empalmar**.
- **Formato**: `UTF-8`, separado por comas (`,`), punto decimal (`.`), esquema estándar `divipola,municipio,fecha,variable,valor,unidad,fuente_url`.

---

## 3. Las 4 Familias Metodológicas Históricas Incluidas (Sin Empalmar)

| Familia metodológica | Institución / Fuente primaria | Base del índice | Rango temporal en el CSV | Cobertura geográfica | Variables principales (`variable`) |
|---|---|---|---|---|---|
| **1. DANE — IPVN Metodología Fisher (53 municipios)** | DANE — Censo de Edificaciones (CEED) | **Base IV-2020 = 100** | **Variaciones**: `1997Q2` – `2026Q2`<br>**Niveles índice**: `2016Q1` – `2026Q2` | 15 áreas urbanas/metropolitanas, 15 capitales individuales, `Cundinamarca (12 mpios Sabana)` (`25000`), `Bogotá + Cundinamarca (13 mpios)` (`25000`), `Bogotá + Soacha` (`11001`) y `Total Nacional` (`00000`) | `DANE_IPVN_HIST_VAR_TRIM_*` (`1997Q2–2026Q2`), `DANE_IPVN_HIST_VAR_ANUAL_*` (`1998Q1–2026Q2`), `DANE_IPVN_HIST_VAR_ANOCORR_*` (`1998Q1–2026Q2`) y `DANE_IPVN_BASE2020Q4_INDICE_*` (`2016Q1–2026Q2`), por total, apartamentos, casas y estratos (`Bajo`, `Medio`, `Alto`). |
| **2. DANE — IPEN (Índice de Precios de Edificaciones Nuevas)** | DANE — Boletines históricos IPEN (`IPEN_areas_Itrim09_indice.xls` y `anexos_ipen_Itrim09.xls`) | **Base IV-2006 = 100** | **Niveles índice**: `1997Q1` – `2009Q1`<br>**Variaciones**: `2003Q1` – `2009Q1` | 7 áreas metropolitanas principales (`Bogotá`, `Medellín`, `Cali`, `Barranquilla`, `Bucaramanga`, `Pereira`, `Armenia`) + `Total 7 Áreas` (`00000`), más Cúcuta y Cartagena desde `2007Q1` | `DANE_IPEN_BASE2006Q4_INDICE_TOTAL`, `DANE_IPEN_BASE2006Q4_VAR_TRIM_TOTAL`, `DANE_IPEN_BASE2006Q4_VAR_ANUAL_TOTAL`, `DANE_IPEN_BASE2006Q4_VAR_ANOCORR_TOTAL` y desagregaciones para `VIVIENDA`, `APARTAMENTOS` y `CASAS`. |
| **3. DANE — IPVN Metodología 23 Municipios (Desagregación Municipal Individual Pre-2010)** | DANE — Anexos históricos `anexos_ipvn_IIItrim06.xls` y `anexos_ipvn_IVtrim08.xls` | Metodología pre-Fisher (23 municipios en 7 áreas urbanas) | **Áreas**: `2002Q1` – `2008Q4`<br>**18 Municipios individuales**: `2002Q3` – `2008Q4`<br>**Estratos 1–6**: `2006Q3` | **18 municipios individuales** (incluyendo municipios metropolitanos no capitales como **Soacha, Bello, Envigado, Itagüí, Sabaneta, Barbosa, Caldas, Copacabana, Girardota, La Estrella, Soledad, Dosquebradas, Floridablanca, Girón, Piedecuesta y Yumbo**) | `DANE_IPVN_MET2006_VAR_*_MPIO_*` (`2002Q3–2006Q3`), `DANE_IPVN_MET2008_VAR_*_MPIO_*` (`2004Q4–2008Q4`), `DANE_IPVN_MET2006_VAR_*_ESTRATO_1` a `ESTRATO_6` (`2006Q3`) y series por área (`2002Q1–2008Q4`). |
| **4. Banco de la República — IPVNBR (Galería Inmobiliaria)** | Banco de la República (SUAMECA Serie 15254) con microdatos de Galería Inmobiliaria | **Base diciembre 2006 = 100** | **`2004Q1` – `2026Q3`** | `Bogotá, D.C.` (`11001`), **`Alrededores de Bogotá / Sabana` (`25000`)**, `Medellín` (`05001`), `Cali` (`76001`) y `Agregado` (`00000`) | `BANREP_IPVNBR_BASE2006M12_PROM_TRIM_NOMINAL`, `BANREP_IPVNBR_BASE2006M12_PROM_TRIM_REAL`, `BANREP_IPVNBR_BASE2006M12_FIN_TRIM_NOMINAL`, `BANREP_IPVNBR_BASE2006M12_FIN_TRIM_REAL`, y variaciones trimestrales y anuales nominales y reales. |

---

## 4. Evolución Metodológica e Hallazgos Clave sobre la Desagregación Municipal Histórica

1. **Etapa 1 — IPEN e IPVN Metodología 23 Municipios (`1997Q1–2009Q1`)**:
   - Entre 1997 y 2009, el DANE publicó simultáneamente el **IPEN (Índice de Precios de Edificaciones Nuevas, Base IV-2006 = 100)** —que incluía tanto vivienda como otros destinos edificadores— y la primera versión del **IPVN** sobre 23 municipios pertenecientes a 7 áreas metropolitanas.
   - **Hallazgo crucial para el Grupo A**: A diferencia de la metodología actual (que desde 2016 solo publica individualmente los 15 municipios capitales y agrupa los demás municipios metropolitanos dentro de su respectiva Área Metropolitana o en Cundinamarca), los anexos históricos del DANE de **2006 (`anexos_ipvn_IIItrim06.xls`)** y **2008 (`anexos_ipvn_IVtrim08.xls`)** publicaron variaciones trimestrales, anuales y año corrido **para 18 municipios individuales no capitales**, incluyendo:
     - **Sabana de Bogotá**: `25754` **Soacha** (`2002Q3–2008Q4`).
     - **Valle de Aburrá (Antioquia)**: `05088` **Bello**, `05266` **Envigado**, `05360` **Itagüí**, `05631` **Sabaneta**, `05079` **Barbosa**, `05129` **Caldas**, `05212` **Copacabana**, `05308` **Girardota**, `05380` **La Estrella**.
     - **Área Metropolitana de Barranquilla**: `08758` **Soledad**.
     - **Área Metropolitana de Bucaramanga**: `68276` **Floridablanca**, `68307` **Girón**, `68547` **Piedecuesta**.
     - **Área Metropolitana de Pereira**: `66170` **Dosquebradas**.
     - **Área Metropolitana de Cali**: `76892` **Yumbo**.
   - Asimismo, en `anexos_ipvn_IIItrim06.xls` el DANE publicó variaciones desagregadas para cada uno de los **6 estratos socioeconómicos individuales (`Estrato 1` a `Estrato 6`)** antes de agruparlos en Bajo (1–2), Medio (3–4) y Alto (5–6).

2. **Etapa 2 — Rediseño Metodológico IPVN Fisher (`2010–presente`, Base IV-2020 = 100)**:
   - A partir de 2010 (y con actualización de base en el IV trimestre de 2020 = 100), el DANE adoptó el **índice superlativo de Fisher encadenado**, ampliando la muestra a **53 municipios** (incluyendo los 12 municipios de la Sabana de Bogotá en el agregado `Cundinamarca`).
   - En los archivos oficiales `VarTrim.xlsx`, `VarAnual.xlsx` y `VarAnoCorr.xlsx` (incluidos en `02_sabana_precios/crudo/`), el DANE reconstruyó hacia atrás con metodología Fisher las **variaciones trimestrales desde `1997Q2` hasta `2026Q2`** y las **variaciones anuales y año corrido desde `1998Q1` hasta `2026Q2`** para las áreas urbanas y para **`Cundinamarca (12 municipios Sabana)` (`25000`)**.
   - Por su parte, los niveles del índice con `Base IV-2020 = 100` se publican oficialmente desde **`2016Q1` hasta `2026Q2`** (`Indices.xlsx`, `IndicesxMunicipios.xlsx`, `IndicesxEstrato.xlsx`).

3. **Etapa 3 — Serie Independiente del Banco de la República (`IPVNBR`, `2004Q1–2026Q3`, Base dic-2006 = 100)**:
   - Proporciona una serie continua con base fija (`diciembre de 2006 = 100`) desde **`2004Q1` hasta `2026Q3`** para `Bogotá, D.C.` (`11001`) y **`Alrededores de Bogotá / Sabana` (`25000`)**, tanto como promedio trimestral de los 3 meses del trimestre (`PROM_TRIM`) como valor del último mes del trimestre (`FIN_TRIM`), en términos nominales y reales.

---

## 5. Cobertura Geográfica sobre los Grupos A y B

Contrastando los códigos `divipola` de [`ipvn_historico_trimestral.csv`](file:///C:/Users/diego/Documents/ACIUR_Jacobo/datos_nuevos/03_ipvn_historico/ipvn_historico_trimestral.csv) frente a [`00_divipola/unidades_A_y_B.csv`](file:///C:/Users/diego/Documents/ACIUR_Jacobo/datos_nuevos/00_divipola/unidades_A_y_B.csv):

| Grupo de referencia | Municipios con serie individual (`divipola` propio) | Cobertura agregada (vía Área Metropolitana o Sabana `25000`) | Detalle de municipios cubiertos individualmente |
|---|---|---|---|
| **`grupo_A_estricto` (39 mpios)** | **30 / 39 (76.9%)** | **38 / 39 (97.4%)** | **15 capitales** (`1997Q1–2026Q2`) + **15 municipios metropolitanos no capitales** con serie histórica individual en `2002Q3–2008Q4` (*Bello, Caldas, Copacabana, Envigado, Girardota, Itagüí, La Estrella, Sabaneta, Soledad, Soacha, Dosquebradas, Floridablanca, Girón, Piedecuesta, Yumbo*). |
| **`grupo_A_ampliado` (54 mpios)** | **31 / 54 (57.4%)** | **53 / 54 (98.1%)** | Los 30 anteriores + `05079` **Barbosa** (`2002Q3–2008Q4`). |
| **`grupo_B_estricto` (14 mpios Sabana)** | **2 / 14 (14.3%)** individual (`11001` Bogotá y `25754` Soacha) | **14 / 14 (100.0%)** en el agregado Sabana `25000` | `11001` Bogotá (`1997Q1–2026Q3`), `25754` Soacha individual (`2002Q3–2008Q4` y `Bogotá+Soacha` `1997Q2–2026Q2`), y el agregado de **Sabana de Bogotá (`25000`)** tanto en DANE IPVN (`1997Q2–2026Q2`, 12 mpios) como en BanRep IPVNBR (`2004Q1–2026Q3`, 13 mpios). |

---

## 6. Archivos Originales Sin Modificar (`03_ipvn_historico/crudo/`)

En [`03_ipvn_historico/crudo/`](file:///C:/Users/diego/Documents/ACIUR_Jacobo/datos_nuevos/03_ipvn_historico/crudo) se preservan **16 archivos originales históricos** descargados del DANE (incluyendo capturas históricas en Wayback Machine) y del Banco de la República:
1. `IPEN_areas_Itrim09_indice.xls`: Índices trimestrales del IPEN (Base IV-2006 = 100) desde `1997Q1` hasta `2009Q1` por áreas urbanas.
2. `anexos_ipen_Itrim09.xls`: Variaciones trimestrales, anuales y año corrido del IPEN (`2003Q1–2009Q1`) por destino (`Vivienda`, `Apartamentos`, `Casas`, `No residencial`).
3. `anexos_ipvn_IIItrim06.xls`: Anexos históricos del IPVN (`2002Q1–2006Q3`) con desagregación para **18 municipios individuales** y **estratos 1 a 6**.
4. `anexos_ipvn_IVtrim08.xls`: Anexos históricos del IPVN (`2003Q1–2008Q4`) con desagregación para **18 municipios individuales** y áreas urbanas.
5. `anexos_ipvn_IVtrim13.xls`: Anexos históricos del IPVN corte IV trimestre de 2013.
6. `anex_ipvn_IVtrim15.xls`: Anexos históricos del IPVN corte IV trimestre de 2015 (cierre de la base anterior a IV-2020).
7. `anex_ipvn_IIItrim20.xls` y `bol_IPVN_IIItrim20.pdf`: Último corte publicado antes del cambio de base a IV-2020 = 100.
8. `anex_ipvn_IVtrim20.xls` y `bol_IPVN_IVtrim20.pdf`: Corte de transición a la base IV-2020 = 100.
9. `anex_ipvn_Itrim21.xls` y `bol_IPVN_Itrim21.pdf`: Primer corte en base IV-2020 = 100.
10. `anex_ipvn_IVtrim22.xls`, `anex-IPVN-IItrim2023.xls`, `anex-IPVN-IVtrim2024.xlsx`: Cortes intermedios de verificación de consistencia.
11. `indice_de_precios_vivienda_nueva_banco_republica_ipvnbr_iqy.xlsx`: Serie histórica mensual del IPVNBR (Banco de la República / Galería Inmobiliaria, `2004M01–2026M09`, Base diciembre 2006 = 100).

---

## 7. Recomendación para Uso Econométrico (Sin Empalme Artificial)

Si en una etapa posterior del modelado econométrico se desea construir un índice continuo en niveles anterior a `2016Q1` para las áreas urbanas o para Cundinamarca/Sabana (`25000`), el investigador puede optar por:
1. **Retroproyectar el índice DANE Base IV-2020 = 100 (`DANE_IPVN_BASE2020Q4_INDICE_*`)** desde `2016Q1` hacia atrás hasta `1997Q1` utilizando exactamente la serie oficial de variaciones trimestrales Fisher (`DANE_IPVN_HIST_VAR_TRIM_*`), mediante la identidad $I_{t-1} = I_t / (1 + \Delta\% I_t / 100)$.
2. **Usar directamente el índice del Banco de la República (`BANREP_IPVNBR_BASE2006M12_*`)** para Bogotá (`11001`) y Sabana de Bogotá (`25000`), que ya se encuentra expresado en niveles continuos con base fija (`diciembre 2006 = 100`) desde `2004Q1` hasta `2026Q3`.

---

## 8. Reproducibilidad

El script que procesa los archivos `.xls` y `.xlsx` históricos y genera [`ipvn_historico_trimestral.csv`](file:///C:/Users/diego/Documents/ACIUR_Jacobo/datos_nuevos/03_ipvn_historico/ipvn_historico_trimestral.csv) se encuentra en:
- [`sub2_build_03_ipvn_historico.py`](file:///C:/Users/diego/.gemini/antigravity/brain/d9a4df1e-9a45-4682-874d-10bef8a5415c/scratch/sub2_build_03_ipvn_historico.py)
