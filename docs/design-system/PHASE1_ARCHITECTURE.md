# AKapex Phase 1 — Structural Foundation

Phase 1 separates the demo into domain, data, application, and presentation layers. It does not add real POI detection yet.

The existing repository namespace is `AKapex`, so the new layers live under `MQL5/Include/AKapex/` rather than introducing a second `APEX` include root.

## Layer map

```text
MQL5/
├── Experts/AKapex.mq5                 thin EA entry point
└── Include/AKapex/
    ├── Domain/
    │   ├── AKapex_PoiModel.mqh        AKapexPoi, enums, display helpers
    │   └── AKapex_EventModel.mqh      AKapexEvent
    ├── Data/
    │   ├── AKapex_PoiRepository.mqh   in-memory POI store + demo provider
    │   └── AKapex_EventRepository.mqh  in-memory event store + demo provider
    ├── App/
    │   ├── AKapex_AppState.mqh        tabs, selection, filters, theme, dirty flags
    │   └── AKapex_Controller.mqh      state + repositories + event routing
    └── DesignSystem/
        ├── Core/
        │   ├── AKapex_Types.mqh
        │   ├── AKapex_ObjectRegistry.mqh
        │   └── AKapex_UI_Manager.mqh  panel view + dirty-state application
        ├── Theme/AKapex_Theme.mqh
        ├── Layout/AKapex_Layout.mqh
        ├── Chart/AKapex_ChartRenderer.mqh
        └── AKapex_DesignSystem.mqh
```

## Data flow

```text
CAKapexPoiRepository
        │
        ▼
CAKapexAppState  ◄──── CAKapexController ──── CAKapexEventRepository
        │
        ▼
CAKapexUIManager ──► panel chart objects
        │
        ▼
CAKapexChartRenderer ──► POI rectangles + labels
```

## Dirty flags

`CAKapexAppState` exposes:

- `AKAPEX_DIRTY_LAYOUT`
- `AKAPEX_DIRTY_THEME`
- `AKAPEX_DIRTY_STATUS`
- `AKAPEX_DIRTY_POI_OVERLAY`
- `AKAPEX_DIRTY_TABLE`
- `AKAPEX_DIRTY_INSPECTOR`

`CAKapexUIManager::ApplyDirty()` consumes the flags, updates only the affected groups, and calls `ChartRedraw()` once. `OnTick()` and `OnTimer()` only request an update when a dirty flag exists.

## Demo data

`CAKapexPoiRepository::LoadDemoPois()` creates nine demo POIs for M1 through MN1. Every item has `isDemoData = true`, a timeframe, type, direction, status, time range, price range, and parent IDs for the H4 → H1 → M15 relationship. `CAKapexEventRepository::LoadDemoEvents()` creates three demo events linked to sample POI IDs.

The controller derives the demo window from the chart's visible bars and price range, so the chart remains visually populated without a real detector.

## Boundaries

- Domain models have no UI or trading dependencies.
- UI components read state and models; they do not own domain data.
- Chart overlays are time/price objects; panel controls are pixel objects.
- Object names remain deterministic and are tracked by `CAKapexObjectRegistry`.
- No `OrderSend`, `CTrade`, or position-management calls are present in Phase 1.
