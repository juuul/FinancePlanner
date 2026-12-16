# Plan: automatisering van financeplanner

Epic: Claude-werkwijze automatiseren (alle repos).
Feature: hook en agent in `.claude/` van financeplanner.

## Feiten (gecontroleerd)

| Onderwerp | Bevinding |
|---|---|
| Zichtbaarheid | **Openbaar** (`gh repo view`). Vóór elke commit: agent `privacy-scan` (globaal, `~/.claude/agents`). Plannen en hooks mogen geen namen, e-mailadressen, tokens of lokale IP's bevatten. |
| Hoofd-md | `CLAUDE.md` op `main` (sinds de vertaling van `AGENTS.md`). Bevat "Bouwen en live zetten", blogregels, taalwisselaar, SEO. |
| Branches | `main` (productie, `deploy-gh-pages.yml` bij elke push) en `feature/**` (voorbeeldomgeving via `feature-preview.yml`). PR's krijgen een preview onder `/pr-preview/pr-<nummer>/`. |
| Test-URL | Preview per PR en per `feature/**`-branch. Productie: `https://financeplannerapp.com`. |
| Tests | Geen testmap, geen unit-tests. De checklist in `CLAUDE.md` is handmatig. |
| Migraties / server-hooks | Geen (statische Jekyll-site). |
| Harde regel | `Gemfile` nooit committen (staat al in `.gitignore`, samen met `Gemfile.lock`). |
| Blogregel | Altijd EN + NL, permalink `blog_YYYY_MM_DD_slug.html`, `asset_prefix` `""` of `"../"`, `alternate_lang` en `alternate_url`. |
| Voorbeeldregel | Alleen relatieve URL's (`{{ page.asset_prefix }}`), anders werkt de preview niet. |
| `.claude/` | Bestaat nog niet. |
| Huidige checkout | Mijn werkmap stond op een oudere `feature/tabel-totaal-vermogen` zonder `CLAUDE.md`; dit werk staat op een eigen branch vanaf `origin/main`. |

## Wat past, wat niet

| Onderdeel | Hier? | Reden |
|---|---|---|
| `blokkeer-env.sh` | Nee | Globaal. |
| `blokkeer-migratie.sh` | Nee | Geen migraties. |
| `voor-push.sh` met tests | Nee | Geen tests. |
| Skills `push-test` / `zet-live` | Nee | Live = merge naar `main` via PR; geen eigen testbranch. |
| Nieuw: `blokkeer-gemfile.sh` | Ja | Harde regel; `git add -f` of een vergissing zou de Pages-build breken. |
| Nieuw: agent `blog-check` | Ja | Concrete regels in `CLAUDE.md`; mechanisch te toetsen. |
| `privacy-scan` | Globaal | Staat al; wordt vóór elke commit gebruikt (hoofd-md). |

## PBI's (uitvoeren)

### PBI FP-1 — Hook: blokkeer Gemfile in commit
agent: hook-bouwer (Haiku)
  > Maak `.claude/hooks/blokkeer-gemfile.sh` (bash, `set -euo pipefail`, hook-JSON op stdin, lezen met `python3`, uitvoerbaar). PreToolUse, matcher Bash. Bij een echt `git add` of `git commit` (ook `git -C pad`, `-a`, `&&`-ketens, `bash -c`): blokkeer met exit 2 en uitleg (verwijs naar "Gemfile: NOOIT committen" in `CLAUDE.md`) als (a) een `git add`-argument `Gemfile` of `Gemfile.lock` is (ook `-f`/`--force`), of (b) bij `git commit` `git diff --cached --name-only` (in de repo van het commando) `Gemfile` of `Gemfile.lock` bevat. Tekst in `echo` of een commit-bericht telt niet. Neem de segment-splitsing en git-detectie uit `~/projects/hockey/.claude/hooks/voor-push.sh`.
  > Maak `.claude/settings.json` met de hook. Raak `settings.local.json` niet aan. Controleer dat `.claude/` niet in `.gitignore` staat.
  > Test in een tijdelijke testrepo in de scratchpad (niet in de echte repo): `git add Gemfile`, `git add -f Gemfile`, `git add .` met een ongetrackte Gemfile (door: staat in `.gitignore`), commit met een gestaged `Gemfile`, commit zonder, `echo "git add Gemfile"`.
  → hook + `.claude/settings.json`, alle testgevallen gemeld.

