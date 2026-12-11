//+------------------------------------------------------------------+
//| AKapex.mq5                                                       |
//| Native MT5 design-system demonstration.                          |
//| IMPORTANT: This EA does not trade and does not submit orders.     |
//+------------------------------------------------------------------+
#property copyright "AKAPEX"
#property version   "1.00"
#property strict
#property description "AKapex native MT5 interface - no trading"

#include <AKapex/DesignSystem/AKapex_DesignSystem.mqh>

input ENUM_AKAPEX_THEME   InpInitialTheme = AKAPEX_THEME_DARK;
input bool              InpShowDemoPOIOverlays = true;

CAKapexUIManager g_akapex_ui;

int OnInit()
  {
   if(!g_akapex_ui.Init(ChartID(),InpInitialTheme,InpShowDemoPOIOverlays))
     {
      Print("AKapex UI initialization failed. Error=",GetLastError());
      return INIT_FAILED;
     }

   Print("AKapex initialized. UI objects: ",g_akapex_ui.OwnedObjectCount());
   Print("DEMO ONLY: no trading operations are implemented in this EA.");
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   g_akapex_ui.Destroy();
   Print("AKapex removed. Reason=",reason);
  }

void OnTick()
  {
   // Intentionally empty.
   // The UI does not run heavy work or redraw on every market tick.
   // Future AKAPEX market/strategy engines must remain separate from rendering.
  }

void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
  {
   g_akapex_ui.OnChartEvent(id,lparam,dparam,sparam);
  }
