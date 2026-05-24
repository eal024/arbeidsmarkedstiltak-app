# Parse NAV TILT-tidsserier til felles long-format
#
# Steg 1 (denne fila): NYTT format (TILT100 + TILT110–180), gjelder
# perioden jan 2023 – siste publisering. Hver fil dekker ett år (eller
# pågående år for siste publisering).
#
# Utdata: to RDS i data/clean/parsed/
#   - hovedgruppe_tidsserie.rds  (fra TILT100)
#   - undertype_tidsserie.rds    (fra TILT110–180)
#
# Skjema: (maalgruppe, hovedgruppe, undertype, periode, antall, prikket).
# undertype er NA i hovedgruppe-tabellen.

library(tidyverse)
library(readxl)
library(here)
library(fs)
library(lubridate)

dir_raw    <- here("data", "raw", "nav_excel", "tidsserie_alder")
dir_parsed <- here("data", "clean", "parsed")
dir_create(dir_parsed)

# 1. Mapping TILT-kode → hovedgruppenavn (gjelder TILT110–180) -----------

mapping_tilt_hovedgruppe <- c(
    TILT110 = "Lønnstilskudd",
    TILT120 = "Arbeidspraksis",
    TILT130 = "Opplæring",
    TILT140 = "Oppfølging",
    TILT150 = "Avklaringstiltak",
    TILT160 = "Arbeidsrettet rehabilitering",
    TILT170 = "Tilrettelagt arbeid",
    TILT180 = "Jobbskaping og egenetablering"   # NB: TILT180 inneholder
    # også Tilretteleggings-undertyper (Funksjonsassistanse, Inkluderings-
    # tilskudd, Tilskudd til ekspertbistand). Disse remappes nedenfor.
)

# TILT180-undertyper som hører hjemme under hovedgruppen "Tilrettelegging"
# (ikke "Jobbskaping og egenetablering"). Brukes i steg 5.
undertype_til_tilrettelegging <- c(
    "Funksjonsassistanse",
    "Inkluderingstilskudd",
    "Tilskudd til ekspertbistand"
)

# 2. Identifiser filer i nytt format -------------------------------------

filer <- dir_ls(dir_raw, regexp = "TILT1[0-8]0") |>
    tibble(sti = _) |>
    mutate(
        filnavn = path_file(sti),
        # Trekk ut TILT-kode
        tilt_kode = str_extract(filnavn, "TILT\\d{3}"),
        # Trekk ut YYYY og MM fra prefix. Formater: "202312_", "2026.04_"
        aar = str_extract(filnavn, "^\\d{4}") |> as.integer(),
        mnd = str_extract(filnavn, "(?<=^\\d{4}[._])\\d{2}") |> as.integer(),
        # For årsfiler (YYYY12_): dekker hele året jan-des
        # For løpende publisering (2026.04_): dekker jan-mnd
        til_periode = make_date(aar, mnd, 1)
    ) |>
    # Bare TILT100-180, droppe gamle TILT030/TILT010
    filter(!is.na(tilt_kode), tilt_kode != "TILT010", tilt_kode != "TILT030")

cat("Identifisert ", nrow(filer), " filer i nytt format:\n", sep = "")
filer |> select(filnavn, tilt_kode, aar, mnd) |> print(n = Inf)

# 3. Hjelper: parse én "Arbeidsmarkedsstatus og tiltak"-ark ---------------
# Struktur: 3 blokker (Arbeidssøkere / Nedsatt arbeidsevne / Andre).
# Hver blokk: rad med "I alt X på tiltak" → så rader med hoved-/under-typer.
# Kolonner: kol 2 = "Gjennomsnitt hittil i år", kol 3–14 = jan–des.
# Måned-headere ligger i raden rett over "I alt"-raden.