### PBI FP-2 — Agent `blog-check`
agent: agent-schrijver (Haiku)
  > Maak `.claude/agents/blog-check.md` (model sonnet, tools Read, Grep, Glob, Bash alleen voor `git diff`, `git status`, `git ls-files`). Bron: sectie "Blogposts", "Taalwisselaar" en "Bouwen en live zetten" in `CLAUDE.md`. Hij controleert nieuwe of gewijzigde bestanden in `_posts/`: elke post heeft een EN- en een NL-versie met dezelfde datum; front matter bevat `layout`, `title`, `date`, `author`, `lang`, `permalink` (`blog_YYYY_MM_DD_slug.html`), `asset_prefix` (`""` bij EN, `"../"` bij NL), `description`, `alternate_lang`, `alternate_url`; `alternate_url` van de ene versie verwijst naar de permalink van de andere; afbeeldingen staan in `assets/images/blog/` en gebruiken `{{ page.asset_prefix }}`; geen absolute `href`/`src` naar de eigen site. Rapport: tabel bestand, regel, probleem; eindig met `BLOG_OK` of `BLOG_FOUT: <aantal>`. Alleen-lezen; schrijft niets; nooit persoonsgegevens citeren.
  → één agent-bestand met geldige frontmatter.

### PBI FP-3 — Controle
agent: controleur (Sonnet)
  > Lees FP-1, FP-2 en `CLAUDE.md`. Controleer JSON, `bash -n`, rechten, en draai de hook met nagebootste invoer in een testrepo. Laat `blog-check` echt draaien op de bestaande posts in `_posts/` (verwacht `BLOG_OK`; meld valse alarmen). Controleer dat er geen namen, e-mailadressen of tokens in de nieuwe bestanden staan (openbare repo). Pas niets aan.
  → verslag.

### PBI FP-4 — Privacy-scan, docs en commit
agent: privacy-scan (Haiku), daarna hoofdsessie
  > Draai `privacy-scan` op de wijzigingen. Pas bij `PRIVACY_OK`: één regel in `CLAUDE.md` onder "Bouwen en live zetten" die naar `.claude/` verwijst; commit en push op de **branch** `chore/claude-automatisering`. Geen PR en geen push naar `main` zonder verzoek van de eigenaar.
  → commit op de branch.

## Twijfelpunten (aparte sessies)

| # | Punt | Vraag | Advies | Model |
|---|---|---|---|---|
| F1 | Direct pushen naar `main` | Elke push op `main` zet de site live (Pages). Hook die dat blokkeert, zodat alles via een PR met preview gaat? De md zegt dit niet. | Eerst met de eigenaar afstemmen; dan een hook als `blokkeer-master` in CalcProject. | Opus |
| F2 | Absolute URL-check als hook | `href="/..."` en `https://financeplannerapp.com` in `.html` en `.md` breken de preview. Als hook (PostToolUse) of alleen in de agent? | Eerst in de agent; hook pas bij herhaalde fouten. | Sonnet |
| F3 | Jekyll-build lokaal | `bundle exec jekyll build` als check vóór push. Vereist Ruby en een lokale `Gemfile` (nooit committen). Is Ruby hier geïnstalleerd? | Eerst vaststellen of het hier kan draaien. | Sonnet |
| F4 | Vertaalcontrole `_data/en.yml` en `nl.yml` | Zelfde sleutels in beide? Mechanisch en nuttig. | Past in een tweede agent of in `blog-check`; eigen sessie. | Haiku |
| F5 | Privacy-reminder bij `git commit` | Een hook kan de agent niet starten; alleen herinneren of een simpele patroonscan op `+`-regels (e-mail, token). | Eerst F1 beslissen; scan als aparte kleine hook. | Sonnet |
| F6 | `claude.yml` (GitHub Action) | Draait Claude op de server. Geen onderdeel van dit werk. | Niet aanraken. | — |
| F7 | Sitemap en hreflang controleren | Nodig bij nieuwe pagina's. | Skill `nieuwe-pagina` met stappen uit `CLAUDE.md`; eigen sessie. | Sonnet |
| F8 | Bestaande fout in een NL-blogpost | `_posts/2026-04-15-de-5-soorten-fire-welke-past-bij-jou.md` heeft `alternate_url` met een voorloop-`../`. De layout plakt `asset_prefix` er zelf voor; de hreflang wordt daardoor onjuist. | Aparte kleine fix op een eigen branch; geen onderdeel van dit werk (live inhoud). | Haiku |
