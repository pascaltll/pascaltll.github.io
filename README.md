# pascaltll.github.io

Personal site of **Juan Carlos Tuesta Llaja**, NLP researcher and ML engineer (M.Sc., MIPT).
Live at **https://pascaltll.github.io/**

The site is a single static page (`index.html` + `style.css`) served by GitHub Pages. No build step is needed for the page itself.

Design: "paper + Swiss" — warm paper background, Source Serif 4 / Source Sans 3 / IBM Plex Mono (Google Fonts, Cyrillic included), a 12-column grid and index-style rows. Light and dark themes: the page follows the system setting, and the header button overrides it (remembered in `localStorage`).

## Features

- Three languages: English, Spanish and Russian. The initial language follows the visitor's browser settings, and a manual choice is remembered (`localStorage`).
- Light/dark theme toggle.
- Downloadable CVs in three versions (General / Research / Engineering) for each language.
- Publications with one-click BibTeX copy, conference materials and research notes.
- Open Graph / Twitter metadata and a preview image (`assets/og-image.png`) for link previews.

## Repository layout

```
index.html, style.css      Page and styles (translations live in the <script> at the end of index.html)
js/black-hole-bg.js        Animated ASCII black hole — not loaded by the page; kept for future use.
                           To use it: add <div id="ascii-bg"></div> and <script src="js/black-hole-bg.js" defer></script>
favicon.*, apple-touch-icon.png
assets/                    Published files: CV PDFs, conference PDF, preview image
cv-latex/                  LaTeX sources of the CVs (moderncv, XeLaTeX)
  cv_{en,ru,es}.tex                  General CV
  research/cv_research_*.tex         Research-oriented CV
  engineering/cv_engineering_*.tex   Engineering-oriented CV
update_cv.sh               Compiles all CVs and copies the PDFs to assets/
```

## Updating the CVs

Requirements: XeLaTeX with the `moderncv` package and the DejaVu fonts.

```bash
./update_cv.sh
```

This compiles the nine CVs (`cv-latex/compile.sh`) and copies the PDFs to `assets/`. Compiled PDFs inside `cv-latex/` are ignored by git; only the copies in `assets/` are published. Commit and push to `main` to update the live site.

## Adding a new translation key

Add the key to all three dictionaries (`ru`, `en`, `es`) in the `translations` object in `index.html`, then reference it from the HTML with `data-i18n="key"` (plain text) or `data-i18n-html="key"` (HTML).
