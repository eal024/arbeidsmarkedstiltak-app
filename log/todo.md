# TODO — arbeidsmarkedstiltak-app

## Aktivt — Fase 3 (Tab 2 Hovedgruppe)

- [ ] Bestem tab-struktur: Quarto `panel-tabset` vs. egne `.qmd`-filer
- [ ] Small multiples grid via `Plot.plot` med `fy:` facet — én panel per hovedgruppe
- [ ] Målgruppe-radio (Arbeidssøkere / Nedsatt)
- [ ] Sortering: største hovedgruppe øverst-til-venstre, minste nederst
- [ ] Grå base + grønn fremheving siste 12 mnd (Healy-stil)

## Lukket — Fase 2 (Tab 1 Oversikt)

- [x] `arbeidsmarkedstiltak.qmd` i app-roten med KPI-bokser, linjegraf, footer
- [x] Brudd-perioder dempes som stiplet linje
- [x] Lokal render + HTTP-test OK

## Lukket — Fase 1e (JSON-eksport)

- [x] `03_eksporter_json.R` — skriv JSON til `data/web/`
- [x] Sanity: hver fil < 500 KB (oppnådd ved å splitte tiltakstyper per målgruppe + drope prikket-felt)

## Lukket — Fase 1d (aggregering)

- [x] `02_aggreger.R` — tre output-tabeller (oversikt/hovedgruppe/tiltakstype), 2 målgrupper, brudd-flagg apr–jul 2025
- [x] Avledede felter (indeks, glidende snitt): utsatt — beregnes i OJS hvis nødvendig (Q4 sier absolutte tall)
- [x] Brudd-håndtering: `brudd` boolean per rad — frontend velger demping/skjul senere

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
