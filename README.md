# Leanna A. Stackhouse e-portfolio (Quarto)

Personal website built with Quarto and published with GitHub Pages at **https://lastackhouse.github.io**

## One-time setup

1. Install [Quarto](https://quarto.org/docs/get-started/). RStudio and Positron already include it.
2. In R, install the three packages the site uses:
   ```r
   install.packages(c("yaml", "jsonlite", "commonmark"))
   ```
3. On GitHub, open the repository, go to **Settings → Pages**, and under *Build and deployment* choose **Deploy from a branch**, then branch **main** and folder **/docs**. Click **Save**.

## Where things are

| To change… | Edit this file |
|---|---|
| Home page text, bio, "Lately" news | `index.qmd` |
| Research page intro | `research.qmd` |
| Research projects | `data/projects.yml` |
| Map pins, site descriptions, map colours | `data/fieldsites.yml` |
| Papers | `data/publications.yml` |
| 3MT, workshops, teaching, open tools | `scicomm.qmd` |
| Gallery videos and images | `data/gallery.yml` |
| Conference talks | `data/talks.yml` |
| Downloadable icons | `data/icons.yml` |
| CV highlights | `cv.qmd` |
| Menu | `_quarto.yml` |
| Contact links in the footer, on every page | `_footer.html` |
| Colours and fonts | `theme.scss` |
| Layout and spacing | `styles.css` |

You shouldn't need to touch `R/helpers.R` or `js/`. They turn the YAML lists into the page.

## Writing in the .qmd files

Ordinary markdown works: `*italics*`, `**bold**`, `[link text](https://...)`.
The `::: {.something}` lines are layout boxes. Leave them in place and edit the text between them.
`[text]{.when}` and similar put a style on a piece of text. Keep the brackets and edit the words.

## Adding files

- Photos go in `images/`, videos in `videos/`, icons in `downloads/icons/`, your CV as `files/CV.pdf`.
- Keep videos as MP4 and under about 25 MB each. Upload anything bigger to YouTube and use `youtube:` in `data/gallery.yml`.
- Gallery videos play only when someone clicks them.

## Previewing and publishing

1. **Preview:** in the RStudio or Positron terminal, run `quarto preview`. A live copy of the site opens in your browser and refreshes whenever you save a file.
2. **Build:** run `quarto render`. This rebuilds the finished site into the `docs/` folder.
3. **Publish:** in GitHub Desktop, commit everything (including `docs/`), then click **Push origin**. The site updates in about a minute.

Always run `quarto render` before you commit, or the live site won't show your changes.
