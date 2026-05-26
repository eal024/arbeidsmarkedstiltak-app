#!/usr/bin/env bash
# update.sh — månedlig oppdatering av arbeidsmarkedstiltak-appen.
#
# Kjør manuelt eller fra cron. Skriptet er idempotent: trygt å kjøre
# flere ganger samme måned. Det laster bare ned nye filer og publiserer
# bare hvis JSON-output faktisk endret seg.
#
# NAV publiserer TILT-statistikken månedlig. Eksakt dato er ikke
# verifisert mot offisielle kilder i denne økten (web-tilgang var
# blokkert) — vi venter til dag 20 som trygg buffer. Hvis NAV viser
# seg å publisere tidligere/senere, juster MIN_DAG nedenfor.
#
# Bruk:
#   ./update.sh                  — normal kjøring (sjekker dato)
#   ./update.sh --force          — kjør selv om det er før dag 20
#   ./update.sh --no-copy        — hopp over kopiering til homepage
#
# Skriptet auto-committer IKKE. Etter at det melder om ny data,
# verifiser manuelt og kjør selv:
#   cd ~/Documents/arbeidsmarkedstiltak-app && git commit ...
#   cd ~/Documents/homepage && quarto publish quarto-pub && git commit ...

set -euo pipefail

REPO="$(cd "$(dirname "$0")" && pwd)"
HOMEPAGE="$HOME/Documents/homepage/arbeidsmarkedstiltak"
LOG="$REPO/log/update.log"
MIN_DAG=20

force=false
copy_to_homepage=true
for arg in "$@"; do
    case "$arg" in
        --force)   force=true ;;
        --no-copy) copy_to_homepage=false ;;
        *) echo "Ukjent flagg: $arg"; exit 2 ;;
    esac
done

ts() { date -Iseconds; }
log() { echo "[$(ts)] $*" | tee -a "$LOG"; }

mkdir -p "$(dirname "$LOG")"
log "=== Oppdatering startet ==="

dag=$(date +%-d)
if [[ "$force" != "true" && "$dag" -lt "$MIN_DAG" ]]; then
    log "Dag $dag < $MIN_DAG. Avbryter (bruk --force for å overstyre)."
    exit 0
fi

cd "$REPO"

# Snapshot av JSON-filer før pipeline. Ignorerer metadata.json fordi
# `generert`-feltet endres ved hver kjøring og gir falske diffs.
snapshot() {
    find data/web -name "*.json" ! -name "metadata.json" -exec md5sum {} + 2>/dev/null | sort
}
json_pre=$(snapshot || true)

log "Kjører pipeline 00 → 03 ..."
Rscript code/R/2026-05-24_00_last_ned.R     >>"$LOG" 2>&1
Rscript code/R/2026-05-24_01_parse_nav.R    >>"$LOG" 2>&1
Rscript code/R/2026-05-24_02_aggreger.R     >>"$LOG" 2>&1
Rscript code/R/2026-05-24_03_eksporter_json.R >>"$LOG" 2>&1

json_post=$(snapshot || true)

if [[ "$json_pre" == "$json_post" ]]; then
    log "Ingen endring i data/web/ — ingen ny NAV-data ennå."
    exit 0
fi

log "Ny data oppdaget. Diff:"
diff <(echo "$json_pre") <(echo "$json_post") | tee -a "$LOG" || true

if [[ "$copy_to_homepage" == "true" ]]; then
    if [[ -d "$HOMEPAGE" ]]; then
        log "Kopierer qmd + JSON til $HOMEPAGE ..."
        cp arbeidsmarkedstiltak.qmd "$HOMEPAGE/index.qmd"
        # Behold homepage-spesifikke metadata (description) — bruk Python
        # for å sette inn description hvis den mangler.
        python3 - "$HOMEPAGE/index.qmd" <<'PYEOF'
import sys, re
path = sys.argv[1]
src = open(path).read()
if 'description:' not in src.split('---', 2)[1]:
    src = src.replace(
        'subtitle: "Tidsserier over deltakere på NAVs tiltak"',
        'subtitle: "Tidsserier over deltakere på NAVs tiltak"\n'
        'description: "Interaktiv app som viser deltakere på NAVs '
        'arbeidsmarkedstiltak, månedlig fra januar 2019 og frem til siste '
        'publiserte måned. Datakilde: NAV TILT-statistikk."',
        1
    )
    open(path, 'w').write(src)
PYEOF
        cp data/web/*.json "$HOMEPAGE/data/web/"
        log "Kopiering ferdig."
    else
        log "ADVARSEL: $HOMEPAGE finnes ikke — hopper over kopiering."
    fi
fi

log "=== Oppdatering ferdig — manuelle steg gjenstår: ==="
log "  1. cd $REPO && git status && git commit -am 'Månedlig oppdatering YYYY-MM'"
log "  2. cd ~/Documents/homepage && quarto publish quarto-pub --no-prompt --no-browser"
log "  3. cd ~/Documents/homepage && git status && git commit -am 'Oppdater arbeidsmarkedstiltak YYYY-MM'"
