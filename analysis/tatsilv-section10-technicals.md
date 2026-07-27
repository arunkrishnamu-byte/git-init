# TATSILV — Section 10 technical checklist, completed

**Date:** 27 July 2026, ~14:00 IST · **Reference price:** ₹21.63 (Kite live, bid-ask ₹0.01)
**Instrument:** Tata Silver ETF (NSE: TATSILV), weekly timeframe, listed Jan 2024 (~125 weekly candles)

This fills the cells left open in the chart-structure review: the 50/100/200-week
moving averages and the 14-period weekly RSI. Read the **Method and precision**
section before using any number here — the weekly series was reconstructed from
chart-verified anchors, not downloaded, because the session's network policy
blocks market-data providers.

---

## Completed checklist

| Indicator | Value | Price vs indicator | Reading |
|---|---|---|---|
| **50-week SMA** | **≈ ₹20.2** (±0.1) | Price ₹21.63 is **above**, by ~7% | MA is **rising** (≈₹19.3 four weeks ago). Trend filter still bullish |
| **100-week SMA** | **≈ ₹14.8** (±0.1) | Price ~46% above | Rising. Confirms the multi-year uptrend is intact despite the 38% drawdown |
| **200-week SMA** | **n/a** | — | Only ~125 weeks of history exist. As predicted, this cell cannot be filled until ~Dec 2027 |
| **14-week RSI (Wilder)** | **≈ 47** (±1) | — | Neutral, slightly below the 50 midline. Down from ~97 at the January blow-off peak |
| *Cross-ref: daily RSI* | 31.8 (Trendlyne, ~24 Jul) | — | Short-term oversold-ish; MFI 18.7 strongly oversold |
| *Cross-ref: daily SMA-50 / SMA-200* | ₹24.2 / ₹21.0 (Trendlyne) | Below 50d, at/near 200d | Daily trend weak inside the range — consistent with price sitting in the lower third |

## What the new cells change

**1. The 50-week MA lands inside the demand band — the strongest confluence on the
chart.** The ₹19.4–21 band was defined purely by wick-lows (Feb ~21, Mar/Apr 19.4,
Jul 20.2). The 50-week MA at ≈₹20.2 sits in the middle of that band, and it is
rising. Support defined by two independent methods at the same price is materially
more meaningful than either alone. The line in the sand stays ₹19.4, but it now has
a moving average behind it.

**2. The momentum reset is complete.** Weekly RSI went from ~97 (the most
overbought this instrument has ever been — blow-off confirmation) to ~47 without
price ever closing below range support. A six-month, 50-point RSI unwind on a flat
price is what re-accumulation usually looks like; distribution tops more often
break support *while* RSI is still in the 50s. This is the first datapoint that
leans — mildly — toward the bullish resolution of the range ambiguity. It does not
resolve it.

**3. A convergence clock is running.** If price simply holds ~₹21.6, the rising
50-week MA reaches ~₹21.9 within eight weeks (late September — FOMC window). Range
+ rising MA converging on price forces a resolution: either price breaks up through
₹23.5–24 and the MA becomes trailing support, or the MA flattens and the ₹19.4 test
comes with the trend filter neutralized. Either way, the "everything in between is
noise" period has a rough expiry date.

**4. Nothing here overrides the levels.** Resolution triggers are unchanged:
weekly close above ₹28.2 on expanding volume (upward) or below ₹19.4 (downward,
target ₹14–15). RSI 47 and a rising 50-week MA are context, not signals — per the
Section 10 rule, this remains entry timing, not a thesis.

---

## Method and precision — read this

Live OHLC downloads (Yahoo, stooq, mfapi/AMFI, Trendlyne, WSJ) are all blocked by
this session's network allowlist. The weekly close series was therefore
**reconstructed** (125 weeks, Feb 2024 → now) from anchors already verified against
the Kite chart:

- Exact: week of 09-Feb-26 candle (O24.52 / H25.75 / L23.01 / C23.57), current
  ₹21.63, 52-week extremes 35.10 / 10.11
- Level anchors: listing ~₹7.0, ~₹10 at Aug 2025, ~₹24 at end-Dec 2025, crash to
  ~₹21 in two weeks, Feb bounce ~₹26.5–27, Mar/Apr spike low 19.4, May high 28.2,
  July test 20.2–21
- Non-anchor weeks interpolated along the known USD-silver/INR path

**Error bars:** perturbing every non-anchor week ±4% across 4,000 trials moves the
50-week SMA only within ₹20.1–20.3, the 100-week within ₹14.7–14.8, and RSI within
46.9–47.8 (90% bands). The MAs are insensitive to interpolation error by
construction; the RSI is dominated by the last ~14 weeks, which are the
best-anchored stretch of the chart.

**Verification (2 clicks, recommended):** on the Kite weekly chart add Studies →
Moving Average (50, simple) and RSI (14). Expected: MA line passing ≈₹20.2 this
week, curling up; RSI in the mid-40s. If Kite shows materially different values
(>±5%), trust Kite and discard the affected conclusion — #1 fails only if the MA
is outside ₹19.4–21; #2 fails only if weekly RSI is above ~55 or below ~35.

Reproduction script: [`tools/tatsilv_indicators.py`](tools/tatsilv_indicators.py)
(series, SMA/Wilder-RSI implementations, perturbation test).

*Not investment advice. Levels on a derivative of a derivative — TATSILV tracks
INR silver, which tracks USD silver + FX + duty.*
