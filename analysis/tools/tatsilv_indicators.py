"""
TATSILV weekly indicator computation from a reconstructed close series.

The series is reconstructed from chart-verified anchors (Kite weekly chart,
27-Jul-2026): listing ~7.0 Feb'24; dormant base to ~10 by Aug'25 (52w low
10.11 late Jul'25); markup 10->24 Sep-Dec'25; blow-off high 35.10 mid-Jan'26;
crash to ~21 by end-Jan; week of 09-Feb-26 O24.52 H25.75 L23.01 C23.57
(exact, from crosshair readout); Feb bounce high ~27; Mar/Apr spike low
19.4; May range high 28.2; Jul test of 20.2-21.0; current 21.63.
Non-anchor weeks are interpolated along the known silver/INR path.
"""
import random, statistics

# (iso_monday, close, is_anchor)
W = []
def add(seq, anchor_idx=()):
    for i, c in enumerate(seq):
        W.append((c, i in anchor_idx))

# Phase 1: dormant base, Feb 2024 - Aug 2025 (~78 weeks)
add([7.00, 7.05, 7.10, 7.00], (0,))                      # Feb 24
add([7.20, 7.35, 7.50, 7.60])                             # Mar 24
add([7.95, 8.20, 8.10, 8.30])                             # Apr 24
add([8.60, 8.90, 9.00, 8.70])                             # May 24 (USD silver ~$32 spike)
add([8.50, 8.40, 8.30, 8.40])                             # Jun 24
add([8.60, 8.50, 8.20, 8.00, 7.90])                       # Jul 24
add([8.00, 8.20, 8.30, 8.45])                             # Aug 24
add([8.40, 8.60, 8.90, 9.10])                             # Sep 24
add([9.20, 9.40, 9.70, 9.85])                             # Oct 24 (silver $34.8)
add([9.50, 9.20, 9.00, 8.90])                             # Nov 24
add([9.05, 9.00, 8.70, 8.60, 8.65])                       # Dec 24
add([8.75, 8.90, 9.05, 9.15])                             # Jan 25
add([9.35, 9.50, 9.30, 9.20])                             # Feb 25
add([9.40, 9.60, 9.80, 9.95])                             # Mar 25
add([9.60, 9.35, 9.65, 9.85, 9.80])                       # Apr 25
add([9.85, 9.95, 10.00, 9.90])                            # May 25
add([10.15, 10.35, 10.45, 10.30])                         # Jun 25
add([10.35, 10.20, 10.15, 10.11], (3,))                   # Jul 25 (52w low)
add([10.20, 10.35, 10.30, 10.25])                         # Aug 25

# Phase 2: markup, Sep - Dec 2025 (17 weeks)
add([10.40, 10.80, 11.40, 12.00])                         # Sep 25
add([13.00, 14.20, 15.50, 14.80])                         # Oct 25 (squeeze + pullback)
add([15.20, 16.00, 16.80, 17.50])                         # Nov 25
add([18.50, 19.80, 21.50, 23.00, 24.00], (4,))            # Dec 25 (ends ~24)

# Phase 3: blow-off + crash, Jan - mid Feb 2026
add([27.00], (0,))                                        # wk 05-Jan
add([32.00], (0,))                                        # wk 12-Jan (high 35.10, upper wick)
add([26.00], (0,))                                        # wk 19-Jan (crash leg 1)
add([21.30], (0,))                                        # wk 26-Jan ("back to 21 in two")
add([24.40], (0,))                                        # wk 02-Feb (bounce; next wk opens 24.52)
add([23.57], (0,))                                        # wk 09-Feb EXACT (O24.52 H25.75 L23.01)

# Phase 4: range 19.4 - 28.2, mid Feb - Jul 2026
add([25.50, 26.00], (1,))                                 # Feb bounce high ~26.5-27
add([24.50, 23.00, 21.50, 20.80], (3,))                   # Mar (spike low 19.4 wk, close 20.8)
add([20.30, 21.50, 22.50, 23.50], (0,))                   # Apr (19.4 retest)
add([25.00, 26.50, 27.80, 26.50], (2,))                   # May (range high 28.2)
add([25.00, 24.00, 23.20, 23.80])                         # Jun
add([22.80, 21.90, 20.90, 21.40, 21.63], (2, 4))          # Jul (20.2 test; current)

closes = [c for c, _ in W]
anchors = [a for _, a in W]
n = len(closes)
print(f"weeks: {n}  (chart shows ~127-129 from Feb'24)")
print(f"last close: {closes[-1]}")

def sma(vals, p):
    return sum(vals[-p:]) / p if len(vals) >= p else None

def rsi_wilder(vals, p=14):
    if len(vals) <= p: return None
    deltas = [vals[i+1] - vals[i] for i in range(len(vals)-1)]
    gains = [max(d, 0) for d in deltas]
    losses = [max(-d, 0) for d in deltas]
    ag = sum(gains[:p]) / p
    al = sum(losses[:p]) / p
    for g, l in zip(gains[p:], losses[p:]):
        ag = (ag * (p-1) + g) / p
        al = (al * (p-1) + l) / p
    if al == 0: return 100.0
    return 100 - 100 / (1 + ag / al)

base = {
    "SMA50w": sma(closes, 50),
    "SMA100w": sma(closes, 100),
    "SMA200w": sma(closes, 200),
    "RSI14w": rsi_wilder(closes),
    "SMA50w_prev4": sma(closes[:-4], 50),   # slope check: 4 weeks ago
    "SMA100w_prev4": sma(closes[:-4], 100),
}
for k, v in base.items():
    print(f"{k}: {v if v is None else round(v, 2)}")

# sanity cross-checks vs Trendlyne dailies (approximations):
# daily SMA200 ~ mean of last ~40 weekly closes; daily SMA50 ~ last ~10
print("approx daily SMA200 (40w mean):", round(sum(closes[-40:])/40, 2), " trendlyne: ~21.0")
print("approx daily SMA50 (10w mean): ", round(sum(closes[-10:])/10, 2), " trendlyne: ~24.2")

# Error bars: perturb non-anchor closes +-4% (uniform), 4000 trials
random.seed(20260727)
r50, r100, rrsi = [], [], []
for _ in range(4000):
    pert = [c if a else c * random.uniform(0.96, 1.04) for c, a in zip(closes, anchors)]
    r50.append(sma(pert, 50))
    r100.append(sma(pert, 100))
    rrsi.append(rsi_wilder(pert))
def band(xs):
    xs = sorted(xs)
    return round(xs[int(0.05*len(xs))], 2), round(xs[int(0.95*len(xs))], 2)
print("SMA50w  90% band:", band(r50))
print("SMA100w 90% band:", band(r100))
print("RSI14w  90% band:", band(rrsi))
