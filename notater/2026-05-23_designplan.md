# Designplan — arbeidsmarkedstiltak-app

Opprettet: 2026-05-23
Status: Til avklaring med bruker

Erstatter ikke `2026-05-23_design_skisse.md` (som var første utkast) — supplerer den med en strukturert plan basert på utdypet input fra bruker.

---

## 1. Strukturert input fra bruker

Hva brukeren har gitt meg, organisert:

### A. Statistikk-mål
- Vis **utvikling over tid** (tidsserier, ikke bare snapshots)
- Følg **NAVs naturlige kategorier og hierarki** — ikke konstruer egne grupperinger
- Det er en **avveining mellom detalj og oversikt** — brukeren vil ha hjelp til å vurdere

### B. Estetikk og design
- Figurer, farger og design må være **estetisk pent**
- Følg prinsipper fra **presentasjon-skill** (`commands/presentasjon/prinsipper.md`)
- Følg **Kieran Healys** visualiseringsprinsipper

### C. Teknologi
- **Highcharter** for interaktive grafer (`highcharter`-pakken i R, wrapper rundt highcharts.js)

### D. Prosess
- Planlegg først — ikke kode før vi er enige om struktur

---

## 2. Designproblemet — detalj vs. oversikt

### NAVs hierarki (slik TILT-statistikken er strukturert)

```
Målgruppe (2)            ← Mest aggregert
  └─ Hovedgruppe (~6)
       └─ Undertype/tiltakstype (mange)
            └─ Spesifikt tiltak / tiltakskode (mange)
```

| Nivå | Antall kategorier | Egnethet for tidsserie |
|---|---|---|
| Målgruppe | 2 | 2 linjer — meget oversiktlig |
| Hovedgruppe (pr. målgruppe) | 6–7 | Egnet som small multiples (én panel pr. gruppe) |
| Undertype | 20–30+ | For mange for én figur — krever drill-down |
| Tiltakskode | 50+ | Bare meningsfullt etter valg |

### Spenningen

For mye aggregering → kjedelig, skjuler innsiktene.
For mye detalj → kakofoni, leseren mister tråden.

### Healys løsning på dette: small multiples + hierarkisk avsløring

Healys hovedpoeng (fra "Data Visualization: A Practical Introduction"):

1. Perseptuell rangering: **posisjon > lengde > vinkel > areal > fargenyanse > metning > volum**. For tidsserier: linjer i felles akser slår alt annet.
2. Når antall kategorier > 4, gå over til **small multiples** (faceting) — øyet kan ikke følge flere overlappende linjer.
3. **Hierarkisk avsløring**: vis aggregert som default, la interaksjon avsløre detalj. Aldri vis 30 linjer samtidig "i tilfelle".
4. **Gråskala-base, aksentfarge for fremheving.** De fleste linjer grå, én farget om noe skal trekkes ut.
5. **Direkte etiketter** der linjen ender — bedre enn legend.
6. **Sortér etter data** (størst først eller siste verdi), aldri alfabetisk.

### Anbefalt løsning på trade-off

Tre nivåer av aggregering, ett pr. tab:

```
Tab 1: Oversikt          → Målgruppe (2 linjer) + KPI-bokser
Tab 2: Hovedgruppe       → 6 small multiples pr. målgruppe (egen panel pr. hovedgruppe)
Tab 3: Tiltakstype       → Velg hovedgruppe → drill ned til undertyper
```

Tab 4 (sammenligning) som var i første skisse parkeres til vi har grunnstrukturen.

---

## 3. Designprinsipper som styrer alle valg

### Fra presentasjon-skill (`prinsipper.md`)

- **Lov 1: Skjønnhet er funksjon.** Et plot er vakkert når hvert element fortjener sin plass.
- **Lov 2: Kognitiv kostnad er fienden.** Ett spørsmål pr. figur. Tittel som påstand, ikke etikett.
- **Visuelt hierarki er mening.** Det som er stort, er viktig. Det som er isolert av luft, er viktig.
- **Chartjunk er fienden.** 3D, gradienter, dekorative akser — vekk.
- **Titler er påstander, ikke etiketter.** Ikke "Antall deltakere pr. tiltak" men "Oppfølging dominerer — 46 % av arbeidssøkere".

### Fra Kieran Healy

- **Show the data.** Ingen pynt som ikke bærer informasjon.
- **Position over color** for kvantitativ sammenligning.
- **Small multiples** når kategorier > 4.
- **Direkte etiketter** > legend.
- **Sortering etter data** > alfabetisk.
- **Honest scales** — y-aksen starter på 0 for søyler; faceted plots kan ha frie akser hvis nivåer varierer voldsomt (men da må det merkes).
- **Greyscale base + én aksentfarge** — mer enn 2–3 farger i samme plot kreves rettferdiggjøres.

