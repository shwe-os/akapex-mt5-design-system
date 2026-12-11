//+------------------------------------------------------------------+
//| AKapex_Controller.mqh                                            |
//| Application controller: state, repositories, engine, events.     |
//+------------------------------------------------------------------+
#ifndef AKAPEX_CONTROLLER_MQH
#define AKAPEX_CONTROLLER_MQH

#include <AKapex/App/AKapex_AppState.mqh>
#include <AKapex/Data/AKapex_PoiRepository.mqh>
#include <AKapex/Data/AKapex_EventRepository.mqh>
#include <AKapex/Engine/AKapex_PoiDetector.mqh>
#include <AKapex/Engine/AKapex_PoiLifecycle.mqh>
#include <AKapex/DesignSystem/Core/AKapex_UI_Manager.mqh>

#define AKAPEX_BAR_TF_COUNT 5

class CAKapexController
  {
private:
   CAKapexAppState        m_state;
   CAKapexPoiRepository   m_pois;
   CAKapexEventRepository m_events;
   CAKapexUIManager       m_ui;
   CAKapexPoiDetector     m_detector;
   CAKapexPoiLifecycle    m_lifecycle;

   bool                   m_initialized;
   bool                   m_useRealDetection;

   ENUM_TIMEFRAMES        m_barPeriods[AKAPEX_BAR_TF_COUNT];
   datetime               m_lastBar[AKAPEX_BAR_TF_COUNT];

   void                   LoadDemoData();
   void                   RunScan();
   void                   RefreshContext();
   void                   InitBarGates();
   bool                   CheckNewBars();
   void                   EvaluateLifecycle();
   void                   SelectActivePoi(const long previousSelectedId);
   bool                   HasMarketBars();

public:
                           CAKapexController();
   bool                    Initialize(const long chartId,
                                      const ENUM_AKAPEX_THEME initialTheme,
                                      const bool showDemoOverlays,
                                      const bool useRealDetection);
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
   m_useRealDetection=true;

   m_barPeriods[0]=PERIOD_H4;
   m_barPeriods[1]=PERIOD_H1;
   m_barPeriods[2]=PERIOD_M15;
   m_barPeriods[3]=PERIOD_M5;
   m_barPeriods[4]=PERIOD_M1;

   for(int i=0; i<AKAPEX_BAR_TF_COUNT; i++)
      m_lastBar[i]=0;
  }

//+------------------------------------------------------------------+
bool CAKapexController::Initialize(const long chartId,
                                   const ENUM_AKAPEX_THEME initialTheme,
                                   const bool showDemoOverlays,
                                   const bool useRealDetection)
  {
   if(m_initialized)
      Deinitialize();

   const long chart=(chartId>0 ? chartId : ChartID());
   if(chart==0)
      return(false);

   m_state.Reset(chart,ChartSymbol(chart),ChartPeriod(chart));
   m_state.darkTheme=(initialTheme!=AKAPEX_THEME_LIGHT);
   m_state.demoOverlays=showDemoOverlays;
   m_useRealDetection=useRealDetection;

   RefreshContext();
   RunScan();
   InitBarGates();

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
   m_state.SetFilterSymbol(m_state.symbol);
  }

//+------------------------------------------------------------------+
bool CAKapexController::HasMarketBars()
  {
   const string symbol=m_state.symbol;
   if(Bars(symbol,PERIOD_H4)<60)
      return(false);
   if(Bars(symbol,PERIOD_H1)<60)
      return(false);
   if(Bars(symbol,PERIOD_M15)<60)
      return(false);
   return(true);
  }

//+------------------------------------------------------------------+
void CAKapexController::InitBarGates()
  {
   for(int i=0; i<AKAPEX_BAR_TF_COUNT; i++)
      m_lastBar[i]=iTime(m_state.symbol,m_barPeriods[i],0);
  }

//+------------------------------------------------------------------+
bool CAKapexController::CheckNewBars()
  {
   bool changed=false;
   for(int i=0; i<AKAPEX_BAR_TF_COUNT; i++)
     {
      const datetime time=iTime(m_state.symbol,m_barPeriods[i],0);
      if(time>0 && time!=m_lastBar[i])
        {
         m_lastBar[i]=time;
         changed=true;
        }
     }
   return(changed);
  }

