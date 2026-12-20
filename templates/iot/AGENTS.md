# {{NAME}}

<!-- First session: ask me for every TODO. Never guess a pin or a version. -->

## 1. Target and toolchain

- Board and chip, with revision: TODO
- Framework and exact version: TODO (Arduino / ESP-IDF / STM32 HAL / Embassy)
- Flash and PSRAM: TODO
- Docs: use the `espressif-docs` MCP for ESP32 (limit 40 requests per hour).

## 2. Commands

| Job | Command |
| --- | --- |
| Build | `pio run` (or TODO) |
| Test on the PC | `pio test -e native` (or TODO) |
| Flash | `pio run -t upload --upload-port PORT`. Asks me every time |
| Log | `serial-log PORT --seconds 10 --until "ready"` |

- PORT is `COM3` on Windows, `/dev/ttyUSB0` or `/dev/ttyACM0` on Linux.
- Never open a serial monitor (`pio device monitor`, `idf.py monitor`). It
  waits forever. `serial-log` always stops by itself.
- Flash only a bench board. I flash hardware that is mounted in a vehicle.

## 3. Pins

| Pin | Use | Note |
| --- | --- | --- |
| TODO | TODO | |

- Forbidden pins: TODO (flash, strapping, ADC2 together with Wi-Fi on ESP32)
- A pin that is not in this table is not available. Ask me.

## 4. Memory, interrupts, timing

- No heap allocation, no logging and no blocking call in an ISR.
- An ISR and a task share data through a queue, an atomic or a critical
  section. `volatile` alone is not enough.
- No `delay()` in the main loop. Concurrency model: TODO (tick state machine /
  FreeRTOS tasks / Embassy)
- Every wait has a timeout. Say what happens on a timeout, a lost sensor and a
  watchdog reset.

## 5. Where the facts are

- `docs/`: datasheet excerpts and schematics. Read only the one you need.

## Before you say it works

1. The build has no new warnings. Report flash and RAM use.
2. Logic that does not need hardware has a test that runs on the PC.
3. Say clearly what was only compiled and what really ran on the board.

## Agents

- The main agent writes the code. A second agent only reviews: it does not
  edit, commit or push.
- Never read `.env` or `.dev.vars`. Use `.env.example` for the names.
