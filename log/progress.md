# Fremdriftslogg — arbeidsmarkedstiltak-app

Nyeste øverst. Korte entries — én ved hver naturlig pause, ikke kun ved øktslutt.

---

## 2026-12-01 — Månedlig oppdatering: september–oktober 2026 lagt til

Appen sto på august 2026. Kjørt pipelinen 00→03 manuelt (samme grunn som sist).

- `00_last_ned.R` lastet ned 9 nye filer med prefiks `202610_` (TILT100–180).
  November er ikke publisert av NAV ennå.
- Serien går nå 2019-01 – 2026-10. Kvalitetssjekk mot forrige JSON-versjon:
  ingen reviderte verdier t.o.m. august, ingen rader forsvunnet, ingen
  dupliserte nøkler. Oversikt = sum av hovedgrupper (0/188 avvik).
  Konsistens-avvik undertype vs hovedgruppe 3,6 % (maks 7, prikkede celler).
- Oversikt okt 2026: Arbeidssøkere 13 578, Nedsatt arbeidsevne 69 793
  (sep: 12 838 / 68 688).
- `tiltakstyper_nedsatt.json` er nå 518 KB (506 KiB) — over 500 KB-grensen.
  Publisert likevel; splitting står fortsatt i `log/todo.md`.
- JSON kopiert til `homepage/arbeidsmarkedstiltak/data/web/`. qmd uendret.

**Publisert** samme dag: `quarto publish quarto-pub` fra homepage (commit `5d051fc`, pushet). Live-URL verifisert: metadata `sist_oppdatert = 2026-10-01`, JSON-filene identiske med app-repoet (md5). App-repo: commit `0c16613`, pushet.

**Neste:** november-tall når NAV publiserer (samme rutine: 00→03 manuelt, kopier JSON, publiser). Splitt `tiltakstyper_nedsatt.json` først — se `log/todo.md`.

---

## 2026-09-04 — Månedlig oppdatering: mai–august 2026 lagt til

Appen sto på april 2026 (siste kjøring 2026-05-26). Kjørt pipelinen 00→03
manuelt (ikke via `update.sh`, fordi JSON-snapshot-sjekken der ikke fanger
opp en kjøring der pipelinen allerede har oppdatert filene).

- `00_last_ned.R` fant og lastet ned 9 nye filer med prefiks `202608_`
  (TILT100–180, hele 2026 jan–aug). Merk nytt prefiksformat uten skilletegn
  (`202608_` mot `2026.04_` i mai) — `mnd` blir NA i filoversikten i
  `01_parse_nav.R`, men bare `aar` brukes videre, så parsingen er upåvirket.
  Dedup velger `202608_` foran `2026.04_` (strengsortering), som ønsket.
- Serien går nå 2019-01 – 2026-08. Jan–apr 2026 er identiske med publisert
  versjon (ingen revisjon fra NAV). Konsistens-avvik undertype vs
  hovedgruppe 3,6 % (maks 7 deltakere, prikkede celler) — samme bilde som
  ved forrige kjøring (3,1 %).
- Oversikt aug 2026: Arbeidssøkere 11 433, Nedsatt arbeidsevne 65 668.
  Juli-dippen (9 593 / 60 984) er normal sommersesong.
- `tiltakstyper_nedsatt.json` er 496 KB — rett under 500 KB-grensen. Ved
  neste oppdatering må den trolig splittes (per hovedgruppe).
- JSON kopiert til `homepage/arbeidsmarkedstiltak/data/web/`. qmd uendret.

**Publisert** samme dag: `quarto publish quarto-pub` fra homepage (commit `e6410c6`). Live-URL verifisert: metadata `sist_oppdatert = 2026-08-01`, august-tall i `oversikt.json`.

---

## 2026-05-26 — Side-by-side på tab 1 + KPI på tab 2 og tab 3

**Etter live-verifisering kom to nye ønsker:**

