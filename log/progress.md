# Fremdriftslogg — arbeidsmarkedstiltak-app

Nyeste øverst. Korte entries — én ved hver naturlig pause, ikke kun ved øktslutt.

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
