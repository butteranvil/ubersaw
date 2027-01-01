// ============================================================================
// ÜBERSAW — Main Entry Point
// ============================================================================
// JP-8000 Supersaw recreation for Electro-Smith Daisy Patch Init
//
// Hardware: Daisy Patch Init (10HP Eurorack)
//   - STM32H750 ARM Cortex-M7 @ 480MHz
//   - 24-bit audio codec, stereo I/O
//   - 4 knobs, 4 CV inputs, 2 gate inputs
//
// Control mapping:
//   Knob 1 (CV_1) — Pitch (coarse frequency select)
//   Knob 2 (CV_2) — Detune (oscillator spread)
//   Knob 3 (CV_3) — Mix (center vs. side oscillators)
//   Knob 4 (CV_4) — Tone (HPF cutoff offset)
//   CV 1 (CV_5)    — 1V/Oct pitch input
//   CV 2 (CV_6)    — Detune CV modulation
//   CV 3 (CV_7)    — Mix CV modulation
//   CV 4 (CV_8)    — Tone CV modulation
//   Gate 1         — Note trigger (randomize phases)
//   Toggle         — Authentic (24-bit) / Modern (float) mode
//   Button         — Manual trigger
//   LED            — Gate activity indicator
// ============================================================================

#include <atomic>
#include "daisy_patch_sm.h"
#include "daisysp.h"
#include "supersaw.h"
#include "voct.h"
#include "panel_io.h"
#include "gate_output.h"

using namespace daisy;
using namespace patch_sm;

// Hardware and DSP objects
DaisyPatchSM hw;
SuperSaw     supersaw;
Switch       toggle;
Switch       button;
GateOutput   gate_logic;

// State tracking
bool prev_gate = false;
bool prev_button = false;
std::atomic<bool> gate_seen{false};  // set in the callback, so the LED misses no trigger
GateHold gate_hold;

#ifdef SCOPE_DEBUG
// Test signal modes: button cycles through these
// 0 = Normal supersaw (real knobs/CV)
// 1 = Single saw @ 440 Hz (verify waveform + freq counter)
// 2 = Single saw @ knob pitch (verify V/Oct tracking)
// 3 = Full supersaw @ 440 Hz, detune=0.5, mix=1.0 (verify full algo)
int scope_mode = 0;
constexpr int kScopeModeCount = 4;
uint32_t led_counter = 0;
#endif

// The patch.Init() panel LED sits on CV_OUT_2. SetLed() only drives the LED on
// the Patch SM board itself, which is hidden behind the panel: drive both.
// 3.5 V through the 100 ohm on the Patch SM lights any colour: about 15 mA for
// a 2 V red LED, 4 mA for a 3.1 V green or blue one.
constexpr float kLedOn = 3.5f;

static void SetPanelLed(float volts) {
    hw.SetLed(volts > 0.0f);
    hw.WriteCvOut(CV_OUT_2, volts);
}

// ============================================================================
// Audio callback — runs at interrupt priority, ~96000/4 = 24000 times/sec
// ============================================================================