fn_parse_blokker <- function(fil, aar) {
    # Ark-navnet varierer litt mellom filer: "Arbeidsmarkedsstatus og tiltaks"
    # (TILT100) vs "Arbeidsmarkedsstatus og tiltak" (TILT110+).
    ark_kandidater <- excel_sheets(fil)
    ark <- ark_kandidater[str_detect(ark_kandidater, "Arbeidsmarkedsstatus og tiltak")][1]
    if (is.na(ark)) stop("Fant ikke målgruppe-arket i ", path_file(fil))

    raw <- read_excel(fil, sheet = ark, col_names = FALSE,
                      .name_repair = "minimal")

    # Finn "I alt X på tiltak"-rader
    rot_rad <- which(
        str_detect(raw[[1]], "^I alt .* på tiltak\\.?$") |
        str_detect(raw[[1]], "^I alt .*, på tiltak\\.?$")
    )

    map_dfr(seq_along(rot_rad), function(i) {
        start <- rot_rad[i]
        slutt <- if (i < length(rot_rad)) rot_rad[i + 1] - 1 else nrow(raw)

        malgruppe <- raw[[1]][start] |>
            str_remove("^I alt\\s+") |>
            str_remove(",?\\s*på tiltak\\.?$") |>
            str_trim()

        # Måned-headere ligger i raden over "I alt"-raden (start - 1)
        if (start < 2) return(tibble())
        mnd_headere <- as.character(raw[start - 1, ])
        # kol 2 er "Gjennomsnitt hittil i år" — ignoreres
        mnd_indeks <- which(mnd_headere %in% c(
            "Januar","Februar","Mars","April","Mai","Juni",
            "Juli","August","September","Oktober","November","Desember"
        ))
        if (length(mnd_indeks) == 0) return(tibble())

        mnd_navn_til_nr <- c(
            "Januar"=1,"Februar"=2,"Mars"=3,"April"=4,"Mai"=5,"Juni"=6,
            "Juli"=7,"August"=8,"September"=9,"Oktober"=10,"November"=11,"Desember"=12
        )

        # Datarader: start til slutt, med ikke-NA i kol 1
        data_rader <- (start):slutt
        data_rader <- data_rader[!is.na(raw[[1]][data_rader])]

        map_dfr(data_rader, function(r) {
            kategori <- raw[[1]][r]
            er_i_alt <- str_detect(kategori, "^I alt")
            tibble(
                maalgruppe = malgruppe,
                kategori   = if (er_i_alt) "I alt" else kategori,
                periode    = make_date(aar, mnd_navn_til_nr[mnd_headere[mnd_indeks]], 1),
                antall_raw = as.character(raw[r, mnd_indeks])
            )
        })
    }) |>
        mutate(
            antall  = suppressWarnings(as.integer(antall_raw)),
            prikket = !is.na(antall_raw) & antall_raw == "*"
        ) |>
        select(-antall_raw)
}

# 4. Parse alle TILT100-filer → hovedgruppe-tidsserie ---------------------

cat("\n", strrep("-", 70), "\n", sep = "")
cat("Parser TILT100 (hovedgruppe-tidsserier)\n\n", sep = "")

hovedgruppe_long <- filer |>
    filter(tilt_kode == "TILT100") |>
    pmap_dfr(function(sti, aar, ...) {
        cat("  ", path_file(sti), "\n", sep = "")
        fn_parse_blokker(sti, aar) |>
            mutate(filkilde = path_file(sti))
    }) |>
    rename(hovedgruppe = kategori) |>
    # Dropp "I alt"-rader — vi har dem implisitt og rotnoden er på et annet sted
    filter(hovedgruppe != "I alt") |>
    mutate(undertype = NA_character_) |>
    select(maalgruppe, hovedgruppe, undertype, periode, antall, prikket, filkilde)

cat("\n  Rader: ", nrow(hovedgruppe_long), "\n", sep = "")
cat("  Periode: ", as.character(min(hovedgruppe_long$periode)),
    " – ", as.character(max(hovedgruppe_long$periode)), "\n", sep = "")
cat("  Målgrupper: ", paste(unique(hovedgruppe_long$maalgruppe), collapse = ", "), "\n", sep = "")
cat("  Hovedgrupper: ", paste(unique(hovedgruppe_long$hovedgruppe), collapse = ", "), "\n", sep = "")

# 5. Parse TILT110-180 → undertype-tidsserie ------------------------------

cat("\n", strrep("-", 70), "\n", sep = "")
cat("Parser TILT110–180 (undertype-tidsserier)\n\n", sep = "")

