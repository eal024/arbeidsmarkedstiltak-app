# Parse NAV-månedsstatistikk for ALMP — nedsatt arbeidsevne
# Kilde: NAV TILT100/110/120/130/140/150/160/170/180 (mars 2026)
# Mål: bygge en to-nivåers tabell (hovedgruppe → underkategori) for trefigur

# 1. Pakker og oppsett ---------------------------------------------------

library(tidyverse)
library(readxl)

dir_excel  <- here::here("data", "nav_excel")
dir_parsed <- here::here("data", "parsed")

# Måned vi vil snapshote (siste tilgjengelige)
maaned <- "Mars"

# 2. Hjelper: parse en hovedgruppe-fil (TILT110-180) ----------------------
# Hver fil har samme struktur i ark "Arbeidsmarkedsstatus og tiltak":
# - Tre blokker (Arbeidssøkere, Nedsatt arbeidsevne, Andre)
# - Hver blokk: header-rad med "I alt ..." etterfulgt av underkategorier
# - Kolonner: Gjennomsnitt | Januar | Februar | Mars

fn_parse_undertype <- function(fil, maaned = "Mars", malgruppe_filter = "Nedsatt arbeidsevne") {
    raw <- read_excel(fil, sheet = "Arbeidsmarkedsstatus og tiltak", col_names = FALSE)

    # Finn header-raden (har "Januar", "Februar", "Mars" i kolonner)
    header_rad <- which(raw[[3]] == "Januar" & raw[[4]] == "Februar")[1]

    # Map måned → kolonne
    maaned_kol <- case_when(
        maaned == "Januar"  ~ 3L,
        maaned == "Februar" ~ 4L,
        maaned == "Mars"    ~ 5L
    )

    # Finn alle "I alt ..."-rader (start på blokk)
    i_alt_rader <- which(str_starts(raw[[1]], "I alt") & !is.na(raw[[1]]))

    # For hver blokk: lag start-slutt-intervall
    blokk_data <- map_dfr(seq_along(i_alt_rader), function(i) {
        start <- i_alt_rader[i]
        slutt <- if (i < length(i_alt_rader)) i_alt_rader[i + 1] - 1 else nrow(raw)

        malgruppe <- str_remove(raw[[1]][start], "^I alt ") |>
            str_remove(",? på tiltak\\.?$") |>
            str_trim()

        # Underkategori-rader: ikke header, ikke NA, ikke kommentarrad
        sub_rader <- (start + 1):slutt
        sub <- raw[sub_rader, ] |>
            filter(!is.na(.data[["...1"]])) |>
            transmute(
                malgruppe   = malgruppe,
                undertype   = .data[["...1"]],
                antall_raw  = .data[[paste0("...", maaned_kol)]]
            )

        sub
    })

    # Konverter antall (håndter "*" = prikket pga. anonymisering)
    blokk_data |>
        mutate(
            antall = suppressWarnings(as.integer(antall_raw)),
            prikket = is.na(antall) & antall_raw == "*"
        ) |>
        filter(str_detect(malgruppe, malgruppe_filter)) |>
        select(-antall_raw)
}

# 3. Parse hver hovedgruppe-fil ------------------------------------------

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

# TILT180 dekker både "Jobbskaping og egenetablering" og "Tilrettelegging"
# i TILT100. Mapping av underkategori til riktig TILT100-hovedgruppe:
mapping_undertype_til_hovedgruppe <- c(
    "Egenetablering"              = "Jobbskaping og egenetablering",
    "Funksjonsassistanse"         = "Tilrettelegging",
    "Inkluderingstilskudd"        = "Tilrettelegging",
    "Tilskudd til ekspertbistand" = "Tilrettelegging"
)

undertype_long <- filer |>
    mutate(
        data = map(fil, \(f) fn_parse_undertype(file.path(dir_excel, f), maaned = maaned))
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
# TILT100 ark "Arbeidsmarkedsstatus og tiltaks" gir hovedgruppe-fordeling
# innenfor hver målgruppe (Arbeidssøkere / Nedsatt / Andre)

raw_master <- read_excel(
    file.path(dir_excel, "tilt100_202603.xlsx"),
    sheet = "Arbeidsmarkedsstatus og tiltaks",
    col_names = FALSE
)

# Fra inspeksjon: tre blokker à 9 hovedgrupper. Bruk samme parse-mønster.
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
    filter(str_detect(malgruppe, "Nedsatt arbeidsevne")) |>
    select(-antall_raw)

# 5. I alt-rad (rotnoden) ------------------------------------------------

rot_total <- {
    rad <- which(raw_master[[1]] == "I alt Nedsatt arbeidsevne, på tiltak")[1]
    as.integer(raw_master[[paste0("...", maaned_kol_m)]][rad])
}

# 6. Skriv ut til disk + til konsoll -------------------------------------

dir.create(dir_parsed, showWarnings = FALSE, recursive = TRUE)

# Hovedgruppe-tabell
write_csv(hovedgruppe_long, file.path(dir_parsed, "almp_nedsatt_hovedgruppe_mars2026.csv"))
saveRDS(hovedgruppe_long,   file.path(dir_parsed, "almp_nedsatt_hovedgruppe_mars2026.rds"))

# Underkategori-tabell
write_csv(undertype_long, file.path(dir_parsed, "almp_nedsatt_undertype_mars2026.csv"))
saveRDS(undertype_long,   file.path(dir_parsed, "almp_nedsatt_undertype_mars2026.rds"))

# Konsoll-rapport
cat("\n", strrep("=", 70), "\n", sep = "")
cat("NAV ALMP — Nedsatt arbeidsevne, ", maaned, " 2026\n", sep = "")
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

# Sammenligning: sum av underkategorier per hovedgruppe vs. TILT100-tall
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
cat("  ", file.path(dir_parsed, "almp_nedsatt_hovedgruppe_mars2026.csv"), "\n")
cat("  ", file.path(dir_parsed, "almp_nedsatt_undertype_mars2026.csv"), "\n")
cat("  ", file.path(dir_parsed, "almp_nedsatt_hovedgruppe_mars2026.rds"), "\n")
cat("  ", file.path(dir_parsed, "almp_nedsatt_undertype_mars2026.rds"), "\n")
