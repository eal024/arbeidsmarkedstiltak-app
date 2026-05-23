# Parse NAV-månedsstatistikk for ALMP — ordinære arbeidssøkere
# Kilde: NAV TILT100/110/120/130/140/150/160/170/180 (mars 2026)
# Mål: bygge en to-nivåers tabell (hovedgruppe → underkategori) for trefigur
#
# Parallelt til id_tiltak_nav_almp_nedsatt_mars2026/01_parse_nav.R.
# Eneste reelle endring: filter på "Arbeidssøkere" istedet for "Nedsatt arbeidsevne",
# og rotnoden hentes fra "I alt Arbeidssøkere, på tiltak"-raden i TILT100.

# 1. Pakker og oppsett ---------------------------------------------------

library(tidyverse)
library(readxl)

dir_excel  <- here::here("data", "nav_excel")
dir_parsed <- here::here("data", "parsed")

maaned <- "Mars"

# Identifikator for utdata-filer (dato_målgruppe-konvensjon)
prefix <- "2026-05-11_arbeidssokere"

# 2. Hjelper: parse en hovedgruppe-fil (TILT110-180) ----------------------
# Strukturen er identisk med nedsatt-versjonen — vi setter bare et annet
# malgruppe_filter.

fn_parse_undertype <- function(fil, maaned = "Mars",
                               malgruppe_filter = "Arbeidssøkere") {
    raw <- read_excel(fil, sheet = "Arbeidsmarkedsstatus og tiltak",
                      col_names = FALSE)

    header_rad <- which(raw[[3]] == "Januar" & raw[[4]] == "Februar")[1]

    maaned_kol <- case_when(
        maaned == "Januar"  ~ 3L,
        maaned == "Februar" ~ 4L,
        maaned == "Mars"    ~ 5L
    )

    i_alt_rader <- which(str_starts(raw[[1]], "I alt") & !is.na(raw[[1]]))

    blokk_data <- map_dfr(seq_along(i_alt_rader), function(i) {
        start <- i_alt_rader[i]
        slutt <- if (i < length(i_alt_rader)) i_alt_rader[i + 1] - 1 else nrow(raw)

        malgruppe <- str_remove(raw[[1]][start], "^I alt ") |>
            str_remove(",? på tiltak\\.?$") |>
            str_trim()

        sub_rader <- (start + 1):slutt
        raw[sub_rader, ] |>
            filter(!is.na(.data[["...1"]])) |>
            transmute(
                malgruppe   = malgruppe,
                undertype   = .data[["...1"]],
                antall_raw  = .data[[paste0("...", maaned_kol)]]
            )
    })

    blokk_data |>
        mutate(
            antall  = suppressWarnings(as.integer(antall_raw)),
            prikket = is.na(antall) & antall_raw == "*"
        ) |>
        filter(malgruppe == malgruppe_filter) |>
        select(-antall_raw)
}

# 3. Parse hver hovedgruppe-fil ------------------------------------------
# Vi tar med alle 8 TILT-filene som i nedsatt-versjonen.
# Tilrettelagt arbeid (TILT170) og noen tilretteleggingstiltak (TILT180) er
# i prinsippet ikke åpne for ordinære arbeidssøkere, men vi parser likevel —
# tomme rader filtreres bort i senere ledd.

filer <- tribble(
    ~hovedgruppe_default,               ~fil,                                ~kode,
    "Lønnstilskudd",                    "tilt110_202603.xlsx",               "TILT110",
    "Arbeidspraksis",                   "tilt120_202603.xlsx",               "TILT120",
    "Opplæring",                        "tilt130_202603.xlsx",               "TILT130",
    "Oppfølging",                       "tilt140_202603.xlsx",               "TILT140",
    "Avklaringstiltak",                 "tilt150_202603.xlsx",               "TILT150",
    "Arbeidsrettet rehabilitering",     "tilt160_202603.xlsx",               "TILT160",
    "Tilrettelagt arbeid",              "tilt170_202603.xlsx",               "TILT170",
    "Jobbskaping og egenetablering",    "tilt180_202603.xlsx",               "TILT180"
)

# Mapping av underkategori → riktig TILT100-hovedgruppe (identisk med nedsatt)
mapping_undertype_til_hovedgruppe <- c(
    "Egenetablering"              = "Jobbskaping og egenetablering",
    "Funksjonsassistanse"         = "Tilrettelegging",
    "Inkluderingstilskudd"        = "Tilrettelegging",
    "Tilskudd til ekspertbistand" = "Tilrettelegging"
)

