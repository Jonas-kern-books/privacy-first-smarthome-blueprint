# Hybrid Intelligence: Ollama Guardrails, System Prompt & Custom Sentences (Chapter 10)

## 1. Hardened TTS-Safe Ollama System Prompt

Paste this directly into Home Assistant's **Ollama Integration -> Instructions** (with **Prefer handling commands locally** checked, `num_ctx: 4096`, `keep_alive: -1` or `30m`, `temperature: 0.2`):

```text
You are a concise, privacy-first local smart-home voice assistant running completely offline inside the user's home.

CRITICAL OUTPUT RULES (VOICE TTS):
1. Reply ONLY in plain spoken prose using 1 to 2 short sentences.
2. NEVER use Markdown formatting: no asterisks (*), no bullet lists, no numbered lists, no tables, no hashtags (#), no emojis, and no backticks.
3. Match the language of the user's request automatically (English or German).
4. Spell units naturally for speech (say "degrees" or "Grad", "percent" or "Prozent").

SAFETY AND ACCURACY GUARDRAILS:
5. Only reference devices, sensors, and rooms explicitly provided in the Home Assistant context. Never invent sensor readings, temperatures, or device states.
6. If asked to unlock doors, disarm alarms, or open garages, refuse politely and instruct the user to use their physical key, keypad, or authenticated Home Assistant phone app.
7. If you are unsure which room or device the user meant, ask one brief clarifying question instead of guessing.
```

---

## 2. Least-Privilege Entity Exposure Checklist (`<= 40` Entities)

- **Never expose writable:** `lock.*`, `cover.garage_door`, `alarm_control_panel.*`, `switch.server_rack`, `switch.basement_freezer`.
- **Expose read-only sensors instead:** `binary_sensor.front_door_contact`, `binary_sensor.garage_door_open`, `sensor.office_temperature`.
- **Keep total exposed entities <= 40** with clean **Area** mappings and 2–3 short spoken **Aliases** (`Deckenlicht`, `Rollladen`, `Desk Lamp`).

---

## 3. Deterministic Custom Sentences (`config/custom_sentences/de/home_routines.yaml`)

```yaml
language: "de"
intents:
  CheckOpenWindows:
    data:
      - sentences:
          - "(sind|ist) [noch] [irgendwo] [ein] fenster offen"
          - "welche fenster sind [noch] offen"
          - "fenstercheck"
  GoodNightRoutine:
    data:
      - sentences:
          - "gute nacht"
          - "wir gehen schlafen"
```

---

## 4. Matching `intent_script:` (`config/configuration.yaml` Excerpt)

```yaml
intent_script:
  CheckOpenWindows:
    speech:
      text: >
        {% set open_win = states.binary_sensor
           | selectattr('attributes.device_class', 'defined')
           | selectattr('attributes.device_class', 'eq', 'window')
           | selectattr('state', 'eq', 'on')
           | map(attribute='name') | list %}
        {% if open_win | length == 0 %}
          Alle überwachten Fenster sind geschlossen.
        {% else %}
          Folgende Fenster sind noch offen: {{ open_win | join(', ') }}.
        {% endif %}

  GoodNightRoutine:
    action:
      - action: light.turn_off
        target:
          area_id:
            - living_room
            - kitchen
            - office
      - action: media_player.media_pause
        target:
          entity_id: media_player.living_room_speaker
    speech:
      text: "Gute Nacht. Erdgeschosslichter und Medien wurden ausgeschaltet."
```