- **Tab 1 layout:** zoom-grafen flyttet fra under hovedfiguren til ved siden av (3fr 2fr-grid). Begynnelsen og slutten av tidsserien kan nå sammenlignes side om side. Stacker til 1 kolonne på mobil (<900px).
- **KPI for tab 2 og tab 3** med samme stil som tab 1 (3 bokser: nivå + siste 12 mnd + siste måned). Reactive på radio/select-valg.
  - Tab 2: total for valgt målgruppe (Arbeidssøkere: 13 032, −16.3 % siste 12 mnd, +4.3 % siste mnd)
  - Tab 3: total for valgt målgruppe × hovedgruppe (Nedsatt/Opplæring: 13 452, −9.1 % siste 12 mnd, +0.9 % siste mnd)
  - Endring vises både som % og absolutt antall deltakere (med opp/ned-fargekoding)

Verifisert i playwright (lokal HTTP-server, 1280×900 viewport): 0 errors, 0 failed requests. KPI oppdaterer som forventet ved radio/select-bytte.

Live på samme URL: https://eirikala.quarto.pub/along-the-way-in-time/arbeidsmarkedstiltak/

---

## 2026-05-26 — Forbedringer fra dataviz-review + flytting til navbar + update.sh

**Innspill fra uavhengig review-agent** (live URL åpnet med playwright): typografi/oppsett bra, men flere konkrete funn — bl.a. manglende brudd-markering i tab 2, ulike x-akser på tvers av small multiples som bryter Tufte-prinsippet, og at "siste utvikling" druknet i historikken på tab 1.

**Implementert (alle 4 forbedrings-bolker brukeren valgte):**

1. **Brudd-markering i tab 2 (Hovedgrupper)** — `brudd`-flagget var allerede i `hovedgrupper.json` fra pipelinen, men ikke brukt i frontend. Lagt på samme bridge-logikk som tab 1/3. Verifisert: 6 stiplete linjer for arbeidssøker-hovedgruppene apr–jul 2025.
2. **Lik x-akse på tvers** av small multiples i tab 2 og 3 — eksplisitt `domain: [unike_perioder[0], siste_periode]` og `ticks: 4`. Nå er 2025 samme sted i alle paneler.
3. **Skjul utfasede tiltak (tab 3) med toggle.** Utfaset = siste-12-mnd-snitt < 5 % av all-time max. Default skjult, meta-tekst viser antall skjulte. Konsistent styling: grå panel-tittel matcher hvilke paneler som er skjult.
4. **Tab 1 KPI-finpuss + zoom-graf:**
   - KPI-delta byttet fra «fra forrige måned» → «siste 12 mnd» (mer informativt, mindre støy)
   - «PER APRIL 2026» overskrift over KPI-rekken (i stedet for å gjenta måneden per boks)
   - Ny mini-graf «SISTE 24 MÅNEDER — ZOOM» under hovedfiguren — siste-utvikling drukner ikke lenger i historikken

**Navbar-flytting (krav 4):**
- Ny side på `homepage/arbeidsmarkedstiltak/index.qmd` (toppnivå, ikke blogg)
- Navbar utvidet med «Job Programmes» mellom Blog og Presentations
- Gammel post flyttet til `homepage/legacy/` — blog-listingen er ren

**Månedlig oppdatering (krav 3, web-research blokkert):**
- `update.sh` lagt til — idempotent. Sjekker dato >= 20, kjører pipeline 00→03, sammenlikner JSON-snapshots (eksklusive `metadata.json` pga timestamp), kopierer til homepage hvis ny data, og printer hvilke commit/publish-kommandoer brukeren må kjøre selv.
- Auto-commit unngås bevisst — brukeren verifiserer før publisering.
- NAVs faktiske publiseringsdato ble ikke verifisert (`WebSearch`/`WebFetch` blokkert i økten). Den 20. er trygt utgangspunkt; juster `MIN_DAG` i skriptet etter behov.

**Publisert til:** https://eirikala.quarto.pub/along-the-way-in-time/arbeidsmarkedstiltak/