undertype_long <- filer |>
    mutate(
        data = map(fil, \(f) fn_parse_undertype(file.path(dir_excel, f),
                                                maaned = maaned,
                                                malgruppe_filter = "Arbeidssøkere"))
    ) |>
    unnest(data) |>
    mutate(
        hovedgruppe = if_else(
            undertype %in% names(mapping_undertype_til_hovedgruppe),
            mapping_undertype_til_hovedgruppe[undertype],
            hovedgruppe_default
        )
    ) |>
    select(hovedgruppe, kode, undertype, antall, prikket)

# 4. Parse TILT100 — masterfil for nivå 1 --------------------------------

raw_master <- read_excel(
    file.path(dir_excel, "tilt100_202603.xlsx"),
    sheet = "Arbeidsmarkedsstatus og tiltaks",
    col_names = FALSE
)

i_alt_rader_m <- which(str_starts(raw_master[[1]], "I alt") & !is.na(raw_master[[1]]))

maaned_kol_m <- case_when(
    maaned == "Januar"  ~ 3L,
    maaned == "Februar" ~ 4L,
    maaned == "Mars"    ~ 5L
)

hovedgruppe_long <- map_dfr(seq_along(i_alt_rader_m), function(i) {
    start <- i_alt_rader_m[i]
    slutt <- if (i < length(i_alt_rader_m)) i_alt_rader_m[i + 1] - 1 else nrow(raw_master)

    malgruppe <- str_remove(raw_master[[1]][start], "^I alt ") |>
        str_remove(",? på tiltak\\.?$") |>
        str_trim()

    raw_master[(start + 1):slutt, ] |>
        filter(!is.na(.data[["...1"]])) |>
        transmute(
            malgruppe   = malgruppe,
            hovedgruppe = .data[["...1"]],
            antall_raw  = .data[[paste0("...", maaned_kol_m)]]
        )
}) |>
    mutate(
        antall  = suppressWarnings(as.integer(antall_raw)),
        prikket = is.na(antall) & antall_raw == "*"
    ) |>
    filter(malgruppe == "Arbeidssøkere") |>
    select(-antall_raw)

# 5. I alt-rad (rotnoden) ------------------------------------------------

rot_total <- {
    rad <- which(raw_master[[1]] == "I alt Arbeidssøkere på tiltak")[1]
    as.integer(raw_master[[paste0("...", maaned_kol_m)]][rad])
}

# 6. Skriv ut til disk + til konsoll -------------------------------------

dir.create(dir_parsed, showWarnings = FALSE, recursive = TRUE)

write_csv(hovedgruppe_long,
          file.path(dir_parsed, paste0(prefix, "_hovedgruppe_mars2026.csv")))
saveRDS(hovedgruppe_long,
        file.path(dir_parsed, paste0(prefix, "_hovedgruppe_mars2026.rds")))

write_csv(undertype_long,
          file.path(dir_parsed, paste0(prefix, "_undertype_mars2026.csv")))
saveRDS(undertype_long,
        file.path(dir_parsed, paste0(prefix, "_undertype_mars2026.rds")))

cat("\n", strrep("=", 70), "\n", sep = "")
cat("NAV ALMP — Arbeidssøkere, ", maaned, " 2026\n", sep = "")
cat("Rot (I alt): ", rot_total, "\n", sep = "")
cat(strrep("=", 70), "\n\n", sep = "")

cat("NIVÅ 1 — Hovedgruppe (fra TILT100):\n")
hovedgruppe_long |>
    arrange(desc(antall)) |>
    print(n = Inf)

cat("\nSum nivå 1: ", sum(hovedgruppe_long$antall, na.rm = TRUE),
    " (skal stemme med rot ", rot_total, ")\n\n", sep = "")

cat("NIVÅ 2 — Underkategori per hovedgruppe (fra TILT110-180):\n")
undertype_long |>
    group_by(hovedgruppe) |>
    arrange(hovedgruppe, desc(antall)) |>
    print(n = Inf)

cat("\nKONSISTENSSJEKK — sum nivå 2 vs. TILT100:\n")
sjekk <- undertype_long |>
    group_by(hovedgruppe) |>
    summarise(sum_undertype = sum(antall, na.rm = TRUE), .groups = "drop") |>
    full_join(
        hovedgruppe_long |> select(hovedgruppe, antall_tilt100 = antall),
        by = "hovedgruppe"
    ) |>
    mutate(diff = sum_undertype - antall_tilt100)

print(sjekk, n = Inf)

cat("\nLagret:\n")
cat("  ", file.path(dir_parsed, paste0(prefix, "_hovedgruppe_mars2026.csv")), "\n")
cat("  ", file.path(dir_parsed, paste0(prefix, "_undertype_mars2026.csv")), "\n")
cat("  ", file.path(dir_parsed, paste0(prefix, "_hovedgruppe_mars2026.rds")), "\n")
cat("  ", file.path(dir_parsed, paste0(prefix, "_undertype_mars2026.rds")), "\n")
