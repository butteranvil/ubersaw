#pragma once

#include <cmath>
#include <cstdint>
#include "voct.h"

// Helpers for our own control board (UBERSAW_BOARD), free of hardware calls
// so they can be tested on the desktop.

/// FINE knob to frequency ratio: 0.0 = -1 semitone, 0.5 = none, 1.0 = +1.
static inline float FineRatio(float knob) {
    return powf(2.0f, (fclamp(knob, 0.0f, 1.0f) * 2.0f - 1.0f) / 12.0f);
}

/// Status LED for a 1 kHz loop: full on while a gate is present, otherwise a
/// soft glow (1 ms on, 9 ms off) that shows the firmware is running. Pulsing
/// instead of a lower voltage keeps the glow the same for any LED.
static inline bool StatusLed(bool gate, uint32_t tick_ms) {
    return gate || tick_ms % 10 == 0;
}
