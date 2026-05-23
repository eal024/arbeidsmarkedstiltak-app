# Designskisse — arbeidsmarkedstiltak-app

Opprettet: 2026-05-23
Status: Utkast

---

## Mål

Interaktiv webapp som lar bruker utforske NAV-tiltaksstatistikk. Skal embeddes i hjemmesiden via Shinylive.

## Inspirasjonskilde

[andreaskostol.no/ai](https://www.andreaskostol.no/ai/) — AI Exposure Explorer (BI). Hva vi tar med:

- Tab-navigasjon (3 tabs)
- "+ Sammenlign"-funksjon — flere tiltak side-om-side
- CSV-eksport
- Datakilde-attribusjon nederst
- Minimalistisk typografi, ingen overflod av farger

## Skissert struktur

### Tab 1: Oversikt
- Bar chart over hovedgrupper for valgt målgruppe
- Velger: Målgruppe (Arbeidssøkere / Nedsatt arbeidsevne / Begge)
- Toggle: Måned / Tidsserie
- KPI-bokser øverst: Totalt antall, %-endring siden forrige måned, %-endring siden 2019

### Tab 2: Tiltakstype
- Drill-down på enkelttiltak
- For valgt tiltak: tidsutvikling (linjegraf), budsjettkobling (kap. 634), evidens (von Simson 2023)

### Tab 3: Sammenlign
- Velg 2–4 tiltak fra dropdown
- Plot side-om-side: tidsutvikling, deltakere, effektestimat hvis tilgjengelig

## Data som brukes

| Datasett | Fil | Kilde |
|---|---|---|
| Hovedgrupper mars 2026 (arbeidssøkere) | `parsed/2026-05-11_arbeidssokere_hovedgruppe_mars2026.csv` | NAV TILT |
| Undertype-aggregat (arbeidssøkere) | `parsed/2026-05-11_arbeidssokere_undertype_aggregert_mars2026.csv` | NAV TILT |
| Budsjettmapping (arbeidssøkere) | `parsed/2026-05-11_arbeidssokere_budsjett_mapping.csv` | Kap. 634 |
| VGS-tidsserie 2019–2026 | `parsed/2026-05-12_vgs_arbeidssokere_2019_2026_samlet.csv` | NAV (kombinert format-brudd) |
| Tiltakskode-mapping | `tiltakskode_kategorier.csv` | Manuell |

Mangler fortsatt: tidsserier for **alle** tiltak (ikke bare VGS-arbeidssøkere), nedsatt-undertyper.

## Åpne spørsmål

- Skal tidsserier vises som indeks (1 = referansemåned) eller absolutte tall? Forskjellig grupper varierer mye i nivå.
- Hvordan håndtere TILT-formatbruddet 2023? Egen merknad? To paneler (pre/post)?
- Skal evidens-info fra von Simson 2023 vises som farge på baren, tooltip, eller egen seksjon?

## Neste steg

1. Avklare tabs og hvilke tre spørsmål appen skal svare på
2. Skrive minimal app.R som demonstrerer Shinylive-bundlet kjører lokalt og rendres til HTML
3. Lage en testside i homepage-repoet som embedder Shinylive-bundlet
