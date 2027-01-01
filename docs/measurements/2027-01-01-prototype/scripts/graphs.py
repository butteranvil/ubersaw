"""Draws the graphs from the raw captures. Run in the folder above this one:
uv run --no-project --with numpy --with matplotlib python scripts/graphs.py"""
import gzip, json, pathlib
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt

RAW = pathlib.Path("raw"); OUT = pathlib.Path("graphs"); OUT.mkdir(exist_ok=True)
INDEX = {m["file"]: m for m in json.loads((RAW / "index.json").read_text())}
BG, INK, SOFT, GRID, GOLD, BLUE = "#191919", "#f2efe6", "#a8a49a", "#34332f", "#c98500", "#3987e5"
plt.rcParams.update({
    "figure.facecolor": BG, "axes.facecolor": BG, "savefig.facecolor": BG, "text.color": INK,
    "axes.labelcolor": SOFT, "xtick.color": SOFT, "ytick.color": SOFT, "axes.edgecolor": GRID,
    "axes.spines.top": False, "axes.spines.right": False, "axes.grid": True, "grid.color": GRID,
    "grid.linewidth": .6, "axes.axisbelow": True, "font.family": ["Helvetica Neue", "Arial", "sans-serif"],
    "font.size": 11, "lines.linewidth": 2, "legend.frameon": False, "xtick.major.size": 0, "ytick.major.size": 0})


def load(name):
    m = INDEX[name + ".u8.gz"]
    v = np.frombuffer(gzip.open(RAW / m["file"]).read(), np.uint8) * m["volts_per_step"] + m["volts_at_zero"]
    return v, m["seconds_per_sample"]


def figure(title, sub, size=(9, 4.6), **kw):
    fig, ax = plt.subplots(figsize=size, layout="constrained", **kw)
    fig.suptitle(title, x=.012, ha="left", fontsize=15, fontweight="bold")
    fig.supxlabel("ÜBERSAW prototype on a patch.Init(), R&S RTC1002, 1 January 2027. " + sub, x=.012, ha="left",
                  fontsize=8.5, color=SOFT)
    return fig, ax


def save(fig, name):
    fig.savefig(OUT / (name + ".png"), dpi=170); plt.close(fig); print(name)


def crossings(v, dt):
    """Steep edges of a single saw, in samples with a fraction."""
    k = int(15e-6 / dt); j = v[k:] - v[:-k]; t = j.max() * .6
    i = np.flatnonzero((j[:-1] < t) & (j[1:] >= t)); i = i[np.r_[True, np.diff(i) * dt > 50e-6]]
    return i + (t - j[i]) / (j[i + 1] - j[i])


def frequency(name):
    v, dt = load(name); e = crossings(v, dt); return (len(e) - 1) / ((e[-1] - e[0]) * dt)


def frames(v, dt, length, step):
    n, h = int(length / dt), int(step / dt)
    for i in range(0, len(v) - n, h):
        x = v[i:i + n] - v[i:i + n].mean()
        yield (i + n / 2) * dt, x, abs(np.fft.rfft(x * np.hanning(n), 2 * n)), np.fft.rfftfreq(2 * n, dt)


# 1. real saw and calculated saw
v, dt = load("09-switch-up"); e = crossings(v, dt); G = np.linspace(0, 1, 2000, endpoint=False); pos = np.arange(len(v))
M = np.mean([np.interp(a + G * (b - a), pos, v) for a, b in zip(e[1:-2], e[2:-1])], 0); f = frequency("09-switch-up")
s = -np.loadtxt(RAW / "09-calculated-switch-up.txt"); p = np.flatnonzero(abs(np.diff(s)) > .15)[0]; best = None
for sh in np.linspace(-.03, .03, 121):
    C = np.interp(p + 1 + ((G + sh) % 1) * 96000 / f, np.arange(len(s)), s); ok = (G > .03) & (G < .97)
    a, b = np.polyfit(C[ok], M[ok], 1); err = np.std(M[ok] - a * C[ok] - b)
    if best is None or err < best[0]: best = (err, a * C + b)
fig, ax = figure("The real saw lies on top of the calculated one", "Average of %d cycles at %.1f Hz." % (len(e) - 3, f))
ms = np.r_[G, G + 1] * 1000 / f
ax.plot(ms, np.tile(M, 2), color=GOLD, lw=4.5, label="Measured at OUT_L")
ax.plot(ms, np.tile(best[1], 2), color=BLUE, lw=1.6, label="Calculated by the firmware's engine")
ax.set(xlabel="Time (ms)", ylabel="Volts", xlim=(0, ms[-1])); ax.legend(loc="upper right")
ax.annotate("Apart from the edge: %.0f mV apart" % (best[0] * 1000), (.02, .05), xycoords="axes fraction", color=INK)
save(fig, "1-saw")

