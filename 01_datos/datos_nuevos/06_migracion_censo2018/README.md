# Dataset 6: Migración Intermunicipal e Interdepartamental — Censo Nacional de Población y Vivienda (CNPV 2018)

## 1. Fuentes Oficiales Descargadas (en `crudo/`)
1. **Tabulados Oficiales en Base de Datos Geovisor CNPV 2018 (`DANE_DBODDAT`)**:
   - `geovisor_cnpv2018_mpio_02203.json`: Consulta directa a la tabla oficial `DANE_DBODDAT.CNPV18_LUGAR_RES_5A_MPIO` (`https://geoportal.dane.gov.co/laboratorio/serviciosjson/visores/variables.php?codigo_subgrupo=02203&codigo_categoria=02203001&filtro_geografico=all`). Contiene el conteo exacto de personas por municipio (`U_MPIO`, 1.121 municipios censados en 2018), área (`CLASE`: `0`=Total, `1`=Cabecera, `2`=Centro poblado, `3`=Rural disperso) y categoría de residencia hace 5 años (`PA_VIVIA_5ANOS`: `2`=En este municipio, `3`=En otro municipio colombiano, `4`=En otro país, `9`=No informa).
   - `geovisor_cnpv2018_mpio_02202.json`: Consulta directa a la tabla oficial `DANE_DBODDAT.CNPV18_LUGAR_RES_12M_MPIO` (`...codigo_subgrupo=02202&codigo_categoria=02202001&filtro_geografico=all`). Contiene el conteo exacto por municipio, área y residencia hace 12 meses (`PA_VIVIA_1ANO`: `2`=En este municipio, `3`=En otro municipio colombiano, `4`=En otro país, `9`=No informa).
   - `geovisor_cnpv2018_mpio_02201.json`: Consulta directa a la tabla oficial `DANE_DBODDAT.CNPV18_V_LUGAR_NAC_MPIO` (`...codigo_subgrupo=02201&codigo_categoria=02201001&filtro_geografico=all`). Contiene el conteo exacto por municipio, área y lugar de nacimiento (`PA_LUG_NAC`: `1`=En este municipio, `2`=En otro municipio colombiano, `3`=En otro país, `9`=No informa).
2. **Cuadros Demográficos Oficiales CNPV 2018 (`PERSONAS_DEMOGRAFICO_Cuadros_CNPV_2018.xlsx`, `140.5 MB`)**:
   - **URL directa**: `https://www.dane.gov.co/files/censo2018/informacion-tecnica/PERSONAS_DEMOGRAFICO_Cuadros_CNPV_2018.xlsx`
   - **Hojas utilizadas**:
     - `Cuadro 9PD`: Matriz origen-destino interdepartamental (33 x 33) de población de 5 años y más por departamento de residencia 5 años antes del censo según departamento y área de residencia actual.
     - `Cuadro 11PD`: Matriz origen-destino interdepartamental (33 x 33) de población de 1 año y más por departamento de residencia 1 año antes del censo según departamento y área de residencia actual.
     - `Cuadro 6PD`: Matriz origen-destino interdepartamental (33 x 33) de población total censada por departamento de nacimiento según departamento y área de residencia actual.
3. **Series Municipales de Indicadores de Migración CNPV 2018**:
   - `lugar_nac5meses_mun.json`, `lugar_nac12meses_mun.json`, `lugar_nac2018_mun.json` (`https://sitios.dane.gov.co/cnpv/app/data/json/de/migracion/`).
4. **Marco Geoestadístico Integrado y Documentación Técnica de Microdatos (ANDA Catálogo 643)**:
   - `MGN_NivelMunicipioIntegrado_CNPV.zip` (`https://microdatos.dane.gov.co/index.php/catalog/643/download/14037`)
   - `CNPV2018_DIC_ANDA2_MGN_MZA_20200129.zip` (`https://microdatos.dane.gov.co/index.php/catalog/643/download/12620`)
   - `metadata_anda_643.json` (`https://microdatos.dane.gov.co/index.php/metadata/export/643/json`)

## 2. Nota Técnica sobre Anonimización de Microdatos Públicos (`_A2_`) y Matriz Origen-Destino Municipal
- En el Archivo Nacional de Datos (ANDA, Catálogo 643: `https://microdatos.dane.gov.co/index.php/catalog/643/get-microdata`), los archivos públicos de microdatos de personas (`CNPV2018_5PER_A2_XX.CSV`) corresponden a la versión de **anonimización tipo A2**, la cual preserva la geocodificación a nivel de **manzana censal** (`COD_DANE_ANM` en la tabla `MGN`). Por reglas de reserva estadística del DANE para evitar la reidentificación de individuos a nivel de manzana, en la versión `_A2_` se suprimió el código DIVIPOLA de 5 dígitos del municipio de origen (`PA1_COD_MPIO5`, `PA1_COD_MPIO1`, `PA1_COD_MPIO_NAC`), conservando únicamente las variables categóricas de estatus migratorio municipal (`PA_VIVIA_5ANOS`, `PA_VIVIA_1ANO`, `PA_LUG_NAC`).
- Adicionalmente, el servidor REDATAM Web antiguo del DANE (`http://systema59.dane.gov.co/bincol/rpwebengine.exe/PortalAction?lang=esp`) se encuentra fuera de línea (`Connection Timeout`).
- Por consiguiente, sin inventar ni imputar ningún dato:
  1. En **`migracion_cnpv2018_municipal.csv`** (`26,847` filas) se entregan los conteos exactos y porcentajes oficiales de inmigración interna municipal (5 años, 1 año y toda la vida, total y cabecera) para la totalidad de los **1.121 municipios censados** (incluyendo los **169 municipios** de los Grupos A y B sin ningún faltante).
  2. En **`migracion_cnpv2018_flujos_bogota_departamentos.csv`** (`460` filas) se entregan los flujos bilaterales exactos con **Bogotá, D.C. (`11001`)** (inmigrantes desde Bogotá y emigrantes hacia Bogotá a 5 años, 1 año y lugar de nacimiento, más totales interdepartamentales) extraídos de los Cuadros `9PD`, `11PD` y `6PD`, asignados al código DIVIPOLA de 5 dígitos de la ciudad principal de cada departamento.
