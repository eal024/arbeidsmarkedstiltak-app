# TODO — arbeidsmarkedstiltak-app

## Aktivt

- [ ] Splitt `tiltakstyper_nedsatt.json` — over grensen fra oktober-oppdateringen (518 KB, grensen er 500 KB). F.eks. én fil per hovedgruppe
- [ ] `update.sh`: snapshot-sjekken sammenlikner før/etter pipeline; hvis pipelinen er kjørt manuelt først, melder den «ingen endring» og kopierer ikke. Vurder å sammenlikne mot homepage-kopien i stedet
- [ ] `01_parse_nav.R`: regex for `mnd` godtar ikke prefiks uten skilletegn (`202608_`). Harmløst nå, men rett opp

- [ ] Verifiser NAVs faktiske publiseringsdato (krever web-tilgang). Juster `MIN_DAG` i update.sh deretter.
- [ ] Vurder cron-oppsett av update.sh (f.eks. daglig 09:00 fra dag 20 til 5 i påfølgende måned)

## Mulig polish (utsatt)

- [ ] Stack-plot som alternativ visning i Tab 3 (toggle radio)
- [ ] Budsjettkobling (kap. 634) i sidepanel for valgt undertype
- [ ] Mer eksplisitt «utfaset 2022/2023»-merking på panel-tittel i tab 3 (i dag vises bare grå farge)

## Lukket — review-runde 2026-05-26

- [x] Brudd-markering i Tab 2 (Hovedgrupper) — port bridge-logikk fra Tab 1/3
- [x] Lik x-akse på tvers av small multiples (Tab 2 og Tab 3) — eksplisitt `domain` + `ticks: 4`
- [x] Skjul utfasede tiltak i Tab 3 med toggle (default skjult, definert som siste-12-mnd-snitt < 5 % av max)
- [x] KPI-delta i Tab 1 = siste 12 mnd (i stedet for «fra forrige måned»)
- [x] Tab 1: zoom-graf med siste 24 mnd nederst
- [x] Flytt appen ut av posts/ og inn i navbar som «Job Programmes»
- [x] update.sh for månedlig oppdatering (idempotent, trygt utgangspunkt)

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
