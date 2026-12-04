# ============================================================
# Exportar los datos de los gráficos interactivos
# Author: Daniel Sánchez Pazmiño
# Purpose: Escribir los JSON de los gráficos interactivos del artículo
#   (Observable Plot) en elquantificador.org: las 20 palabras más
#   frecuentes, la nube de palabras y el mapa de los lugares desde donde
#   se publicaron los tuits. Repite la limpieza de
#   code/analysis/01_describe_tweets_iess.R.
#   qdap ya no está en CRAN; su conteo, freq_terms(), además borra los
#   símbolos que [[:punct:]] no quita (|, $, ▮), y aquí se hace lo mismo
#   con stringr.
# Inputs:  data/raw/tweets_iess_list.RData, data/raw/provincias.shp
# Outputs: outputs/observable/grafico1.json, grafico2.json, grafico3.json
# ============================================================

# 0. Setup ----

library(dplyr)
library(jsonlite)
library(purrr)
library(rmapshaper)
library(rtweet)
library(sf)
library(stringr)
library(tm)

output_dir <- "outputs/observable"
script_path <- "code/analysis/02_export_observable_json.R"

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

custom_stopwords <- c(
  "iessec", "iess", "iessknows", "va", "si", "solo", "decir", "hace",
  "hacer", "parte", "sino", "igual", "iess_knows", "u ", "f ", "fu ",
  "ser", " u ", " u"
)

# Límites de Ecuador continental usados para descartar coordenadas fuera
# del mapa, los mismos de 01_describe_tweets_iess.R

lng_range <- c(-81.07861, -75.19098)
lat_range <- c(-5.015210, 1.456722)

# 1. Read inputs ----

load("data/raw/tweets_iess_list.RData")

provinces <- st_read("data/raw/provincias.shp", quiet = TRUE)

# 2. Prepare data ----

# La limpieza del texto sigue el orden del script original: minúsculas,
# sin enlaces, menciones, emojis, puntuación, números ni palabras de una
# letra, y sin palabras vacías en español ni las palabras propias de la
# búsqueda.

tweet_text <- tweets_iess$text |>
  str_to_lower() |>
  str_remove_all("http\\S*") |>
  str_remove_all("@\\S*") |>
  str_remove_all("[:emoji:]") |>
  str_replace_all("[[:punct:]]", " ") |>
  str_replace_all("[[:digit:]]", " ") |>
  str_replace_all("\\s[a-z]{1}\\s", " ") |>
  str_replace_all("\\s[a-z]{1}\\s", " ") |>
  str_replace_all("[\\s]+", " ") |>
  removeWords(stopwords("es")) |>
  removeWords(custom_stopwords)

# freq_terms() de qdap separa por espacios y deja solo letras, números y
# apóstrofos en cada palabra: así "atención||" cuenta como "atención".

tweet_words <- tweet_text |>
  str_squish() |>
  str_split(" ") |>
  unlist() |>
  str_remove_all("[^[:alnum:]']")

# 3. Calculate estimates ----

# Los empates se ordenan alfabéticamente, como en el gráfico publicado
# ("así" antes de "quito").

top_words <- tibble(word = tweet_words) |>
  filter(word != "") |>
  count(word, name = "freq") |>
  arrange(desc(freq), word) |>
  slice_head(n = 20) |>
  mutate(series = "Frecuencia")

# Nube de palabras: las 50 palabras más frecuentes, contadas igual que en
# el Gráfico 1. Son las mismas 50 que dibuja wordcloud() con su conteo de
# tm; ese conteo difiere en una o dos menciones en cuatro palabras. El
# color sigue la regla de wordcloud() para colores no aleatorios: el tono
# número ceiling(8 * frecuencia / frecuencia máxima) de la paleta Dark2 de
# 8 colores.

dark2 <- c(
  "#1B9E77", "#D95F02", "#7570B3", "#E7298A",
  "#66A61E", "#E6AB02", "#A6761D", "#666666"
)

cloud_words <- tibble(palabra = tweet_words) |>
  filter(palabra != "") |>
  count(palabra, name = "frecuencia") |>
  arrange(desc(frecuencia), palabra) |>
  slice_head(n = 50) |>
  mutate(color = dark2[ceiling(8 * frecuencia / max(frecuencia))])

# Coordenadas de cada tuit geolocalizado dentro de Ecuador continental y
# número de tuits por punto. El mapa publicado distingue los puntos con un
# solo tuit de los que tienen más de uno.

tweet_points <- lat_lng(tweets_iess) |>
  select(lng, lat) |>
  filter(!is.na(lng), !is.na(lat)) |>
  filter(
    between(lng, lng_range[1], lng_range[2]),
    between(lat, lat_range[1], lat_range[2])
  ) |>
  count(lng, lat, name = "freq") |>
  mutate(lng = round(lng, 4), lat = round(lat, 4))

# Provincias simplificadas al 15% de los vértices, como el mapa publicado.
# La simplificación devuelve algunos polígonos simples; todos pasan a
# MultiPolygon para escribir una sola forma de coordenadas.

province_rings <- provinces |>
  ms_simplify(keep = 0.15) |>
  st_cast("MULTIPOLYGON") |>
  st_geometry() |>
  map(\(geometry) {
    list(
      type = "Feature",
      properties = setNames(list(), character(0)),
      geometry = list(
        type = "MultiPolygon",
        coordinates = map(unclass(geometry), \(polygon) {
          map(polygon, \(ring) round(unclass(ring), 4))
        })
      )
    )
  })

# 4. Write outputs ----

grafico1 <- list(
  id = "twitter-iess-2022-grafico1",
  kind = "panel-ci",
  config = list(
    title = "Palabras frecuentes",
    mark = "bar",
    panel = "panel",
    category = "word",
    series = "series",
    value = "freq",
    category_order = top_words$word,
    category_tick_rotate = -45,
    category_label = "Palabra",
    panels = list(list(id = "palabras", y_label = "Frecuencia")),
    palette = list(Frecuencia = "#09A4CC"),
    hide_legend = TRUE,
    value_domain = c(0, 800),
    value_ticks = c(0, 200, 400, 600, 800),
    value_label = "Frecuencia",
    decimals = 0,
    height = 420,
    height_compact = 400
  ),
  source_script = script_path,
  data = top_words |> mutate(panel = "palabras")
)

grafico2 <- list(
  id = "twitter-iess-2022-grafico2",
  kind = "wordcloud",
  config = list(
    word = "palabra",
    value = "frecuencia",
    color = "color",
    min_size = 12,
    max_size = 46,
    tip_lines = c("{palabra}", "Aparece {frecuencia} veces")
  ),
  source_script = script_path,
  data = cloud_words
)

grafico3 <- list(
  id = "twitter-iess-2022-grafico3",
  kind = "point-map",
  config = list(
    x = "lng",
    y = "lat",
    size = "freq",
    size_threshold = 1,
    fill = "#DEEFF3",
    stroke = "#BEBEBE",
    point_color = "#008B8B",
    small_label = "Un tuit",
    large_label = "Más de un tuit",
    legend_title = "Tuits publicados desde el punto"
  ),
  source_script = script_path,
  data = tweet_points,
  boundary = province_rings
)

walk2(
  list(grafico1, grafico2, grafico3),
  c("grafico1.json", "grafico2.json", "grafico3.json"),
  \(payload, file_name) {
    write_json(
      payload,
      file.path(output_dir, file_name),
      auto_unbox = TRUE,
      pretty = FALSE,
      digits = NA
    )
  }
)

message("JSON de los gráficos interactivos escritos en ", output_dir)
