# Encrypted 3-2-1 Backup Strategy & Vital Five Checklist (Chapter 12)

## 1. The 3-2-1 Encrypted Backup Tiers

- [ ] **Copy 1 — Local NVMe (`5–7` Days):** Automated nightly AES-256 encrypted backup on host SSD for fast 90-second YAML rollbacks.
- [ ] **Copy 2 — Local NAS (`10.20.10.50`, `30` Days):** Home Assistant **Network Storage** SMB/NFS share (`Backup` usage) or Proxmox PBS snapshot surviving complete mini-PC hardware failure.
- [ ] **Copy 3 — Offsite Zero-Knowledge Vault (`30–90` Days):** Client-side AES-256 encrypted archive pushed to Backblaze B2 / S3 / Hetzner Storage Box / Nabu Casa / remote WireGuard NAS.

---

## 2. Lean Archive Sizing (`150–600 MB`, `< 2 Min`)

| Include Always | Exclude Always |
| :--- | :--- |
| Home Assistant `configuration.yaml`, `automations.yaml`, `.storage/` | Frigate `/media/frigate/recordings` & `/clips` (multi-TB loops) |
| Recorder database (`home-assistant_v2.db` or DB dump) | `./whisper-data` & `./piper-data` (re-downloadable weights) |
| Zigbee2MQTT (`configuration.yaml`, `database.db`, `coordinator_backup.json`) | Multi-GB Ollama GGUF model weights |
| ESPHome YAMLs, Mosquitto auth, Frigate `config.yaml` + `frigate.db` | Temporary OS swap/cache directories |

---

## 3. Two-Vault Emergency Key Custody

- [ ] Backup Encryption Key saved inside offline-capable password manager (**KeePassXC** / **Bitwarden** synced to two devices).
- [ ] Backup Encryption Key **printed on archival paper** and sealed inside your physical home fire safe.
- [ ] Never store the decryption key solely on the Home Assistant host or NAS!

---

## 4. Pre-Update & Vital Five Audit Rhythm

- [ ] Wait 5–7 days after monthly `.0` releases (`YYYY.M.1+`); check breaking changes for MQTT, Frigate, Zigbee2MQTT, and ESPHome.
- [ ] Run **Developer Tools -> YAML -> Check Configuration** (`ha core check`) and confirm fresh backup exists before updating.
- [ ] Quarterly: check **Settings -> System -> Repairs**, run `Spook` / `System Unavailable Entities Count` (`ha-health-watchdog.yaml`), and replace low coin cells.
