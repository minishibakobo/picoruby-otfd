# picoruby-otfd

A MIDI finger drum for the **M5 Chain DualKey (ESP32-S3)**, written in PicoRuby on [R2P2-ESP32](https://github.com/picoruby/R2P2-ESP32). The app is `src_components/R2P2-ESP32/storage/home/otfd.rb`.

## Buttons

| Button | GPIO | Drum (MIDI note) | LED color |
|---|---|---|---|
| KEY1 (built in) | 17 | Kick (36) | Red |
| KEY2 (built in) | 0 | Snare (38) | Cyan |
| Left button of a Dual Button unit on the right Chain Bus | 48 | Crash (49) | Yellow |
| Right button of the same unit | 47 | Crash (49) | Yellow |

- A press sends a note-on on MIDI channel 10 with velocity 127. The same button is ignored for the next 150 ms
- Both built-in LEDs flash in the color of the button, then go back to dim gray

| Other pins | GPIO |
|---|---|
| MIDI (31250 bps), on the left Chain Bus | TX 6, RX 5. Nothing reads RX |
| Built-in LEDs (WS2812, 2) | 21, power on 40 |

## Build and flash

You need:

- [ESP-IDF](https://github.com/espressif/esp-idf/tree/v5.5.4) v5.5, in `~/esp/esp-idf` or where `IDF_PATH` points
- The CRuby in `.ruby-version`, with Bundler
- git and a C compiler

```bash
rake init APP=otfd    # get R2P2-ESP32 and build. Once
rake flash
rake monitor          # Ctrl-] quits
```

`APP` names the app that starts when the board starts. Without it the board starts the R2P2 shell. After an edit:

```bash
rake build APP=otfd && rake flash
```

`rake -T` lists the tasks. Every task also runs with [picorake](https://github.com/minishibakobo/picorake), which is rake on PicoRuby.

| Variable | Meaning |
|---|---|
| `PORT` | The serial port. Without it, the connected board is found |
| `FLASH_BAUD` | The speed of `rake flash`. 115200 when not set |

`rake init` puts R2P2-ESP32 in `components/`, which is not in git. It copies the gems of `src_components/R2P2-ESP32/mrbgems`, adds `build_config/app_gems.rb` to the build config of R2P2-ESP32, and compiles the app to `.mrb`. The app runs on the mruby/c VM.

## Tests

`rake test` needs no board and no ESP-IDF. It needs [`pico`](https://github.com/minishibakobo/picoruby-selfhost) and the PicoRuby in `pico.yml`. It compiles the app with the `mrbc` of that PicoRuby, then runs it with stand-ins for the parts (`test/parts`) and checks what goes to MIDI and to the LEDs.

```bash
rake test
bundle install && rake lint    # RuboCop on the code that CRuby runs
```

The tests run on the mruby VM of the host. Timing, sound, light and the firmware build itself have to be checked with the board. The firmware build with the versions below and the app on it are not yet verified on a board.

## Versions

| What | Where |
|---|---|
| R2P2-ESP32, and with it the PicoRuby of the firmware | `R2P2_COMMIT` in `Rakefile` |
| The PicoRuby and the tools of the tests | `pico.yml`, `pico.lock` |
| esp_flash, RuboCop | `Gemfile.lock` |

The PicoRuby in `pico.lock` has to be the one R2P2-ESP32 uses; `rake init` stops when they differ. After changing `R2P2_COMMIT`, run `rake update`, which deletes `components/R2P2-ESP32` and builds again.

## License

MIT (see `LICENSE`). `src_components/R2P2-ESP32/mrbgems/picoruby-ws2812` is by Miyuki Koshiba, also MIT.