### Konkrete konsekvenser

| Prinsipp | Konkret valg i appen |
|---|---|
| Position > color | Linjegrafer er primær figurtype; bar charts der nivåer skal sammenlignes |
| Small multiples | Hovedgruppe-tab: én panel pr. hovedgruppe, samme x-akse |
| Direkte etiketter | Highchart-tooltip ved hover + statisk endepunkts-etikett |
| Sortér etter data | Søyler i fallende rekkefølge; small multiples sortert etter siste verdi |
| Greyscale base | Lange tidsserier som grå linje, siste år / fremhevet kategori i grønn |
| Aksentfarge | Hjemmesidens grønn (#1a6b4a) som primæraksent |
| Påstandstitler | "Oppfølging dominerer arbeidssøkere — 46 %", ikke "Fordeling av tiltak" |

---

## 4. Forslag til app-struktur

### Tab 1 — Oversikt

**Spørsmål figuren svarer på:** Hvor mange deltar i NAVs tiltak, og hvordan har det utviklet seg?

**Komponenter:**
- KPI-bokser øverst (3 stk.): Total nå, endring siste 12 mnd, endring siden 2019
- Hovedfigur: 2 linjer over tid (én pr. målgruppe), 2019–2026
- Mindre figur: andel av yrkesaktiv befolkning (kontekst — fra SSB?)

**Designnoter:**
- Begge linjer i samme plot, men forskjellig farge — kun 2 linjer er innenfor Healys "max 4" og direkte labeling er enkelt
- Markering for format-bruddet 2023 (vertikal grå linje + annotering)

### Tab 2 — Hovedgruppe

**Spørsmål:** Hvilke typer tiltak vokser, og hvilke krymper?

**Komponenter:**
- Velger: Målgruppe (radio: Arbeidssøkere / Nedsatt arbeidsevne / Begge)
- Small multiples grid: én panel pr. hovedgruppe (6 stk.), faste y-akser hvis sammenlignbart, ellers frie med merknad
- Alle plots samme bredde, samme x-akse
- Plotlinjen grå med siste 12 mnd. fremhevet i aksentfarge

**Designnoter:**
- Sortering: størst hovedgruppe øverst-til-venstre, minste nederst-til-høyre — leseøyet finner det viktigste først
- Hver panel-tittel er hovedgruppe-navnet pluss siste verdi: "Oppfølging — 5 768"

### Tab 3 — Tiltakstype

**Spørsmål:** Hva skjer innenfor en gitt hovedgruppe? Hvilket spesifikt tiltak driver utviklingen?

**Komponenter:**
- Velger: Målgruppe + Hovedgruppe (kaskaderende dropdown)
- Hovedfigur: stackplot eller small multiples av undertyper innenfor valgt hovedgruppe
- Sidefelt: budsjettkobling (kap. 634-post), evidensoppsummering fra von Simson (2023)
- Eksport-knapp: last ned data som CSV

**Designnoter:**
- Stackplot vs. small multiples: avhenger av om vi vil vise *sammensetning* (stack) eller *nivå pr. undertype* (multiples). Foreløpig hypotese: small multiples — mer ærlig.

---

## 5. Visuelt språk

### Farger
- **Primær aksent:** `#1a6b4a` (grønn fra hjemmesiden)
- **Sekundær:** `#2c3e50` (mørk blågrå fra hjemmesidens navbar)
- **Bakgrunn:** `#fdfdfd`
- **Brødtekst / akser:** `#111111`
- **Grå linje (kontekst):** `#9ca3a3`
- **Markering av format-brudd / merknader:** `#5d6d7e` (skiferblå, fra rapport-skill)

Maks 2 farger i samme plot. Hvis flere kategorier vises samtidig: gråskala for alle, aksent for den valgte.

### Typografi
- Hjemmesidens font (Lux-tema, sans-serif)
- Plot-akser: sans-serif, samme størrelse på tvers
- Påstandstitler: bold, venstrejustert, 16–18px

### Layout
- Rikelig hvitrom — Healy: "the most overlooked design element"
- Maks 1 figur pr. skjermside (mobil); 2 figurer side-om-side på desktop
- Datakilde alltid synlig nederst på hver tab — ikke skjult i footer
- Ingen kant rundt plot, ingen panel-bakgrunner

---

## 6. Tekniske beslutninger

### Highcharter i Shinylive — må verifiseres

**Antakelse:** `highcharter` (R-pakken) genererer JSON som tegnes av highcharts.js i nettleseren. Siden Shinylive uansett kjører i nettleseren, bør dette fungere.

**Risiko:**
- `highcharter` har avhengigheter (`purrr`, `rlist`, `htmlwidgets`) som øker WASM-bundle-størrelse. Anslag 5–15 MB ekstra på toppen av R-runtime.
- Ikke alle htmlwidgets-pakker har vært testet med Shinylive — det finnes en kuratert liste, og highcharter har vært på den, men status kan ha endret seg.
- Highcharts har lisens: gratis for personlig/ikke-kommersiell bruk, betalt for kommersiell. Hjemmesiden = personlig = OK.

**Verifikasjonssteg (før vi commiterer til highcharter):**
1. Sett opp minimal Shinylive-quartoside med én highchart
2. Render og sjekk at det fungerer
3. Mål bundle-størrelse

**Alternativer hvis highcharter ikke fungerer i Shinylive:**
- `echarts4r` (apache echarts) — også htmlwidget, ofte lettere
- `plotly` (kjent å fungere i Shinylive, men plotly-stil er ikke spesielt vakker)
- `ggiraph` (ggplot + tooltips, lett bundle, mindre interaktivitet)
- Rå highcharts.js via `htmltools::tags$script()` — full kontroll, mer kode

### Datapipeline-utvidelse

Krever utvidelse av eksisterende pipeline:

- I dag: snapshot mars 2026 (én måned) + VGS-tidsserie (én utdanningstype, én aldersgruppe)
- Trenger: månedlig serie 2019–nå for **alle** hovedgrupper og undertyper, begge målgrupper

Dette er en egen jobb — flere måneders Excel-filer må parses og slås sammen. Format-bruddet 2023 må håndteres eksplisitt (TILT030 → TILT130).

---

## 7. Låste beslutninger (2026-05-23)

| ID | Beslutning | Begrunnelse / konsekvens |
|---|---|---|
| Q1 | **Tre tabs** (Oversikt / Hovedgruppe / Tiltakstype) | Hierarkisk avsløring slik Healy foreskriver |
| Q2 | **Fra 2016**, med mulighet for å velge intervall | Fanger pre-pandemi-trend; intervallvelger gir bruker kontroll |
| Q3 | **Skjul format-bruddet 2023** | Kontinuerlig serie. Krever harmonisering i pipeline — TILT030/TILT130 mappes til felles skjema. Liten merknad nederst at metoden ble endret. |
| Q4 | **Absolutte tall** | Lavterskel — ingen indekstankegang for leseren |
| Q5 | **Ingen evidens-integrasjon nå** | Holder appen ren — von Simson 2023 kan legges til senere |
| Q6 | **Sammenligning kommer senere** | Tab 4 parkeres til grunnstrukturen er på plass |
| Q7 | **PC primær, mobil sekundær** | UI designes responsivt, men optimaliseres ikke for tiltakstype-detalj på små skjermer. WASM-bundle 10–15 MB betyr 10–30 sek første-last på 4G. |
| Q8 | **Lenke til appen på navbar (homepage)** | Ikke skjult i post-liste — appen er et primært inngangspunkt. Krever fast URL (f.eks. `/arbeidsmarkedstiltak/`) som settes når vi embedder. Påvirker Quarto-yml på homepage (navbar-tillegg). |

### Konsekvenser for byggeplan

- **Intervallvelger (Q2):** Felles tidsperiode-velger øverst som påvirker alle tabs. Date range slider eller two-handle slider 2016–nå.
- **Pipeline må utvides (Q3):** TILT030 (pre-2023) og TILT130 (post-2023) må parses, harmoniseres til felles tiltakskode-skjema og slås sammen. Dette er den største blokken nå.
- **Mobil-design (Q7):** Bruk `fluidRow`/`column` med Bootstrap-breakpoints. Small multiples re-flower til vertikal stack < 768px. Test på iPhone-bredde (~390px).

---

## 8. Neste steg

1. **Verifiser highcharter i Shinylive** — minimal test, en figur i en quartoside, render og sjekk bundle-størrelse og funksjon. *Risiko-mitigering før vi bygger videre.*
2. **Utvid pipeline til 2016–nå** — parser TILT030 + TILT130, harmoniserer skjema, skriver én lang RDS pr. (målgruppe × hovedgruppe × undertype). Største enkelt-jobb.
3. **Bygg Tab 1 (Oversikt)** som referanse for visuelt språk — påstandstittel, KPI-bokser, en linjegraf med 2 målgrupper, format-brudd skjult.
4. **Bygg Tab 2 (Hovedgruppe)** med small multiples når Tab 1-stilen er låst.
5. **Bygg Tab 3 (Tiltakstype)** med drill-down.
6. **Embed-test mot homepage** — testside i `homepage/posts/`.
