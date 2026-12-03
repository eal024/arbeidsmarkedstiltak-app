# CLAUDE.md — arbeidsmarkedstiltak-app

> Prosjektets institusjonelle hukommelse. Globale regler (kodestil, språk, git) arves fra `~/.claude/CLAUDE.md` og dupliseres ikke her.

---

## Oppstart av ny økt

1. Les denne filen (CLAUDE.md)
2. Les siste entry i `log/progress.md` — hvor slapp vi
3. Formuler målet for økten
4. Spør om noe er uklart

## Loggrutine — fordi økter blir avbrutt (mobil)

Brukeren jobber ofte fra mobil og blir avbrutt. For at neste økt skal gjenopptas trivielt:

- **Mikro-commit** ved naturlige stoppunkter (etter hver delfase: 1a, 1b, ...), ikke vent til hele fasen er ferdig
- **Kort entry i `log/progress.md`** ved hver pause, ikke kun ved øktslutt — én linje holder: "Avbrutt midt i 1b — har lastet ned 2024, mangler 2016–2023"
- **Hold `log/todo.md` synkronisert** — kryss av fortløpende
- Ved tegn til avbrudd (kort melding, "må gå"): foreslå commit + logg før vi slutter

---

## Prosjektoversikt

Interaktiv webapp som viser statistikk over arbeidsmarkedstiltak i NAV. Bygget i R/Shiny, kompilert til WebAssembly via **Shinylive** og embeddes i den personlige hjemmesiden (`homepage/`, Quarto Pub). Erstatter ikke de eksisterende statiske trefigurene — den **utvider** dem med tidsutvikling og sammenligning på tvers av tiltak.

### Målgruppe

- Eirik (primær bruker)
- Bredere publikum (forskere, journalister, NAV-ansatte, allmennhet)

### Datakilder

- **NAV TILT-statistikk** (åpne data fra nav.no) — månedlig
- Tiltakskategorier og mapping mot statsbudsjettets kap. 634
- Effektestimater fra von Simson (2023) for utvalgte tiltak

Datadekning: Begge målgrupper — nedsatt arbeidsevne (~66 000 deltakere) og ordinære arbeidssøkere (~12 500 deltakere).

### Oppdateringsfrekvens

Månedlig. Når NAV publiserer ny TILT-fil:
1. Last ned til `data/raw/`
2. Kjør `code/R/01_parse_nav.R` → `02_aggreger.R`
3. Resultat skrives til `data/clean/`
4. Shinylive-bundlet regenereres
5. Render og publiser hjemmesiden på nytt

---

## Arkitektur

```
data/raw/        NAV TILT Excel (én fil per måned)
   ↓ code/R/01_parse_nav.R → 02_aggreger.R → 03_eksporter_json.R
data/clean/      RDS/CSV — én tidsserie per tiltakstype × målgruppe
data/web/        JSON-eksport for OJS (oversikt, hovedgrupper, tiltakstyper)
   ↓ arbeidsmarkedstiltak.qmd (OJS + Plot.js) leser herfra
   ↓ quarto render
output/          Statisk HTML embeddet i Quarto-side
   ↓ kopier til homepage/posts/ eller dedikert side
```

### Hvorfor Quarto + OJS + Plot.js (ikke Shinylive eller server-Shiny)?

- Statisk hosting via Quarto Pub — ingen serverkostnad
- Total nedlast få MB (vs. 108 MB for Shinylive-bundlet) — instant første-last
- All R-logikk kjøres lokalt før publisering; bare ferdig JSON sendes til klient
- OJS gir reaktivitet uten manuell event-håndtering
- Stack matcher allerede hjemmesiden (Quarto)

---

## Designprinsipper

