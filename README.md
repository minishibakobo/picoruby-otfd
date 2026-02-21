# picoruby-otfd: Chain DualKey Finger Drum

A PicoRuby (R2P2-ESP32) application for **M5 Chain DualKey (ESP32-S3)** that turns the device into an interactive MIDI finger drum instrument.

## Overview

**picoruby-otfd** is a dedicated ESP32-S3 finger drum controller with:
- **4 drumpad buttons**: 2 built-in buttons (GPIO 17, 0) + 2 external M5 Dual Button Unit buttons (GPIO 48, 47)
- **MIDI sound synthesis**: Real-time MIDI communication (31250 bps) with external drum machine/synthesizer
- **RGB LED feedback**: 2 built-in WS2812B RGB LEDs (GPIO 21), one per button, with instant visual feedback
- **Responsive control**: IRQ-based edge-triggered GPIO interrupts for minimal latency
- **4 drum voices**: KICK, SNARE, CRASH (external buttons), with independent color mapping

## Hardware

**Device**: M5 Chain DualKey (ESP32-S3)

**Configuration**:
```
┌─────────────────────┐
│  Chain DualKey      │
├─────────────────────┤
│ KEY1 (GPIO17)       │ ──→ KICK (MIDI note 36) + Red LED
│ KEY2 (GPIO0)        │ ──→ SNARE (MIDI note 38) + Cyan LED
├─────────────────────┤
│ Chain Bus (left)    │
│ GPIO6 (TX)          │ ──→ MIDI OUT (31250 bps)
│ GPIO5 (RX)          │ ──→ MIDI IN
└─────────────────────┘
```

**External Expansion**:
```
M5 Dual Button Unit (via Chain Bus right):
├── GPIO48 ──→ CRASH (MIDI note 49) + Yellow LED
└── GPIO47 ──→ CRASH (MIDI note 49) + Yellow LED
```

## File Structure

```
picoruby-otfd/
├── src_components/R2P2-ESP32/
│   ├── storage/home/
│   │   └── otfd.rb                    # Main finger drum application
│   └── components/picoruby-esp32/
│       └── picoruby/build_config/
│           └── riscv-esp.rb           # RISC-V (ESP32-S3) build config
├── Rakefile                           # Build automation (rake init, build, flash, etc.)
├── CLAUDE.md                          # Project development guidelines
├── README.md                          # This file
└── .gitignore                         # Git exclusions
```

## Quick Start

**Prerequisites**:
- ESP-IDF installed at `$HOME/esp/esp-idf/`
- Homebrew with OpenSSL (macOS)
- M5 Chain DualKey device

**Setup**:
```bash
# Step 1: Initialize project and build environment
rake init

# Step 2: Build the application
rake build APP=otfd

# Step 3: Flash to Chain DualKey
rake flash

# Step 4: Monitor serial output (debug)
rake monitor
```

## Usage

### Button Mapping

| Button | GPIO | Sound | Color |
|--------|------|-------|-------|
| KEY1 (internal) | 17 | KICK | Red |
| KEY2 (internal) | 0 | SNARE | Cyan |
| EXT_BTN_L | 48 | CRASH | Yellow |
| EXT_BTN_R | 47 | CRASH | Yellow |

### LED States

- **Idle**: Dim gray (RGB 5,5,5)
- **On Press**: Full brightness color for pressed button
- **Update Rate**: Every 10ms

### MIDI Output

```
Protocol: MIDI over UART
Baud: 31250 (standard MIDI)
Port: Chain Bus left (GPIO 6=TX, GPIO 5=RX)
Unit: ESP32_UART1
Message: Note On (0x99) + note + velocity (0x7F)
```

## Development

**Edit otfd.rb**:
```bash
# Modify the application
vim src_components/R2P2-ESP32/storage/home/otfd.rb

# Build and flash
rake build APP=otfd && rake flash
```

**Common Tasks**:
```bash
rake -T            # List all available rake tasks
rake check_env     # Verify ESP-IDF environment
rake monitor       # Show device serial output (Ctrl+C to exit)
rake cleanbuild    # Full rebuild (slow but thorough)
```

## Architecture

```
otfd.rb (PicoRuby application)
  ├── FingerDrum class
  │   ├── BUTTON_PINS: GPIO → MIDI note mapping
  │   └── play_note(pin): Send MIDI Note On message
  ├── DualKeyLED class
  │   ├── FLASH_COLORS: GPIO → RGB mapping
  │   ├── flash(pin): Set LED to button color
  │   └── show_idle(): Display idle state
  ├── UART communication (MIDI at 31250 bps)
  ├── GPIO interrupts (EDGE_FALL trigger, 150ms debounce)
  └── Main loop: IRQ.process + LED idle update
```

## Performance

- **Latency**: <10ms (IRQ-based, no polling)
- **Debounce**: 150ms (eliminates button chatter)
- **Memory**: ~250KB used (ESP32-S3: 400KB available)
- **LED Update**: 10ms cycle

## Building from Source

**System Dependencies**:
- macOS: Homebrew + openssl (required by esp-idf)
- Linux: gcc, make, python3

**Build Process**:
1. `rake init` clones R2P2-ESP32 runtime into `components/`
2. Compiles Ruby (.rb) to mruby bytecode (.mrb) using `picorbc`
3. Triggers ESP-IDF build for ESP32-S3 target
4. Produces `build/firmware.bin` for flashing

## Troubleshooting

**Serial connection fails**:
```bash
# Identify device port
ls /dev/cu.usbserial*

# Set explicit port
ESPPORT=/dev/cu.usbserial-XXXXXX rake monitor
```

**MIDI not working**:
1. Verify `otfd.rb` has correct MIDI_TX_PIN (6) and MIDI_RX_PIN (5)
2. Check MIDI device `:ESP32_UART1` assignment
3. Confirm baud rate is 31250
4. Test with external MIDI monitor on host computer

**Button not responding**:
1. Check GPIO number in BUTTON_PINS hash
2. Verify debounce timing (currently 150ms)
3. Enable DEBUG mode in otfd.rb to see button press logs

## References

- [M5 Chain DualKey Documentation](https://docs.m5stack.com/ja/chain/Chain_DualKey)
- [PicoRuby Docs](https://picoruby.org/)
- [R2P2-ESP32 Repository](https://github.com/picoruby/R2P2-ESP32)
- [MIDI Specification](https://en.wikipedia.org/wiki/MIDI)

## License

Educational example for PicoRuby development on ESP32-S3.
