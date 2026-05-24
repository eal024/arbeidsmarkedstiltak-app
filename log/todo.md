# TODO — arbeidsmarkedstiltak-app

## Aktivt — Fase 1d (aggregering)

- [ ] `02_aggreger.R` — bygg de tre output-tabellene som matcher implementeringsplanen:
      - oversikt: 2 målgrupper × periode (KPI + linjegraf for Tab 1)
      - hovedgrupper: 6+6 hovedgrupper × periode (small multiples for Tab 2)
      - tiltakstyper: flat per (målgruppe, hovedgruppe, undertype, periode) (Tab 3)
- [ ] Vurder avledede felter: indeks (1 = referansemåned), glidende snitt
- [ ] Bestem håndtering av april–juli 2025-bruddet (skjul, dempet farge, merknad-flagg?)

## Fase 1e (JSON-eksport)

- [ ] `03_eksporter_json.R` — skriv `oversikt.json`, `hovedgrupper.json`, `tiltakstyper.json` til `data/web/`
- [ ] Sanity: hver fil < 500 KB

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
