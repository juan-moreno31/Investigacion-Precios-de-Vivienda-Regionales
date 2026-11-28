# Documentación de Fuentes y Bases de Datos (`datos_nuevos\`)

**Fecha de consulta y descarga**: `2026-11-03`  
**Directorio raíz**: `C:\Users\diego\Documents\ACIUR_Jacobo\datos_nuevos\`

Todos los archivos limpios están codificados en `UTF-8`, con coma (`,`) como separador de columnas, punto (`.`) como separador decimal y estructura larga uniforme:

```text
divipola,municipio,fecha,variable,valor,unidad,fuente_url
```

No se interpolaron, imputaron ni extrapolaron observaciones en ninguno de los archivos. Los archivos originales descargados de cada entidad se conservan intactos dentro de la subcarpeta `crudo\` de cada conjunto de datos.

---

## 0. Marco Geográfico y Verificación DIVIPOLA (`00_divipola\`)

- **¿Fue posible descargarlo?**: Sí (completo).
- **URL exacta**: `https://www.datos.gov.co/api/views/gdxc-w37w/rows.csv?accessType=DOWNLOAD` (portal Datos Abiertos Colombia — DANE DIVIPOLA Municipios).
- **Fecha de consulta**: `2026-11-03`.
- **Archivos**:
  - Crudo: `00_divipola\crudo\DIVIPOLA_CentrosPoblados_DANE_datos_gov_co.csv`
  - Limpios de referencia: `00_divipola\divipola_dane_oficial.csv` (1,122 municipios de Colombia) y `00_divipola\unidades_A_y_B.csv` (169 municipios que integran los grupos de análisis A y B).
- **Definición de unidades geográficas verificadas**:
  - **15 capitales IPVN (`es_capital_15_ipvn`, 15 municipios)**: Bogotá D.C. (`11001`), Medellín (`05001`), Cali (`76001`), Barranquilla (`08001`), Cartagena de Indias (`13001`), Bucaramanga (`68001`), Cúcuta (`54001`), Pereira (`66001`), Ibagué (`73001`), Villavicencio (`50001`), Manizales (`17001`), Neiva (`41001`), Armenia (`63001`), Popayán (`19001`) y Pasto (`52001`).
  - **Grupo A estricto (`grupo_A_estricto`, 39 municipios)**: Las 15 capitales más los municipios que integran sus áreas metropolitanas según la definición del modelo base y del IPVN/GEIH:
    - *Bogotá*: Bogotá D.C. (`11001`), Soacha (`25754`).
    - *Medellín (Valle de Aburrá)*: Medellín (`05001`), Barbosa (`05079`), Bello (`05088`), Caldas (`05129`), Copacabana (`05212`), Envigado (`05266`), Girardota (`05308`), Itagüí (`05360`), La Estrella (`05380`), Sabaneta (`05631`).
    - *Cali*: Cali (`76001`), Jamundí (`76364`), Yumbo (`76892`).
    - *Barranquilla*: Barranquilla (`08001`), Galapa (`08296`), Malambo (`08433`), Puerto Colombia (`08573`), Soledad (`08758`).
    - *Bucaramanga*: Bucaramanga (`68001`), Floridablanca (`68276`), Girón (`68307`), Piedecuesta (`68547`).
    - *Cúcuta*: Cúcuta (`54001`), El Zulia (`54261`), Los Patios (`54405`), Villa del Rosario (`54874`).
    - *Pereira*: Pereira (`66001`), Dosquebradas (`66170`).
    - *Manizales*: Manizales (`17001`), Villamaría (`17873`).
    - *Unimunicipales*: Cartagena (`13001`), Ibagué (`73001`), Villavicencio (`50001`), Neiva (`41001`), Armenia (`63001`), Popayán (`19001`), Pasto (`52001`).
  - **Grupo A ampliado (`grupo_A_ampliado`, 54 municipios)**: Añade 15 municipios conurbados incluidos en los marcos ampliados de ELIC/CEED (Rionegro `05615`; Turbaco `13836`; Chinchiná `17174`, Neira `17486`, Palestina `17524`; Puerto Santander `54553`, San Cayetano `54673`; Calarcá `63130`, Circasia `63190`, La Tebaida `63401`, Montenegro `63470`; La Virginia `66400`, Santa Rosa de Cabal `66682`; Candelaria `76130`, Palmira `76520`).
  - **Grupo B estricto (`grupo_B_estricto`, 14 municipios)**: Bogotá D.C. (`11001`), Cajicá (`25126`), Chía (`25175`), Cota (`25214`), Facatativá (`25269`), Funza (`25286`), La Calera (`25377`), Madrid (`25430`), Mosquera (`25473`), Sibaté (`25740`), Soacha (`25754`), Tabio (`25785`), Tenjo (`25799`) y Zipaquirá (`25899`).
  - **Grupo B Cundinamarca (`grupo_B_cundinamarca`, 117 municipios)**: Bogotá D.C. (`11001`) más los 116 municipios del departamento de Cundinamarca (`25001` a `25899`).
  - **Códigos agregados documentados**: `00000` (Total Nacional), `25000` (Agregado Cundinamarca / Sabana de Bogotá cuando la fuente oficial solo publica el dominio departamental/regional sin desagregar por municipio) y `99999` (Otras Áreas Urbanas en IPC).

---

## 1. Licencias de Construcción — DANE, ELIC (`01_licencias\`)

- **¿Fue posible descargarlo?**: Sí (completo).
- **URLs exactas**:
  1. Microdatos mensuales por municipio, destino y tipo de vivienda (`anex-ELIC-SerieTipoBaseMun-ago2026.xlsx`):  
     `https://www.dane.gov.co/files/operaciones/ELIC/anex-ELIC-SerieTipoBaseMun-ago2026.xlsx`
  2. Informe mensual de cobertura por municipio (`anex-ELIC-InfCobertura-ago2026.xlsx`):  
     `https://www.dane.gov.co/files/operaciones/ELIC/anex-ELIC-InfCobertura-ago2026.xlsx`
  3. Serie histórica 1,000+ municipios (`anex-ELIC-SerieHist1000Mun-ago2026.xlsx`):  
     `https://www.dane.gov.co/files/operaciones/ELIC/anex-ELIC-SerieHist1000Mun-ago2026.xlsx`
  4. Serie histórica por coberturas geográficas 77, 88 y 302 municipios (`anex-ELIC-SerieCoberGeo-ago2026.xlsx`):  
     `https://www.dane.gov.co/files/operaciones/ELIC/anex-ELIC-SerieCoberGeo-ago2026.xlsx`
  5. Anexos estadísticos mensuales ELIC agosto 2026 (`anex-ELIC-ago2026.xlsx`):  
     `https://www.dane.gov.co/files/operaciones/ELIC/anex-ELIC-ago2026.xlsx`