**Neste:** Verifisere månedlig rytme mot faktisk NAV-publisering (krever web-tilgang); evt. legge mer eksplisitt «utfaset 2022»-tekst på panel-tittel i tab 3.

---

## 2026-05-26 — Fase 4: Tab 3 (Tiltakstyper) med small multiples + CSV

**Gjort:**
- Lagt til Tab 3 i `arbeidsmarkedstiltak.qmd` med kaskaderende dropdown (målgruppe radio → hovedgruppe select)
- Reactive `FileAttachment` på målgruppe gir lazy-loading av `tiltakstyper_arbeidssokere.json` / `tiltakstyper_nedsatt.json`
- Small multiples i 2-kolonne CSS-grid (gjenbruker `.hg-grid`-stilen fra Tab 2). Sortering: aktive først (siste verdi descending), utfasede sist (max historisk)
- Utfasede tiltak (uten rad i siste globale periode — f.eks. *Resultatbasert finansiering* avsluttet 2022, *Utvidet oppfølging i NAV* avsluttet 2023) markert med grå verdi i panel-tittelen
- Brudd-håndtering per panel: stiplete linjer for arbeidssøker-undertyper apr–jul 2025 (samme bridge-logikk som Tab 1)
- CSV-eksport: Blob URL via `URL.createObjectURL`, download-attribute med æøå-renset filnavn

**Verifisert via playwright (lokal HTTP-server):**
- 3 tabs (Oversikt, Hovedgrupper, Tiltakstyper)
- 10 paneler for Nedsatt/Oppfølging (inkl. 2 utfasede med grå verdi)
- 16 paneler for Nedsatt/Opplæring
- Bytte målgruppe → ny JSON loades, ny hovedgruppe-liste
- 7 stiplete brudd-linjer for Arbeidssøkere/Oppfølging (matcher 7 undertyper med brudd)
- 0 errors / 0 warnings / 0 failed requests

**Designbeslutninger:**
- Stack-plot vs small multiples → small multiples (designplan-anbefaling — ærligere nivå-sammenligning)
- Budsjettkobling (kap. 634) → utsatt til senere
- Utfasede tiltak: vises i sortert rekkefølge etter aktive, ikke skjult (gir historisk kontekst — "Utvidet oppfølging i NAV" hadde 4 352 på topp og er relevant)

**Observert polish-issue (utsatt):**
- Plot.js velger 3-måneders ticks i stedet for år for små paneler — gjelder også Tab 2. Lagt i todo.

**Neste:** Publisere — kopiere qmd + data/web til homepage og kjøre `quarto publish quarto-pub`.

---

## 2026-05-26 — Publisert Fase 4 til homepage

**Gjort:**
- Kopiert `arbeidsmarkedstiltak.qmd` → `homepage/posts/2026-05-24_arbeidsmarkedstiltak/index.qmd` (la tilbake `date`, `description`, `categories` i frontmatter)
- Kopiert `data/web/*.json` til samme post-mappe
- Render i homepage-repo OK
- Lokal verifisering via playwright: 3 tabs, 10 paneler i Tab 3 (default Nedsatt/Oppfølging), 2 utfasede markert i grå, CSV OK, 0 feil
- `quarto publish quarto-pub --no-prompt --no-browser` → live på https://eirikala.quarto.pub/along-the-way-in-time/posts/2026-05-24_arbeidsmarkedstiltak/
- Live-verifisering OK: 3 tabs, 10 paneler, 2 utfasede, CSV OK, 0 errors, 0 failed requests
- Commit i homepage: `0810083`

**Neste:** Mulig: legge appen i navbar; lage `update.sh` for månedlig oppdatering; tick-granularitet-polish for små paneler i Tab 2/3.

---

## 2026-05-25 — Øktslutt etter Fase 3

**Tilstand:**
- App live på https://eirikala.quarto.pub/along-the-way-in-time/posts/2026-05-24_arbeidsmarkedstiltak/
- Tab 1 (Oversikt) og Tab 2 (Hovedgrupper) fungerer både lokalt og publisert
- Pipeline (`00 → 01 → 02 → 03`) er komplett og kjørbar fra app-roten

