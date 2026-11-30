# Privacy-First Smart Home Blueprint (`privacy-first-smarthome-blueprint`)

**Companion Copy-Paste Baseline Configurations & Community Errata** for:
- **EN Edition:** *The Privacy-First Smart Home Blueprint: A Practical Field Guide to Home Assistant, Frigate NVR AI Cameras, and Offline Local Voice Control*
- **DE Edition:** *Das 100 % lokale Smart Home: Praxis-Handbuch für Home Assistant, Frigate KI-Kameras und offline Sprachsteuerung ohne Cloud*

> **Important Note on Versioning / Wichtiger Hinweis zur Versionierung:**  
> This repository is maintained as a **Copy-Paste Baseline Config & Community Errata** archive matching the reference architecture documented in the book. Upstream projects (`Home Assistant`, `Frigate NVR`, `Wyoming`, `Ollama`, `ESPHome`) evolve between releases—check [ERRATA.md](ERRATA.md) for community-submitted schema adjustments before pasting configurations into production.

---

## Tested Reference Baseline Versions

| Component | Tested Baseline | Role in Blueprint |
| :--- | :--- | :--- |
| **Home Assistant OS / Core** | `2025.x – 2026.x` | Central local automation & dashboard orchestrator |
| **Frigate NVR + `go2rtc`** | `0.18.x` | Local dual-stream NVR, OpenVINO detection & native LPR |
| **Wyoming Whisper / Piper** | `2.4.0` / `1.5.0` | Offline EN & DE speech-to-text and streaming neural TTS |
| **`linux-voice-assistant`** | OHF-Voice Mainline | Raspberry Pi + USB conference speakerphone satellite |
| **Ollama (Tool Calling)** | `qwen2.5:7b` / `qwen3:8b` (`Q4_K_M`) | Optional local conversational fallback (`num_ctx: 4096`) |

---

## Repository Index (Mapped to Book Chapters)

### Part I — Network Isolation (`01-network-vlans/`)
- **[01-network-vlans/vlan-firewall-matrix.md](01-network-vlans/vlan-firewall-matrix.md)** *(Chapter 3)* — 4-zone VLAN IP plan (`10.20.10.0/24` – `10.20.40.0/24`) and ordered stateful firewall rules.
- **[01-network-vlans/mdns-and-vpn-notes.md](01-network-vlans/mdns-and-vpn-notes.md)** *(Chapter 3)* — Avahi/mDNS reflector rules, Unbound/AdGuard `.home.arpa` split-DNS, and WireGuard split-tunnel VPN template.

### Part II — Frigate NVR, Zones & Native LPR (`02-frigate-nvr/`)
- **[02-frigate-nvr/docker-compose.yml](02-frigate-nvr/docker-compose.yml)** *(Chapter 5)* — Standalone Frigate container stack with VAAPI (`/dev/dri/renderD128`) & OpenVINO acceleration.
- **[02-frigate-nvr/.env.example](02-frigate-nvr/.env.example)** *(Chapter 5)* — Placeholder credentials template (copy to `.env`; never commit secrets).
- **[02-frigate-nvr/config-vaapi-dualstream.yaml](02-frigate-nvr/config-vaapi-dualstream.yaml)** *(Chapters 4–6)* — `go2rtc` restreaming, dual-stream math, normalized `motion.mask`, `exclude_street` car mask, and ground-plane zones.
- **[02-frigate-nvr/config-lpr-tuned.yaml](02-frigate-nvr/config-lpr-tuned.yaml)** *(Chapter 7)* — Native Frigate LPR with `1080p` pinch-point detection, regex validation, and `known_plates`.
- **[02-frigate-nvr/ha-frigate-alert-blueprint.yaml](02-frigate-nvr/ha-frigate-alert-blueprint.yaml)** *(Chapter 7)* — Home Assistant MQTT `frigate/events` automations for welcome floodlights and nighttime unknown-vehicle + open-garage alerts.

### Part III — Offline Local Voice & Hybrid LLM (`03-local-voice/`)
- **[03-local-voice/assist-pipeline-sizing.md](03-local-voice/assist-pipeline-sizing.md)** *(Chapter 8)* — Sub-1.5 s latency budget, EN/DE quantized model selection, and Assist Debug benchmarking guide.
- **[03-local-voice/docker-compose.wyoming.yml](03-local-voice/docker-compose.wyoming.yml)** *(Chapter 8)* — Production Wyoming `faster-whisper` (`small-int8`, `--beam-size 1`), `piper`, and optional `openwakeword` containers.
- **[03-local-voice/ollama-guardrails-prompt.md](03-local-voice/ollama-guardrails-prompt.md)** *(Chapter 10)* — Hardened TTS-safe system prompt, least-privilege entity exposure policy, and deterministic EN/DE `custom_sentences` + `intent_script`.
- **[03-local-voice/rpi-linux-voice-satellite/README.md](03-local-voice/rpi-linux-voice-satellite/README.md)** *(Chapter 9)* — Headless Raspberry Pi + USB conference speakerphone setup, ALSA pinning, `systemd` units, `journald` volatile RAM config, self-healing watchdog script, and media-ducking YAML.

### Part IV — Family Dashboards, Hardware Protection & 3-2-1 Recovery (`04-dashboards-automations/`, `05-backup-monitoring/`)
- **[04-dashboards-automations/door-garage-3state-template.yaml](04-dashboards-automations/door-garage-3state-template.yaml)** *(Chapter 11)* — Dual-reed 4-state garage door and entry lock+contact verification templates.
- **[04-dashboards-automations/safe-smartplug-shutoff.yaml](04-dashboards-automations/safe-smartplug-shutoff.yaml)** *(Chapter 11)* — OLED TV 20-minute `< 5 W` pixel-refresh protection + washing machine hysteresis & Zigbee door-reset automation.
- **[04-dashboards-automations/actionable-tv-doorbell-notify.yaml](04-dashboards-automations/actionable-tv-doorbell-notify.yaml)** *(Chapters 7 & 11)* — Collapsible `?bbox=1` mobile snapshots, conditional TV toast, and 30-minute snooze action.
- **[05-backup-monitoring/backup-321-checklist.md](05-backup-monitoring/backup-321-checklist.md)** *(Chapter 12)* — AES-256 encrypted 3-2-1 backup checklist, exclusions (`< 600 MB`), and Vital Five health reference.
- **[05-backup-monitoring/ha-health-watchdog.yaml](05-backup-monitoring/ha-health-watchdog.yaml)** *(Chapter 12)* — Home Assistant YAML sensor & alerts for unavailable entities, NVMe saturation (`> 85%`), and stale backups (`> 36 h`).
- **[05-backup-monitoring/restore-drill-runbook.md](05-backup-monitoring/restore-drill-runbook.md)** *(Chapter 12)* — Timed 20-minute bare-metal restore drill & Zigbee `coordinator_backup.json` cloning runbook.

---

## Before You Copy & Paste

1. **Replace All Placeholder IPs & Credentials:** All examples use RFC 1918 blueprint subnets (`10.20.10.42` for Home Assistant / Docker AI host, `10.20.10.50` for NAS, `10.20.30.x` for cameras) and dummy passwords.
2. **Never Expose Locks or Garages Blindly:** Review security guardrails in Chapters 7, 10, and 11 before connecting physical actuators.
3. **Never Commit Secrets:** Copy `02-frigate-nvr/.env.example` to `.env` locally; `.gitignore` keeps `.env`, `secrets.yaml`, and model caches out of Git.