# 2. seven saws
v, dt = load("06-seven-saws"); n = len(v); S = abs(np.fft.rfft((v - v.mean()) * np.hanning(n), 4 * n)) * 4 / n
F = np.fft.rfftfreq(4 * n, dt); m = (F > 190) & (F < 216); F, S = F[m], S[m]
pk = [i for i in range(1, len(S) - 1) if S[i] > S[i - 1] and S[i] >= S[i + 1] and S[i] > S.max() * .3]
fig, ax = figure("Seven saws, equally loud, unevenly spaced", "DETUNE and MIX fully up, 6 s recording.")
ax.fill_between(F, S, color=GOLD, alpha=.25, lw=0); ax.plot(F, S, color=GOLD, lw=1.6)
for q, i in enumerate(pk):
    ax.annotate("%.1f" % F[i], (F[i], S[i]), xytext=({2: -13, 4: 13}.get(q, 0), 6), textcoords="offset points", ha="center")
ax.set(xlabel="Frequency (Hz)", ylabel="Volts", xlim=(190, 216), ylim=(0, .72)); save(fig, "2-seven-saws")

# 3. four jacks, one LFO
fig, axs = figure("One LFO, four jacks: each moves only its own control", "LFO from 0 V to over +5 V. MIX down for TONE.", (9, 6.4), nrows=2, ncols=2, sharex=True)
v, dt = load("04-cv5-pitch-lfo"); P = []
for c, x, S, F in frames(v, dt, .04, .04):
    # repeat time of the wave; a doubled or missed cycle at the +5 V ceiling is corrected from its neighbour
    n = len(x); w = np.hanning(n); q = lambda y: np.fft.irfft(abs(np.fft.rfft(y, 4 * n))**2)[:int(.006 / dt)]
    r = q(x * w) / np.maximum(q(w), q(w)[0] * 1e-3); k = np.flatnonzero(r < .5 * r[0])[0]
    pk = [i for i in range(k + 1, len(r) - 1) if r[i] > .85 * r[k:].max() and r[i] >= r[i - 1] and r[i] >= r[i + 1]]
    f = 1 / (pk[0] * dt)
    if P and abs(np.log2(P[-1][1] / f) - 1) < .1: f *= 2
    if f > 200: P.append((c, f))
P = [(P[i][0], np.median([y for _, y in P[max(0, i - 2):i + 3]])) for i in range(len(P))]
axs[0, 0].plot(*zip(*P), color=GOLD); axs[0, 0].set_yscale("log"); axs[0, 0].set_yticks([250, 500, 1000, 2000, 4000, 8000], ["250", "500", "1k", "2k", "4k", "8k"]); axs[0, 0].minorticks_off(); axs[0, 0].set_title("CV_5: pitch (Hz)", loc="left", fontsize=11)
v, dt = load("04-cv6-detune-lfo"); lo, hi, T = [], [], []
for c, x, S, F in frames(v, dt, .3, .1):
    b = (F > 4 * 244 * .9) & (F < 4 * 244 * 1.1); on = F[b][S[b] > S[b].max() * .15]; T.append(c); lo.append(on.min() / 4); hi.append(on.max() / 4)
axs[0, 1].fill_between(T, lo, hi, color=GOLD, alpha=.35, lw=0); axs[0, 1].plot(T, lo, color=GOLD); axs[0, 1].plot(T, hi, color=GOLD); axs[0, 1].set_title("CV_6: lowest and highest saw (Hz)", loc="left", fontsize=11)
v, dt = load("04-cv7-mix-lfo"); T, R = [], []
# the exact pitch, from the 30th harmonic at the moment when MIX is lowest and the centre saw stands out
i = int(2.0 / dt); n = int(1.0 / dt); S = abs(np.fft.rfft(v[i:i + n] * np.hanning(n), 4 * n)); F = np.fft.rfftfreq(4 * n, dt)
b = abs(F - 30 * 244) < 12; c0 = F[b][S[b].argmax()] / 30; print("   CV_7 pitch", round(c0, 3))
for c, x, S, F in frames(v, dt, 1, .1):
    H = []
    for k in range(20, 36):
        d = abs(F - k * c0); H.append((S[(d > k * .5) & (d < k * 1.6)]**2).sum() / 4 / (S[d < k * .055]**2).sum())
    T.append(c); R.append(np.median(H)**.5)
axs[1, 0].plot(T, R, color=GOLD); axs[1, 0].set(ylim=(0, 1.4), xlabel="Time (s)"); axs[1, 0].set_title("CV_7: side saws against the centre saw", loc="left", fontsize=11)
v, dt = load("04-cv8-tone-lfo"); T, R = [], []
for c, x, S, F in frames(v, dt, .25, .06):
    A = lambda k: k * (S[abs(F - k * 243.8) < 20]**2).sum()**.5
    g = A(1) / np.sqrt(np.mean([A(k)**2 for k in range(8, 20)])); R.append((1 / g**2 - 1)**.5 if g < 1 else 0); T.append(c)
axs[1, 1].plot(T, R, color=GOLD); axs[1, 1].set(ylim=(0, 2), xlabel="Time (s)", xlim=(0, 6)); axs[1, 1].set_title("CV_8: filter cutoff against the pitch", loc="left", fontsize=11)
save(fig, "3-cv-jacks")

