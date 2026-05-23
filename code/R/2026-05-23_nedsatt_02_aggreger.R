# Aggreger små underkategorier — ALMP nedsatt arbeidsevne
# Slå sammen små/forsøk-tiltak til samlekategorier for renere visualisering.
# Aggregeringen brukes av figur-skriptet (og kan brukes av tabellen).
# Bruker forcats::fct_collapse for kategorisammenslåing.

# 1. Pakker og data ------------------------------------------------------

library(tidyverse)
library(forcats)

dir_parsed <- here::here("data", "parsed")

undertype <- readRDS(file.path(dir_parsed, "almp_nedsatt_undertype_mars2026.rds"))

# 2. Definer aggregering -------------------------------------------------
# Beholdes uendret: hovedgrupper Lønnstilskudd, Arbeidspraksis,
# Avklaringstiltak, Arbeidsrettet rehabilitering, Tilrettelegging
# (få og meningsfulle underkategorier).
#
# Endres:
# - Oppfølging: slå sammen 4 minste tiltakene til "Andre oppfølgingstiltak"
# - Tilrettelagt arbeid: fjern VVA (5 personer)
# - Opplæring:
#     - slå sammen alle "Forsøk"-varianter til "Forsøkstiltak"
#     - slå sammen Vgs/yrkesfaglig utdanning + enkeltplass til samlet kategori

undertype_aggregert <- undertype |>
    filter(!is.na(antall)) |>                        # fjern prikkede med ukjent verdi
    filter(undertype != "Varig vernet arbeid (VVA)") |>  # fjern VVA-tiltaket
    mutate(
        undertype = as_factor(undertype),
        undertype = fct_collapse(
            undertype,
            "Andre oppfølgingstiltak" = c(
                "Jobbklubb",
                "Mentor",
                "Digital oppfølging/jobbklubb",
                "Utvidet oppfølging i opplæring"
            ),
            "Vgs/yrkesfaglig utdanning (samlet)" = c(
                "Vgs/yrkesfaglig utdanning",
                "Vgs/yrkesfaglig utdanning enkeltplass"
            ),
            "Forsøkstiltak (samlet)" = c(
                "Høyere utdanning, Forsøk",
                "Opplæringstiltak av lengre varighet, Forsøk",
                "Vgs/yrkesfaglig utdanning enkeltplass, Forsøk"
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
        file.path(dir_parsed, "almp_nedsatt_undertype_aggregert_mars2026.rds"))
write_csv(undertype_aggregert,
          file.path(dir_parsed, "almp_nedsatt_undertype_aggregert_mars2026.csv"))

cat("\n=== Aggregert underkategorier (mars 2026) ===\n")
undertype_aggregert |> print(n = Inf)

# Konsistenssjekk: sum per hovedgruppe skal være lik som før (minus VVA)
hg_sum_orig <- undertype |>
    filter(!is.na(antall)) |>
    filter(undertype != "Varig vernet arbeid (VVA)") |>
    group_by(hovedgruppe) |>
    summarise(sum_orig = sum(antall), .groups = "drop")

hg_sum_agg <- undertype_aggregert |>
    group_by(hovedgruppe) |>
    summarise(sum_agg = sum(antall), .groups = "drop")

sjekk <- full_join(hg_sum_orig, hg_sum_agg, by = "hovedgruppe") |>
    mutate(diff = sum_agg - sum_orig)

cat("\n=== Konsistenssjekk: sum etter aggregering vs. før ===\n")
print(sjekk)

cat("\nLagret:\n")
cat("  ", file.path(dir_parsed, "almp_nedsatt_undertype_aggregert_mars2026.rds"), "\n")
cat("  ", file.path(dir_parsed, "almp_nedsatt_undertype_aggregert_mars2026.csv"), "\n")
