# =============================================================
#  Helper functions that turn the YAML files in data/ into the
#  HTML on each page. You normally don't need to edit this file:
#  change the YAML files instead.
#
#  Needs these R packages: yaml, jsonlite, commonmark
#    install.packages(c("yaml", "jsonlite", "commonmark"))
# =============================================================

library(yaml)

# Always read the YAML files as UTF-8 so accented letters (é, ü...) work on every computer
read_yaml <- function(file, ...) yaml::read_yaml(file, fileEncoding = "UTF-8", ...)

# --- Icons for water / forest / fire (this order sets the filter buttons) ---
ICONS <- list(
  water  = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M2 8.5c2.5 0 2.5-2 5-2s2.5 2 5 2 2.5-2 5-2 2.5 2 5 2V11c-2.5 0-2.5-2-5-2s-2.5 2-5 2-2.5-2-5-2-2.5 2-5 2zM2 14.5c2.5 0 2.5-2 5-2s2.5 2 5 2 2.5-2 5-2 2.5 2 5 2V17c-2.5 0-2.5-2-5-2s-2.5 2-5 2-2.5-2-5-2-2.5 2-5 2z"/></svg>',
  forest = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 1.5l5 7h-2.6l4.1 5.6h-3.3l4.3 5.9H13V22.5h-2V20H4.5l4.3-5.9H5.5l4.1-5.6H7z"/></svg>',
  fire   = '<svg viewBox="0 0 24 24" aria-hidden="true"><path d="M12 2c1 3.5 5.5 5.6 5.5 10.3a5.5 5.5 0 0 1-11 0c0-2.2 1-3.8 2.2-4.9 0 1.6.8 2.8 2 3.2C10.3 7.6 11 4.6 12 2z"/></svg>'
)
ELEMENT_NAMES <- c(fire = "Fire", water = "Water", forest = "Forest")

icon <- function(e) ICONS[[e]]

badge <- function(e) {
  sprintf('<span class="el %s">%s%s</span>', e, ICONS[[e]], ELEMENT_NAMES[[e]])
}

# --- Small utilities -------------------------------------------
`%||%` <- function(a, b) if (is.null(a) || identical(a, "")) b else a

# Markdown text from YAML -> inline HTML (keeps *italics*, [links](...))
md <- function(x) {
  if (is.null(x) || identical(x, "")) return("")
  html <- commonmark::markdown_html(trimws(x))
  html <- trimws(html)
  sub("^<p>(.*)</p>$", "\\1", html)
}

esc <- function(x) {
  x <- gsub("&", "&amp;", x, fixed = TRUE)
  x <- gsub("<", "&lt;", x, fixed = TRUE)
  gsub(">", "&gt;", x, fixed = TRUE)
}

# Writes raw HTML into the page (fenced so Quarto leaves it untouched)
out <- function(...) cat("\n```{=html}", paste0(...), "```\n", sep = "\n")

# --- Research projects -----------------------------------------
project_list <- function(file = "data/projects.yml") {
  projects <- read_yaml(file)
  out('<ul class="projects">')
  for (p in projects) {
    els <- unlist(p$elements)
    out(sprintf(
      '<li class="project" data-elements="%s"><div class="side"><span class="when">%s</span>%s</div><div><p class="place">%s</p><h3>%s</h3><p>%s</p><p class="outputs">%s</p></div></li>',
      paste(els, collapse = " "), esc(p$when %||% ""), paste(sapply(els, badge), collapse = " "),
      esc(p$place %||% ""), esc(p$title), md(p$description), md(p$outputs)
    ))
  }
  out('</ul>')
}

# --- Element filter buttons -------------------------------------
element_filter <- function() {
  out('<div class="filter" role="group" aria-label="Filter projects by theme">',
      '<button data-filter="all" aria-pressed="true">All projects</button>')
  for (e in names(ICONS)) {
    out(sprintf('<button data-filter="%s" aria-pressed="false">%s%s</button>', e, ICONS[[e]], ELEMENT_NAMES[[e]]))
  }
  out('</div>')
}

# --- Fieldwork map ----------------------------------------------
field_map <- function(file = "data/fieldsites.yml") {
  d <- read_yaml(file)
  for (i in seq_along(d$sites)) d$sites[[i]]$text <- md(d$sites[[i]]$text)
  json <- jsonlite::toJSON(d, auto_unbox = TRUE)
  out('<ul class="map-legend"></ul>',
      '<div class="map-layout">',
      '<div id="fieldmap" aria-label="Map of fieldwork sites"></div>',
      '<div class="site-card" aria-live="polite"><div class="site-photo"></div><span class="site-tag"></span><h3 class="site-name"></h3><p class="site-where"></p><p class="site-text"></p></div>',
      '</div>',
      sprintf('<script>window.FIELD_DATA = %s;</script>', json),
      '<script src="https://cdnjs.cloudflare.com/ajax/libs/leaflet/1.9.4/leaflet.min.js"></script>',
      '<script src="js/fieldmap.js"></script>')
}