- **Fecha de consulta**: `2026-11-03`.
- **Archivos limpios**:
  - `01_licencias\elic_municipios_mensual.csv` (`498,624` filas, `AAAA-MM`)
  - `01_licencias\elic_municipios_trimestral.csv` (`116,739` filas, `AAAAQn`, suma de los 3 meses en trimestres con los 3 meses observados)
- **Cobertura**:
  - **Periodo**: Mensual desde `2005-01` hasta `2026-08` (`260` meses); trimestral desde `2005Q1` hasta `2026Q2` (`86` trimestres cerrados).
  - **Municipios**: `1,080` municipios en la base mensual (`791` en la trimestral). Cubre **15/15** capitales IPVN, **39/39** municipios de `grupo_A_estricto`, **54/54** de `grupo_A_ampliado`, **14/14** de `grupo_B_estricto` (Sabana) y **116/117** de `grupo_B_cundinamarca` (solo `25120` Cabrera no registra licencias en todo el periodo).
- **Variables y unidades**:
  - `area_aprobada_total`, `area_aprobada_vivienda`, `area_aprobada_vis`, `area_aprobada_novis` (unidad: `m2`).
  - `unidades_vivienda_total`, `unidades_vivienda_vis`, `unidades_vivienda_novis` (unidad: `unidades`).
- **Frecuencia**: Mensual (y agregación trimestral por suma).
- **Cambios de base o metodología**:
  1. *Ampliaciones del marco geográfico*:
     - `2005-01`: 77 municipios (incluye las 15 capitales IPVN, 38/39 de `grupo_A_estricto` y 5/14 de `grupo_B_estricto`: Bogotá, Chía, Facatativá, Soacha y Zipaquirá).
     - `2009-01`: 88 municipios (+11 municipios de la Sabana de Bogotá: Cajicá, Cota, Funza, La Calera, Madrid, Mosquera, Sibaté, Sopó, Tabio, Tenjo y Tocancipá; completa 14/14 de `grupo_B_estricto`).
     - `2015-01`: 302 municipios (+214 municipios; entra Galapa `08296`, completando 39/39 de `grupo_A_estricto`).
     - `2019-01`: 1,104 municipios (cobertura nacional; entra San Cayetano `54673`, completando 54/54 de `grupo_A_ampliado`).
  2. *Desagregación VIP/VIS*: Desde `2013-01` el DANE separó la Vivienda de Interés Prioritario (`VIS_NVIS = 3`) de la VIS sin VIP (`VIS_NVIS = 1`). Para conservar la serie homogénea desde `2005-01` conforme a los cuadros oficiales del DANE, `area_aprobada_vis` y `unidades_vivienda_vis` suman los códigos `1` y `3`.
- **Vacíos encontrados y porcentaje de faltantes**:
  - La base de microdatos `anex-ELIC-SerieTipoBaseMun-ago2026.xlsx` solo incluye filas para meses con movimiento positivo (`M`). Cuando un municipio expide cero licencias en un mes (reportado como `CNM`, *Certificado de No Movimiento*, en `anex-ELIC-InfCobertura-ago2026.xlsx`), no figura en el microdato; siguiendo la regla de no imputar, no se rellenaron ceros artificiales.
  - En `2005-01` a `2026-08` (260 meses):
    - **15 capitales IPVN**: `0.08%` no observado (solo 3 municipio-meses de 3,900: `2020-04` en Cali, Neiva y Pasto por cierre de curadurías en cuarentena COVID-19).
    - **Grupo A estricto (39 municipios)**: `3.92%` no observado (`1.18%` por entrada de Galapa en 2015 + `2.73%` por meses `CNM` con 0 licencias; en la ventana `2016-01` a `2026-06` es `3.03%`).
    - **Grupo B estricto (14 municipios Sabana)**: `14.37%` no observado (`11.87%` por entrada de 9 municipios de Sabana en 2009 + `2.50%` por meses `CNM`; en la ventana `2016-01` a `2026-06` es solo `3.74%`).

---

## 2. Precios de Vivienda y Oferta por Municipio, Incluida la Sabana (`02_sabana_precios\`)

