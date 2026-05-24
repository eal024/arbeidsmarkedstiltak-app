# TODO — arbeidsmarkedstiltak-app

## Aktivt — Fase 1c (parsing)

- [ ] Utvid `01_parse_nav.R` — bryt på TILT030 (≤ 2022-12) vs TILT100/110–180 (≥ 2023-01)
- [ ] Harmoniser til felles skjema `(maalgruppe, hovedgruppe, undertype, periode, antall, prikket)`
- [ ] Mapping-CSV for koder som finnes i ett format men ikke det andre — flagg som brutt linje i appen
- [ ] Verifiser at april–juli 2025 ikke er brutt (NAV byttet arbeidssøkerregister da)
- [ ] Dedupliser 2023/2024/2025 TILT130-filer (gamle understrek-navn vs nye NAV-navn)

## Fase 1d–1e (aggregering + JSON-eksport)

- [ ] `02_aggreger.R` — to tabeller: hovedgruppe-tidsserie + undertype-tidsserie, begge målgrupper
- [ ] `03_eksporter_json.R` — skriv `oversikt.json`, `hovedgrupper.json`, `tiltakstyper.json` til `data/web/`

## Fase 2–6 (app + embed)

- [ ] Tab 1 Oversikt: `arbeidsmarkedstiltak.qmd` med OJS, 2 målgrupper × tid, KPI-bokser
- [ ] Tab 2 Hovedgruppe: small multiples (Plot.plot facet)
- [ ] Tab 3 Tiltakstype: kaskaderende dropdown, CSV-eksport
- [ ] Embed på homepage + navbar-lenke (`homepage/_quarto.yml`)
- [ ] Månedlig oppdateringsskript `update.sh`

## Design (åpne)

- [ ] Bestem: tidsserier som indeks (1 = referansemåned) eller absolutte tall?
- [ ] Hvordan vise evidens fra von Simson 2023 — farge, tooltip, eller egen panel?
- [ ] Mobil-respons — re-stack til 1-kolonne under 768px
