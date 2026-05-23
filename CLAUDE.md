# CLAUDE.md — arbeidsmarkedstiltak-app

> Prosjektets institusjonelle hukommelse. Globale regler (kodestil, språk, git) arves fra `~/.claude/CLAUDE.md` og dupliseres ikke her.

---

## Oppstart av ny økt

1. Les denne filen (CLAUDE.md)
2. Les siste fil i `log/` — hvor slapp vi
3. Formuler målet for økten
4. Spør om noe er uklart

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
   ↓ code/R/01_parse_nav.R
data/clean/      RDS/CSV — én tidsserie per tiltakstype × målgruppe
   ↓ app/app.R leser herfra (bundlet med Shinylive)
app/             Shiny-app (UI + server + helpers)
   ↓ quarto render
output/          Shinylive-HTML embeddet i Quarto-side
   ↓ kopier til homepage/posts/ eller dedikert side
```

### Hvorfor Shinylive (ikke server-Shiny eller NAIS)?

- Statisk hosting via Quarto Pub — ingen serverkostnad
- Hele dataen pakkes med (~MB-skala, holder fint)
- Samme R-kode kan migreres til NAIS senere uten omskrivning hvis behov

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

---

## Forkastede analyser / valg

- **Server-Shiny via NAIS:** Vurdert, men overkill for målgruppe + dataomfang. Statisk er nok.
- **Dash/Streamlit (Python):** Bryter med R-stacken; ingen fordel for denne oppgaven.

---

## Nøkkelfiler

| Formål | Plassering |
|--------|------------|
| Shiny-app | `app/app.R` |
| UI-moduler | `app/R/` (planlagt) |
| Data-pipeline | `code/R/01_parse_nav.R`, `02_aggreger.R`, ... |
| Renset data (input til app) | `data/clean/` |
| Tiltakskode-mapping | `data/clean/tiltakskode_kategorier.csv` |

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
- **Shinylive-bundles:** Hele R-pakker som `dplyr`, `ggplot2` lastes i klient. Hold pakkebruk minimal og prefer base R/data.table der mulig.

---

## Status

**Fase:** Oppstart (2026-05-23)

Repo opprettet. Pipeline og data fra `literature-almp` kopieres inn. Neste steg: minimal Shinylive-app som leser én tiltakstype og viser tidsutvikling — så bygger vi tab-strukturen.
