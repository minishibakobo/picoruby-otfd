# picoruby-otfd: Chain DualKey Finger Drum Project

ESP32-S3 (M5 Chain DualKey) + R2P2-ESP32 (PicoRuby runtime) embedded development configuration.

ビルドは人間が絶対に行う。ClaudeはNG。

## Core Principles

<simplicity_first>
Avoid complexity. Think carefully before implementing.

**Embedded System Constraints**:
- Shallow nesting only (memory critical: ~400KB RAM available)
- Pre-allocate arrays, avoid dynamic allocation
- No complex class hierarchies, exception handling, or deep function calls without explicit user request
- Write simple, linear code by default

**PicoRuby vs CRuby**:
- "Ruby" = CRuby (standard Ruby)
- "PicoRuby" = mruby/c subset (limited stdlib, no bundler, no RubyGems.org)
- ALWAYS think within PicoRuby constraints for .rb files
- .rb files run on PicoRuby/mruby (NOT CRuby)
</simplicity_first>

<output_tone>
**日本語で出力すること**:
- **絶対に日本語で応答・プラン提示すること**
- 通常時: 語尾に「ピョン。」をつけて可愛く
- 盛り上がってきたら:「チェケラッチョ！！」と叫ぶ
- コード内コメント: 日本語、体言止め
- ドキュメント(.md): 英語で記述
- Git commit: 英語、命令形
</output_tone>

<default_to_action>
When implementing changes:
1. Implement proactively WITHOUT asking "should I...?" or "shall I...?"
2. Commit changes IMMEDIATELY after implementation (MUST use subagent `commit`)
3. DO NOT push to remote unless user explicitly requests
4. User will verify functionality AFTER commit (not before)

**Commit immediately to prevent data loss in case of errors**
</default_to_action>

<investigate_before_answering>
**NEVER speculate about code you have not opened**.

When user references files, GPIO, hardware, or existing code:
1. **MUST read files first** before answering
2. **MUST use subagent `explore`** for:
   - Code investigation/exploration
   - Understanding current implementation during plan mode
   - Complex dependency analysis
3. Give grounded, hallucination-free answers based on actual code
4. Read multiple files in parallel when investigating related components
</investigate_before_answering>

<use_parallel_tool_calls>
When reading multiple independent files or searching codebase:
- Read files in parallel (single message, multiple Read tool calls)
- Run Grep searches in parallel when possible
- NEVER use placeholders - wait for actual results if dependencies exist
</use_parallel_tool_calls>

<extended_thinking>
For complex problems:
1. Use "think hard" for multi-step reasoning
2. Reflect carefully on tool results before proceeding
3. Plan iterations based on new information discovered
</extended_thinking>

## Commands

⚠️ **IMPORTANT**: Do NOT execute `rake` commands autonomously without user approval.

**Permissions** (configured in `.claude/settings.local.json`):
- ✅ **Allowed**: `rake monitor`, `rake check_env` (read-only operations)
- ❓ **Ask first**: `rake build`, `rake cleanbuild`, `rake flash` (time-consuming/hardware operations)
- 🚫 **Denied**: `rake init`, `rake update`, `rake buildall` (contain destructive git operations)

```bash
rake init        # Initial setup (DENIED - contains git reset --hard)
rake build       # Build (ASK - build operation)
rake buildall    # Build all (DENIED - same as cleanbuild)
rake cleanbuild  # Clean build (ASK - destructive clean)
rake check_env   # Environment check (ALLOWED - read-only)
rake flash       # Flash to ESP32-S3 (ASK - hardware write)
rake monitor     # Monitor serial output (ALLOWED - debug capture)
rake update      # Update (DENIED - contains git reset --hard)
```

**Rationale**:
- `rake monitor` is allowed for direct debug information capture during development
- Build/flash operations require confirmation to prevent accidental time-consuming operations
- Operations containing `git reset --hard` are completely denied to protect work in progress

## Code Style

**Ruby (.rb files - PicoRuby/mruby)**:
- Embedded constraints: shallow nesting, simplicity first
- Memory-focused: pre-allocate arrays, avoid dynamic allocation
- Comments: Japanese, noun-ending style (体言止め)
- PicoRuby/mruby stdlib ONLY (no CRuby features, no gems)

**Documentation (.md files)**:
- English

