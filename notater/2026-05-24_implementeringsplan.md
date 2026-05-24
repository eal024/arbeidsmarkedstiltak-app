# Implementeringsplan — Quarto + OJS + Plot.js

Opprettet: 2026-05-24
Status: Vedtatt — fase 0 startes umiddelbart

Supplerer (erstatter ikke) `2026-05-23_designplan.md`. Designprinsippene og Q1–Q8-beslutningene gjelder uendret; denne planen handler kun om *renderingssjiktet*.

---

## Bakgrunn for teknologi-bytte

Designplanen forutsatte Shinylive (R/Shiny → WASM). Verifikasjonstest 2026-05-24 viste:

- Statisk bundle ≈ **108 MB** (full webR-runtime), første-last 10–60 sek
- All R-logikk vi planlegger trenger ikke å kjøre i nettleseren — den kjøres på PC før publisering

Inspirasjonen [Kostøl](https://www.andreaskostol.no/ai/) bruker Chart.js 4.4.7 + vanilla JS + static JSON — total nedlast <200 KB, last <1 sek.

### Vurderte alternativer

| | Stack | Bundle | Reaktivitet | Forkastet fordi |
|---|---|---|---|---|
| A | **Quarto + OJS + Plot.js** | ~few MB | Innebygget i OJS | — Valgt |
| B | Ren HTML + Chart.js (à la Kostøl) | <200 KB | Manuell DOM | ~1000 linjer JS for hånd |
| C | Behold Shinylive | 108 MB | Shiny reactive | Brukervennlig ventetid, overkill for oppgaven |
| D | Streamlit/Dash + pyodide | tilsvarende C | — | Samme WASM-problem som C |
| E | Highcharter htmlwidget (uten Shiny) | mellom | Ingen | Drill-down blir tungvint |

**A vinner** fordi:
- Quarto er allerede stacken på homepage
- Plot.js har ggplot-aktig estetikk (Healy-vennlig)
- OJS gir reaktivitet uten manuell event-håndtering
- R-pipelinen består uendret; bare nytt JSON-eksportsteg

---

## Faser

### Fase 0 — Verifisering (~1 t)

Bevis at stacken funker før vi commiterer.

- Arkiver Shinylive-tester til `legacy/`
- Lag `2026-05-24_ojs_test.qmd`: én Plot.js-linjegraf + én `Inputs.select`, falske data
- Render lokalt + verifiser i nettleser (mobil senere)
- **Verifiseringskrav:** <2 sek første-last, plotting matcher hjemmesidens grønne aksent

### Fase 1 — Datapipeline + JSON-eksport (2–3 økter)

Største faktiske jobb.

- **1a** Inventory: hvilke NAV TILT-filer trenger vi (2016–2026, månedlig)?
- **1b** `00_last_ned.R` — scrape NAV-landingssiden (URL har versjonshash), last ned alle historiske Excel-er til `data/raw/nav_excel/`
- **1c** Utvid `01_parse_nav.R` — bryt på TILT030 (≤ 2022-12) vs TILT130 (≥ 2023-01), harmoniser til felles skjema `(tiltakskode, maalgruppe, periode, deltakere)`
- **1d** `02_aggreger.R` — to tabeller: (i) hovedgruppe-tidsserie, (ii) undertype-tidsserie; begge målgrupper
- **1e** `03_eksporter_json.R` skriver til `data/web/`:
  - `oversikt.json` — 2 målgrupper × periode (~5 KB)
  - `hovedgrupper.json` — 6+6 × periode (~30 KB)
  - `tiltakstyper.json` — flate poster pr. (målgruppe, hovedgruppe, undertype, periode) (~200–500 KB)

**Beslutningspunkt under 1c:** koder som finnes i ett format men ikke det andre flagges i mapping-CSV; appen viser brutt linje + merknad.

### Fase 2 — Tab 1 (Oversikt) (1–2 økter)

Bygges først for å låse visuelt språk.

- `arbeidsmarkedstiltak.qmd` i app-roten
- OJS fetcher `oversikt.json`
- Påstandstittel + 3 KPI-bokser
- Plot.js-linje: 2 målgrupper, intervall-slider 2016–nå, direkte etiketter
- Datakilde-footer

### Fase 3 — Tab 2 (Hovedgruppe) (1–2 økter)

- Small multiples grid (`Plot.plot` med `fy:` facet), 6 paneler
- Målgruppe-radio (`Inputs.radio`)
- Sortering etter siste verdi
- Grå base + grønn fremheving på siste 12 mnd

### Fase 4 — Tab 3 (Tiltakstype) (1–2 økter)

- Kaskaderende dropdown (målgruppe → hovedgruppe)
- Plot.js linjegraf av undertyper innenfor valgt hovedgruppe
- CSV-eksport (`Inputs.button` + Blob)
- Sidefelt: budsjettpost-info

### Fase 5 — Embed på homepage (1 økt)

- Kopier ferdig `.qmd` til `homepage/posts/arbeidsmarkedstiltak/`
- Navbar-lenke i `homepage/_quarto.yml` (Q8)
- Render hele homepage + publiser til Quarto Pub
- Mobil-test via faktisk URL

### Fase 6 — Månedlig oppdaterings-skript (1 økt)

- `update.sh`: `00 → 01 → 02 → 03 → quarto render homepage/`
- Dokumenter rutinen i CLAUDE.md
- CRON/GitHub Actions: senere

---

## Risiko + mitigering

| Risiko | Mitigering |
|---|---|
| Plot.js ikke ekspressiv nok | Fase 0 verifiserer; ECharts eller D3 som backup |
| NAV pre-2023-filer har inkonsistent skjema | Antar månedlige snapshots har likt TILT030-format; verifiseres i 1a |
| `tiltakstyper.json` for stor for ett fetch | Splitt pr målgruppe; <500 KB/fil er trygt |
| Mobil-rendering av 6-panel grid trang | Re-stack til 1-kolonne under 768px (designplan Q7 sier mobil sekundær) |
| OJS i Quarto Pub vs lokal — diskrepans | Verifiseres i Fase 5 før navbar-bytte |

---

## Med vilje *ikke* med

- Evidens-integrasjon (von Simson) → Q5 sier senere
- Sammenligningsmodus (chips à la Kostøl) → designplan parkerer
- Server-deployment (NAIS) → ikke relevant før appen tar av

---

## Endring til CLAUDE.md (etter Fase 0)

Når Fase 0 er bekreftet, oppdater "Metodiske beslutninger"-tabellen:

| 2026-05-24 | Bytte fra Shinylive til Quarto + OJS + Plot.js | 108 MB statisk bundle vs <200 KB JS — første-last avgjørende for mobil |

Og oppdater arkitektur-diagrammet i CLAUDE.md (`app/app.R` → `arbeidsmarkedstiltak.qmd`).
