# Ficha del artículo

Completa esta ficha al crear el repositorio y mantenla al día. Es el único
lugar con datos propios del artículo; el README es igual en todos los
repositorios.

## Identificación

- **Título:** ¿Qué piensan los ecuatorianos sobre el Instituto Ecuatoriano de Seguridad Social (IESS)?
- **Autoría:** André Sebastián Cóndor
- **Fecha de publicación:** 2022-09-08
- **Artículo publicado:** https://elquantificador.org/post/politica/2022-09-08-twitter-iess-analysis/
- **Categoría:** Política; Salud (el sitio lista ambas)
- **Edición:** Julio 2022-Enero 2023

## Estado

Publicado el 2022-09-08. El texto publicado está en `article/index.md` y el
PDF en `pdf/articulos/2022-09-08-iess-twitter.pdf`. Las figuras publicadas
están en `article/images/` (sin versionar al momento de la adaptación) y las
que genera el código, en `outputs/graphs/`.

En 2026 el repositorio se adaptó a la plantilla: `MASTER.R` corre el análisis
de punta a punta a partir de los tuits ya guardados (ver "Reproducción").

## Pregunta y alcance

El artículo analiza qué opinan los ecuatorianos sobre el IESS a partir de unos
10 mil tuits ecuatorianos con menciones del instituto, descargados con la API
de Twitter en 2022 (el informe en `documentation/archive/report/` está fechado
en agosto de 2022). Identifica las 20 palabras más frecuentes, una nube de 50
palabras, el tuit con más retuits y la ubicación de los tuits con coordenadas
en el mapa de las provincias de Ecuador. La unidad de análisis es el tuit.

## Requisitos

- R 4.5.2 (versión con la que se verificó la corrida de 2026; el registro está
  en `outputs/tables/session_info.txt`).
- Paquetes de R: purrr 1.2.1, qdap 2.4.6.1, RColorBrewer 1.1-3, rmapshaper
  0.6.1, rtweet 2.0.0, sf 1.1-0, tidyverse 2.0.0, tm 0.7-20, wordcloud 2.6.
- `rtweet` ya no está en CRAN para R 4.5. Se instala desde el archivo de CRAN,
  fuera del pipeline: `remotes::install_version("rtweet", version = "2.0.0")`.
  El script solo usa su función `lat_lng()`.
- `qdap` necesita Java (vía `rJava`). Si R no encuentra Java en el registro de
  Windows, define `JAVA_HOME` antes de correr `MASTER.R`; por ejemplo, en Git
  Bash: `JAVA_HOME="C:/Program Files/Java/jre..." Rscript MASTER.R`. La
  corrida de 2026 usó un JRE 1.8 de 64 bits.

## Fuentes de datos

| Fuente | Institución | Periodo | Acceso | Script |
|---|---|---|---|---|
| Tuits públicos con menciones del IESS (`data/raw/tweets_iess_list.RData`) | Twitter (hoy X) | 2022; el rango exacto de fechas no consta en el repositorio ni en el artículo | Descargados con la API de Twitter fuera de este repositorio; el archivo se versiona | `code/analysis/01_describe_tweets_iess.R` |
| Límites provinciales (`data/raw/provincias.shp`, `.shx`, `.dbf`) | No documentada en el repositorio | No documentado | Versionados en `data/raw/` | `code/analysis/01_describe_tweets_iess.R` |

Los insumos se versionan porque no se pueden volver a descargar: el
repositorio nunca tuvo el código de descarga de los tuits, la API de Twitter
ya no permite repetir la consulta sin un plan de pago y el origen del
shapefile no está documentado. Los tuits son públicos; el repositorio no
documenta quién publicó el shapefile de provincias ni su vintage.

## Salidas

- `outputs/graphs/bar_plot.png`: las 20 palabras más frecuentes en los tuits.
- `outputs/graphs/wordcloud.png`: nube de las 50 palabras más frecuentes.
- `outputs/graphs/map.png`: mapa de las provincias con los puntos de origen de
  los tuits.
- `outputs/tables/session_info.txt`: registro de la corrida.

## Reproducción

Verificación de noviembre de 2026 con R 4.5.2:

- `bar_plot.png` reproduce las mismas 20 palabras, en el mismo orden y con las
  mismas frecuencias que la figura versionada en 2022 (encabeza "afiliados",
  con unas 770 menciones).
- `map.png` muestra los mismos puntos y tamaños. Los contornos provinciales
  cambian levemente porque el shapefile se lee con `sf` y se simplifica con
  una versión nueva de `rmapshaper`.
- `wordcloud.png` no fija semilla en el código original, así que la
  disposición de las palabras cambia en cada corrida; las palabras salen de
  las mismas frecuencias.

## Cambios al adaptar el repositorio

- `code/twitter_analysis.R` pasó a `code/analysis/01_describe_tweets_iess.R`.
  Cambiaron las rutas (`data/` a `data/raw/`, `images/` a `outputs/graphs/`) y
  la lectura del shapefile: `rgdal::readOGR()` salió de CRAN y se reemplazó
  por `sf::as_Spatial(sf::st_read())`, que entrega el mismo objeto `sp` al
  resto del script.
- `data/` pasó a `data/raw/`, `images/` a `outputs/graphs/` y `report/` a
  `documentation/archive/report/`.

## README anterior

Texto del README de este repositorio antes de adoptar el README estándar,
conservado sin cambios de contenido para no perder información. Las rutas y
paquetes que menciona son los anteriores a la adaptación.

### [¿Qué piensan los ecuatorianos sobre el Instituto Ecuatoriano de Seguridad Social (IESS)?](https://elquantificador.org/post/salud/2022-09-08-twitter-iess-analysis/)

Este repositorio incluye todos los archivos y código necesarios para reproducir el análisis de tweets sobre el Instituto Ecuatoriano de Seguridad Social.

#### Requisitos

Se recomienda utilizar **R 4.1** o superior y tener instalados los siguientes
paquetes:

- `tidyverse`
- `tm`
- `qdap`
- `wordcloud`
- `RColorBrewer`
- `rgdal`
- `rtweet`
- `rmapshaper`

Aparte de instalar los paquetes necesarios listados en `code/twitter_analysis.R`,
es indispensable contar con **Java** configurado en RStudio. Primero descarga e
instala Java desde este enlace. Luego abre la ventana de comandos de Windows y
ejecuta la siguiente línea:

```
setx PATH "C:\\Program Files\\Java\\jre1.8.0_211\\bin\\server;%PATH%"
```

Finalmente, establece la variable de entorno en la consola de RStudio:

```
Sys.setenv(JAVA_HOME = "")
```
Para más detalles sobre este proceso, consulta las respuestas de StackOverflow.

#### Cómo ejecutar el análisis

Ejecuta el script `code/twitter_analysis.R` desde R o RStudio con el
directorio del repositorio como directorio de trabajo. El script generará los
gráficos `bar_plot.png`, `map.png` y `wordcloud.png` dentro de la carpeta
`images/`.

Para más información, consulta el [perfil de GitHub del autor](https://github.com/asebastianc).