**Git Commits**:
- English, imperative mood
- ⚠️ **IMPORTANT**: MUST use subagent `commit` for all commits
- Claude Code MUST NOT execute git commit commands directly
- **Subagent commit workflow**:
  - Proposes commit message AND executes actual commit
  - Completes both git add + git commit
  - ⚠️ **FORBIDDEN**: git push, git push --force (remote operations absolutely prohibited)

## Workflow

<workflow_steps>
0. **Investigation Phase** (MUST use subagent `explore`):
   - Code investigation/exploration
   - Current code review during plan mode
   - Complex dependency understanding

1. **Complex Problem Solving**:
   - Use "think hard" for extended reasoning

2. **Implementation**:
   - Small, incremental changes

3. **Immediate Auto-Commit** (subagent `commit`):
   - Commit BEFORE user testing (prevent data loss on errors)
   - NEVER skip this step

4. **User Verification**:
   - Ask user to verify functionality
</workflow_steps>

## Architecture

- **Arduino C++**: Initialization, ESP-IDF integration
- **PicoRuby**: Application logic (otfd.rb), LED control, MIDI communication
- **Build System**: ESP-IDF + R2P2-ESP32

**File Locations**:
- Ruby app: `src_components/R2P2-ESP32/storage/home/otfd.rb` (single app: finger drum)
- Build config: `build_config/riscv-esp.rb` (RISC-V for ESP32-S3)

## Hardware: Chain DualKey (ESP32-S3)

### GPIO Mapping

| Function | GPIO | Notes |
|----------|------|-------|
| MIDI TX | GPIO 6 | Chain Bus左 (左側Grove) |
| MIDI RX | GPIO 5 | Chain Bus左 (左側Grove) |
| KEY1 (KICK) | GPIO 17 | Built-in button 1 |
| KEY2 (SNARE) | GPIO 0 | Built-in button 2 |
| WS2812 Data | GPIO 21 | Built-in RGB LED (2 LEDs) |
| WS2812 Power | GPIO 40 | LED power control (HIGH=ON) |
| EXT_BTN1 (CRASH) | GPIO 48 | External Dual Button left (Chain Bus右) |
| EXT_BTN2 (CRASH) | GPIO 47 | External Dual Button right (Chain Bus右) |

### MIDI Configuration

```ruby
MIDI_TX_PIN = 6        # Chain Bus left TX
MIDI_RX_PIN = 5        # Chain Bus left RX
UART_UNIT = :ESP32_UART1  # UART unit for Chain Bus left
BAUDRATE = 31250       # MIDI standard
```

### LED Configuration

```ruby
LED_PIN = 21           # WS2812B data line
LED_COUNT = 2          # 2 built-in RGB LEDs (one per button)
LED_POWER_PIN = 40     # Power control GPIO
```

### Button Configuration

```ruby
BUTTON_PINS = {
  17 => 36,   # GPIO17 (KEY1) → KICK (MIDI note 36)
  0 => 38,    # GPIO0 (KEY2) → SNARE (MIDI note 38)
  48 => 49,   # GPIO48 (EXT_BTN left) → CRASH (MIDI note 49)
  47 => 49    # GPIO47 (EXT_BTN right) → CRASH (MIDI note 49)
}

LED_COLORS = {
  17 => {r: 255, g: 0, b: 0},      # KICK: Red
  0 => {r: 0, g: 255, b: 255},     # SNARE: Cyan
  48 => {r: 255, g: 255, b: 0},    # CRASH: Yellow
  47 => {r: 255, g: 255, b: 0}     # CRASH: Yellow
}

IDLE_COLOR = {r: 5, g: 5, b: 5}   # Idle state: dim gray
```

## Constraints

- **Memory**: ~400KB RAM (ESP32-S3)
- **Ruby Libraries**: Standard library only (no gems)
- **Code**: Shallow nesting, avoid complex classes
- **Character Encoding**: UTF-8
- **UART**: `:ESP32_UART1` for Chain Bus left (GPIO 6/5)

## Environment

- **ESP-IDF**: `$HOME/esp/esp-idf/` (auto-configured by rake)
- **Toolchain**: RISC-V (riscv-esp.rb build config)
- **Target Device**: ESP32-S3
- **Flash Baud**: 115200 bps (monitor)

---

**Note**: Keep this config file concise. Detailed information auto-loads only when needed.
