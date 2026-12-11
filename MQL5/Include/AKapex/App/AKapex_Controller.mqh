//+------------------------------------------------------------------+
//| AKapex_Controller.mqh                                            |
//| Application controller: state, repositories, event routing.      |
//+------------------------------------------------------------------+
#ifndef AKAPEX_CONTROLLER_MQH
#define AKAPEX_CONTROLLER_MQH

#include <AKapex/App/AKapex_AppState.mqh>
#include <AKapex/Data/AKapex_PoiRepository.mqh>
#include <AKapex/Data/AKapex_EventRepository.mqh>
#include <AKapex/DesignSystem/Core/AKapex_UI_Manager.mqh>

class CAKapexController
  {
private:
   CAKapexAppState        m_state;
   CAKapexPoiRepository   m_pois;
   CAKapexEventRepository m_events;
   CAKapexUIManager       m_ui;
   bool                   m_initialized;

   void                   LoadDemoData();
   void                   RefreshContext();

public:
                           CAKapexController();
   bool                    Initialize(const long chartId,
                                      const ENUM_AKAPEX_THEME initialTheme,
                                      const bool showDemoOverlays);
   void                    Deinitialize();
   void                    OnTick();
   void                    OnTimer();
   void                    OnChartEvent(const int id,
                                        const long &lparam,
                                        const double &dparam,
                                        const string &sparam);
   int                     OwnedObjectCount();
  };

//+------------------------------------------------------------------+
CAKapexController::CAKapexController()
  {
   m_initialized=false;
  }

//+------------------------------------------------------------------+
bool CAKapexController::Initialize(const long chartId,
                                   const ENUM_AKAPEX_THEME initialTheme,
                                   const bool showDemoOverlays)
  {
   if(m_initialized)
      Deinitialize();

   const long chart=(chartId>0 ? chartId : ChartID());
   if(chart==0)
      return(false);

   m_state.Reset(chart,ChartSymbol(chart),ChartPeriod(chart));
   m_state.darkTheme=(initialTheme!=AKAPEX_THEME_LIGHT);
   m_state.demoOverlays=showDemoOverlays;

   RefreshContext();
   LoadDemoData();

   if(!m_ui.Init(chart,m_state,m_pois,m_events,showDemoOverlays))
      return(false);

   EventSetTimer(1);
   m_initialized=true;
   return(true);
  }

//+------------------------------------------------------------------+
void CAKapexController::Deinitialize()
  {
   if(!m_initialized)
      return;

   EventKillTimer();
   m_ui.Destroy();
   m_initialized=false;
  }

//+------------------------------------------------------------------+
void CAKapexController::RefreshContext()
  {
   m_state.chartWidth=(int)ChartGetInteger(m_state.chartId,CHART_WIDTH_IN_PIXELS,0);
   m_state.chartHeight=(int)ChartGetInteger(m_state.chartId,CHART_HEIGHT_IN_PIXELS,0);
   m_state.symbol=ChartSymbol(m_state.chartId);
   m_state.timeframe=ChartPeriod(m_state.chartId);
   m_state.filterSymbol=m_state.symbol;
  }

//+------------------------------------------------------------------+
void CAKapexController::LoadDemoData()
  {
   const string symbol=m_state.symbol;
   const ENUM_TIMEFRAMES period=m_state.timeframe;
   if(symbol=="" || period==PERIOD_CURRENT)
      return;

   //--- Derive a recent visible time window.
   const int firstBar=(int)ChartGetInteger(m_state.chartId,CHART_FIRST_VISIBLE_BAR,0);
   const int visibleBars=(int)ChartGetInteger(m_state.chartId,CHART_VISIBLE_BARS,0);
   int startBar=firstBar;
   if(firstBar>0 && visibleBars>1)
      startBar=firstBar-(int)MathRound((double)visibleBars*0.42);
   if(startBar<0)
      startBar=0;

   datetime startTime=iTime(symbol,period,startBar);
   datetime endTime=iTime(symbol,period,1);
   if(endTime<=0)
      endTime=TimeCurrent();
   if(startTime<=0)
      startTime=endTime-(datetime)(10*PeriodSeconds(period));
   if(startTime>=endTime)
      startTime=endTime-(datetime)(10*PeriodSeconds(period));

   //--- Use the visible price scale with a small margin.
   double low=ChartGetDouble(m_state.chartId,CHART_PRICE_MIN,0);
   double high=ChartGetDouble(m_state.chartId,CHART_PRICE_MAX,0);
   if(high<=low || high<=0.0 || low<=0.0)
     {
      const double bid=SymbolInfoDouble(symbol,SYMBOL_BID);
      const double range=MathMax(bid*0.0060,0.0001);
      low=bid-range;
      high=bid+range;
     }
   const double padding=(high-low)*0.02;
   low+=padding;
   high-=padding;

   m_pois.LoadDemoPois(symbol,period,startTime,endTime,low,high);
   m_events.LoadDemoEvents(symbol,period,endTime);

   //--- Select the active timeframe POI by default.
   AKapexPoi active[];
   const int count=m_pois.CopyFilteredPois(active,symbol,period,-1,-1);
   if(count>0)
      m_state.SetSelectedPoiId(active[0].id);
   else
      m_state.SetSelectedPoiId(0);

   m_state.MarkAllDirty();
  }

//+------------------------------------------------------------------+
void CAKapexController::OnTick()
  {
   if(m_initialized && m_state.HasDirty())
      m_ui.ApplyDirty();
  }

//+------------------------------------------------------------------+
void CAKapexController::OnTimer()
  {
   if(m_initialized && m_state.HasDirty())
      m_ui.ApplyDirty();
  }

//+------------------------------------------------------------------+
void CAKapexController::OnChartEvent(const int id,
                                     const long &lparam,
                                     const double &dparam,
                                     const string &sparam)
  {
   if(!m_initialized)
      return;

   if(id==CHARTEVENT_OBJECT_CLICK)
      m_ui.HandleClick(sparam);
   else if(id==CHARTEVENT_KEYDOWN)
      m_ui.HandleKey(lparam);
   else if(id==CHARTEVENT_CHART_CHANGE)
     {
      const string symbol=ChartSymbol(m_state.chartId);
      const ENUM_TIMEFRAMES period=ChartPeriod(m_state.chartId);
      const int width=(int)ChartGetInteger(m_state.chartId,CHART_WIDTH_IN_PIXELS,0);
      const int height=(int)ChartGetInteger(m_state.chartId,CHART_HEIGHT_IN_PIXELS,0);
      m_state.SetContext(symbol,period,width,height);
      RefreshContext();
      LoadDemoData();
     }

   m_ui.ApplyDirty();
  }

//+------------------------------------------------------------------+
int CAKapexController::OwnedObjectCount()
  {
   return(m_ui.OwnedObjectCount());
  }

#endif // AKAPEX_CONTROLLER_MQH
//+------------------------------------------------------------------+
