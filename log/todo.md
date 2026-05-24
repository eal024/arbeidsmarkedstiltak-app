# TODO — arbeidsmarkedstiltak-app

## Aktivt — Fase 1b (datainnhenting)

- [ ] Scrape NAV-landingssiden og list alle tilgjengelige TILT-tidsserie-filer 2019–2026 (titler + URL-er)
- [ ] Verifiser tilgjengelighet av TILT100 for 2024 og 2025
- [ ] Verifiser tilgjengelighet av TILT110, TILT120, TILT140–TILT180 som tidsserier 2023–2025
- [ ] Hvis tidsserier mangler: fallback-plan med månedssnapshots
- [ ] Skriv `00_last_ned.R` som henter alle identifiserte filer til `data/raw/nav_excel/`

## Fase 1c–1e (parsing + JSON-eksport)

- [ ] Utvid `01_parse_nav.R` — bryt på TILT030 (≤ 2022-12) vs TILT100/130-serien (≥ 2023-01)
- [ ] Harmoniser til felles skjema `(tiltakskode, maalgruppe, periode, deltakere)`
- [ ] Mapping-CSV for koder som finnes i ett format men ikke det andre — flagg som brutt linje i appen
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
