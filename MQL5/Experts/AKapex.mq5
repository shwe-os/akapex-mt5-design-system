//+------------------------------------------------------------------+
//| AKapex.mq5                                                       |
//| Native MT5 interface demo. No trading operations.                |
//+------------------------------------------------------------------+
#property copyright "AKAPEX"
#property version   "1.10"
#property strict
#property description "AKapex native MT5 interface - no trading"

#include <AKapex/DesignSystem/AKapex_DesignSystem.mqh>

input ENUM_AKAPEX_THEME InpInitialTheme = AKAPEX_THEME_DARK;
input bool             InpShowDemoPOIOverlays = true;
input bool             InpEnableRealDetection = true;

CAKapexController g_akapex;

int OnInit()
  {
   if(!g_akapex.Initialize(ChartID(),InpInitialTheme,
                           InpShowDemoPOIOverlays,
                           InpEnableRealDetection))
     {
      Print("AKapex initialization failed. Error=",GetLastError());
      return INIT_FAILED;
     }

   Print("AKapex initialized. UI objects: ",g_akapex.OwnedObjectCount());
   Print("DEMO ONLY: no trading operations are implemented in this EA.");
   return INIT_SUCCEEDED;
  }

void OnDeinit(const int reason)
  {
   g_akapex.Deinitialize();
   Print("AKapex removed. Reason=",reason);
  }

void OnTick()
  {
   //--- UI work is dirty-driven; no panel rebuild on ticks.
   g_akapex.OnTick();
  }

void OnTimer()
  {
   g_akapex.OnTimer();
  }

void OnChartEvent(const int id,
                  const long &lparam,
                  const double &dparam,
                  const string &sparam)
  {
   g_akapex.OnChartEvent(id,lparam,dparam,sparam);
  }
