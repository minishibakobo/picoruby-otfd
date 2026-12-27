---
name: finger-drum
description: Lists what has to change together in otfd.rb, the finger drum for the M5 Chain DualKey, and the pin and LED traps of that board. Use when adding or changing a button, a drum note, an LED color, the debounce time or the main loop of otfd.rb.
---

# Finger drum

## One button is in four places of otfd.rb

1. `FingerDrum::BUTTON_PINS`: GPIO to MIDI note
2. `DualKeyLED::FLASH_COLORS`: the same GPIO to a color. A missing entry stops the app at the first press
3. A `GPIO.new(pin, GPIO::IN|GPIO::PULL_UP)` and its `irq` with `capture: {drum:, led:, pin:}`
4. The `unregister` at the end of the file

Add the button to `BUTTONS` in `test/otfd_test.rb` as well, and run `rake test`.

## Traps

- GPIO0 (KEY2) is also the boot pin. Holding it during a reset starts the download mode instead of the app
- The LEDs get power only while GPIO40 is high
- GPIO5 and GPIO6 (MIDI) and GPIO47 and GPIO48 (the external Dual Button) are the two Chain Bus connectors, left and right
- Handlers run inside `IRQ.process`, so a press waits for the main loop. The loop sleeps 2 ms a turn
- `show_idle` runs every 5 turns and overwrites the flash, so a flash is visible for about 10 ms at most. Both LEDs always show the same color

The LED driver, `src_components/R2P2-ESP32/mrbgems/picoruby-ws2812`, is a copy with an API of its own (`WS2812.new(RMTDriver.new(pin))`, `show_rgb`). The current ksbmyk/picoruby-ws2812 cannot replace it without rewriting the app.
