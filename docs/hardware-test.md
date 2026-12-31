# First hardware test on the patch.Init()

Do these in order. Stop at the first step that fails: later steps depend on it.

With a scope, use the illustrated [RTC1002 test manual](rtc1002-test-manual.pdf): it has the hookup,
the expected signals and a results sheet.

On the panel, `CV_1` to `CV_4` are the knobs (PITCH, DETUNE, MIX, TONE). The CV jacks are `CV_5`
(1V/Oct), `CV_6` (detune), `CV_7` (mix) and `CV_8` (tone).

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

If step 1 plays about 185 Hz, the module still has old firmware with knobs and jacks swapped. If
step 4 sounds harsh or folded, suspect the mixer.

## 4. Check with cables

Set all knobs back to noon first: at an end stop, CV can only move a parameter one way.

| Step | Patch | Expected |
|---|---|---|
| 1 | Slow LFO into `CV_5`, `CV_6`, `CV_7`, `CV_8` in turn | Pitch, detune, mix, tone move, in that order |
| 2 | 0V, 1V, 2V, 3V into `CV_5` | One octave up per volt |
| 3 | Gate into `gate_in_1` | Panel LED follows the gate, phases change on each rising edge |
| 4 | Scope on `gate_out_1` | Copy of the gate input |
| 5 | Scope on `OUT_L` | A saw, sloping either way |

Step 1 matters: libDaisy's internal order for `CV_5` to `CV_8` does not match the patch.Init()
schematic. If another parameter moves, note which jack does what.

In step 5 the saw may be upside down. An open libDaisy report says the Patch SM outputs are inverted,
with full scale at about 9 V ([issue 575](https://github.com/daisyaudio/libDaisy/issues/575)).

Write down the measured frequency at each voltage in step 2. ADC tolerance can cause a small
scale error, which would need per-unit calibration (not implemented).

## 5. CPU load

Build the test firmware with `mise run build-scope`, flash `build-scope/uebersaw.bin`, and follow test
8 in the [manual](rtc1002-test-manual.pdf) or [scope-debug.md](scope-debug.md). Check float mode too:
it calls `powf` for every oscillator on every sample.
