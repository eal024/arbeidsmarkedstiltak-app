# TODO — arbeidsmarkedstiltak-app

## Oppstart (mai 2026)

- [ ] Verifiser at `shiny::runApp("app")` fungerer lokalt
- [ ] Installer `quarto-shinylive`-extension og test render
- [ ] Skriv `_quarto.yml` for Shinylive-bundlet
- [ ] Avklare tab-struktur: hvilke tre spørsmål skal appen svare på?
- [ ] Embed-test mot homepage — lag en testside i `homepage/posts/` som inkluderer Shinylive-bundlet
- [ ] Når embed er klart: legg lenke til appen på navbar i homepage (`_quarto.yml`), ikke som vanlig post

## Systemavhengigheter

- [ ] Installer `libarchive-dev` (`sudo apt install libarchive-dev`) — kreves av R-pakken `archive`, som er dep for `shinylive`

## Datapipeline

- [ ] Utvid pipeline til å gi tidsserier for **alle** tiltak (ikke bare VGS-arbeidssøkere)
- [ ] Tidsserie for nedsatt arbeidsevne (i dag finnes bare mars 2026-snapshot)
- [ ] Håndter TILT-formatbruddet 2023 (TILT030 → TILT130) eksplisitt
- [ ] Lag månedlig oppdateringsskript som henter ny NAV-fil og kjører pipeline ende-til-ende

## Design

- [ ] Bestem: tidsserier som indeks (1 = referansemåned) eller absolutte tall?
- [ ] Hvordan vise evidens fra von Simson 2023 — farge, tooltip, eller egen panel?
- [ ] Eksport-knapp (CSV) per tab
- [ ] Mobil-respons (Shinylive kan være tungt på mobil — test)
