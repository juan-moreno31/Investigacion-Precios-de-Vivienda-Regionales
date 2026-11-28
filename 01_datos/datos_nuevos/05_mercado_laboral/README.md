# Dataset 5: Mercado Laboral por Ciudades y Áreas Metropolitanas (DANE - GEIH)

## 1. Fuentes Oficiales Descargadas (en `crudo/`)
1. **`anex-GEIH-sep2026.xlsx`** (`3,722,464` bytes)
   - **URL directa**: `https://www.dane.gov.co/files/operaciones/GEIH/anex-GEIH-sep2026.xlsx`
   - **Descripción**: Anexo estadístico oficial vigente de la Gran Encuesta Integrada de Hogares (GEIH, Marco Censo 2018, CIIU 4 A.C. / CIET-19, PET >= 15 años, actualizado al 30 de octubre de 2026 con corte a septiembre de 2026).
   - **Hojas utilizadas**:
     - `'Total 23 ciudades A.M. Trim'`: Serie empalmada en trimestre móvil desde **Ene-Mar 2007 (`2007-03`) hasta Jul-Sep 2026 (`2026-09`)** para las **23 ciudades y áreas metropolitanas** (incluye las 15 ciudades/áreas del Grupo A).
     - `'Total 7 ciudades sin A.M.'`: Serie en trimestre móvil desde **Ene-Mar 2021 (`2021-03`) hasta Jul-Sep 2026 (`2026-09`)** para las 7 ciudades capitales excluyendo sus municipios metropolitanos (`05001` Medellín, `08001` Barranquilla, `17001` Manizales, `54001` Cúcuta, `66001` Pereira, `68001` Bucaramanga, `76001` Cali), identificada con el sufijo `_sin_am`.
     - `'Año_móvil_5_ciudades_interm'`: Serie en año móvil (ventanas móviles de 12 meses finalizadas en `AAAA-MM` / `AAAAQn`, desde `Ene-Dic 2021` = `2021-12` hasta `Oct 25 - Sep 26` = `2026-09`) para 5 ciudades intermedias: **Soacha (`25754`)**, **Rionegro (`05615`)**, Buenaventura (`76109`), Barrancabermeja (`68081`) y San Andrés de Tumaco (`52835`).
     - `'Año_móvil_32_ciudades'`: Serie en año móvil (`2021-12` a `2026-09`) para las 9 capitales departamentales adicionales de la Orinoquía, Amazonía y San Andrés (`81001` Arauca, `85001` Yopal, `86001` Mocoa, `88001` San Andrés, `91001` Leticia, `94001` Inírida, `95001` San José del Guaviare, `97001` Mitú, `99001` Puerto Carreño).
2. **`anexo-mercado-laboral-segun-proyecciones-CNPV2018.xlsx`** (`7,556,793` bytes)
   - **URL directa**: `https://www.dane.gov.co/files/investigaciones/boletines/ech/nuevo-enfoque-conceptual-metodologico-2018/anexo-mercado-laboral-segun-proyecciones-CNPV2018.xlsx`
   - **Descripción**: Serie histórica GEIH retroproyectada con base en el CNPV 2018. Se utiliza su hoja `'areas trim movil'` para cubrir el tramo **Ene-Mar 2001 (`2001-03`) a Oct-Dic 2006 (`2006-12`)** de las 13 ciudades y áreas metropolitanas principales (y Jul-Sep 2006 a Oct-Dic 2006 de las 10 ciudades adicionales), anterior al inicio de la serie empalmada 2007–2026.
3. **`anexo_empleo_dic_21.xlsx`** (`9,697,419` bytes) y **`anex-GEIHCiudadesIntermedias-2023.xlsx`** (`153,021` bytes)
   - **URLs directas**:
     - `https://www.dane.gov.co/files/investigaciones/boletines/ech/ech/anexo_empleo_dic_21.xlsx`
     - `https://www.dane.gov.co/files/operaciones/GEIH/anex-GEIHCiudadesIntermedias-2023.xlsx`
   - **Descripción**: Anexos históricos de respaldo preservados en `crudo/`.

## 2. Archivos Limpios Generados
1. **`geih_ciudades_mensual.csv`** (`25,026` filas de datos)
   - Contiene la serie completa en trimestre móvil mensual (y año móvil para las 5 ciudades intermedias y 9 nuevas capitales), donde `fecha` es `AAAA-MM` correspondiente al mes de cierre de la ventana móvil (ej. `Ene - Mar 2016` -> `2016-03`).
2. **`geih_ciudades_trimestral.csv`** (`8,430` filas de datos)
   - Contiene únicamente los trimestres calendario cerrados:
     - `Ene - Mar` -> `AAAAQ1`
     - `Abr - Jun` -> `AAAAQ2`
     - `Jul - Sep` -> `AAAAQ3`
     - `Oct - Dic` -> `AAAAQ4`

## 3. Variables y Unidades
- `tasa_desempleo`: Tasa de Desocupación (`TD`), en `porcentaje`.
- `tasa_ocupacion`: Tasa de Ocupación (`TO`), en `porcentaje`.
- `poblacion_ocupada`: Población ocupada expandida, en `miles_de_personas`.
- `tasa_desempleo_sin_am`, `tasa_ocupacion_sin_am`, `poblacion_ocupada_sin_am`: Indicadores exclusivos de la cabecera de la ciudad central sin municipios metropolitanos (disponibles desde `2021-03` para Medellín, Cali, Barranquilla, Bucaramanga, Manizales, Pereira y Cúcuta).