# --- Publications -----------------------------------------------
pub_list <- function(status, file = "data/publications.yml", me = "Stackhouse, L.A.") {
  pubs <- Filter(function(p) identical(p$status, status), read_yaml(file))
  out('<ul class="pubs">')
  for (p in pubs) {
    authors <- sub(me, paste0("<strong>", me, "</strong>"), esc(p$authors), fixed = TRUE)
    title <- if (!is.null(p$link) && p$link != "") sprintf('<a href="%s">%s</a>', p$link, esc(p$title)) else esc(p$title)
    tags <- paste(sapply(unlist(p$elements), badge), collapse = " ")
    if (status == "review") tags <- paste('<span class="status">In review</span>', tags)
    out(sprintf(
      '<li><span class="yr">%s</span><div><span class="title">%s</span><span class="authors">%s</span><span class="venue">%s</span><div class="tags">%s</div></div></li>',
      esc(as.character(p$year %||% "")), title, authors, esc(p$venue %||% ""), tags
    ))
  }
  out('</ul>')
}

# --- Talks -------------------------------------------------------
talk_list <- function(file = "data/talks.yml") {
  out('<ul class="talks">')
  for (t in read_yaml(file)) {
    out(sprintf('<li><time>%s</time><span>%s. <em>%s</em></span></li>', esc(t$date), md(t$title), esc(t$venue)))
  }
  out('</ul>')
}

# --- Gallery ----------------------------------------------------
video_player <- function(src, poster = NULL, label = "video") {
  poster_attr <- if (!is.null(poster)) sprintf(' poster="%s"', poster) else ""
  sprintf('<div class="player"><video src="%s"%s preload="none" playsinline></video><button class="play-btn" aria-label="Play %s"></button></div>',
          src, poster_attr, esc(label))
}

gallery <- function(file = "data/gallery.yml") {
  out('<div class="gallery">')
  for (g in read_yaml(file)) {
    inner <- if (!is.null(g$video)) {
      sprintf('<div class="slot media">%s</div>', video_player(g$video, g$poster, g$caption))
    } else if (!is.null(g$youtube)) {
      sprintf('<div class="slot media"><iframe src="https://www.youtube.com/embed/%s" title="%s" allowfullscreen style="width:100%%;height:100%%;border:0"></iframe></div>', g$youtube, esc(g$caption))
    } else if (!is.null(g$image)) {
      sprintf('<div class="slot media"><img src="%s" alt="%s"></div>', g$image, esc(g$caption))
    } else {
      sprintf('<div class="slot">%s</div>', esc(g$placeholder %||% ""))
    }
    out(sprintf('<figure>%s<figcaption>%s</figcaption></figure>', inner, md(g$caption)))
  }
  out('</div>')
}

# --- Three Minute Thesis (or any single featured video) ---------
feature_video <- function(youtube = "", file = "") {
  if (youtube != "") {
    out(sprintf('<div class="video"><iframe src="https://www.youtube.com/embed/%s" title="Three Minute Thesis talk" allowfullscreen></iframe></div>', youtube))
  } else if (file != "") {
    out(sprintf('<div class="video">%s</div>', video_player(file, label = "Three Minute Thesis talk")))
  } else {
    out('<div class="video"><div><div class="play"></div>Add your Three Minute Thesis video here</div></div>')
  }
}

# --- Downloads ---------------------------------------------------
icon_grid <- function(file = "data/icons.yml") {
  out('<div class="icon-grid">')
  for (i in read_yaml(file)) {
    out(sprintf(
      '<figure class="icon-card"><div class="icon-preview"><img src="%s" alt="%s icon"></div><figcaption><h3>%s</h3><p>%s</p><a class="btn" href="%s" download="%s">Download SVG</a></figcaption></figure>',
      i$file, esc(i$name), esc(i$name), md(i$text), i$file, basename(i$file)
    ))
  }
  out('</div>')
}

# --- Home page: fire / water / forest panels --------------------
# The panels appear in the order the arguments are written in index.qmd
threads <- function(...) {
  text <- c(...)
  out('<div class="threads">')
  for (e in names(text)) {
    out(sprintf('<a class="thread %s" href="research.html#%s">%s<h3>%s</h3><p>%s</p></a>', e, e, ICONS[[e]], ELEMENT_NAMES[[e]], md(text[[e]])))
  }
  out('</div>')
}