- **¿Fue posible descargarlo?**: Parcial (se descargaron todas las series públicas de DANE IPVN, DANE CEED, DANE VIS/No VIS por rangos de precios en SMMLV para 91 municipios, Banco de la República IPVNBR —con fuente Galería Inmobiliaria para Bogotá y Sabana— e IPVU, y Observatorio de Hábitat SDHT para los 117 municipios de Bogotá y Cundinamarca; el microdato privado por proyecto/municipio individual de Coordenada Urbana y Galería Inmobiliaria es de suscripción comercial).
- **URLs exactas**:
  1. **DANE — IPVN (Anexo estadístico II trimestre 2026, Base IV-2020 = 100)**:  
     `https://www.dane.gov.co/files/operaciones/IPVN/anex-IPVN-IItrim2026.xlsx`
  2. **DANE — CEED (Censo de Edificaciones, Anexo II trimestre 2026)**:  
     `https://www.dane.gov.co/files/operaciones/CEED/anex-CEED-IItrim2026.xlsx`
  3. **DANE — Vivienda VIS y No VIS por rangos de precios en SMMLV a nivel municipal (IV trimestre 2024)**:  
     `https://www.dane.gov.co/files/operaciones/VIS/anex-ViviendaVISyNoVIS-IVtrim2024.xlsx`
  4. **Banco de la República (SUAMECA) — Índice de Precios de Vivienda Nueva del BanRep (`IPVNBR`, fuente Galería Inmobiliaria, Base Dic 2006 = 100)**:  
     `https://suameca.banrep.gov.co/estadisticas-economicas-back/rest/estadisticaEconomicaRestService/exportarReporteExcel?reportPath=/shared/Estadisticas_Banco_de_la_Republica/1_Precios_e_Inflacion/5_Indice_de_precios_de_la_vivienda/2_Indice_de_precios_de_la_vivienda_nueva_banco_de_la_republica_IPVNBR/1_Indice_de_precios_de_la_vivienda_nueva_Total_ciudades_iqy&formato=xlsx`
  5. **Banco de la República (SUAMECA) — Índice de Precios de la Vivienda Usada (`IPVU`, Base 1990 = 100, trimestral y anual)**:  
     - Trimestral: `https://suameca.banrep.gov.co/estadisticas-economicas-back/rest/estadisticaEconomicaRestService/exportarReporteExcel?reportPath=/shared/Estadisticas_Banco_de_la_Republica/1_Precios_e_Inflacion/5_Indice_de_precios_de_la_vivienda/1_Indice_de_precios_de_la_vivienda_usada_IPVU/1_IPVU_trimestral_total_iqy&formato=xlsx`  
     - Anual por ciudades y VIS/No VIS: `https://suameca.banrep.gov.co/estadisticas-economicas-back/rest/estadisticaEconomicaRestService/exportarReporteExcel?reportPath=/shared/Estadisticas_Banco_de_la_Republica/1_Precios_e_Inflacion/5_Indice_de_precios_de_la_vivienda/1_Indice_de_precios_de_la_vivienda_usada_IPVU/2_IPVU_anual_por_ciudades_y_tipo_de_vivienda_iqy&formato=xlsx`
  6. **Secretaría Distrital del Hábitat (SDHT) / Datos Abiertos Bogotá — Oferta, ventas, lanzamientos (fuente Camacol Coordenada Urbana) y precios por m² en Bogotá y Sabana/Cundinamarca**:  
     - `https://datosabiertos.bogota.gov.co/dataset/68232d6f-aa32-4ea4-942c-8ff8ca8c73f0/resource/be04b8c3-7fd1-4090-be48-87ffaa997c93/download/bd_mercado_vivienda_cundinamarca.xlsx`  
     - `https://datosabiertos.bogota.gov.co/dataset/f0f491a7-52b0-427e-a838-3ef8450f4c46/resource/17c01373-8635-43b8-9359-f506259dc615/download/precio-promedio-del-m2-de-vivienda-nueva-en-bogota-y-ciudad-verde-soacha.xlsx`
  7. **Camacol — Diccionario oficial de variables de Coordenada Urbana**:  
     `https://camacol.co/sites/default/files/descargables/Diccionario%20de%20Variables%20BD%20CU%20Clientes%20V4.pdf`
