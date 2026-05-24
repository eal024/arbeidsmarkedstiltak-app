# TODO — arbeidsmarkedstiltak-app

## Aktivt — Fase 2 (Tab 1 Oversikt)

- [ ] `arbeidsmarkedstiltak.qmd` i app-roten — Quarto-side med OJS-celler
- [ ] OJS fetcher `data/web/oversikt.json` + `metadata.json`
- [ ] Påstandstittel + 3 KPI-bokser (deltakere arbeidssøkere, nedsatt, total)
- [ ] Plot.js-linje: 2 målgrupper, hele tidsspennet 2019–2026, brudd-perioder dempes
- [ ] Datakilde-footer (NAV TILT, sist oppdatert fra metadata)
- [ ] Verifiser i nettleser at lasting < 2 sek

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
