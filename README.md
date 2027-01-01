# ÜBERSAW

<p align="center">
  <a href="https://github.com/butteranvil"><img src="https://raw.githubusercontent.com/butteranvil/butteranvil/master/logos/butter-anvil-github.png" alt="Butter Anvil logo: a melting golden anvil" width="160"></a>
</p>

A module by [Butter Anvil](https://github.com/butteranvil).

**The Roland JP-8000 supersaw, recreated for Eurorack.**

ÜBERSAW brings the JP-8000 supersaw to the [Electro-Smith Daisy Patch Init](https://electro-smith.com/products/patch-init). Its oscillators follow the algorithm that was reverse engineered from the original chip and shown at 39C3 in December 2025: seven saws in 24-bit fixed-point arithmetic.

It is close, not identical. It runs at 96 kHz instead of 88.2 kHz, and what the published algorithm leaves open is our own choice: the high-pass filter, how the parameters are scaled, and the knob curves, which use Adam Szabo's measurements. [docs/algorithm.md](docs/algorithm.md) has the details.

The JP-8000's Supersaw oscillator — seven detuned sawtooth waves through a pitch-tracked high-pass filter — defined the sound of trance music from Darude's *Sandstorm* to an entire generation of electronic music. For nearly 30 years the exact algorithm was unknown. Now it runs in your rack.

## Features

- **Published oscillator algorithm** — 7 naive sawtooth phase accumulators with the original asymmetric detune table `{0, 128, -128, 816, -824, 1408, -1440}`; a test checks them bit for bit against the 39C3 slide, up to the high-pass
- **24-bit fixed-point arithmetic** — emulates the integer overflow wrapping behavior of the original hardware that gives the supersaw its unique character
- **96 kHz sample rate** — closest available match to the JP-8000's internal 88.2 kHz, preserving the aliasing characteristics that contribute brightness without harshness
- **Pitch-tracked high-pass filter** — removes sub-fundamental aliasing products, as in the original; ours is a simple one-pole
- **Full CV control** — 1V/Oct pitch input, CV-controllable detune, mix, and filter with dedicated knobs for each
- **Random phase on trigger** — each gate trigger randomizes oscillator phases, matching the JP-8000's note-on behavior
- **10 HP Eurorack module** — runs on the open-source Daisy Patch Init platform

## Hardware

- [Electro-Smith Daisy Patch Init](https://electro-smith.com/products/patch-init) (10HP, Eurorack)
- STM32H750 ARM Cortex-M7 @ 480 MHz
- 24-bit audio codec, stereo I/O
- 4 CV inputs, 4 knobs, 2 gate inputs, 2 audio outputs

Our own 12 HP version has a [control board](docs/superpowers/specs/2026-12-31-control-pcb-design.md),
a [panel](panel/README.md), a [plain panel](panel/plain) to order yourself, and a
[BOM](docs/bom.md). There are test manuals for the [prototype](docs/test-manuals/prototype.pdf) and the [finished module](docs/test-manuals/module.pdf).

## Control mapping

| Control   | Function           | Range / Notes                        |
|-----------|--------------------|--------------------------------------|
| Knob 1    | Pitch (coarse)     | Base frequency select                |
| Knob 2    | Detune             | 0 = unison → max = full JP-8000 spread |
| Knob 3    | Mix                | Center vs. side oscillator balance   |
| Knob 4    | Tone               | HPF cutoff offset from pitch-track   |
| CV 1      | 1V/Oct pitch       | Standard Eurorack V/Oct              |
| CV 2      | Detune mod         | Adds to Knob 2                       |
| CV 3      | Mix mod            | Adds to Knob 3                       |
| CV 4      | Tone mod           | Adds to Knob 4                       |
| Gate 1    | Note trigger       | Randomizes oscillator phases         |
| Gate 2    | (reserved)         | Future use                           |
| Audio L   | Supersaw out       | Main output                          |
| Audio R   | Supersaw out       | Duplicated mono output               |
| Toggle    | Mode               | Authentic (24-bit) vs. modern (float)|
| Button    | Manual trigger     | Acts as gate when no CV connected    |
| LED       | Gate indicator     | Lights on active gate                |

## Quick start

```bash
# Clone with submodules
git clone --recurse-submodules https://github.com/butteranvil/ubersaw.git
cd ubersaw

# Build the libraries (first time only)
cd libDaisy && make && cd ..
cd DaisySP && make && cd ..

# Build the firmware
make

# Flash to Daisy (hold BOOT, press RESET, release both, then run:)
make program-dfu
```

That is the patch.Init() version. For our own control board, run `mise run build-board` and load
`build-board/uebersaw.bin` with the [web programmer](https://flash.daisy.audio) in Chrome.

### Prerequisites

- `arm-none-eabi-gcc` **v10.3-2021.10** — [download](https://developer.arm.com/downloads/-/gnu-rm/10-3-2021-10)
- `dfu-util` for USB flashing
- GNU `make`
- `git`

See [docs/build-guide.md](docs/build-guide.md) for detailed platform-specific setup instructions.

## How it works

The JP-8000 supersaw is remarkably simple. Seven sawtooth oscillators are generated as raw phase accumulators in 24-bit integer arithmetic — no wavetables, no anti-aliasing, no band-limiting. The integer overflow at the 24-bit boundary *is* the sawtooth discontinuity. Each oscillator is detuned by a fixed asymmetric offset scaled by pitch and a user detune parameter. The center oscillator plays at full volume; the six side oscillators are scaled by a mix parameter. The summed output passes through a single high-pass filter tracking the fundamental frequency.

```
pitch ──┬── saw[0] ────────── × 1.0 ──┐
        ├── saw[1] (+detune) ── × mix ─┤
        ├── saw[2] (-detune) ── × mix ─┤
        ├── saw[3] (+detune) ── × mix ─┼── Σ ── HPF ── out
        ├── saw[4] (-detune) ── × mix ─┤
        ├── saw[5] (+detune) ── × mix ─┤
        └── saw[6] (-detune) ── × mix ─┘
```

See [docs/algorithm.md](docs/algorithm.md) for the complete technical breakdown.

## References

- **39C3 talk** — "From Silicon to Darude Sand-storm: breaking famous synthesizer DSPs" by Giulioz ([video](https://www.youtube.com/watch?v=XM_q5T7wTpQ))
- **Gearmulator** — JE-8086 bit-accurate JP-8000 emulation ([github.com/dsp56300/gearmulator](https://github.com/dsp56300/gearmulator))
- **Adam Szabo** — "How to Emulate the Super Saw" (2010, KTH Stockholm) — black-box analysis that correctly predicted most of the algorithm's structure
- **Roland JP-8000** — [Wikipedia](https://en.wikipedia.org/wiki/Roland_JP-8000)

## License

| What | Licence |
|---|---|
| Firmware, tests and docs, except the 39C3 slide in `docs/screenshot_algo.png` | [MIT](LICENSE) |
| Control board in `hardware/` and the plain panel in `panel/plain/` | [CERN-OHL-S-2.0](hardware/LICENSE): build and sell it, but share your changes |
| Library parts from others in `hardware/lib/` | [their own](hardware/lib/LICENSES.md) |
| Panel drawing, and the Butter Anvil name and logo | [all rights reserved](panel/LICENSE) |

Source location of the hardware: <https://github.com/butteranvil/ubersaw>. If you sell your own
version, please use your own name and logo.

Versions up to commit `5c40f03` were published under MIT as a whole.
