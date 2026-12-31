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

/// Status LED: full on while a gate is present, otherwise a soft 20% glow that
/// shows the firmware is running. Two ticks wide because System::Delay(1) takes
/// 1 to 2 ms, so the loop can miss every other tick. Pulsing instead of a lower
/// voltage keeps the glow the same for any LED.
static inline bool StatusLed(bool gate, uint32_t tick_ms) {
    return gate || tick_ms % 10 < 2;
}