# 4. 1V/Oct
V = np.arange(5); hz = np.array([frequency("05-voct-%dv" % i) for i in V]); err = 1200 * np.log2(hz / hz[0]) - 1200 * V
a, b = np.polyfit(V, err, 1)
fig, ax = figure("1V/Oct is a straight line, 1.2 % too steep", "Source checked with a multimeter to 0.01 V.")
ax.axhline(0, color=SOFT, lw=1); ax.plot(V, err, color=GOLD, marker="o", ms=8, label="Measured"); ax.plot(V, err - a * V - b, color=BLUE, marker="o", ms=8, label="With the slope corrected (calculated)")
for x, y in zip(V[1:], err[1:]): ax.annotate("+%.0f" % y, (x, y), xytext=(0, 9), textcoords="offset points", ha="center")
ax.annotate("within 1 cent", (4, 0), xytext=(0, 9), textcoords="offset points", ha="right")
ax.set(xlabel="Volts into CV_5", ylabel="Error (cents)", xticks=V, ylim=(-8, 72)); ax.legend(loc="upper left"); save(fig, "4-volt-per-octave")
print("  ", np.round(hz, 2), np.round(err, 1), "slope", round(a, 2))

# 5. gate restarts the saws
a_, dt = load("07-trigger-audio"); g, _ = load("07-trigger-out"); up = np.flatnonzero((g[:-1] < 2) & (g[1:] >= 2)); u = up[5]
i = slice(u - int(.02 / dt), u + int(.03 / dt)); ms = (np.arange(len(g))[i] - u) * dt * 1000
fig, axs = figure("Every trigger restarts the seven saws", "4.7 ms trigger into gate_in_1.", (9, 5), nrows=2, sharex=True, height_ratios=[3, 1])
for x in axs: x.axvline(0, color=SOFT, lw=1, ls=(0, (4, 3)))
axs[0].plot(ms, a_[i], color=GOLD, lw=1.5); axs[0].set_ylabel("OUT_L (V)"); axs[1].plot(ms, g[i], color=BLUE); axs[1].set(ylabel="Gate (V)", xlabel="Time (ms)", xlim=(-20, 30), ylim=(-.5, 6))
save(fig, "5-gate")

# 6. steady
q = np.loadtxt(RAW / "10-frequency-one-minute.txt"); c = 1200 * np.log2(q / q.mean())
fig, ax = figure("One minute of pitch: it stays within 1 cent", "Scope reading twice a second, mean %.2f Hz." % q.mean(), (9, 3.8))
ax.axhspan(-5, 5, color=GRID, alpha=.6, lw=0); ax.plot(np.arange(len(q)) * .5, c, color=GOLD, lw=1.6); ax.annotate("grey: 5 cents either way", (1, 5.4), color=SOFT)
ax.set(xlabel="Time (s)", ylabel="Cents from the mean", ylim=(-10, 10), xlim=(0, 55)); save(fig, "6-steady")
print("   range %.2f cents" % np.ptp(c))

# 7. CPU, from the height and the slow slopes of gate_out_1
SU, SD = .677, .756  # V/us, from 12-cpu-pulse-shape
def load_percent(name):
    g, dt = load(name); z = np.where(g > 1.15, 1, np.where(g < .85, 0, -1)); k = np.flatnonzero(z >= 0)
    t = z[k[np.maximum(np.searchsorted(k, np.arange(len(z)), "right") - 1, 0)]] == 1
    u, d = np.flatnonzero(~t[:-1] & t[1:]), np.flatnonzero(t[:-1] & ~t[1:]); d = d[d > u[0]]; n = min(len(u), len(d)); W = (d[:n] - u[:n]) * dt * 1e6
    on = (W + 1 / SU + 1 / SD) / (1 + SU / SD); on = np.where(on * SU > 4.92, W + 1 / SU - 3.92 / SD, on); return on.mean() / 41.67 * 100, on.max() / 41.67 * 100
rows = [("Finished module, stereo, float", "13-cpu-module-switch-down"), ("Finished module, stereo, authentic", "13-cpu-module-switch-up"),
        ("patch.Init(), mono, float", "12-cpu-signal0-switch-down"), ("patch.Init(), mono, authentic", "12-cpu-signal0-switch-up")]
fig, ax = figure("The processor has room to spare", "Share of the 41.67 µs per audio block. Number: average, and the longest of 1440 blocks.", (9, 3.6))
for y, (label, name) in enumerate(rows):
    mean, top = load_percent(name); ax.barh(y, mean, color=GOLD, height=.5); ax.annotate("%.0f %%  (longest %.0f %%)" % (mean, top), (mean, y), xytext=(8, 0), textcoords="offset points", va="center"); print("  ", label, round(mean, 1), round(top, 1))
ax.set_yticks(range(4), [r[0] for r in rows], color=INK); ax.set(xlim=(0, 100), xlabel="Processor busy (%)"); ax.grid(axis="y", visible=False); save(fig, "7-cpu")
