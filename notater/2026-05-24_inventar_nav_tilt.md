# Inventar NAV TILT-filer (Fase 1a)

Opprettet: 2026-05-24
Formål: Kartlegge hva vi har i `data/raw/nav_excel/` og hvilke gap vi må tette i Fase 1b før vi kan bygge tidsserier 2016–2026.

---

## Hva vi har

### Tidsserier (månedlig) — `data/raw/nav_excel/tidsserie_alder/`

| Fil | Periode | Format | Innhold | Målgrupper |
|---|---|---|---|---|
| `201912_TILT010_tiltak_tidsserie_maaned.xlsx` | jan–des 2019 | Gammel | Tiltak uten alder | Samlet |
| `201912_TILT030_tiltak_og_alder_tidsserie_maaned.xlsx` | jan–des 2019 | Gammel | Tiltak + alder | 4a Arbeidssøkere / 4b Nedsatt / 4c Andre |
| `202012_TILT030_…` | jan–des 2020 | Gammel | Som over | Begge |
| `202112_TILT030_…` | jan–des 2021 | Gammel | Som over | Begge |
| `202212_TILT030_…` | jan–des 2022 | Gammel | Som over | Begge |
| `202312_TILT100_hovedgruppe_demografi_…` | jan–des 2023 | Nytt | **Kun hovedgruppe** | Begge |
| `202312_TILT130_opplaring_demografi_…` | jan–des 2023 | Nytt | **Kun undertyper i Opplæring** | Begge |
| `202412_TILT130_…` | jan–des 2024 | Nytt | Kun Opplæring | Begge |
| `202512_TILT130_…` | jan–des 2025 | Nytt | Kun Opplæring | Begge |
| `2026-04_TILT130_demografi_…` | jan–apr 2026 | Nytt | Kun Opplæring | Begge |

### Snapshots — `data/raw/nav_excel/`

| Fil | Periode | Innhold |
|---|---|---|
| `tilt100.xlsx` | jan–feb 2026 | Hovedgrupper (feb-publisering) |
| `tilt100_202603.xlsx` | jan–mars 2026 | Hovedgrupper (mars-publisering) |
| `tilt110_202603.xlsx` | jan–mars 2026 | Lønnstilskudd — undertyper |
| `tilt120_202603.xlsx` | jan–mars 2026 | Arbeidspraksis — undertyper |
| `tilt130.xlsx`, `tilt130_202603.xlsx` | jan–feb / jan–mars 2026 | Opplæring — undertyper |
| `tilt140_…` til `tilt180_…` | jan–mars 2026 | Oppfølging, Avklaring, AR, Tilrettelagt arbeid, Jobbskaping |

### Aggregerte historiske data

| Fil | Periode | Innhold |
|---|---|---|
| `tabell11_arbeidssokere_tiltak_alder_aarsgjennomsnitt_1993-2025.xlsx` | 1993–2025 | **Årsgjennomsnitt**, kun ordinære arbeidssøkere, alder-fordelt |

---

## Gap-analyse mot Fase 1-mål (månedlig 2016–2026, begge målgrupper, hovedgruppe + undertype)

### Hovedgruppe-tidsserie

| Periode | Status | Kilde |
|---|---|---|
| 2016-jan – 2018-des | **Mangler** | Ingen månedlige filer; kun årsgjennomsnitt i tabell11 (kun arbeidssøkere) |
| 2019-jan – 2022-des | OK (utledet) | TILT030 ark 4a/4b — aggregeres opp fra undertyper til hovedgruppe |
| 2023-jan – 2023-des | OK (direkte) | TILT100 hovedgruppe-tidsserie |
| 2024-jan – 2025-des | **Mangler** | Vi har ikke TILT100 for 2024 og 2025 — bare TILT130 |
| 2026-jan – 2026-mars | OK | `tilt100_202603.xlsx` snapshot |

### Undertype-tidsserie

| Periode | Hovedgrupper med data | Hovedgrupper uten data |
|---|---|---|
| 2019–2022 | Alle 8 hovedgrupper (TILT030 ark 4a/4b) | — |
| 2023–2026 | **Kun Opplæring** (TILT130-tidsserie) | Lønnstilskudd, Arbeidspraksis, Oppfølging, Avklaring, AR, Tilrettelagt arbeid, Jobbskaping/egenetablering |
| 2026-mars | Alle 8 (snapshot `tilt110_…`–`tilt180_…`) | — |

---

## Hva må skaffes i Fase 1b

Prioritert rekkefølge:

1. **TILT100 for 2024 og 2025** — gir sammenhengende hovedgruppe-tidsserie 2019–2026 (med formatbrudd i 2023).
   - Antagelse: NAV publiserer årsversjoner `202412_TILT100_…` og `202512_TILT100_…` på samme måte som de gjorde for 2023. Må sjekkes mot NAV-landingssiden.