Inspirasjon: [andreaskostol.no/ai](https://www.andreaskostol.no/ai/) — tab-navigasjon, sammenligningsfunksjon, datakilde-attribusjon, minimalistisk typografi.

- **Design før kode.** Hvilke spørsmål skal appen svare på? Hver tab skal ha klar lesningsretning.
- **Resultatløse beslutninger først.** Layout, filtre og navigasjon avklares før vi feiltunet plot.
- **Tematisk koherens med hjemmesiden.** Lux-tema, grønne lenker (#1a6b4a), nesten-svart brødtekst.

---

## Metodiske beslutninger

| Dato | Beslutning | Begrunnelse |
|------|------------|-------------|
| 2026-05-23 | Shinylive (WebAssembly) framfor server-Shiny | Statisk hosting via Quarto Pub matcher eksisterende stack |
| 2026-05-23 | Data + pipeline kopieres inn (ikke symlink mot literature-almp) | App-repo er selvstendig; månedlig oppdatering blir trygt |
| 2026-05-23 | Mars 2026 er startsnapshot | Dekker begge målgrupper, koblet til kap. 634 og von Simson 2023 |
| 2026-05-24 | Bytte fra Shinylive til Quarto + OJS + Plot.js | Verifikasjonstest viste 108 MB statisk bundle vs <2 MB for OJS — første-last avgjørende. R kjøres lokalt før publisering, kun JSON sendes til klient. Se `notater/2026-05-24_implementeringsplan.md`. |

---

## Forkastede analyser / valg

- **Server-Shiny via NAIS:** Vurdert, men overkill for målgruppe + dataomfang. Statisk er nok.
- **Dash/Streamlit (Python):** Bryter med R-stacken; ingen fordel for denne oppgaven.

---

## Nøkkelfiler

| Formål | Plassering |
|--------|------------|
| Hovedside (OJS + Plot.js) | `arbeidsmarkedstiltak.qmd` (planlagt — i app-roten) |
| Data-pipeline | `code/R/00_last_ned.R`, `01_parse_nav.R`, `02_aggreger.R`, `03_eksporter_json.R` |
| Renset data (R-internt) | `data/clean/` |
| JSON-eksport (input til OJS) | `data/web/` |
| Tiltakskode-mapping | `data/clean/tiltakskode_kategorier.csv` |
| Arkivert Shinylive-utkast | `legacy/2026-05-23_shinylive_test*` |

---

## Variabeldefinisjoner

| Variabel | Definisjon | Kilde |
|----------|------------|-------|
| `tiltakskode` | NAV-kode for tiltakstype | NAV TILT |
| `tiltakstype` | Menneskelesbar navn | NAV TILT |
| `maalgruppe` | Nedsatt arbeidsevne / Ordinære arbeidssøkere | NAV TILT |
| `deltakere` | Antall deltakere ved måned-slutt | NAV TILT |
| `periode` | Måned, format YYYY-MM-01 | Normalisert via `lubridate::floor_date()` |
| `budsjettpost` | Kap. 634 post-tilknytning | Manuell mapping |

---

## Utvalgsbegrensninger

Hele tiltaksporteføljen for begge målgrupper. Ingen ekskludering. Tidsdimensjonen begrenses av at NAV endret format i 2023 (TILT030 → TILT130) — pre-2023-serier kan ha brudd som må flagges i appen.

---

## Notater til Claude

- **Erfaring fra literature-almp (les denne):** NAV/SSB/Norges Bank bruker `dato = 1. i måneden`. Andre kilder (EIA o.l.) bruker 15. Normaliser alltid med `lubridate::floor_date(., "month")` før merge — ellers blir det 100 % NA i én kolonne, ofte usynlig uten `summary()`.
- **NAV HL100-URL har versjonshash som byttes ved hver oppdatering** — ikke hardkod nedlastings-URL i scripts.
- **TILT-formatbruddet 2023:** TILT030 → TILT130. Alder × målgruppe ble slått sammen. Sjekk format før parsing.
- **Stack er nå Quarto + OJS + Plot.js:** R kjøres lokalt, JSON eksporteres til `data/web/`, OJS i `.qmd` leser herfra. Pakkestørrelse i klienten er ikke et issue lenger — men hold JSON-filene < 500 KB hver.

---

## Status

**Fase:** Appen er live (tre faner) på https://eirikala.quarto.pub/along-the-way-in-time/arbeidsmarkedstiltak/ og er i månedlig drift. Data t.o.m. oktober 2026 (oppdatert 2026-12-01).

Neste steg: månedlig oppdatering når NAV publiserer nye tall. Åpne punkter står i `log/todo.md` — først splitting av `tiltakstyper_nedsatt.json`, som er over 500 KB.