//+------------------------------------------------------------------+
void CAKapexController::SelectActivePoi(const long previousSelectedId)
  {
   if(previousSelectedId>0)
     {
      AKapexPoi existing;
      if(m_pois.GetPoiById(previousSelectedId,existing))
         return;
     }

   AKapexPoi active[];
   const int count=m_pois.CopyFilteredPois(active,m_state.symbol,
                                           m_state.timeframe,-1,-1);
   if(count>0)
      m_state.SetSelectedPoiId(active[0].id);
   else
      m_state.SetSelectedPoiId(0);
  }

//+------------------------------------------------------------------+
void CAKapexController::EvaluateLifecycle()
  {
   if(!m_useRealDetection)
      return;

   AKapexPoi all[];
   const int count=m_pois.CopyAll(all);
   if(count<=0)
      return;

   const int changed=m_lifecycle.Evaluate(all,count,m_state.symbol);
   if(changed>0)
     {
      m_pois.ReplaceAll(all,count);
      m_state.MarkDirty((int)AKAPEX_DIRTY_POI_OVERLAY|
                        (int)AKAPEX_DIRTY_TABLE|
                        (int)AKAPEX_DIRTY_INSPECTOR|
                        (int)AKAPEX_DIRTY_STATUS);
     }
  }

//+------------------------------------------------------------------+
void CAKapexController::RunScan()
  {
   const string symbol=m_state.symbol;
   const ENUM_TIMEFRAMES period=m_state.timeframe;
   if(symbol=="" || period==PERIOD_CURRENT)
      return;

   const long previousSelectedId=m_state.selectedPoiId;

   if(!m_useRealDetection || !HasMarketBars())
     {
      LoadDemoData();
      return;
     }

   AKapexPoi detected[];
   const int detectedCount=m_detector.ScanAll(symbol,detected);
   if(detectedCount<=0)
     {
      //--- Market data exists but no candidates were found.
      m_pois.Clear();
      m_state.SetSelectedPoiId(0);
      m_state.MarkAllDirty();
      return;
     }

   m_pois.ReplaceAll(detected,detectedCount);

   datetime anchor=iTime(symbol,period,1);
   if(anchor<=0)
      anchor=TimeCurrent();
   m_events.LoadDemoEvents(symbol,period,anchor);

   EvaluateLifecycle();
   SelectActivePoi(previousSelectedId);
   m_state.MarkAllDirty();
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
   if(!m_initialized)
      return;

   //--- Cheap new-bar gate; detection runs only when a bar changes.
   if(CheckNewBars())
      RunScan();

   if(m_state.HasDirty())
      m_ui.ApplyDirty();
  }

//+------------------------------------------------------------------+
void CAKapexController::OnTimer()
  {
   if(!m_initialized)
      return;

   if(CheckNewBars())
      RunScan();

   //--- Lifecycle is cheap; status changes are dirty-gated.
   EvaluateLifecycle();

   if(m_state.HasDirty())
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

   if(id==CHARTEVENT_CLICK)
      m_ui.HandleChartClick((int)lparam,(int)dparam);
   else if(id==CHARTEVENT_OBJECT_CLICK)
      m_ui.HandleClick(sparam);
   else if(id==CHARTEVENT_MOUSE_WHEEL)
      m_ui.HandleMouseWheel(lparam,dparam);
   else if(id==CHARTEVENT_KEYDOWN)
      m_ui.HandleKey(lparam);
   else if(id==CHARTEVENT_CHART_CHANGE)
     {
      const string symbol=ChartSymbol(m_state.chartId);
      const ENUM_TIMEFRAMES period=ChartPeriod(m_state.chartId);
      const int width=(int)ChartGetInteger(m_state.chartId,CHART_WIDTH_IN_PIXELS,0);
      const int height=(int)ChartGetInteger(m_state.chartId,CHART_HEIGHT_IN_PIXELS,0);

      const bool contextChanged=(symbol!=m_state.symbol || period!=m_state.timeframe);

      m_state.SetContext(symbol,period,width,height);
      RefreshContext();

      if(contextChanged)
        {
         RunScan();
         InitBarGates();
        }
      else
         m_state.MarkDirty((int)AKAPEX_DIRTY_LAYOUT);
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