2. **Tidsserier for TILT110, TILT120, TILT140, TILT150, TILT160, TILT170, TILT180 (2023–2025)** — gir komplett undertype-historikk i nytt format.
   - Antagelse: usikkert om disse finnes som månedlige tidsserier eller bare som månedlige snapshots. Sjekkes mot NAV.

3. **Månedssnapshots for 2016–2018** — for å forlenge hovedgruppe-tidsserien bakover.
   - Antagelse: NAV har trolig arkiv av månedlige snapshots, men ikke nødvendigvis i kjørbart format. Lavere prioritet — 2019 er en akseptabel startgrense for v1.

Lav prioritet / valgfritt:

4. **April–mai 2026 snapshots** — `tilt100_202604.xlsx` osv. Vi har TILT130 t.o.m. april, men ikke de andre. Trenger neste NAV-publisering.

---

## Avhengigheter / nedstrøms beslutninger

- **Brudd 2022→2023 (TILT030 → TILT100):** Undertype-strukturen endret seg. Mapping må verifiseres i Fase 1c (parse-steget).
- **Hvis vi ikke får tak i TILT100 for 2024/2025:** Vi kan utlede hovedgruppe-tall fra TILT130 (Opplæring) + andre kilder, men det blir ufullstendig. Realistisk faller "hovedgruppe-tidsserie" tilbake til 2019–2023 + 2026, med 2024–2025 som gap.
- **v1-grense:** Vurder å sette startår til **2019** (eller **2023** for nytt format) for v1, og dokumentere gap-en eksplisitt i appen. Pre-2019 har vi uansett kun årsgjennomsnitt for arbeidssøkere — ikke nok for to-målgruppe-design.

---

## Beslutninger (2026-05-24)

- **Startår v1: 2019.** Pre-2019 droppes; 2016–2018 har vi uansett kun årsgjennomsnitt for arbeidssøkere.
- **Undertype-dekning: alle hovedgrupper, hele perioden 2019–2026.** Krever scraping av TILT110, 120, 140–180 fra NAV-arkivet for 2023–2025.

## Fase 1b — utført (2026-05-24)

`code/R/2026-05-24_00_last_ned.R` scraper landingssiden og arkiv-sidene for 2023, 2024, 2025, og laster ned alle TILT100–TILT180 månedlige tidsserier (idempotent — hopper over filer som finnes lokalt). Totalt 36 filer matchet, 36 lastet ned/verifisert.

### Datadekning etter Fase 1b

| Periode | Format | Filer (alle i `data/raw/nav_excel/tidsserie_alder/`) |
|---|---|---|
| jan 2019 – des 2022 | TILT030 (gammelt) | `2019.12_TILT030_…` til `202212_TILT030_…` (ark 4a/4b) |
| jan 2023 – des 2023 | TILT100/110–180 | `202312_TILT100 …` + `202312_TILT110 …` … `202312_TILT180 …` |
| jan 2024 – des 2024 | TILT100/110–180 | `202412_TILT100 …` … `202412_TILT180 …` |
| jan 2025 – des 2025 | TILT100/110–180 | `202512_TILT100 …` … `202512_TILT180 …` |
| jan 2026 – apr 2026 | TILT100/110–180 | `2026.04_TILT100 …` … `2026.04_TILT180 …` |

### Kjente risikoer — flagges for Fase 1c

- **Statistikkbrudd april–juli 2025:** NAV innførte nytt arbeidssøkerregister. Verdier kan være missing eller ikke-sammenlignbare i denne perioden. Må verifiseres ved parsing.
- **Formatbrudd 2022→2023 (TILT030 → TILT100):** Undertype-strukturen endret seg. Mapping må bygges i Fase 1c.
- **Dupliserte filer for 2023/2024/2025 TILT130:** Vi hadde gamle versjoner med understrek-navngivning fra tidligere kopi-inn fra `literature-almp/`. De nye NAV-genererte filene (med mellomrom og store bokstaver) lever side om side. Pipeline-koden i 1c bør deduplisere på (år, TILT-kode) og foretrekke ett mønster (forslag: nyeste filer med kanonisk NAV-navn).

## Neste — Fase 1c

- [ ] Utvid `01_parse_nav.R` til å håndtere både TILT030 (≤ 2022-12) og TILT100/110–180 (≥ 2023-01)
- [ ] Bygg felles utdata-skjema `(maalgruppe, hovedgruppe, undertype, periode, antall, prikket)`
- [ ] Mapping-CSV `tiltakskode_mapping.csv` — flagg koder som finnes i ett format men ikke det andre
- [ ] Verifiser at april–juli 2025 er sammenhengende (eller dokumenter brudd)
