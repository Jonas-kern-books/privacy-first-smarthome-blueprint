# 20-Minute Bare-Metal Restore Drill Runbook (Chapter 12)

Practice this timed drill once a year onto a spare `~250 GB` SSD or isolated Proxmox test VM **before** hardware fails.

---

## Phase 1 (Minutes 0–4): Bare-Metal Flash & Static IP Binding
1. Swap in the spare NVMe SSD and flash clean **Home Assistant OS** (or spin up a fresh HA OS VM).
2. Connect Ethernet to your Trusted LAN switch (`VLAN 10`) and bind MAC reservation to **`10.20.10.42`**.

## Phase 2 (Minutes 4–8): Onboarding & AES-256 Decryption
1. Open `http://10.20.10.42:8123` -> click **Restore from Backup**.
2. Upload latest `.tar` archive from NAS (`10.20.10.50`) or Offsite Vault.
3. Enter your printed **Emergency Encryption Key** -> select **Full Restore**.

## Phase 3 (Minutes 8–14): Automated Unpack & Boot
1. Wait for Core, `.storage/`, recorder DB, and pinned add-ons (Mosquitto, Zigbee2MQTT, ESPHome, Frigate) to unpack and boot cleanly.
2. Sign in and check **Settings -> System -> Repairs**.

## Phase 4 (Minutes 14–17): Hardware & Accelerator Paths
- **PoE Zigbee Coordinator (e.g., SLZB-06):** Reconnects automatically via LAN IP/TCP with zero USB passthrough tweaks.
- **USB Zigbee Coordinator:** Verify `/dev/serial/by-id/usb-...` on a USB 2.0 extension cable.
- **Frigate VAAPI:** Confirm `/dev/dri/renderD128` passes through cleanly.

## Phase 5 (Minutes 17–20): Critical-5 Smoke Test
1. **Lighting:** Toggle one physical wall switch + one dashboard Tile.
2. **Frigate:** Open one live `go2rtc` camera stream + confirm MQTT detection event.
3. **Offline Voice:** Say *"Okay Nabu, what time is it?"* -> confirm `< 1.5 s` Piper response.
4. **WireGuard VPN:** Test remote access over cellular 5G.
5. **Backups:** Verify nightly encrypted NAS backup schedule (`10.20.10.50`) is active and run one test snapshot.

---

## Cloning a Dead Zigbee Coordinator (Without Re-Pairing 80 Devices)
1. Keep `/config/zigbee2mqtt/coordinator_backup.json` inside your automated encrypted 3-2-1 backups.
2. Plug in a spare coordinator (`SLZB-06` or CC2652P USB stick), update the port/IP in Zigbee2MQTT config, and start Zigbee2MQTT.
3. Zigbee2MQTT restores your preserved PAN ID, network keys, and IEEE address onto the new radio automatically.
