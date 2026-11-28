# ¿Arrastra Bogotá los precios de la vivienda de otras ciudades?

Proyecto para ACIUR 2026. La pregunta: cuando sube el precio de la vivienda nueva en Bogotá, ¿suben después los precios en las demás ciudades? ¿Y más en las que están más cerca?

## Datos

- **Precios de vivienda:** Índice de Precios de Vivienda Nueva (IPVN) del DANE, trimestral, 2016-I a 2026-II, para Bogotá y 14 áreas urbanas. Está en `01_datos/Datos y Estimaciones_SpVAR.xlsx`.
- **Distancia a Bogotá:** kilómetros en línea recta entre ciudades.
- **Datos nuevos** (`01_datos/datos_nuevos`, fuentes en `LEEME_fuentes.md`), usados como controles y pruebas:
  - IPC por ciudad (DANE)
  - desempleo (GEIH)
  - licencias de construcción (ELIC)
  - precios de la Sabana de Bogotá (IPVN)
  - pasajeros aéreos (Aerocivil)
  - migración desde Bogotá (Censo 2018)
  - km por carretera (SICE-TAC)
- **Externos** (`01_datos/externos`):
  - crédito hipotecario por área urbana (Superfinanciera)
  - tasa de política del Banco de la República (BIS)

## Modelo

Proyecciones locales en panel. Para cada ciudad *i* y cada horizonte *h* = 0 a 8 trimestres:

> crecimiento acumulado del precio en *i* entre *t−1* y *t+h* = **β_h** × (cercanía de *i* a Bogotá × crecimiento de Bogotá en *t*) + controles + efectos fijos

- **Cercanía** = −ln(km a Bogotá), estandarizada.
- **β_h** responde a esta pregunta: si Bogotá crece 1 punto porcentual, ¿cuántos puntos más crece una ciudad que está 1 desviación estándar más cerca?
- **Los efectos fijos de tiempo** quitan todo lo que mueve a todas las ciudades a la vez (tasas, inflación, ciclo).
- **El modelo preferido (M4)** también tiene efectos fijos de ciudad y de ciudad × trimestre del año, tendencia por ciudad, y controles por inflación y por el ciclo de las demás ciudades.

## Resultados principales

- **Sí hay arrastre, y es mayor cerca de Bogotá.** A 4 trimestres, β = 0,86: una ciudad 1 d.e. más cerca crece 0,86 pp adicionales por cada punto que crece Bogotá. El efecto se acumula hasta 1 o 1,5 años y luego se desvanece.
- **Es robusto a la inferencia con pocas ciudades:**
  - p = 0,004 con wild bootstrap por ciudad
  - p = 0,004 permutando la cercanía entre ciudades
  - las bandas simultáneas excluyen el cero en varios horizontes
- **Es específico de Bogotá:** si se repite el ejercicio con cada ciudad como centro, Bogotá queda primera (0,57 frente a 0,26 de Medellín).
- **No hay anticipación:** el choque de hoy no "predice" crecimientos pasados.
- **Rango razonable del efecto a 4 trimestres:** 0,57 a 0,86, según rezagos, muestra y medida de distancia.
- **Variable instrumental** (choque de licencias de Bogotá): β = 1,60 a 4 trimestres, con instrumento fuerte desde h = 3.
- **Advertencias:**
  - Con efectos región × tiempo el efecto pierde significancia (p = 0,44).
  - La Sabana, aunque es lo más cercano, responde poco.
  - No se puede separar la cercanía de la conexión por carretera ni de la migración.

## Cómo correrlo

Doble clic en `organizar_todo.bat`. Instala los paquetes de R que falten, ordena la carpeta, corre los scripts de `02_codigo` (01 a 06) y compila la presentación. Los resultados quedan en `03_resultados`, los gráficos en `04_figuras` y la presentación en `05_presentacion`.
