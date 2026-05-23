# Aggreger små underkategorier — ALMP ordinære arbeidssøkere
# Parallelt til nedsatt-versjonens 02-skript.
#
# Beslutninger spesifikt for ordinære arbeidssøkere (mars 2026):
# - Fjern Arbeidsforberedende trening (26 personer) — AFT er per definisjon
#   for nedsatt arbeidsevne; 26 ordinære er en grenseflate-/registreringseffekt.
# - Fjern Mentor (9) — for få deltakere til å vises meningsfullt.
# - Fjern Vgs/yrkesfaglig utdanning enkeltplass, Forsøk (prikket — under 5).
# - Slå sammen Vgs/yrkesfaglig utdanning + enkeltplass til samlet kategori.
# - Behold Opplæringstiltak av lengre varighet, Forsøk (12) under navnet
#   "Forsøkstiltak (samlet)" for konsistens med nedsatt-versjonen.

# 1. Pakker og data ------------------------------------------------------

library(tidyverse)
library(forcats)

dir_parsed <- here::here("data", "parsed")
prefix     <- "2026-05-11_arbeidssokere"

undertype <- readRDS(file.path(dir_parsed, paste0(prefix, "_undertype_mars2026.rds")))

# 2. Aggregering ---------------------------------------------------------

undertype_aggregert <- undertype |>
    filter(!is.na(antall)) |>
    filter(!undertype %in% c(
        "Arbeidsforberedende trening",  # 26, feilregistrering for ordinære
        "Mentor"                        # 9, for liten
    )) |>
    mutate(
        undertype = as_factor(undertype),
        undertype = fct_collapse(
            undertype,
            "Vgs/yrkesfaglig utdanning (samlet)" = c(
                "Vgs/yrkesfaglig utdanning",
                "Vgs/yrkesfaglig utdanning enkeltplass"
            ),
            "Forsøkstiltak (samlet)" = c(
                "Opplæringstiltak av lengre varighet, Forsøk"
            )
        ),
        undertype = as.character(undertype)
    ) |>
    group_by(hovedgruppe, kode, undertype) |>
    summarise(
        antall  = sum(antall, na.rm = TRUE),
        prikket = any(prikket),
        .groups = "drop"
    ) |>
    arrange(hovedgruppe, desc(antall))

# 3. Lagre + verifiser ---------------------------------------------------

saveRDS(undertype_aggregert,
        file.path(dir_parsed, paste0(prefix, "_undertype_aggregert_mars2026.rds")))
write_csv(undertype_aggregert,
          file.path(dir_parsed, paste0(prefix, "_undertype_aggregert_mars2026.csv")))

cat("\n=== Aggregert underkategorier (mars 2026, ordinære arbeidssøkere) ===\n")
undertype_aggregert |> print(n = Inf)

cat("\n=== Konsistenssjekk: sum etter aggregering vs. før (fjernet AFT + Mentor) ===\n")
hg_sum_orig <- undertype |>
    filter(!is.na(antall)) |>
    filter(!undertype %in% c("Arbeidsforberedende trening", "Mentor")) |>
    group_by(hovedgruppe) |>
    summarise(sum_orig = sum(antall), .groups = "drop")

hg_sum_agg <- undertype_aggregert |>
    group_by(hovedgruppe) |>
    summarise(sum_agg = sum(antall), .groups = "drop")

full_join(hg_sum_orig, hg_sum_agg, by = "hovedgruppe") |>
    mutate(diff = sum_agg - sum_orig) |>
    print()
