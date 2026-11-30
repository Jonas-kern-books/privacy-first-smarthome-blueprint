# Offline Voice Pipeline Sizing & Latency Budget (Chapter 8)

Target: **< 1,500 ms End-of-Speech Perceived Latency** (`0.8–1.2 s` for deterministic commands) on Trusted LAN (`10.20.10.42`) with zero WAN access.

---

## 1. Latency Budget Breakdown

| Pipeline Stage | Target Budget | Common Bottleneck | Production Fix |
| :--- | :--- | :--- | :--- |
| **VAD Silence Hang** | `500–650 ms` | Default `1.2–1.5 s` tail wait | Set silence threshold to `0.55–0.65 s` on satellite |
| **LAN Audio Framing** | `15–30 ms` | Wi-Fi power-save / weak 2.4 GHz | Disable `power_save`; use 5 GHz (`> -65 dBm`) or PoE |
| **STT Inference (`int8`)** | `120 ms` (`Speech-to-Phrase`) / `450 ms` (`small-int8`) | `fp32` precision + `beam_size: 5` | Force `--compute-type int8 --beam-size 1` |
| **Intent Match (`hassil`)** | `10–30 ms` | Sending lights through LLM | Enable `Prefer handling commands locally` |
| **Piper Streaming TTS** | `90–160 ms` | `high` checkpoint without streaming | Use `medium` ONNX checkpoint + sentence streaming |
| **Total Dead Air** | **`735–1,370 ms`** | `3,000+ ms` defaults | Consistently clears `< 1.5 s` wall on Intel N100 CPU |

---

## 2. English & German Model Matrix

| Engine / Checkpoint | EN / DE Strength | Hardware Minimum | Typical Latency |
| :--- | :--- | :--- | :--- |
| **`Speech-to-Phrase`** | **EN: Excellent / DE: Excellent** (entity grammar) | Raspberry Pi 4/5 or N100 CPU | `80–180 ms` |
| **`faster-whisper` `base-int8`** | EN: Strong / DE: Fair (weak on compounds) | Raspberry Pi 5 or N100 (`int8`, `beam=1`) | `250–400 ms` |
| **`faster-whisper` `small-int8`** | **EN: Excellent / DE: Strong** (German compounds) | Intel N100 / x86 mini-PC | `450–750 ms` |
| **`Piper` `medium` (`lessac` / `thorsten`)** | **EN & DE Sweet Spot** (`22.05 kHz`) | Raspberry Pi 4/5 or N100 CPU | `90–160 ms` (`RTF ~0.10`) |

---

## 3. Bilingual Household Pattern (No `language: auto`!)

Bind **two explicit Assist pipelines** instead of slow Whisper auto-detection:
1. **`English Local`** -> Wake word `Okay Nabu` -> Whisper `--language en` -> Piper `en_US-lessac-medium`.
2. **`Deutsch Lokal`** -> Wake word `Hey Jarvis` -> Whisper `--language de` -> Piper `de_DE-thorsten-medium`.

---

## 4. Verifying Offline Operation & Debug Traces

1. Start `docker compose -f docker-compose.wyoming.yml up -d` once to populate `./whisper-data` and `./piper-data`.
2. Block outbound WAN egress for both containers in your router firewall (Chapter 3) or Docker `internal: true` network.
3. Speak a command and open **Home Assistant -> Settings -> Voice Assistants -> Three-dot menu -> Debug** to verify `intent` executes in `10–40 ms` and total post-speech time stays `< 1,500 ms`.
