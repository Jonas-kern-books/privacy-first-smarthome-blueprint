#!/usr/bin/env bash
# /usr/local/bin/voice-satellite-watchdog.sh
set -euo pipefail

GATEWAY_IP="10.20.10.1"
USB_AUDIO_MATCH="S330"
SERVICE_NAME="linux-voice-assistant.service"

# 1. Verify USB conference speakerphone is still enumerated in ALSA
if ! arecord -l | grep -qi "${USB_AUDIO_MATCH}"; then
  logger -t voice-watchdog "USB audio device '${USB_AUDIO_MATCH}' missing; restarting service."
  systemctl restart "${SERVICE_NAME}"
  exit 0
fi

# 2. Verify gateway reachability (detect silent Wi-Fi drop)
if ! ping -c 2 -W 2 "${GATEWAY_IP}" >/dev/null 2>&1; then
  logger -t voice-watchdog "Gateway ${GATEWAY_IP} unreachable; bouncing wlan0."
  ip link set wlan0 down && sleep 2 && ip link set wlan0 up
  sleep 4
  systemctl restart "${SERVICE_NAME}"
  exit 0
fi

# 3. Verify voice daemon itself is active
if ! systemctl is-active --quiet "${SERVICE_NAME}"; then
  logger -t voice-watchdog "${SERVICE_NAME} inactive; restarting."
  systemctl restart "${SERVICE_NAME}"
fi