- **Fecha de consulta**: `2026-11-03`.
- **Archivos limpios en `02_sabana_precios\`**:
  - `ipvn_dane_2015_2026_trimestral.csv` (`14,467` filas, `2015Q1–2026Q2`, 17 dominios: las 15 áreas urbanas, las 15 capitales individuales, `11001` Bogotá+Soacha, y `25000` Cundinamarca/Sabana —12 municipios: Cajicá, Chía, Cota, Facatativá, Funza, Fusagasugá, La Calera, Madrid, Mosquera, Soacha, Sopó y Zipaquirá— total, casas, apartamentos y estratos bajo, medio y alto).
  - `banrep_ipvnbr_ipvu_trimestral.csv` (`2,128` filas, `1988Q1–2026Q3`) y `banrep_ipvnbr_mensual.csv` (`2,730` filas, `2004-01` a `2026-09`): Incluye el índice mensual y trimestral **IPVNBR (fuente Galería Inmobiliaria)** nominal y real para `11001` Bogotá, **`25000` Alrededores de Bogotá / Sabana** (Chía, Cota, Cajicá, Tabio, Tenjo, La Calera, Sopó, Funza, Madrid, Mosquera, Facatativá, Soacha/Ciudad Verde), `05001` Medellín y `76001` Cali, además del `IPVU` trimestral (`1988Q1–2026Q2`).
  - `banrep_ipvu_anual.csv` (`532` filas, `1988–2025`): IPVU anual nominal y real para Bogotá (incl. Soacha), Medellín (incl. Bello, Envigado, Itagüí), Cali y Otras ciudades (total, VIS y No VIS).
  - `dane_vis_novis_rangos_precios_municipios_trimestral.csv` (`65,264` filas, `2001Q2–2024Q4`, **91 municipios individuales**): Unidades y área (`m2`) de vivienda iniciada en obras nuevas desagregada por **6 rangos de precio de venta en SMMLV** (`0-50`, `51-90`, `91-110`, `111-135`, `136-350` y `>350 SMMLV`) para los **39/39 municipios de `grupo_A_estricto`** y los **14/14 municipios de `grupo_B_estricto` (Sabana)** (más 6 municipios adicionales de Cundinamarca: Sopó, Tocancipá, Gachancipá, Bojacá, El Rosal, Fusagasugá, Girardot y Ricaurte).
  - `dane_ceed_edificaciones_areas_trimestral.csv` (`12,015` filas, `2012Q2–2026Q2`, 20 áreas incluyendo las 15 áreas IPVN y `25000` Cundinamarca): Área censada en obras nuevas, en proceso, paralizadas y culminadas, y área por estrato socioeconómico (1 a 6). **Verificación metodológica**: el anexo público del CEED no publica el precio por m² directamente (ese insumo interno del formulario CEED pasa al cálculo del IPVN y al anexo de rangos de precios VIS/No VIS en SMMLV).
  - `sdht_indicadores_y_precios_sabana_bogota.csv` (`3,616` filas, `2005–2023`, **117 municipios**: Bogotá + los 116 municipios de Cundinamarca): Series anuales de lanzamientos, iniciaciones, oferta disponible y ventas de vivienda (`VIP`, `VIS`, `No VIS` y `Total`, con fuente primaria **Coordenada Urbana — Camacol**), más precios promedio por m² (`millones_COP_m2`) en Bogotá y Ciudad Verde (Soacha).
  - Consolidados por frecuencia: `precios_vivienda_sabana_y_municipios_trimestral.csv` (`93,874` filas, `1988Q1–2026Q3`), `precios_vivienda_sabana_y_municipios_mensual.csv` (`2,730` filas, `2004-01` a `2026-09`) y `precios_vivienda_sabana_y_municipios.csv` (`100,752` filas).
- **Documentación de fuentes privadas (sin registro ni pago)**:
  - **Camacol — Coordenada Urbana**: Sistema georreferenciado de censo mensual de proyectos de edificaciones nuevas en 127 municipios de 19 regionales (incluye Bogotá y 24 municipios de Cundinamarca/Sabana). Variables recolectadas a nivel de proyecto/etapa (documentadas en `crudo\Camacol_Diccionario_Variables_BD_CU_Clientes_V4.pdf`): `Precio m² ($/m²)`, `Precio de la unidad ($)`, `Tipo de vivienda (VIP, VIS, No VIS)`, `Área privada construida (m²)`, `Unidades lanzadas, vendidas, en oferta y terminadas`, `Estado constructivo` y `Estrato (1 a 6)`. Solicitudes de convenio o acceso académico: Dirección de Estudios Económicos de Camacol Presidencia (`contactenos@camacol.org.co`, tel. `+57 (601) 743 0265`) y Departamento de Estudios Económicos y Coordenada Urbana de Camacol Bogotá y Cundinamarca (`ppenuela@camacol.org.co`, Carrera 19 # 90-10, Piso 2, Bogotá).
  - **Galería Inmobiliaria**: Censo mensual de oferta y ventas de vivienda nueva y avalúos en Bogotá, 13 municipios de la Sabana de Bogotá, Medellín/Oriente, Cali, Barranquilla, Cartagena, Bucaramanga, Santa Marta y Eje Cafetero. Variables: `Precio por m² área privada`, `Valor total del inmueble`, `Unidades en oferta y ventas mensuales`, `Velocidad de ventas y rotación de inventario`. Acceso mediante licencia comercial o solicitud académica institucional (`mercadeo@galeriainmobiliaria.com` / `+57 (601) 236 6666`, Carrera 11B # 99-25 Piso 12, Bogotá). Su índice agregado para Bogotá y el agregado de 13 municipios de la Sabana es de acceso público a través del `IPVNBR` del Banco de la República descargado en esta carpeta.
- **Vacíos encontrados y porcentaje de faltantes**:
  - En `ipvn_dane_2015_2026_trimestral.csv` (`2016Q1–2026Q2`, 42 trimestres): **0.00% de faltantes** en las 15 áreas/capitales IPVN y en el agregado de la Sabana de Bogotá (`25000` Cundinamarca). Los municipios individuales de la Sabana no tienen índice IPVN individual separado del dominio `Cundinamarca (25000)` en la publicación actual del DANE (`92.86%` si se evalúa por código municipal individual sin asignarles `25000`, `0.00%` usando el índice de Sabana `25000`).
  - En `dane_vis_novis_rangos_precios_municipios_trimestral.csv` (composición de precios en SMMLV por municipio individual): cubre **39/39 municipios de `grupo_A_estricto`** (`0.00%` faltantes en `2016Q1–2024Q4`; `13.33%` en `2001Q2–2024Q4`) y **14/14 municipios de `grupo_B_estricto` (Sabana)** (`10.71%` faltantes en `2016Q1–2024Q4`; `47.14%` en `2001Q2–2024Q4` porque 9 municipios de la Sabana ingresaron al censo en 2012Q2).

---

## 3. IPVN Histórico Anterior a 2016 — DANE y BanRep (`03_ipvn_historico\`)

- **¿Fue posible descargarlo?**: Sí (completo, sin empalmar).
- **URLs exactas**:
  1. DANE — IPVN actual con series históricas de variaciones desde `1997Q2` (`anex-IPVN-IItrim2026.xlsx`):  
     `https://www.dane.gov.co/files/operaciones/IPVN/anex-IPVN-IItrim2026.xlsx`
  2. DANE — IPEN (`Índice de Precios de Edificaciones Nuevas`, Base IV-2006 = 100, índices `1997Q1–2009Q1` y variaciones `2003Q1–2009Q1`):  
     - `https://www.dane.gov.co/files/investigaciones/boletines/ipen/IPEN_areas_Itrim09_indice.xls`  
     - `https://www.dane.gov.co/files/investigaciones/boletines/ipen/anexos_ipen_Itrim09.xls`
  3. DANE — IPVN Metodología 23 municipios (`Base II-1999 = 100` / `Base I-2004 = 100`, variaciones por municipio individual `2002Q1–2008Q4`):  
     - `https://www.dane.gov.co/files/investigaciones/boletines/ipvn/anexos_ipvn_IIItrim06.xls`  
     - `https://www.dane.gov.co/files/investigaciones/boletines/ipvn/anexos_ipvn_IVtrim08.xls`  
     - Boletines metodológicos históricos (`bol_ipvn_Itrim04.pdf` a `bol_ipvn_IVtrim08.pdf`).
  4. Banco de la República — IPVNBR (`Base Dic 2006 = 100`, `2004Q1–2026Q3`):  
     `https://suameca.banrep.gov.co/estadisticas-economicas-back/rest/estadisticaEconomicaRestService/exportarReporteExcel?reportPath=/shared/Estadisticas_Banco_de_la_Republica/1_Precios_e_Inflacion/5_Indice_de_precios_de_la_vivienda/2_Indice_de_precios_de_la_vivienda_nueva_banco_de_la_republica_IPVNBR/1_Indice_de_precios_de_la_vivienda_nueva_Total_ciudades_iqy&formato=xlsx`
- **Fecha de consulta**: `2026-11-03`.
- **Archivo limpio**:
  - `03_ipvn_historico\ipvn_historico_trimestral.csv` (`28,184` filas, `1997Q1–2026Q3`, `33` códigos `divipola`, `99` variables diferenciadas por metodología y base, **sin empalmar**).
- **Cambios de base y cobertura documentados para evaluar empalme**:
  1. **Serie histórica de variaciones en `anex-IPVN-IItrim2026.xlsx` (`1997Q2–2026Q2`)**: Aunque el DANE solo publica los *niveles* del índice `Base IV-2020 = 100` desde `2016Q1`, los cuadros 1, 2 y 3 del mismo anexo oficial publican las **variaciones trimestrales continuas desde `1997Q2` hasta `2026Q2`** para las 7 áreas fundadoras (`Bogotá`, `Bogotá+Soacha`, `Bogotá+Cundinamarca`, `Cundinamarca [Sabana]`, `Medellín`, `Cali`, `Barranquilla` y `Bucaramanga`) y desde **`2012Q1` hasta `2026Q2`** para las 8 áreas restantes (`Armenia`, `Cartagena`, `Cúcuta`, `Ibagué`, `Manizales`, `Neiva`, `Pasto`, `Pereira`, `Popayán` y `Villavicencio`). Esto permite reconstruir hacia atrás el nivel del índice encadenando las tasas trimestrales oficiales del propio DANE sin cambiar de fórmula.
  2. **Serie IPEN (`Base IV-2006 = 100`, `1997Q1–2009Q1`)**: Cubre 7 áreas metropolitanas (`Armenia`, `Barranquilla`, `Bogotá`, `Bucaramanga`, `Cali`, `Medellín` y `Pereira`). Aquí `Bogotá` integraba conjuntamente Bogotá + Soacha + Chía + Cajicá + Cota + Funza + Madrid + Mosquera.
  3. **Serie IPVN 23 municipios (`2002Q3–2008Q4`)**: Publicaba variaciones individuales para **18 municipios separados** de 5 áreas metropolitanas (incluyendo municipios no capitales de `grupo_A_estricto` como Soacha `25754`, Bello `05088`, Envigado `05266`, Itagüí `05360`, Sabaneta `05631`, Barbosa `05079`, Caldas `05129`, Copacabana `05212`, Girardota `05308`, La Estrella `05380`, Soledad `08758`, Dosquebradas `66170`, Floridablanca `68276`, Girón `68307`, Piedecuesta `68547` y Yumbo `76892`).
