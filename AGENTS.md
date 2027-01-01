# ÜBERSAW

Instructions for coding agents. JP-8000 supersaw for the Daisy Patch SM (Eurorack): 24-bit
fixed-point, 7 naive saw oscillators, pitch-tracked HPF. C++14, test-first with doctest.

There are two targets:

- **Prototype:** Electrosmith's patch.Init(), used to test the firmware first.
- **Finished module:** our own 12 HP control board, with FINE and WIDTH knobs and stereo output. Same
  Patch SM, other pins. Chosen at compile time with `UBERSAW_BOARD`.

## Commands

Use the `mise run` tasks; they wrap libDaisy's makefiles.

| Task | Result |
|---|---|
| `mise run libs` | Submodules and libraries: once on a fresh clone, and after a submodule update |
| `mise run test` | Desktop unit tests, no hardware needed |
| `mise run build` | `build/uebersaw.bin`, for the patch.Init() |
| `mise run build-board` | `build-board/uebersaw.bin`, for our own board |
| `mise run build-scope` | `build-scope/uebersaw.bin`, test signals and CPU load on the patch.Init() |
| `mise run build-scope-board` | CPU load of the board firmware, also measured on the patch.Init() |
| `mise run check-hardware` | Electrical and board rules check (KiCad 10) |
| `mise run fab` | Order package of the control board |
| `mise run manuals` | Test manuals as PDF (typst) |

Flash from <https://flash.daisy.audio> in Chrome: hold BOOT, press and release RESET, release BOOT.

## Project structure

```text
src/main.cpp        entry point, audio callback, pins of both targets
src/supersaw.*      the engine: SuperSaw, 24-bit helpers (Wrap24, Mul24)
src/voct.h          V/Oct and knob + CV math
src/panel_io.h      helpers for our own board: FINE, WIDTH, LED
tests/              desktop tests (doctest)
hardware/           control board: KiCad files, footprints, order package
panel/              bare faceplate: holes only
docs/               algorithm, build guide, controls, BOM, board design, test manuals
libDaisy/, DaisySP/ git submodules
```

## Architecture

### SuperSaw Engine (`src/supersaw.h`, `src/supersaw.cpp`)

- 7 oscillators (`NUM_OSCS = 7`) as 24-bit signed phase accumulators
- Integer overflow at 24-bit boundary IS the sawtooth discontinuity (no wavetable)
- Asymmetric detune table: `{0, 128, -128, 816, -824, 1408, -1440}`
- Detuning is pitch-proportional: `voice_detune = (kDetuneTable[i] * pitch * detune) >> 7`
- Center osc at full volume, 6 side oscs scaled by mix parameter
- One-pole pitch-tracked HPF on output
- xorshift32 PRNG randomizes phases on gate trigger
- `SlideModel` in `tests/test_supersaw.cpp` is the code on the 39C3 slide. The authentic engine must
  stay bit-exact with it

### Dual Processing Modes

- `ProcessAuthentic()` — 24-bit fixed-point, matches original TC170C140 hardware
- `ProcessFloat()` — floating-point approximation for A/B comparison
- Selected via `SetAuthentic(bool)`, defaults to `true`

### Audio Config

- Sample rate: 96 kHz (closest to JP-8000's 88.2 kHz)
- Block size: 4 samples (~42 us per callback)
- patch.Init(): mono on both outputs. Our board: stereo, `SetSpread()` from the WIDTH knob

## Key Conventions

### Wrap24 on Phase, Never on the Mix Sum

Phase accumulator updates MUST be followed by `Wrap24()`: the overflow is the saw edge.
The mix sum and HPF MUST NOT wrap: the ESP2 accumulates in 30 bits and saturates on store.
Wrapping the sum folds the waveform (it hit ~49% of samples at full mix).

```cpp
saw_[i] = Wrap24(saw_[i] + pitch_inc_ + voice_detune);
sum += saw_[i];  // no wrap
```

### Knob + CV Parameter Pattern

All parameters follow: `final = clamp(knob + (cv_bipolar * 0.5), 0.0, 1.0)`

- `GetAdcValue(CV_1..CV_8)` is already bipolar: -1.0 (-5V) to +1.0 (+5V), unpatched = 0.0
- Knobs read 0.0-1.0 on every pin: they span 0V to +5V on the `CV` pins, 0V to 3.3V on the `ADC` pins
- Use `KnobPlusCv()` and `VoctToFreq()` from `src/voct.h`; never rescale CV by hand
- The channels differ per target, see Hardware

### Naming

- Private members: `trailing_underscore_` (e.g., `pitch_inc_`, `sample_rate_`)
- Static constants: `kCamelCase` (e.g., `kDetuneTable`)
- Public methods: `CamelCase`, helper functions: `camelCase`

### 24-bit Constants

```cpp
INT24_MAX   =  8388607   // (2^23) - 1
INT24_MIN   = -8388608   // -(2^23)
INT24_RANGE = 16777216   // 2^24
```

## Hardware

| | patch.Init() | Our board |
|---|---|---|
| PITCH, DETUNE, MIX, TONE knobs | `CV_1`-`CV_4` | `ADC_9`-`ADC_12` |
| FINE, WIDTH knobs | - | `CV_5`, `CV_6` |
| V/OCT, DETUNE, MIX, TONE jacks | `CV_5`-`CV_8` | `CV_1`-`CV_4` |
| Gate in | `gate_in_1` | `gate_in_1` |
| Mode toggle | `B8` | `B8`, up = authentic |
| Button | `B7` | none |
| LED, on `CV_OUT_2` | gate | soft glow = running, bright = gate |

- The Patch SM crosses `CV_5`-`CV_8` internally and libDaisy undoes it: channel `CV_5` is pin C6, and
  the jack labels on the patch.Init() are right
- STM32H750 ARM Cortex-M7 @ 480 MHz, hardware FPU
- Hardware object: `DaisyPatchSM hw` (namespace `daisy::patch_sm`)
- Audio callback: no malloc, no blocking I/O. A block must be ready every 41.67 us
- CPU load is not measured yet: tests 12 and 13 in `docs/test-manuals/prototype.pdf`

## Control board and panel

- This repo is public. It holds only a bare panel. Our own panel drawing is closed source: never add
  it here, nor pictures of it
- Part positions are shared by the control board and every panel. Never move a hole in only one of
  them: change `hardware/ubersaw-control.kicad_pcb` and `panel/panel.toml` together, and say that our
  own panel must follow
- After a board change run `mise run check-hardware`, then `mise run fab`. After a panel change run
  `rackface -C panel export --bare`
- Order files go stale without a warning: rebuild them in the same commit as the change
- Licences differ per folder, see the README. Keep `hardware/lib/LICENSES.md` up to date

## Workflow

Write the test first: failing test, smallest change, refactor. All tests must pass before the work is
done. When fixing a bug, start with a test that shows it.

If a change affects what you hear, measure or connect, update the test manuals in
`docs/test-manuals/` too. Their expected values are simulated from the engine with
`figures/generate.cpp`.

## Current phase

The firmware is ready for its first hardware test on the patch.Init(). Order the boards after that.
Next: CPU load, then V/Oct calibration, which does not exist yet.
