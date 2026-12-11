# AKAPEX Native MT5 Design Constitution

## Product boundary

AKAPEX is a native MetaTrader 5 Expert Advisor interface. The chart remains the main workspace. This design system is implemented in MQL5 and native MT5 chart objects; it is not a web frontend.

## Core principles

1. Preserve price visibility: panels must not unnecessarily cover the chart.
2. One visual source of truth: semantic colors and dimensions come from the theme and layout systems.
3. Glance → Scan → Drill: summarize first, expose detail on demand.
4. Data-Ink Ratio: meaningful information takes priority over decoration.
5. Preattentive processing: color, line style, position, and shape communicate state, but color is never the only signal.
6. Deterministic ownership: each EA instance tracks and removes only its own chart objects.
7. Selective rendering: update changed objects; do not rebuild the complete UI on every tick.
8. Separation of concerns: UI presentation must not execute trades or own strategy decisions.
9. Honest state: demo values must be labelled as demo data and must not look like confirmed live trading facts.
10. Fail-safe interaction: future trading commands must pass through the execution engine's validation and risk gates.

## Coordinate systems

- Pixel coordinates: panels, labels, buttons, tables, and controls.
- Time/price coordinates: POI zones, structure markers, liquidity levels, and entry annotations.

Do not substitute pixel coordinates for market coordinates when drawing POIs.

## Theme semantics

Bullish and bearish colors are reserved for market direction. General success, warning, error, and informational states have separate semantic tokens. Dark and light themes use the same semantic token names.

## Rendering rules

- Use a unique object prefix per EA instance.
- Keep a registry of owned chart objects.
- Never call broad object deletion against the entire chart.
- Avoid repeated synchronous object-property reads in update loops.
- Batch updates and redraw once after a visual update group.
- Do not redraw the interface in `OnTick()` unless a future measured requirement justifies it.

## Future extension rule

Future modules such as POI Atlas, Event Explorer, Strategy Studio, Risk Monitor, and Execution Monitor must compose existing controls and presentation patterns rather than inventing new visual conventions.
