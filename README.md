# arbeidsmarkedstiltak-app

Interaktiv Shiny-app som viser statistikk over arbeidsmarkedstiltak i NAV. Bygges som **Shinylive** (R/Shiny kompilert til WebAssembly) og embeddes i [Along the Way](https://eirikala.quarto.pub/along-the-way-in-time).

Datakilde: NAV TILT (åpne statistikker). Oppdateres månedlig.

## Struktur

```
arbeidsmarkedstiltak-app/
├── CLAUDE.md              # Prosjektregler og metodiske beslutninger
├── README.md              # Denne filen
├── app/                   # Shinylive-app (app.R + R/moduler)
├── code/
│   ├── R/                 # Data-pipeline (parse → aggreger → clean)
│   └── python/            # (reservert)
├── data/
│   ├── raw/               # NAV TILT Excel — månedlige snapshots (gitignored)
│   └── clean/             # Renset RDS/CSV som appen leser (gitignored)
├── output/
│   ├── tabeller/          # Eksporterte tabeller
│   └── figurer/           # Eksporterte figurer
├── dokumenter/            # Eksterne papers (von Simson 2023 m.fl.)
├── presentasjoner/        # Eventuelle presentasjoner
├── notater/               # Designnotater, ideer, skisser
└── log/                   # Øktlogger for Claude-kontinuitet
```

## Status

**Fase:** Oppstart (2026-05-23)

- Repo opprettet via `/nytt-repo`
- Data og pipeline kopiert fra `literature-almp/`
- Inspirasjon: [andreaskostol.no/ai](https://www.andreaskostol.no/ai/) — tab-navigasjon, sammenligning, datakildereferanser

## Nøkkelfiler

| Formål | Plassering |
|--------|------------|
| Shiny-app | `app/app.R` |
| Data-pipeline | `code/R/01_parse_nav.R` osv. |
| Renset data | `data/clean/` |
| Designnotater | `notater/` |

## Oppdateringsrutine (månedlig)

1. Last ned ny NAV TILT-fil til `data/raw/`
2. `Rscript code/R/01_parse_nav.R`
3. `Rscript code/R/02_aggreger.R`
4. Test appen lokalt: `shiny::runApp("app")`
5. Render Shinylive-bundle: `quarto render`
6. Publiser homepage på nytt: `quarto publish quarto-pub`

## Lisens

Privat. Data følger NAV-statistikkens åpne lisensvilkår.