- **Vacíos encontrados y porcentaje de faltantes**:
  - En las **15 capitales IPVN**: `15/15` presentes; en el periodo completo `1997Q1–2026Q3` (119 trimestres), el porcentaje de celdas no observadas es `33.50%` debido a que 8 de las 15 áreas iniciaron recolección en `2011Q4`/`2012Q1` (`0.00%` de faltantes entre `2012Q1` y `2026Q2`).
  - En `grupo_A_estricto` (39 municipios): `31/39` tienen serie individual en al menos un subperiodo (`70.98%` no observado a nivel municipal individual en `1997Q1–2026Q3`).

---

## 4. IPC por Ciudad — DANE / Banco de la República (`04_ipc_ciudades\`)

- **¿Fue posible descargarlo?**: Sí (completo, tanto en Base Dic 2018 = 100 como en Base Dic 2008 = 100).
- **URLs exactas**:
  1. **Serie mensual de índices IPC por ciudad — Base Diciembre 2018 = 100 (`BanRep_IPC_base2018_por_ciudad.xlsx`, fuente DANE vía SUAMECA)**:  
     `https://suameca.banrep.gov.co/estadisticas-economicas-back/rest/estadisticaEconomicaRestService/exportarReporteExcel?reportPath=/shared/Estadisticas_Banco_de_la_Republica/1_Precios_e_Inflacion/2_Indice_de_precios_al_consumidor/2_IPC_base_2018/1_IPC_2018_por_ciudad_iqy&formato=xlsx`
  2. **Serie mensual de índices IPC por ciudad — Base Diciembre 2008 = 100 (`BanRep_IPC_base2008_por_ciudad.xlsx`, fuente DANE vía SUAMECA)**:  
     `https://suameca.banrep.gov.co/estadisticas-economicas-back/rest/estadisticaEconomicaRestService/exportarReporteExcel?reportPath=/shared/Estadisticas_Banco_de_la_Republica/1_Precios_e_Inflacion/2_Indice_de_precios_al_consumidor/1_IPC_base_2008/1_Indice_de_precios_al_consumidor_IPC_base_2008_por_ciudad_iqy&formato=xlsx`
  3. **Anexos directos DANE IPC (corte septiembre 2026 y cierre base 2008 en diciembre 2018)**:  
     - `https://www.dane.gov.co/files/operaciones/IPC/sep2026/anex-IPC-Indices-sep2026.xlsx`  
     - `https://www.dane.gov.co/files/operaciones/IPC/sep2026/anex-IPC-CiudadesMensuales-sep2026.xlsx`  
     - `https://www.dane.gov.co/files/operaciones/IPC/sep2026/anex-IPC-sep2026.xlsx`  
     - `https://www.dane.gov.co/files/investigaciones/ipc/dic18/IPC_Indices.xls`  
     - `https://www.dane.gov.co/files/investigaciones/ipc/dic18/IPC_Ciudades_mensuales.xls`
- **Fecha de consulta**: `2026-11-03`.
- **Archivos limpios**:
  - `04_ipc_ciudades\ipc_ciudades_mensual.csv` (`10,009` filas, `2003-01` a `2026-09`)
  - `04_ipc_ciudades\ipc_ciudades_trimestral.csv` (`3,336` filas, `2003Q1` a `2026Q3`, promedio aritmético de los 3 meses del trimestre)
- **Variables y unidades**:
  - `ipc_base2018` (unidad: `indice_base_dic2018_100`, `2003-01` a `2026-09`).
  - `ipc_base2008` (unidad: `indice_base_dic2008_100`, `2003-01` a `2018-12`).
- **Cobertura y cambios metodológicos**:
  - Cubre las **24 ciudades capitales del IPC** (incluyendo las **15/15 capitales IPVN**), más `00000` (`Total Nacional`) y `99999` (`Otras Áreas Urbanas`).
  - *Cambio de cobertura en enero de 2009 (IPC-08)*: Hasta diciembre de 2008 el IPC se medía en 13 ciudades (incluyendo 12 de las 15 capitales IPVN: Bogotá, Medellín, Cali, Barranquilla, Bucaramanga, Manizales, Pasto, Pereira, Cúcuta, Cartagena, Neiva y Villavicencio). En `2009-01` ingresaron 11 ciudades adicionales, entre ellas **Armenia (`63001`), Ibagué (`73001`) y Popayán (`19001`)**.
  - *Cambio de base en enero de 2019 (IPC-18 / COICOP, Base Dic 2018 = 100)*: Se mantuvieron series individuales para 22 ciudades (incluyendo las **15 capitales IPVN completas**), mientras que Quibdó (`27001`) y San Andrés (`88001`) pasaron a integrarse en `Otras Áreas Urbanas (99999)`.
- **Vacíos encontrados y porcentaje de faltantes**:
  - En las **15 capitales IPVN**:
    - Ventana `2009-01` a `2026-09` (y ventana del paper `2016Q1–2026Q2`): **0.00% de faltantes** (`15/15` ciudades completas).
    - Ventana `2005-01` a `2026-09` (261 meses): **3.68% de faltantes** (`5.05%` desde `2003-01`), explicado exclusivamente porque Armenia, Ibagué y Popayán iniciaron medición en enero de 2009.
  - Los municipios metropolitanos no capitales de A y B no tienen un IPC municipal independiente del de su ciudad núcleo (`61.54%` en `grupo_A_estricto` y `92.86%` en `grupo_B_estricto` si se evalúa por código municipal sin asignarles el IPC de su capital metropolitana).

---

