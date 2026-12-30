# First hardware test on the patch.Init()

Do these in order. Stop at the first step that fails: later steps depend on it.

## 1. Build

```bash
mise install
mise run test
mise run build
```

On a fresh clone, first do the one-time submodule and library setup in
[build-guide.md](build-guide.md).

This produces `build/uebersaw.bin`. Always rebuild first: an old `.bin` may still be there.

## 2. Flash

1. Connect the Daisy by USB.
2. Hold BOOT, press and release RESET, then release BOOT.
3. Open <https://flash.daisy.audio> in Chrome, connect, and choose `build/uebersaw.bin` as a local
   file. With a working `dfu-util` you can run `make program-dfu` instead.
4. Press RESET.

## 3. Check without any patch cables

Turn your monitoring level down first. Set the toggle to authentic mode.

| Step | Action | Expected |
|---|---|---|
| 1 | All knobs at noon | Steady tone near middle C (262 Hz) |
| 2 | PITCH fully down, then up | About 33 Hz, then about 2093 Hz |
| 3 | MIX fully down | One plain saw |
| 4 | MIX up, DETUNE from low to high | Slow beating, then a wide supersaw, no crackle |
| 5 | TONE from low to high | Bass gets thinner |
| 6 | Press the button | Slight change in tone, new random phases |
| 7 | Flip the toggle | Similar pitch and level in both modes |

If step 1 plays far too low, the CV scaling is wrong. If step 4 sounds harsh or folded, suspect
the mixer.

## 4. Check with cables

Set all knobs back to noon first: at an end stop, CV can only move a parameter one way.

| Step | Patch | Expected |
|---|---|---|
| 1 | 0V, 1V, 2V, 3V into CV 1 | One octave up per volt |
| 2 | LFO into CV 2, 3 and 4 in turn | Moves around the knob position in both directions |
| 3 | Gate into gate in 1 | LED follows the gate, phases change on each rising edge |
| 4 | Scope on gate out 1 | Copy of the gate input |

Write down the measured frequency at each voltage in step 1. ADC tolerance can cause a small
scale error, which would need per-unit calibration (not implemented).

## 5. CPU load

Follow [scope-debug.md](scope-debug.md). Check float mode too: it calls `powf` for every
oscillator on every sample.
