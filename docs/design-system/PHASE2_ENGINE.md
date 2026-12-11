# AKapex Phase 2 — Real POI Engine

Phase 2 adds a bounded, bar-driven detector, multi-timeframe hierarchy, lifecycle evaluation, and label lane allocation on top of the Phase 1 layers.

## Engine files

```text
MQL5/Include/AKapex/Engine/
├── AKapex_PoiDetector.mqh
└── AKapex_PoiLifecycle.mqh
```

## Detection scope

The detector scans five timeframes:

- H4
- H1
- M15
- M5
- M1

Each scan uses a bounded lookback (`m_maxBars = 300`) through `Bars()` and `CopyRates()`. The array is set as a time series after copying, so index `0` is the newest bar.

The scan produces at most four candidates per timeframe:

1. Latest order block (bullish or bearish)
2. Latest fair value gap (bullish or bearish)
3. Latest swing high
4. Latest swing low

Real detected POIs use `isDemoData = false`.

### Order block rule

An order block is the opposite-color origin candle immediately before a displacement candle:

- Bullish: origin closes bearish, impulse closes bullish, impulse closes above the origin high, impulse body > 1.2× average range.
- Bearish: origin closes bullish, impulse closes bearish, impulse closes below the origin low, impulse body > 1.2× average range.

The POI zone is the origin candle's high/low.

### Fair value gap rule

A three-candle imbalance where the outer candle ranges do not overlap:

- Bullish FVG: newer low is above older high, with a minimum gap of `max(0.15× average range, 10× point)`.
- Bearish FVG: newer high is below older low, with the same minimum gap.

### Swing high/low rule

A three-bar fractal on both sides of the candidate bar:

- Swing high: high is above the previous and next three bars.
- Swing low: low is below the previous and next three bars.
- The zone is the swing level ± `0.06× average range`.

## Stable IDs

IDs are packed from:

- A 15-bit FNV-1a symbol hash
- Timeframe code
- POI type
- Anchor timestamp

The ID remains stable across scans for the same symbol/timeframe/type/anchor.

## New-bar gating

`CAKapexController` stores the current open time of each scanned timeframe:

```text
H4, H1, M15, M5, M1
```

`CheckNewBars()` compares `iTime(symbol, tf, 0)` with the stored times. A scan runs only when at least one timeframe opens a new bar, or when the chart symbol/timeframe changes. `OnTick()` and `OnTimer()` do not run a full scan on every tick.

`OnTimer()` also runs the lightweight lifecycle evaluator.

## Parent hierarchy

After all timeframes are scanned, `LinkHierarchy()` assigns `parentId`:

- For each child, only higher-priority timeframes are considered.
- Price ranges must overlap.
- Time ranges must overlap.
- The immediate higher timeframe wins; ties use the smallest midpoint distance.

This produces H4 → H1 → M15 links where the lower-timeframe zone nests inside the parent zone. If no parent overlaps, `parentId` remains `0`.

## Lifecycle

`CAKapexPoiLifecycle::Evaluate()` updates `isDemoData = false` POIs:

- `INVALIDATED` — close beyond the zone plus a 10% zone buffer.
- `MITIGATED` — price fully traversed the zone (bullish low/low or bearish high/high).
- `TOUCHED` — price entered or touched the zone.
- `ACTIVE` — valid and untouched.

`MITIGATED` and `TOUCHED` remain terminal until invalidation. Status changes mark `POI_OVERLAY`, `TABLE`, `INSPECTOR`, and `STATUS` dirty flags.

## Chart selection + labels

- Selected POI uses a thicker outline (`width = 3`) and an `*` suffix on its label.
- Labels use price-based lanes: each label is compared with previously allocated label prices, then shifted by the visible price range / 30 until it no longer overlaps.
- Labels use `ANCHOR_LEFT_LOWER` at the POI's right edge so text extends into the chart's future space rather than under the panel.
- POI objects use deterministic names: `poi_<id>` and `poi_label_<id>`.
- The renderer removes POI objects whose IDs disappeared in a new scan.
- The POI drawing pass uses the in-memory registry rather than repeated `ObjectFind` calls.
- `ChartRedraw()` is called once per dirty update pass by the UI manager.

## Demo fallback

`LoadDemoPois()` remains available. The controller uses it when:

- `InpEnableRealDetection = false`, or
- required H4/H1/M15 history is unavailable.

If bars exist but no candidates are found, the repository is cleared and the panel reports `No POIs`; demo data is not substituted.

## Limitations

- Detection is bounded to recent bars; very old POIs are intentionally not reconstructed.
- Symbols with fewer than 60 H4/H1/M15 bars cannot run real detection and fall back to demo mode.
- Lifecycle evaluation uses the last closed bar, not tick-level wicks.
- Label lane allocation is price-based; extremely dense clusters can still push labels toward the chart edge.
- No trading, order, or position-management calls exist in the Phase 2 code.
