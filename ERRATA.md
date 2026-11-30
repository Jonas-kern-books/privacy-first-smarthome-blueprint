# Community Errata & Breaking-Change Notes (`ERRATA.md`)

This file tracks schema adjustments, upstream software changes, and clarifications submitted after the print release of *The Privacy-First Smart Home Blueprint* (EN) and *Das 100 % lokale Smart Home* (DE).

---

## Baseline Reference Notes

- **Frigate 0.16 – 0.18+:** Native LPR (`lpr:`) and normalized zone/mask coordinates (`0.000`–`1.000`) are used throughout `02-frigate-nvr/`. If upgrading from Frigate 0.13 or 0.14, migrate pixel coordinates to `0.0–1.0` floats using Frigate's Web UI Masks/Zones editor.
- **Home Assistant `service:` -> `action:` Syntax:** All Home Assistant automations in this repository use modern `action:` syntax (`2024.8+`). Legacy instances running older Core releases use `service:` identically.
- **Ollama Context Window (`num_ctx`):** Newer Ollama defaults allocate large context windows automatically on some models; verify `ollama ps` shows `100% GPU` and explicitly pin `num_ctx: 4096` if VRAM spills to system RAM.

---

## Chapter-by-Chapter Errata

*(No critical print errata logged yet for First Edition baselines.)*

### Part I (Chapters 1–3)
- *Pending community notes.*

### Part II (Chapters 4–7)
- *Pending community notes.*

### Part III (Chapters 8–10)
- *Pending community notes.*

### Part IV (Chapters 11–12)
- *Pending community notes.*

---

## Submitting an Erratum or Fix

Found a typo, a cleaner YAML expression, or an upstream schema change in a newer Home Assistant / Frigate release? Open a GitHub Issue including:
1. **Book Edition & Chapter / Appendix** (e.g., `EN Ch. 7` or `DE Kap. 9`).
2. **Software Versions Tested** (e.g., `HA Core 2026.x`, `Frigate 0.18.x`).
3. **Observed Behavior vs. Corrected Snippet.**
