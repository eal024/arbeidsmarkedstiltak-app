# Fremdriftslogg — arbeidsmarkedstiltak-app

Nyeste øverst. Korte entries — én ved hver naturlig pause, ikke kun ved øktslutt.

---

## 2026-05-24 — Fase 0 fullført, stack byttet til Quarto + OJS + Plot.js

**Gjort:**
- Verifikasjonstest av Shinylive: bundle ble 108 MB → forkastet
- Vurdert alternativer (A–E i `notater/2026-05-24_implementeringsplan.md`), valgt **Quarto + OJS + Plot.js**
- Skrevet `2026-05-24_ojs_test.qmd` — fungerer, render < 2 sek
- Arkivert Shinylive-utkast til `legacy/`
- Oppdatert CLAUDE.md (metodisk beslutning + stack-notat)
- Skrevet full implementeringsplan (Fase 0–6)

**Filer endret:**
- `CLAUDE.md`, `log/todo.md`
- Nye: `2026-05-24_ojs_test.qmd`, `notater/2026-05-23_designplan.md`, `notater/2026-05-24_implementeringsplan.md`
- Arkivert: `legacy/2026-05-23_shinylive_test*`, `legacy/app_shinylive/`

**Neste:** Fase 1a — inventar over NAV TILT-filer (hva har vi, hva mangler).

---

## 2026-05-23 — Prosjekt opprettet

Se `2026-05-23_oppstart.md` for detaljer. Repo opprettet via `/nytt-repo`, pipeline + data kopiert fra `literature-almp/`. Opprinnelig stack: Shinylive.
