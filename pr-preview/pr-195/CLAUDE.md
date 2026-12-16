# Finance Planner — werkafspraken

Lees eerst de hoofd-md `~/CLAUDE.md` (geldt voor alle projecten). Dit bestand vult aan met projectzaken.

## Overzicht

**Finance Planner** is een statische Jekyll-site voor de Finance Planner-app, gehost op GitHub Pages.
De site promoot de app en heeft een tweetalige blog (Engels + Nederlands).

## Bouwen en live zetten

- **Gemfile: NOOIT committen naar GitHub.** Het geeft conflicten met de GitHub Pages-build.
- Lokaal draaien: `bundle exec jekyll serve`
- Automatische preview-omgevingen worden per PR gedeployed.
- Gebruik duidelijke commitberichten.
- Test lokaal vóór je pusht (zie de checklist hieronder).
- Gebruik overal relatieve URL's (`{{ page.asset_prefix }}`), anders werkt de preview niet.
- `.claude/` bevat een hook die `Gemfile` uit een commit houdt en de agent `blog-check` voor het toetsen van blogposts.

| Omgeving | URL |
|---|---|
| Productie | `https://financeplannerapp.com` |
| Preview | `https://financeplannerapp.com/pr-preview/pr-<nummer>/` |

Alle CSS, JS, afbeeldingen en links moeten relatief zijn. Dan werken ze in productie én preview.

## Blogposts

Elke blogpost komt in het Engels én het Nederlands.

### Front matter

```yaml
---
layout: post
title: "Your Post Title"
date: 2026-03-04
author: "Author Name"
lang: en              # 'en' or 'nl'
permalink: blog_YYYY_MM_DD_slug.html
asset_prefix: ""       # "" for EN, "../" for NL
description: "SEO description"
alternate_lang: nl     # The alternate language
alternate_url: nl/blog_YYYY_MM_DD_slug.html  # URL of alternate version
---
```

### Bestanden

```
_posts/
├── 2026-03-04-fire-financial-independence-retire-early.md (EN)
└── 2026-03-04-fire-financiele-onafhankelijkheid-veertig-plus.md (NL)
```

### Regels

- Maak altijd 2 versies (EN + NL).
- Permalink-formaat: `blog_YYYY_MM_DD_slug.html`
- NL-versies komen via de permalink vanzelf in de map `/nl/`.
- De taalwisselaar werkt op blogposts (link naar de andere versie).

## Taalwisselaar

De taalwisselaar werkt op **alle pagina's**, ook blogposts.

| Soort pagina | Link |
|---|---|
| Blogpost | `page.alternate_url` |
| Gewone pagina | `nl/page.html` ↔ `page.html` |

Gebruik relatieve URL's (`{{ page.asset_prefix }}`) voor preview-omgevingen.

## SEO

- `<link rel="alternate" hreflang="...">` in de `<head>`.
- `sitemap.xml` bevat `xhtml:link`-metadata.
- Canonical URL's voor beide talen.

## Code-conventies

### HTML
- Gebruik `data-i18n` voor vertaalbare tekst.
- Semantische opmaak.
- Inspringen met 4 spaties.

### CSS
- Volg de bestaande stijl.
- Selectors specifiek, maar niet te ingewikkeld.
- Test responsive gedrag op verschillende schermgroottes.

### JavaScript
- Zet vertalingen in zowel het `en`- als het `nl`-object.
- Test alle interactieve onderdelen.
- Code leesbaar; commentaar waar nodig.

### URL's
- Relatief (`{{ page.asset_prefix }}`), zodat het overal werkt.
- Zo werken preview-omgevingen goed.

## Testchecklist (vóór push)

- [ ] Open `index.html` in de browser
- [ ] Test beide talen (EN/NL-wisselaar)
- [ ] Test responsive (mobiel/tablet/desktop)
- [ ] Test de taalwisselaar op alle pagina's + blogposts
- [ ] Test alle links (intern + extern)
- [ ] Bij blogposts: test de link naar de andere taalversie

## Projectstructuur

```
FinancePlanner/
├── index.html              # Main website page (EN)
├── nl/                     # Dutch version of main pages
│   └── index.html
├── _posts/                 # Blog posts directory
│   ├── 2026-03-04-*.md    # English posts
│   └── 2026-03-04-*.md    # Dutch posts
├── _layouts/
│   ├── default.html       # Main layout
│   └── post.html          # Blog post layout
├── _data/
│   ├── en.yml             # English translations
│   └── nl.yml             # Dutch translations
├── assets/
│   ├── css/
│   │   └── styles.css     # Website styles
│   ├── js/
│   │   └── script.js      # Website functionality and translations
│   └── images/
│       ├── blog/          # Blog post images
│       └── hero.png       # Hero image
├── blog.html              # English blog index
├── Gemfile                # ⚠️ NEVER COMMIT THIS
└── _config.yml            # Jekyll configuration
```

## Vaste taken

### Nieuwe pagina

1. Maak een HTML-bestand met `data-i18n`-attributen.
2. Zet vertalingen in `_data/en.yml` en `_data/nl.yml`.
3. Maak de Nederlandse versie in de map `nl/`.
4. Pas indien nodig de navigatie aan in `_layouts/default.html`.
5. Test beide taalversies.

### Nieuwe blogpost

1. Maak de EN-post in `_posts/YYYY-MM-DD-title.md`.
2. Zet afbeeldingen in `assets/images/blog/`.
3. Maak de NL-post met dezelfde datum maar een Nederlandse titel.
4. Voeg front matter toe met `alternate_lang` en `alternate_url`.
5. Gebruik `asset_prefix: ""` voor EN en `"../"` voor NL.
6. Verwijs naar afbeeldingen met: `{{ page.asset_prefix }}assets/images/blog/my-image.png`
7. Test de taalwisselaar op de post.

### Vertalingen bijwerken

1. Zoek bestaande sleutels in `_data/en.yml` en `_data/nl.yml`.
2. Voeg nieuwe sleutels toe aan beide bestanden.
3. Verwijs ernaar met `data-i18n` in de HTML.

## Let op

- **Alle pagina's zijn tweetalig:** elke pagina bestaat in EN en NL.
- **Mobiel:** de layout is flexibel. Het menu wordt een hamburgermenu op mobiel.

## Verwijzingen

- [BLOG_README.md](BLOG_README.md) — uitleg over blogposts
- [CONTRIBUTING.md](CONTRIBUTING.md) — algemene bijdrage-richtlijnen
