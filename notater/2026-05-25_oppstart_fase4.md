# Oppstart Fase 4 — Tab 3 (Tiltakstype)

Bruk denne fila som første-prompt neste gang vi åpner repoet.

---

## Hvor vi slapp

- Fase 0–3 ferdig og publisert: https://eirikala.quarto.pub/along-the-way-in-time/posts/2026-05-24_arbeidsmarkedstiltak/
- Datapipelinen er komplett (`code/R/2026-05-24_00`–`03_*.R`)
- App-fila `arbeidsmarkedstiltak.qmd` har to fungerende tabs: Oversikt + Hovedgrupper
- JSON-data ligger i `data/web/` og er kopiert inn i `homepage/posts/2026-05-24_arbeidsmarkedstiltak/data/web/`

## Mål for Fase 4

Bygge **Tab 3 — Tiltakstype**: drill-down på enkelttiltak innenfor en hovedgruppe.

### Krav (fra implementeringsplanen)

- Kaskaderende dropdown: målgruppe → hovedgruppe → undertyper
- Lazy-loading av `tiltakstyper_arbeidssokere.json` ELLER `tiltakstyper_nedsatt.json` (vi splittet for å holde under 500 KB)
- Hovedfigur: linjegraf av undertyper innen valgt hovedgruppe
- CSV-eksport (Inputs.button + Blob)
- Brudd-håndtering: stiplet linje også for arbeidssøker-undertyper apr–jul 2025

## Åpen designbeslutning — start med å avklare

**Stack-plot vs small multiples for undertyper?**

| | Stack-plot | Small multiples |
|---|---|---|
| Spørsmål figuren svarer på | Hvordan er sammensetningen, og endrer den seg? | Hvilket nivå har hver undertype? |
| Healy/designplanen | "Mindre ærlig" — areal er vanskelig å sammenligne | "Mer ærlig" — primary recommendation |
| Antall serier (1–10 typisk) | Funker bra | Funker bra |
| Total nivå over tid | Synlig som topp | Ikke synlig (må vises egen) |

Designplanen lener mot small multiples. Vurder.

## Konkret oppstart

1. Les denne fila + `notater/2026-05-23_designplan.md` § Tab 3
2. Bekreft beslutning om stack vs multiples
3. Bygg dropdown-logikken først (kaskade fungerer før plot)
4. Bygg plot etter at dropdown gir riktig undertype-utvalg
5. Legg til CSV-knapp som siste polering

## Forventede friksjonspunkter

- **Lazy-loading**: OJS evaluerer celler reactive. Trigger på målgruppe-endring må re-fetche JSON. Sannsynligvis via `Promise` returnert fra cellen som tar `viewof tt_maalgruppe` som input
- **Tz-fellen** vi fant i Fase 2 gjelder også her — bruk `unike_perioder`-indeks for dato-aritmetikk, ikke `d3.timeMonth.offset` direkte
- **CSV-eksport** i OJS: bruk `htl.html<a download="...">` med Blob URL — kjent mønster

## Publiseringsrutine når Fase 4 er ferdig

1. Render i app-repo: `quarto render arbeidsmarkedstiltak.qmd`
2. Kopier qmd + data/web/* til `homepage/posts/2026-05-24_arbeidsmarkedstiltak/`
3. Publiser: `cd ~/Documents/homepage && quarto publish quarto-pub --no-prompt --no-browser`
4. Commit i begge repoer