## 5. Mercado Laboral por Ciudad — DANE, GEIH (`05_mercado_laboral\`)

- **¿Fue posible descargarlo?**: Sí (completo desde 2001 hasta septiembre de 2026).
- **URLs exactas**:
  1. **Anexo estadístico vigente GEIH (Marco Censo 2018, corte septiembre 2026, series desde 2007 para las 23 ciudades y A.M.)**:  
     `https://www.dane.gov.co/files/operaciones/GEIH/anex-GEIH-sep2026.xlsx`
  2. **Anexo histórico GEIH retroproyectado con CNPV 2018 (tramo `2001–2006` para las 23 ciudades y A.M.)**:  
     `https://www.dane.gov.co/files/investigaciones/boletines/ech/nuevo-enfoque-conceptual-metodologico-2018/anexo-mercado-laboral-segun-proyecciones-CNPV2018.xlsx`
  3. **Anexo histórico GEIH Marco 2005 (`2001–2021`, respaldo)**:  
     `https://www.dane.gov.co/files/investigaciones/boletines/ech/ech/anexo_empleo_dic_21.xlsx`
  4. **Anexo GEIH Ciudades Intermedias (Soacha, Rionegro, etc.)**:  
     `https://www.dane.gov.co/files/operaciones/GEIH/anex-GEIHCiudadesIntermedias-2023.xlsx`
- **Fecha de consulta**: `2026-11-03`.
- **Archivos limpios**:
  - `05_mercado_laboral\geih_ciudades_mensual.csv` (`25,026` filas, trimestre móvil asignado al mes de cierre `AAAA-MM`, `2001-03` a `2026-09`, `307` periodos).
  - `05_mercado_laboral\geih_ciudades_trimestral.csv` (`8,430` filas, trimestres calendario cerrados `Ene-Mar = Q1`, `Abr-Jun = Q2`, `Jul-Sep = Q3`, `Oct-Dic = Q4` en formato `AAAAQn`, `2001Q1` a `2026Q3`, `103` trimestres).
- **Variables y unidades**:
  - `tasa_desempleo`, `tasa_ocupacion` (unidad: `porcentaje`).
  - `poblacion_ocupada` (unidad: `miles_de_personas`).
  - `tasa_desempleo_sin_am`, `tasa_ocupacion_sin_am`, `poblacion_ocupada_sin_am` (disponibles desde `2021Q1` para las 7 capitales con Área Metropolitana, excluyendo sus municipios conurbados).
- **Cobertura y cambios metodológicos**:
  - Cubre `37` ciudades/municipios únicos: las **23 ciudades y áreas metropolitanas principales** (incluyendo las **15/15 ciudades/áreas del Grupo A**), **Soacha (`25754`)** y **Rionegro (`05615`)** (en año móvil desde `2021-12`), más 12 capitales/ciudades intermedias adicionales.
  - *Actualización Marco Censo 2018 y CIET-19*: En 2022 el DANE actualizó el marco muestral de la GEIH al CNPV 2018 y adoptó los lineamientos de la 19.ª CIET de la OIT (población en edad de trabajar $\ge 15$ años), publicando en `anex-GEIH-sep2026.xlsx` la serie oficial empalmada desde `Ene-Mar 2007` hasta `Jul-Sep 2026` para las 23 ciudades y A.M. El tramo `2001Q1–2006Q4` proviene del archivo oficial retroproyectado con proyecciones CNPV 2018.
- **Vacíos encontrados y porcentaje de faltantes**:
  - En las **15 capitales/áreas IPVN**: **0.00% de faltantes** tanto en el horizonte completo (`2001Q1–2026Q3`, 103 trimestres; `2007Q1–2026Q3`, 79 trimestres) como en la ventana `2016Q1–2026Q2`.
  - En `grupo_A_estricto` (39 municipios) y `grupo_B_estricto` (14 municipios): la GEIH se publica por área metropolitana agregada (más Soacha individual desde fines de 2021), por lo que a nivel de código municipal individual están presentes `16/39` municipios de A (`60.38%` no observado individualmente en `2016Q1–2026Q2`) y `2/14` de B (`Bogotá` y `Soacha`, `89.63%` no observado individualmente).

---

## 6. Migración entre Municipios — DANE, Censo Nacional de Población y Vivienda 2018 (`06_migracion_censo2018\`)

- **¿Fue posible descargarlo?**: Parcial (se descargó el 100% de los indicadores e inmigrantes municipales para los 1,121 municipios censados en 2018 desde el backend Oracle del Geovisor CNPV 2018 del DANE y la matriz bilateral exacta origen-destino con Bogotá D.C. a 5 años, 1 año y nacimiento desde el compendio oficial de cuadros demográficos del CNPV 2018; la matriz bilateral municipio-a-municipio no es calculable desde los microdatos públicos `_A2_` porque el DANE suprimió por reserva estadística el código del municipio específico de origen).
- **URLs exactas**:
  1. **Backend Oracle del Geovisor CNPV 2018 del DANE (tablas municipales completas `CNPV18_LUGAR_RES_5A_MPIO`, `CNPV18_LUGAR_RES_12M_MPIO` y `CNPV18_V_LUGAR_NAC_MPIO`)**:  
     - Residencia hace 5 años (`02203`): `https://geoportal.dane.gov.co/laboratorio/serviciosjson/cnpv2018/variables.php?codigo_subgrupo=02203&nivel_geografico=mpio&filtro_geografico=all`  
     - Residencia hace 12 meses (`02202`): `https://geoportal.dane.gov.co/laboratorio/serviciosjson/cnpv2018/variables.php?codigo_subgrupo=02202&nivel_geografico=mpio&filtro_geografico=all`  
     - Lugar de nacimiento (`02201`): `https://geoportal.dane.gov.co/laboratorio/serviciosjson/cnpv2018/variables.php?codigo_subgrupo=02201&nivel_geografico=mpio&filtro_geografico=all`
  2. **Cuadros Demográficos Oficiales CNPV 2018 (`PERSONAS_DEMOGRAFICO_Cuadros_CNPV_2018.xlsx`, 140.5 MB — Cuadros `6PD`, `9PD` y `11PD` de matrices origen-destino $33 \times 33$ con Bogotá D.C.)**:  
     `https://www.dane.gov.co/files/censo2018/informacion-tecnica/PERSONAS_DEMOGRAFICO_Cuadros_CNPV_2018.xlsx`
  3. **JSON municipales del portal temático de migración CNPV 2018**:  
     - `https://sitios.dane.gov.co/cnpv/app/data/json/de/migracion/lugar_nac5meses_mun.json`  
     - `https://sitios.dane.gov.co/cnpv/app/data/json/de/migracion/lugar_nac12meses_mun.json`  
     - `https://sitios.dane.gov.co/cnpv/app/data/json/de/migracion/lugar_nac2018_mun.json`
  4. **Catálogo ANDA Microdatos CNPV 2018 y Diccionario de Anonimización `A2`**:  
     - `https://microdatos.dane.gov.co/index.php/catalog/643`  
     - `https://microdatos.dane.gov.co/index.php/catalog/643/download/12677` (`CNPV2018_DIC_ANDA2_MGN_MZA_20200129.zip`)