**Åpne beslutninger som neste økt må starte med:**
- Tab 3 layout: stack-plot (sammensetning) vs small multiples (nivå per undertype)? Designplanen lener mot small multiples, men ikke låst
- Skal vi vise budsjettkobling (kap. 634) i sidepanelet i Tab 3, eller utsette til senere?

**Oppstartsprompt for neste økt:** se `notater/2026-05-25_oppstart_fase4.md`.

---

## 2026-05-24 — Fase 3: Tab 2 (Hovedgrupper) + embed på homepage

**Gjort:**
- Restrukturert `arbeidsmarkedstiltak.qmd` med Quarto `panel-tabset`: Tab 1 (Oversikt) + Tab 2 (Hovedgrupper)
- Tab 2 lar bruker velge målgruppe via radio. Default: Nedsatt arbeidsevne (9 hovedgrupper)
- Small multiples i 2-kolonne CSS-grid (1-kolonne på mobil) med Plot.plot per hovedgruppe
- Sortering: største hovedgruppe øverst-til-venstre, deretter descending. Siste verdi i grønt i panel-tittel
- Healy-stil: grå base for full historikk, grønn fremheving for siste 12 mnd
- Tooltip per panel viser hovedgruppe-navn, måned og deltakerantall
- Embed på homepage: `homepage/posts/2026-05-24_arbeidsmarkedstiltak/index.qmd` med data/web/ kopiert inn

**Verifisert med playwright:**
- 2 tabs detektert (Oversikt, Hovedgrupper)
- 9 hg-paneler for nedsatt arbeidsevne, sortert descending (Oppfølging 15 108 → Tilrettelegging 303)
- 0 errors / 0 warnings / 0 network failures både i app-repo og homepage-render

**Klar til publisering:** `cd ~/Documents/homepage && quarto publish quarto-pub` — Tab 3 (Tiltakstyper) kan legges til senere uten å bryte publiseringen.

**Neste:** Fase 4 — Tab 3 (Tiltakstype) med kaskaderende dropdown og CSV-eksport.

---

## 2026-05-24 — Fase 2: Tab 1 (Oversikt) — `arbeidsmarkedstiltak.qmd`