undertype_long <- filer |>
    filter(tilt_kode %in% paste0("TILT", c(110, 120, 130, 140, 150, 160, 170, 180))) |>
    pmap_dfr(function(sti, aar, tilt_kode, ...) {
        cat("  ", path_file(sti), "\n", sep = "")
        fn_parse_blokker(sti, aar) |>
            mutate(
                tilt_kode   = tilt_kode,
                hovedgruppe = mapping_tilt_hovedgruppe[tilt_kode],
                filkilde    = path_file(sti)
            )
    }) |>
    rename(undertype = kategori) |>
    filter(undertype != "I alt") |>
    # Remap TILT180-undertyper som hører til Tilrettelegging
    mutate(
        hovedgruppe = if_else(
            undertype %in% undertype_til_tilrettelegging,
            "Tilrettelegging",
            hovedgruppe
        )
    ) |>
    select(maalgruppe, hovedgruppe, undertype, periode, antall, prikket, filkilde)

cat("\n  Rader: ", nrow(undertype_long), "\n", sep = "")
cat("  Hovedgrupper representert: ",
    paste(unique(undertype_long$hovedgruppe), collapse = ", "), "\n", sep = "")

# 6. Dedupliser — flere filer kan dekke samme periode --------------------
# Eks: 202312_TILT100 og 202412_TILT100 dekker ulike år; men hvis to filer
# dekker samme (kategori, periode, målgruppe), velger vi den fra nyeste fil.

dedupliser <- function(df) {
    df |>
        # Sortér slik at nyeste filkilde havner sist; distinct beholder først,
        # så vi reverserer.
        arrange(maalgruppe, hovedgruppe, undertype, periode, desc(filkilde)) |>
        distinct(maalgruppe, hovedgruppe, undertype, periode, .keep_all = TRUE) |>
        select(-filkilde)
}

hovedgruppe_long <- dedupliser(hovedgruppe_long)
undertype_long   <- dedupliser(undertype_long)

cat("\n  Etter dedup — hovedgruppe: ", nrow(hovedgruppe_long), " rader, ",
    "undertype: ", nrow(undertype_long), " rader\n", sep = "")

# 7. Sanity-sjekker -------------------------------------------------------

cat("\n", strrep("-", 70), "\n", sep = "")
cat("Sanity-sjekker\n\n", sep = "")

# Konsistens: sum av undertyper per hovedgruppe/målgruppe/periode skal
# stemme med tilsvarende rad i hovedgruppe_long
sjekk <- undertype_long |>
    group_by(maalgruppe, hovedgruppe, periode) |>
    summarise(sum_undertyper = sum(antall, na.rm = TRUE), .groups = "drop") |>
    left_join(
        hovedgruppe_long |> select(maalgruppe, hovedgruppe, periode, antall_hovedgruppe = antall),
        by = c("maalgruppe", "hovedgruppe", "periode")
    ) |>
    mutate(diff = sum_undertyper - antall_hovedgruppe)

avvik <- sjekk |> filter(!is.na(diff), abs(diff) > 0)
cat("  Konsistens-avvik: ", nrow(avvik), " (", round(100*nrow(avvik)/nrow(sjekk), 1), "%)\n", sep = "")
if (nrow(avvik) > 0) {
    cat("  Største 5 avvik:\n")
    avvik |> arrange(desc(abs(diff))) |> head(5) |> print()
}

# 8. Skriv til disk -------------------------------------------------------

write_rds(hovedgruppe_long, path(dir_parsed, "hovedgruppe_tidsserie.rds"))
write_csv(hovedgruppe_long, path(dir_parsed, "hovedgruppe_tidsserie.csv"))
write_rds(undertype_long,   path(dir_parsed, "undertype_tidsserie.rds"))
write_csv(undertype_long,   path(dir_parsed, "undertype_tidsserie.csv"))

cat("\n", strrep("=", 70), "\n", sep = "")
cat("Lagret:\n")
cat("  ", path(dir_parsed, "hovedgruppe_tidsserie.{rds,csv}"), "\n")
cat("  ", path(dir_parsed, "undertype_tidsserie.{rds,csv}"), "\n")