- **Fecha de consulta**: `2026-11-03`.
- **Archivos limpios**:
  - `06_migracion_censo2018\migracion_cnpv2018_municipal.csv` (`26,847` filas, corte `2018`, **1,121 municipios**, cubriendo el **100% de los 169 municipios de A y B**: conteos y porcentajes exactos de inmigrantes internos desde otro municipio en los últimos 5 años y 12 meses, total y cabecera, inmigrantes internacionales y nacidos en otro municipio).
  - `06_migracion_censo2018\migracion_cnpv2018_flujos_bogota_departamentos.csv` (`460` filas, corte `2018`, **33 dominios departamentales** asignados a sus capitales —incluyendo las **15/15 capitales de A** y **`25754` Soacha** para Cundinamarca— con los flujos bilaterales exactos `inmigrantes_desde_bogota_5a_depto`, `emigrantes_hacia_bogota_5a_depto`, `inmigrantes_desde_bogota_1a_depto`, `emigrantes_hacia_bogota_1a_depto`, `inmigrantes_bogota_desde_cundinamarca_5a` y `emigrantes_bogota_hacia_cundinamarca_5a`).
- **Documentación de los microdatos CNPV 2018 y restricción de anonimización**:
  - En el Archivo Nacional de Datos (`microdatos.dane.gov.co/index.php/catalog/643`), los archivos de Personas por departamento (`CNPV2018_5PER_A2_XX.CSV`) están publicados bajo el esquema de anonimización **Tipo A2** (que incluye el identificador geográfico de manzana censal `COD_DANE_ANM` en el archivo `MGN`).
  - Como se verifica en el diccionario oficial `CNPV2018_DIC_ANDA2_MGN_MZA_20200129.xlsx` (guardado en `06_migracion_censo2018\crudo\`), el archivo de Personas `_A2_` contiene las variables `U_DPTO`, `U_MPIO`, `PA_LUG_NAC`, `PA_VIVIA_5ANOS` y `PA_VIVIA_1ANO` (con categorías `2` = *en este municipio*, `3` = *en otro municipio colombiano*, `4` = *en otro país*), pero **suprime las columnas del código DIVIPOLA del municipio previo (`PA1_COD_MPIO5` y `PA1_COD_MPIO1`)** para evitar reidentificación estadística al cruzar municipio previo con manzana censal actual.
  - Por su parte, el servidor antiguo REDATAM Web (`http://systema59.dane.gov.co/bincol/rpwebengine.exe/PortalAction?lang=esp`) se encuentra fuera de línea (`Connection Timeout`). Para obtener el cruce bilateral municipio-a-municipio no anonimizado se requiere solicitud de procesamiento especializado o acceso a sala de procesamiento seguro del DANE (`contacto@dane.gov.co`).
- **Vacíos encontrados y porcentaje de faltantes**:
  - En `migracion_cnpv2018_municipal.csv`: **0.00% de faltantes** en las 15 capitales IPVN (`15/15`), **0.00%** en `grupo_A_estricto` (`39/39`), **0.00%** en `grupo_A_ampliado` (`54/54`), **0.00%** en `grupo_B_estricto` (`14/14`) y **0.00%** en `grupo_B_cundinamarca` (`117/117`).
  - En `migracion_cnpv2018_flujos_bogota_departamentos.csv`: **0.00% de faltantes** en las 15 capitales IPVN (`15/15`) y en el par bilateral Bogotá ↔ Cundinamarca (`11001` ↔ `25754`).

---

## 7. Pasajeros Aéreos por Ruta — Aerocivil (`07_pasajeros_aereos\`)

- **¿Fue posible descargarlo?**: Sí (para el periodo `2017-01` a `2026-06` desde los repositorios oficiales de Datos Abiertos de Aerocivil; los boletines Excel anteriores a 2017 en `aerocivil.gov.co` están bloqueados por reCAPTCHA v3 en el gestor documental de la entidad).
- **URLs exactas**:
  1. **Aerocivil — Transporte Aéreo Origen-Destino (`2020-01` a `2026-06`, dataset `gb6w-ynu4`)**:  
     `https://www.datos.gov.co/resource/gb6w-ynu4.csv` (portal: `https://www.datos.gov.co/d/gb6w-ynu4`)
  2. **Aerocivil — Operaciones Aéreas por Ruta Origen-Destino (`2017-01` a `2026-02`, dataset `w9ei-uhm3`)**:  
     `https://www.datos.gov.co/resource/w9ei-uhm3.csv` (portal: `https://www.datos.gov.co/d/w9ei-uhm3`)
- **Fecha de consulta**: `2026-11-03`.
- **Archivos limpios**:
  - `07_pasajeros_aereos\pasajeros_aereos_mensual.csv` (`10,560` filas, `2017-01` a `2026-06`, `110` meses observados).
  - `07_pasajeros_aereos\pasajeros_aereos_trimestral.csv` (`3,360` filas, `2017Q1` a `2026Q2`, `35` trimestres completos sumando los 3 meses del trimestre).
- **Cobertura y mapeo de aeropuertos a ciudades del Grupo A**:
  - Cubre las **15/15 ciudades principales del Grupo A (`es_capital_15_ipvn`)** en sus rutas directas con Bogotá (`BOG` / `SKBO`).
  - Los aeropuertos ubicados en municipios vecinos del área metropolitana se asignaron al `divipola` de la capital de A:
    - Medellín (`05001`): suma de José María Córdova (`MDE`/`SKRG`, Rionegro `05615`) + Olaya Herrera (`EOH`/`SKMD`, Medellín `05001`), además de reportar las series separadas por aeropuerto (`_mde_rionegro` y `_eoh_olaya`).
    - Cali (`76001`): Alfonso Bonilla Aragón (`CLO`/`SKCL`, ubicado en Palmira `76520`).
    - Barranquilla (`08001`): Ernesto Cortissoz (`BAQ`/`SKBQ`, ubicado en Soledad `08758`).
    - Bucaramanga (`68001`): Palonegro (`BGA`/`SKBG`, ubicado en Lebrija `68406`).
    - Pasto (`52001`): Antonio Nariño (`PSO`/`SKPS`, ubicado en Chachagüí `52140`).
    - Armenia (`63001`), Cartagena (`13001`), Cúcuta (`54001`), Ibagué (`73001`), Manizales (`17001`), Neiva (`41001`), Pereira (`66001`), Popayán (`19001`) y Villavicencio (`50001`): aeropuertos propios de cada ciudad.
- **Variables y unidades**:
  - `pasajeros_desde_bogota`, `pasajeros_hacia_bogota`, `pasajeros_total_bogota_ruta` (unidad: `personas`).
  - `carga_correo_desde_bogota_kg`, `carga_correo_hacia_bogota_kg`, `carga_correo_total_bogota_ruta_kg` (unidad: `kilogramos`).
- **Vacíos encontrados y porcentaje de faltantes**:
  - En las **15 ciudades del Grupo A**: **0.00% de faltantes** en los 110 meses observados (`2017-01` a `2026-06`) y en los 35 trimestres completos.
  - En el año `2019`, la fuente histórica `w9ei-uhm3` reporta 8 meses (`01, 02, 03, 04, 06, 08, 10, 12`) y omite `2019-05`, `2019-07`, `2019-09` y `2019-11`. Por la regla de no interpolar datos, en el archivo trimestral de 2019 solo se incluye `2019Q1` (único trimestre de 2019 con sus 3 meses completos). Sobre el calendario continuo `2017Q1–2026Q2` (38 trimestres), esos 3 trimestres de 2019 representan `7.89%` (`3.51%` en la serie mensual de 114 meses).
  - Los municipios de la Sabana de Bogotá (`grupo_B_estricto`) comparten la terminal aérea de Bogotá (`El Dorado`) y no tienen rutas aéreas comerciales con Bogotá.

---

## 8. Tiempos de Viaje, Distancias y Peajes por Carretera desde Bogotá — MinTransporte SICE-TAC y RNDC (`08_tiempos_viaje\`)

- **¿Fue posible descargarlo?**: Sí (completo para las 15 capitales de A, los 39 municipios de `grupo_A_estricto` y los 14 municipios de `grupo_B_estricto`).
- **URLs exactas**:
  1. **Ministerio de Transporte — Matriz Oficial de Distancias por Tipo de Terreno SICE-TAC (corte `2026-11-01`)**:  
     `https://plc.mintransporte.gov.co/Download.ashx?file=DISTANCIAS_TIPO_DE_TERRENO_RUTAS_SICETAC-2026-11-01.xlsx`
  2. **Ministerio de Transporte — Matriz Oficial de Peajes y Tarifas por Ruta SICE-TAC (corte `2026-11-01`)**:  
     `https://plc.mintransporte.gov.co/Download.ashx?file=PeajesPorRutasConTarifas_SICETAC_2026-11-01.xlsx`
  3. **Ministerio de Transporte — RNDC Tiempos Logísticos de Viaje por Carretera (`tfrd-amb4`)**:  
     `https://www.datos.gov.co/resource/tfrd-amb4.csv` (portal: `https://www.datos.gov.co/d/tfrd-amb4`)
  4. **Ministerio de Transporte — RNDC Distancias en Despachos de Carga (`vn9u-yhwq`)**:  
     `https://www.datos.gov.co/resource/vn9u-yhwq.csv` (portal: `https://www.datos.gov.co/d/vn9u-yhwq`)
- **Fecha de consulta**: `2026-11-03`.
- **Archivo limpio**:
  - `08_tiempos_viaje\tiempos_distancia_carretera_bogota.csv` (`1,417` filas, cortes `2015`, `2021-01` y `2026-11`, `161` municipios de A y B).
- **Variables y unidades**:
  - `distancia_carretera_sicetac_km`, `distancia_plano_sicetac_km`, `distancia_ondulado_sicetac_km`, `distancia_montana_sicetac_km`, `distancia_urbano_sicetac_km`, `distancia_despavimentado_sicetac_km`, `distancia_carretera_rndc_km` (unidad: `kilometros`).
  - `numero_peajes_ruta_sicetac` (unidad: `peajes`).
  - `costo_peajes_cat1_autos_sicetac`, `costo_peajes_cat2_buses_camiones2ejes_sicetac` (unidad: `COP`).
  - `tiempo_viaje_carga_p25_rndc`, `tiempo_viaje_carga_mediana_rndc`, `tiempo_viaje_carga_promedio_rndc` (unidad: `horas`, calculados sobre manifiestos reales cumplidos en el RNDC con origen/destino Bogotá) y `viajes_observados_tiempos_rndc` (unidad: `viajes`).
- **Frecuencia**: Corte transversal / estructural de red vial (`2015`, `2021-01` y actualización vigente SICE-TAC `2026-11`).
- **Vacíos encontrados y porcentaje de faltantes**:
  - **15 capitales IPVN (`es_capital_15_ipvn`)**: **0.00% de faltantes** (`15/15` con distancia SICE-TAC, peajes, distancia RNDC y tiempos de viaje RNDC).
  - **Grupo A estricto (`39` municipios)**: **0.00% de faltantes** combinando las fuentes oficiales de MinTransporte (`39/39` tienen tiempo de viaje RNDC y `35/39` están parametrizados directamente en SICE-TAC; los 4 municipios conurbados no listados como nodo independiente en SICE-TAC son Barbosa `05079`, Caldas `05129`, La Estrella `05380` y Sabaneta `05631`, que cuentan con tiempos observados en RNDC).
  - **Grupo B estricto (`14` municipios Sabana)**: **0.00% de faltantes** (`14/14` completos tanto en distancias/peajes SICE-TAC como en tiempos de viaje RNDC).
  - **Total 169 municipios de A y B (incluyendo los 116 de Cundinamarca)**: `161/169` cubiertos (`4.73%` sin despacho directo en RNDC/SICE-TAC: San Cayetano `54673` en A ampliado y 7 municipios rurales pequeños de Cundinamarca: Beltrán `25086`, Bituima `25095`, Guataquí `25324`, Jerusalén `25368`, Nariño `25483`, Tibirita `25807` y Zipacón `25898`).
