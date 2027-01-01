// Simulated signals for the manuals in docs/test-manuals, from the real engine in src/.
// From the repo root:
//   clang++ -std=c++14 -O2 -Isrc docs/test-manuals/figures/generate.cpp
//     src/supersaw.cpp -o /tmp/figures && /tmp/figures docs/test-manuals/figures
#include <algorithm>
#include <cmath>
#include <complex>
#include <cstdio>
#include <string>
#include <vector>
#include "supersaw.h"
#include "voct.h"

static const float kNoon = VoctToFreq(0.0f, 0.5f);

// Knob positions 0..1, converted the way src/main.cpp does.
static SuperSaw settled(float detune, float mix, float tone) {
    SuperSaw s;
    s.Init(96000.0f);
    s.SetFreq(kNoon);
    s.SetDetune(detune);
    s.SetMix(mix);
    s.SetFilterOffset(0.25f + tone * 1.5f);
    s.Trigger();
    for (int i = 0; i < 96000; i++) s.Process();
    return s;
}

static void waveform(const std::string& path, SuperSaw s) {
    FILE* f = fopen(path.c_str(), "w");
    for (int i = 0; i < 1152; i++) fprintf(f, "%.4f,%.4f\n", i / 96.0, s.Process());
    fclose(f);
}

// Finished module: OUT L and OUT R with WIDTH fully up, as time,left,right.
static void stereo(const std::string& path, SuperSaw s) {
    float l, r;
    s.SetSpread(1.0f);
    for (int i = 0; i < 96000; i++) s.ProcessStereo(l, r);
    FILE* f = fopen(path.c_str(), "w");
    for (int i = 0; i < 1152; i++) {
        s.ProcessStereo(l, r);
        fprintf(f, "%.4f,%.4f,%.4f\n", i / 96.0, l, r);
    }
    fclose(f);
}

static void spectrum(const std::string& path, SuperSaw s, double lo, double hi) {
    const int n = 96000 * 4;
    std::vector<double> x(n);
    for (int i = 0; i < n; i++) x[i] = s.Process() * (0.5 - 0.5 * cos(2 * M_PI * i / n));
    std::vector<double> db;
    for (int k = 0; k <= 320; k++) {
        double hz = lo + (hi - lo) * k / 320;
        std::complex<double> z = 0, p = 1, w = std::polar(1.0, -2 * M_PI * hz / 96000);
        for (double v : x) {
            z += v * p;
            p *= w;
        }
        db.push_back(20 * log10(std::abs(z) + 1e-9));
    }
    double top = *std::max_element(db.begin(), db.end());
    FILE* f = fopen(path.c_str(), "w");
    for (int k = 0; k <= 320; k++)
        fprintf(f, "%.3f,%.2f\n", lo + (hi - lo) * k / 320, std::max(db[k] - top, -60.0));
    fclose(f);
}

int main(int argc, char** argv) {
    std::string dir = argc > 1 ? argv[1] : ".";
    waveform(dir + "/noon.csv", settled(0.5f, 0.5f, 0.5f));
    waveform(dir + "/saw.csv", settled(0.0f, 0.0f, 0.0f));
    stereo(dir + "/stereo.csv", settled(0.5f, 0.5f, 0.5f));
    spectrum(dir + "/spectrum.csv", settled(1.0f, 1.0f, 0.5f), 240, 284);
}