static void AudioCallback(AudioHandle::InputBuffer  in,
                           AudioHandle::OutputBuffer out,
                           size_t                    size)
{
#ifdef SCOPE_DEBUG
    // CPU profiling: gate out HIGH during callback
    hw.gate_out_1.Write(true);
#endif

    // Read all hardware controls (knobs, CVs, gates, buttons)
    hw.ProcessAllControls();

    // ---- Read knobs (0.0 to 1.0) ----
#ifdef UBERSAW_BOARD
    // Our own control board: see docs/superpowers/specs/2026-12-31-control-pcb-design.md
    float knob_pitch  = hw.GetAdcValue(ADC_9);
    float knob_detune = hw.GetAdcValue(ADC_10);
    float knob_mix    = hw.GetAdcValue(ADC_11);
    float knob_tone   = hw.GetAdcValue(ADC_12);
    float knob_fine   = hw.GetAdcValue(CV_5);
    float knob_width  = hw.GetAdcValue(CV_6);
#else
    float knob_pitch  = hw.GetAdcValue(CV_1);  // Knob 1: Coarse pitch
    float knob_detune = hw.GetAdcValue(CV_2);  // Knob 2: Detune amount
    float knob_mix    = hw.GetAdcValue(CV_3);  // Knob 3: Mix / spread
    float knob_tone   = hw.GetAdcValue(CV_4);  // Knob 4: HPF tone offset
#endif

    // ---- Read CV inputs (-1.0 to +1.0, maps from -5V to +5V) ----
#ifdef UBERSAW_BOARD
    float cv_pitch  = hw.GetAdcValue(CV_1);
    float cv_detune = hw.GetAdcValue(CV_2);
    float cv_mix    = hw.GetAdcValue(CV_3);
    float cv_tone   = hw.GetAdcValue(CV_4);
#else
    float cv_pitch  = hw.GetAdcValue(CV_5);    // CV 1: 1V/Oct
    float cv_detune = hw.GetAdcValue(CV_6);    // CV 2: Detune mod
    float cv_mix    = hw.GetAdcValue(CV_7);    // CV 3: Mix mod
    float cv_tone   = hw.GetAdcValue(CV_8);    // CV 4: Tone mod
#endif

    // ---- Read gate input ----
    bool gate = hw.gate_in_1.State();
    bool gate_trig = (gate && !prev_gate);     // Rising edge detection
    prev_gate = gate;
    if (gate) gate_seen = true;

    // ---- Read toggle switch for mode ----
    toggle.Debounce();
    supersaw.SetAuthentic(toggle.Pressed());

    // ---- Read button ----
    button.Debounce();
    bool btn = button.Pressed();
    bool btn_trig = (btn && !prev_button);
    prev_button = btn;

#ifdef SCOPE_DEBUG
    // Button cycles test signal modes
    if (btn_trig) {
        scope_mode = (scope_mode + 1) % kScopeModeCount;
    }

    switch (scope_mode) {
    case 0:  // Normal supersaw
    {
        float freq = VoctToFreq(cv_pitch, knob_pitch);
        supersaw.SetFreq(freq);

        float detune = KnobPlusCv(knob_detune, cv_detune);
        supersaw.SetDetune(detune);

        float mix = KnobPlusCv(knob_mix, cv_mix);
        supersaw.SetMix(mix);

        float tone = KnobPlusCv(knob_tone, cv_tone);
        supersaw.SetFilterOffset(0.25f + tone * 1.5f);

        if (gate_trig) {
            supersaw.Trigger();
        }
        break;
    }
    case 1:  // Single saw @ 440 Hz
        supersaw.SetFreq(440.0f);
        supersaw.SetDetune(0.0f);
        supersaw.SetMix(0.0f);
        supersaw.SetFilterOffset(0.25f);
        break;
    case 2:  // Single saw @ knob pitch
    {
        float freq = VoctToFreq(cv_pitch, knob_pitch);
        supersaw.SetFreq(freq);
        supersaw.SetDetune(0.0f);
        supersaw.SetMix(0.0f);
        supersaw.SetFilterOffset(0.25f);
        break;
    }
    case 3:  // Full supersaw @ 440 Hz, fixed params
        supersaw.SetFreq(440.0f);
        supersaw.SetDetune(0.5f);
        supersaw.SetMix(1.0f);
        supersaw.SetFilterOffset(1.0f);
        break;
    }
#else
    // ---- Combine knob + CV for each parameter ----
    // Pitch: knob sets base, CV adds V/Oct
#ifdef UBERSAW_BOARD
    float freq = TunedFreq(cv_pitch, knob_pitch, knob_fine);
    supersaw.SetSpread(WidthFromKnob(knob_width));
#else
    float freq = VoctToFreq(cv_pitch, knob_pitch);
#endif
    supersaw.SetFreq(freq);

    // Detune: knob + bipolar CV offset
    float detune = KnobPlusCv(knob_detune, cv_detune);
    supersaw.SetDetune(detune);

    // Mix: knob + bipolar CV offset
    float mix = KnobPlusCv(knob_mix, cv_mix);
    supersaw.SetMix(mix);

    // Tone: knob controls HPF offset from pitch-tracking
    // 0.0 = HPF well below fundamental (less filtering)
    // 1.0 = HPF at fundamental (maximum sub-fundamental removal)
    float tone = KnobPlusCv(knob_tone, cv_tone);
    supersaw.SetFilterOffset(0.25f + tone * 1.5f);  // Range: 0.25x to 1.75x fundamental

    // ---- Trigger on gate rising edge or button press ----
    if (gate_trig || btn_trig) {
        supersaw.Trigger();
    }

    // ---- Gate output (pass-through or clock divider) ----
    bool gate_out = gate_logic.Process(gate);
    hw.gate_out_1.Write(gate_out);
#endif

    // ---- Generate audio ----
    for (size_t i = 0; i < size; i++) {
#ifdef UBERSAW_BOARD
        supersaw.ProcessStereo(OUT_L[i], OUT_R[i]);
#else
        float sample = supersaw.Process();

        // Output to both channels (mono)
        OUT_L[i] = sample;
        OUT_R[i] = sample;
#endif
    }

#ifdef SCOPE_DEBUG
    // CPU profiling: gate out LOW after callback completes
    hw.gate_out_1.Write(false);
#endif
}

