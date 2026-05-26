# TODO — arbeidsmarkedstiltak-app

## Aktivt — publisering Fase 4

- [ ] Kopier `arbeidsmarkedstiltak.qmd` + `data/web/*` til `homepage/posts/2026-05-24_arbeidsmarkedstiltak/`
- [ ] Publiser: `cd ~/Documents/homepage && quarto publish quarto-pub --no-prompt --no-browser`
- [ ] Vurder å legge appen i navbar (Q8)

## Mulig polish (utsatt)

- [ ] Tick-granularitet på små-paneler: enkelte Plot.plot-paneler i Tab 2 og Tab 3 viser 3-måneders ticks i stedet for år (Plot velger auto basert på bredde). Vurder eksplisitt `ticks: 4` eller `interval: d3.timeYear`.
- [ ] Stack-plot som alternativ visning i Tab 3 (toggle radio)
- [ ] Budsjettkobling (kap. 634) i sidepanel for valgt undertype

## Lukket — Fase 4 (Tab 3 Tiltakstype)

- [x] Kaskaderende dropdown: målgruppe (radio) → hovedgruppe (select)
- [x] Lazy-load `tiltakstyper_arbeidssokere.json` / `tiltakstyper_nedsatt.json` via reactive `FileAttachment` på målgruppe-valg
- [x] Small multiples (valgt over stack — designplan-anbefaling)
- [x] Sortering: aktive først (siste verdi descending), utfasede sist (max historisk)
- [x] Utfasede tiltak markert med grå verdi i tittelen
- [x] CSV-eksport via Blob + download-lenke (æøå-renset filnavn)
- [x] Brudd-håndtering: stiplet linje apr–jul 2025 for arbeidssøker-undertyper

## Lukket — Fase 3 (Tab 2 Hovedgruppe)

- [x] Quarto `panel-tabset` valgt (én side med tabs, ikke flere filer)
- [x] Small multiples per hovedgruppe via separate Plot.plot i CSS grid
- [x] Målgruppe-radio (default Nedsatt arbeidsevne)
- [x] Sortering descending etter siste verdi
- [x] Grå base + grønn siste 12 mnd
- [x] Embed på homepage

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
