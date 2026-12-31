#pragma once

#include <cmath>
#include <cstdint>
#include "voct.h"

// Helpers for our own control board (UBERSAW_BOARD), free of hardware calls
// so they can be tested on the desktop.

/// Pitch from V/Oct CV, PITCH knob and FINE knob (0.0 = -1 semitone, 0.5 =
/// none, 1.0 = +1). FINE moves the note, so VoctToFreq still sets the limits.
static inline float TunedFreq(float cv_bipolar, float knob_pitch, float knob_fine) {
    float semitones = fclamp(knob_fine, 0.0f, 1.0f) * 2.0f - 1.0f;
    return VoctToFreq(cv_bipolar, knob_pitch + semitones / 72.0f);
}

/// Keeps a short trigger visible: true while the gate is on and 50 ms after.
class GateHold {
public:
    bool Process(bool gate, uint32_t now_ms) {
        if (gate) {
            until_ = now_ms + 50;
            armed_ = true;
        } else if (static_cast<int32_t>(until_ - now_ms) <= 0) {
            armed_ = false;
        }
        return armed_;
    }

private:
    uint32_t until_ = 0;
    bool     armed_ = false;
};

/// Status LED drive on CV_OUT_2: bright with a gate, otherwise a steady soft glow
/// that shows the firmware is running. The voltage goes through 100 ohm on the
/// Patch SM. 2.1 V suits the green or red LED in the BOM (about 2 V); a blue or
/// white one needs about 2.8 V to glow. Not pulsed: the LED track runs near V/OCT.
static inline float StatusLedVolts(bool gate) {
    return gate ? 3.5f : 2.1f;
}