// ============================================================================
// Main — hardware initialization and start
// ============================================================================

int main(void) {
    // Initialize Daisy Patch SM hardware
    hw.Init();

    // Configure audio: 96kHz to match JP-8000's 88.2kHz as closely as
    // possible. The high sample rate is critical — the original relies on
    // it to push aliasing artifacts above the audible range.
    hw.SetAudioBlockSize(4);
    hw.SetAudioSampleRate(SaiHandle::Config::SampleRate::SAI_96KHZ);

    float sample_rate = hw.AudioSampleRate();

    // Initialize supersaw engine
    supersaw.Init(sample_rate);
    supersaw.Trigger();  // random phases, so power-on is not a clipped unison

    // Initialize toggle switch (pin B8) and button (pin B7)
    toggle.Init(DaisyPatchSM::B8, hw.AudioCallbackRate());
    button.Init(DaisyPatchSM::B7, hw.AudioCallbackRate());

    // Initialize gate output 1 (pin B5)
    hw.gate_out_1.Init(DaisyPatchSM::B5, GPIO::Mode::OUTPUT);

    // Initialize gate logic
    gate_logic.Init();

    // The ADC already runs: hw.Init() starts it. Starting it twice would
    // calibrate during conversion, which the HAL reports as an error.

    // Start audio processing
    hw.StartAudio(AudioCallback);

    // Main loop: handle non-real-time tasks
    while (1) {
#ifdef SCOPE_DEBUG
        // LED indicates test signal mode
        switch (scope_mode) {
        case 0: SetPanelLed(0.0f); break;
        case 1: SetPanelLed(kLedOn); break;
        case 2: SetPanelLed((led_counter / 500) % 2 ? kLedOn : 0.0f); break;  // slow blink
        case 3: SetPanelLed((led_counter / 125) % 2 ? kLedOn : 0.0f); break;  // fast blink
        }
        led_counter++;
#else
        // LED indicates gate activity
        bool seen = gate_seen.exchange(false);  // read and clear in one step
        uint32_t now = System::GetNow();
        bool gate_led = gate_hold.Process(seen, now);
#ifdef UBERSAW_BOARD
        SetPanelLed(StatusLedVolts(gate_led));
#else
        SetPanelLed(gate_led ? kLedOn : 0.0f);
#endif
#endif

        // Small delay to prevent tight-loop issues
        System::Delay(1);
    }
}
