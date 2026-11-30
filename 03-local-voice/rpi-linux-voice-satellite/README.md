# Raspberry Pi + USB Conference Speakerphone Voice Satellite (`linux-voice-assistant`)

Deployment files for **Chapter 9** turning a Raspberry Pi Zero 2 W / Pi 4 + bus-powered USB conference speakerphone (e.g., Anker PowerConf S330, Jabra Speak 410/510, Poly Sync 20) into an unattended far-field ESPHome voice satellite (`:6053`).

---

## Quick Deployment Steps (Raspberry Pi OS Lite 64-bit)

1. **Power Supply Check:** Use an official **`5.1 V / 3.0 A`** PSU or `>= 2.5 A` PoE splitter. Underpowered phone chargers cause USB speakerphone brownouts.
2. **Pin Symbolic ALSA Device Name (Never `hw:1,0`!):**
   ```bash
   arecord -l
   aplay -L | grep -E "default:|plughw:|CARD="
   aplay -D plughw:CARD=S330,DEV=0 /usr/share/sounds/alsa/Front_Center.wav
   ```
3. **Install `linux-voice-assistant` under `/opt/linux-voice-assistant`:**
   ```bash
   sudo apt-get update && sudo apt-get install -y python3-venv python3-pip libportaudio2 alsa-utils git
   sudo useradd -r -m -s /bin/bash -G audio voice || true
   sudo mkdir -p /opt/linux-voice-assistant && sudo chown voice:voice /opt/linux-voice-assistant
   sudo -u voice bash -c '
     cd /opt/linux-voice-assistant
     git clone https://github.com/OHF-Voice/linux-voice-assistant.git .
     python3 -m venv .venv
     .venv/bin/pip install --upgrade pip
     .venv/bin/pip install -e .
   '
   ```
4. **Install `systemd` Service, Volatile `journald` & Watchdog Timer:**
   ```bash
   sudo cp linux-voice-assistant.service /etc/systemd/system/
   sudo mkdir -p /etc/systemd/journald.conf.d
   sudo cp volatile-voice.conf /etc/systemd/journald.conf.d/
   sudo cp voice-satellite-watchdog.sh /usr/local/bin/
   sudo chmod +x /usr/local/bin/voice-satellite-watchdog.sh
   sudo cp voice-watchdog.service voice-watchdog.timer /etc/systemd/system/
   sudo systemctl daemon-reload
   sudo systemctl restart systemd-journald
   sudo systemctl enable --now linux-voice-assistant.service voice-watchdog.timer
   ```
5. **Disable Wi-Fi Power Saving (Recommended on Wall Nodes):**
   ```bash
   sudo iw dev wlan0 set power_save off
   ```
6. **Adopt in Home Assistant:** Auto-discovered via ESPHome (`:6053`) or added manually via static IP (`10.20.20.x:6053`), assigned to its room **Area**, and paired with `ha-media-ducking.yaml`.