**Gjort:**
- Lagd `arbeidsmarkedstiltak.qmd` i app-roten: påstandstittel, 3 KPI-bokser, linjegraf med begge målgrupper, footer med datakilde og brudd-merknad
- Påstandstittel beregnes dynamisk fra data ("Antallet personer på tiltak for nedsatt arbeidsevne har vokst med +27,1 % siden 2019")
- KPI-bokser: total (april 2026, m/ endring fra forrige mnd), arbeidssøkere (siden 2019), nedsatt arbeidsevne (siden 2019)
- Linjegraf: heldekkende for normale perioder, stiplet grå for brudd-perioden apr–jul 2025 (arbeidssøkere). Direkte endepunkts-etiketter, hover-tooltip på norsk
- Lux-tema-koherent CSS: grønn aksent (#1a6b4a), skiferblå metadata (#5d6d7e), responsiv KPI-grid (1 kol på <768px)

**Verifisert:**
- `quarto render` kjører rent (en warning fjernet etter `{{< meta sist >}}` ble fjernet)
- HTML 68 KB, libs 1,8 MB (mest Quarto-OJS-runtime). Plot.js + d3 inkludert.
- Lokal HTTP-server bekrefter at HTML, oversikt.json og metadata.json serves med 200

**Neste:** Fase 3 — Tab 2 (Hovedgruppe) small multiples. Vi må også bestemme tab-strukturen (Quarto tabset vs egne sider) før vi går videre.

---

## 2026-05-24 — Fase 1e: JSON-eksport til data/web/

**Gjort:**
- `code/R/2026-05-24_03_eksporter_json.R` leser de tre aggregerte RDS-ene og skriver JSON for OJS-konsum
- Long-format (array av objekter), ISO-datoer, compact (ingen pretty-printing) for å holde filstørrelse nede
- `tiltakstyper.json` ville blitt 852 KB samlet → splittet per målgruppe (kaskaderer i Tab 3 uansett)
- Droppet `prikket`-feltet fra JSON (kun brukt internt foreløpig, ikke i frontend); behold i RDS for senere
- Lagt til `metadata.json` med periode-spenn, antall serier, generert-timestamp

**Filer i data/web/:**
- `oversikt.json` — 14.9 KB (176 rader)
- `hovedgrupper.json` — 154 KB (1320 rader)
- `tiltakstyper_arbeidssokere.json` — 297 KB (2044 rader)
- `tiltakstyper_nedsatt.json` — 476 KB (3096 rader)
- `metadata.json` — < 1 KB

Alle under 500 KB. Brudd-flagget verifisert (4 rader: arbeidssøkere apr-jul 2025).

**Neste:** Fase 2 — Tab 1 (Oversikt): `arbeidsmarkedstiltak.qmd` i app-roten med OJS-fetcher, KPI-bokser og en linjegraf for de to målgruppene.

---

## 2026-05-24 — Fase 1d: aggregering til tre app-tabeller

**Gjort:**
- `code/R/2026-05-24_02_aggreger.R` leser `hovedgruppe_tidsserie.rds` + `undertype_tidsserie.rds` og produserer tre output-tabeller, én per tab i appen
- Filtrert ut "Andre"-målgruppen (kun Arbeidssøkere + Nedsatt arbeidsevne)
- Lagt til `brudd`-flagg for apr–jul 2025 (Arbeidssøkere) — nytt arbeidssøkerregister hos NAV, frontend håndterer demping/skjul senere
- Sanity-sjekk: oversikt = sum av hovedgrupper for alle 176 rader (0 avvik)

**Resultat (data/clean/parsed/):**
- `oversikt_aggregert.{rds,csv}` — 176 rader (2 målgrupper × 88 perioder), 6 KB
- `hovedgruppe_aggregert.{rds,csv}` — 1320 rader (Arbeidssøkere 6 hovedgrupper, Nedsatt arbeidsevne 9), ~50 KB
- `tiltakstype_aggregert.{rds,csv}` — 5140 rader (80 unike serier), ~280 KB

Mars 2026-totaler: 12 496 arbeidssøkere + 66 375 nedsatt arbeidsevne (matcher CLAUDE.md).

**Beslutninger som ble løst av designplanen (ingen ekstra avklaring nødvendig):**
- Q3: format-bruddet 2023 skjult (allerede harmonisert av parser)
- Q4: absolutte tall, ingen indeks
- Indeks/glidende snitt: ikke nå — kan beregnes i OJS hvis nødvendig

**Neste:** Fase 1e — `03_eksporter_json.R` skriver `data/web/{oversikt,hovedgrupper,tiltakstyper}.json` (< 500 KB per fil).

---

## 2026-05-24 — Fase 1c: parser for begge formater (TILT030 + TILT100/110–180)

**Gjort:**
- `code/R/2026-05-24_01_parse_nav.R` håndterer begge formater og slår sammen til ett long-format-skjema `(maalgruppe, hovedgruppe, undertype, periode, antall, prikket)`
- **Nytt format (≥ 2023):** TILT100 → hovedgruppe-tidsserie, TILT110–180 → undertype-tidsserie. Per fil parses tre målgruppe-blokker (Arbeidssøkere, Nedsatt arbeidsevne, Andre)
- **Gammelt format (2019–2022):** TILT030 ark 4a/4b/4c parses; alder-blokker aggregeres opp til måned-nivå. Prikket-flagg propageres
- TILT180-undertyper splittes mellom hovedgruppene "Jobbskaping og egenetablering" og "Tilrettelegging"
- Dedup på (maalgruppe, hovedgruppe, undertype, periode) hvis flere filer dekker samme tidspunkt

**Resultat:** 2012 hovedgruppe-rader + 7476 undertype-rader. Periode 2019-jan – 2026-apr, sammenhengende. Konsistens-avvik 3.1 % (maks 7 deltakere; alle knyttet til prikkede celler).

**Neste:** Fase 1d — `02_aggreger.R` som lager to JSON-klare tabeller (hovedgruppe og undertype) med ev. avledede felter (indeks, glidende snitt, kategorisering).

---

## 2026-05-24 — Fase 1b: nedlasting av NAV TILT-tidsserier

**Gjort:**
- Skrevet `code/R/2026-05-24_00_last_ned.R` — scraper NAV-landingssiden + arkiv 2023/2024/2025 med `rvest`, identifiserer alle TILT100–180 månedlige tidsserie-filer, laster ned det som mangler. Idempotent.
- Lastet ned 36 filer til `data/raw/nav_excel/tidsserie_alder/` (TILT100–180 × 4 år = 2023–2026, pluss eldre TILT030-filer som allerede lå der)
- Komplett datadekning 2019-jan til 2026-apr nå sikret

**Risikoer notert for Fase 1c:**
- Statistikkbrudd april–juli 2025 (nytt arbeidssøkerregister hos NAV) — kan gi missing eller ikke-sammenlignbare verdier
- Formatbrudd 2022→2023 (TILT030 → TILT100) krever mapping
- Dupliserte TILT130-filer fra tidligere kopi-inn — pipeline må deduplisere

**Neste:** Fase 1c — utvide `01_parse_nav.R` til å håndtere både gammelt og nytt format og produsere felles utdata-skjema.

---

## 2026-05-24 — Fase 1a: inventar NAV TILT-filer

**Gjort:**
- Kartlagt alt i `data/raw/nav_excel/` — månedlige tidsserier 2019–2023 (TILT030 + TILT100), Opplæring-tidsserie 2023–apr 2026 (TILT130), månedssnapshots for mars 2026
- Identifisert gap: TILT100 mangler for 2024 og 2025; TILT110/120/140–180 mangler som tidsserier 2023–2025 (kun snapshot for mars 2026)
- Notat: `notater/2026-05-24_inventar_nav_tilt.md`

**Beslutninger:**
- Startår v1: **2019** (pre-2019 har vi kun årsgjennomsnitt for arbeidssøkere)
- Undertype-dekning: **alle hovedgrupper, hele perioden 2019–2026** — krever scraping av historiske TILT-filer fra NAV

**Neste:** Fase 1b — scrape NAV-landingssiden og kartlegge nedlastbare tidsserie-filer (titler + URL-er) før vi laster ned.

---

## 2026-05-24 — Fase 0 fullført, stack byttet til Quarto + OJS + Plot.js

**Gjort:**
- Verifikasjonstest av Shinylive: bundle ble 108 MB → forkastet
- Vurdert alternativer (A–E i `notater/2026-05-24_implementeringsplan.md`), valgt **Quarto + OJS + Plot.js**
- Skrevet `2026-05-24_ojs_test.qmd` — fungerer, render < 2 sek
- Arkivert Shinylive-utkast til `legacy/`
- Oppdatert CLAUDE.md (metodisk beslutning + stack-notat)
- Skrevet full implementeringsplan (Fase 0–6)

**Filer endret:**
- `CLAUDE.md`, `log/todo.md`
- Nye: `2026-05-24_ojs_test.qmd`, `notater/2026-05-23_designplan.md`, `notater/2026-05-24_implementeringsplan.md`
- Arkivert: `legacy/2026-05-23_shinylive_test*`, `legacy/app_shinylive/`

**Neste:** Fase 1a — inventar over NAV TILT-filer (hva har vi, hva mangler).

---

## 2026-05-23 — Prosjekt opprettet

Se `2026-05-23_oppstart.md` for detaljer. Repo opprettet via `/nytt-repo`, pipeline + data kopiert fra `literature-almp/`. Opprinnelig stack: Shinylive.
