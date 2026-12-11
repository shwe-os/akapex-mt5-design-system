//+------------------------------------------------------------------+
//| AKapex_AppState.mqh                                              |
//| Central application state and dirty flags.                       |
//+------------------------------------------------------------------+
#ifndef AKAPEX_APP_STATE_MQH
#define AKAPEX_APP_STATE_MQH

#include <AKapex/DesignSystem/Core/AKapex_Types.mqh>

enum ENUM_AKAPEX_DIRTY
  {
   AKAPEX_DIRTY_NONE        = 0,
   AKAPEX_DIRTY_LAYOUT      = 1,
   AKAPEX_DIRTY_THEME       = 2,
   AKAPEX_DIRTY_STATUS      = 4,
   AKAPEX_DIRTY_POI_OVERLAY = 8,
   AKAPEX_DIRTY_TABLE       = 16,
   AKAPEX_DIRTY_INSPECTOR   = 32,
   AKAPEX_DIRTY_SCROLL      = 64,
   AKAPEX_DIRTY_ALL         = 127
  };

class CAKapexAppState
  {
private:
   //--- Filters are encapsulated so page reset and dirty flags stay consistent.
   string                filterSymbol;
   ENUM_TIMEFRAMES       filterTimeframe;
   int                   filterDirection;
   int                   filterStatus;
   int                   atlasPage;

public:
   //--- Navigation and selection.
   ENUM_AKAPEX_TAB       activeTab;
   bool                  homeView;
   long                  selectedPoiId;

   //--- Presentation.
   bool                  darkTheme;
   int                   densityMode;   // Reserved; layout is compact.
   int                   layoutMode;    // Reserved for future layout variants.
   bool                  demoOverlays;

   //--- Chart context.
   long                  chartId;
   string                symbol;
   ENUM_TIMEFRAMES       timeframe;
   int                   chartWidth;
   int                   chartHeight;

   //--- Dirty state.
   int                   m_dirty;

                        CAKapexAppState();
   void                 Reset(const long chart,const string sym,const ENUM_TIMEFRAMES tf);
   void                 SetContext(const string sym,const ENUM_TIMEFRAMES tf,
                                   const int width,const int height);
   void                 SetActiveTab(const ENUM_AKAPEX_TAB tab);
   void                 ShowHome();
   bool                 IsHome();
   void                 SetSelectedPoiId(const long id);
   long                 GetSelectedPoiId();
   void                 SetFilterSymbol(const string sym);
   void                 SetFilterTimeframe(const ENUM_TIMEFRAMES tf);
   void                 SetFilterDirection(const int direction);
   void                 SetFilterStatus(const int status);
   void                 ResetFilters();
   string               GetFilterSymbol();
   ENUM_TIMEFRAMES      GetFilterTimeframe();
   int                  GetFilterDirection();
   int                  GetFilterStatus();
   void                 SetAtlasPage(const int page);
   int                  GetAtlasPage();
   void                 SetTheme(const bool dark);
   void                 ToggleTheme();
   void                 SetDensity(const int density);
   void                 SetLayoutMode(const int mode);

   void                 MarkDirty(const int flags);
   void                 ClearDirty(const int flags);
   void                 ClearAllDirty();
   void                 MarkAllDirty();
   bool                 HasDirty();
   bool                 IsDirty(const int flags);
   int                  DirtyFlags();
  };

//+------------------------------------------------------------------+
CAKapexAppState::CAKapexAppState()
  {
   Reset(0,"",PERIOD_CURRENT);
  }

//+------------------------------------------------------------------+
void CAKapexAppState::Reset(const long chart,const string sym,const ENUM_TIMEFRAMES tf)
  {
   activeTab=AKAPEX_TAB_OVERVIEW;
   homeView=true;
   selectedPoiId=0;

   filterSymbol=sym;
   filterTimeframe=PERIOD_CURRENT;
   filterDirection=-1;
   filterStatus=-1;
   atlasPage=0;

   darkTheme=true;
   densityMode=0;
   layoutMode=0;
   demoOverlays=true;

   chartId=chart;
   symbol=sym;
   timeframe=tf;
   chartWidth=0;
   chartHeight=0;

   m_dirty=(int)AKAPEX_DIRTY_ALL;
  }

//+------------------------------------------------------------------+
void CAKapexAppState::SetContext(const string sym,const ENUM_TIMEFRAMES tf,
                                 const int width,const int height)
  {
   bool changed=false;
   if(sym!=symbol)
     {
      symbol=sym;
      filterSymbol=sym;
      atlasPage=0;
      changed=true;
     }
   if(tf!=timeframe)
     {
      timeframe=tf;
      atlasPage=0;
      changed=true;
     }
   if(width!=chartWidth)
     {
      chartWidth=width;
      changed=true;
     }
   if(height!=chartHeight)
     {
      chartHeight=height;
      changed=true;
     }

   if(changed)
      MarkDirty((int)AKAPEX_DIRTY_LAYOUT|(int)AKAPEX_DIRTY_TABLE|
                (int)AKAPEX_DIRTY_POI_OVERLAY|(int)AKAPEX_DIRTY_STATUS);
  }

//+------------------------------------------------------------------+
void CAKapexAppState::SetActiveTab(const ENUM_AKAPEX_TAB tab)
  {
   if(activeTab==tab && !homeView)
      return;
   activeTab=tab;
   homeView=false;
   MarkDirty((int)AKAPEX_DIRTY_LAYOUT|(int)AKAPEX_DIRTY_TABLE|
             (int)AKAPEX_DIRTY_INSPECTOR);
  }

//+------------------------------------------------------------------+
void CAKapexAppState::ShowHome()
  {
   if(homeView)
      return;
   homeView=true;
   MarkDirty((int)AKAPEX_DIRTY_LAYOUT|(int)AKAPEX_DIRTY_TABLE|
             (int)AKAPEX_DIRTY_INSPECTOR);
  }

//+------------------------------------------------------------------+
bool CAKapexAppState::IsHome()
  {
   return(homeView);
  }

//+------------------------------------------------------------------+
void CAKapexAppState::SetSelectedPoiId(const long id)
  {
   if(selectedPoiId==id)
      return;
   selectedPoiId=id;
   MarkDirty((int)AKAPEX_DIRTY_POI_OVERLAY|(int)AKAPEX_DIRTY_TABLE|
             (int)AKAPEX_DIRTY_INSPECTOR);
  }

//+------------------------------------------------------------------+
long CAKapexAppState::GetSelectedPoiId()
  {
   return(selectedPoiId);
  }

//+------------------------------------------------------------------+
void CAKapexAppState::SetFilterSymbol(const string sym)
  {
   if(filterSymbol==sym)
      return;
   filterSymbol=sym;
   atlasPage=0;
   MarkDirty((int)AKAPEX_DIRTY_TABLE|(int)AKAPEX_DIRTY_POI_OVERLAY|
             (int)AKAPEX_DIRTY_INSPECTOR);
  }

//+------------------------------------------------------------------+
void CAKapexAppState::SetFilterTimeframe(const ENUM_TIMEFRAMES tf)
  {
   if(filterTimeframe==tf)
      return;
   filterTimeframe=tf;
   atlasPage=0;
   MarkDirty((int)AKAPEX_DIRTY_TABLE|(int)AKAPEX_DIRTY_POI_OVERLAY|
             (int)AKAPEX_DIRTY_INSPECTOR);
  }

//+------------------------------------------------------------------+
void CAKapexAppState::SetFilterDirection(const int direction)
  {
   if(filterDirection==direction)
      return;
   filterDirection=direction;
   atlasPage=0;
   MarkDirty((int)AKAPEX_DIRTY_TABLE|(int)AKAPEX_DIRTY_POI_OVERLAY|
             (int)AKAPEX_DIRTY_INSPECTOR);
  }

//+------------------------------------------------------------------+
void CAKapexAppState::SetFilterStatus(const int status)
  {
   if(filterStatus==status)
      return;
   filterStatus=status;
   atlasPage=0;
   MarkDirty((int)AKAPEX_DIRTY_TABLE|(int)AKAPEX_DIRTY_POI_OVERLAY|
             (int)AKAPEX_DIRTY_INSPECTOR);
  }

//+------------------------------------------------------------------+
void CAKapexAppState::ResetFilters()
  {
   filterSymbol=symbol;
   filterTimeframe=PERIOD_CURRENT;
   filterDirection=-1;
   filterStatus=-1;
   atlasPage=0;
   MarkDirty((int)AKAPEX_DIRTY_TABLE|(int)AKAPEX_DIRTY_POI_OVERLAY|
             (int)AKAPEX_DIRTY_INSPECTOR);
  }

//+------------------------------------------------------------------+
string CAKapexAppState::GetFilterSymbol()
  {
   return(filterSymbol);
  }

//+------------------------------------------------------------------+
ENUM_TIMEFRAMES CAKapexAppState::GetFilterTimeframe()
  {
   return(filterTimeframe);
  }

//+------------------------------------------------------------------+
int CAKapexAppState::GetFilterDirection()
  {
   return(filterDirection);
  }

//+------------------------------------------------------------------+
int CAKapexAppState::GetFilterStatus()
  {
   return(filterStatus);
  }

//+------------------------------------------------------------------+
void CAKapexAppState::SetAtlasPage(const int page)
  {
   const int next=(page<0 ? 0 : page);
   if(atlasPage==next)
      return;
   atlasPage=next;
   MarkDirty((int)AKAPEX_DIRTY_TABLE);
  }

//+------------------------------------------------------------------+
int CAKapexAppState::GetAtlasPage()
  {
   return(atlasPage);
  }

//+------------------------------------------------------------------+
void CAKapexAppState::SetTheme(const bool dark)
  {
   if(darkTheme==dark)
      return;
   darkTheme=dark;
   MarkDirty((int)AKAPEX_DIRTY_THEME|(int)AKAPEX_DIRTY_TABLE|
             (int)AKAPEX_DIRTY_POI_OVERLAY|(int)AKAPEX_DIRTY_INSPECTOR);
  }

//+------------------------------------------------------------------+
void CAKapexAppState::ToggleTheme()
  {
   SetTheme(!darkTheme);
  }

//+------------------------------------------------------------------+
void CAKapexAppState::SetDensity(const int density)
  {
   if(densityMode==density)
      return;
   densityMode=density;
   MarkDirty((int)AKAPEX_DIRTY_LAYOUT|(int)AKAPEX_DIRTY_TABLE);
  }

//+------------------------------------------------------------------+
void CAKapexAppState::SetLayoutMode(const int mode)
  {
   if(layoutMode==mode)
      return;
   layoutMode=mode;
   MarkDirty((int)AKAPEX_DIRTY_LAYOUT|(int)AKAPEX_DIRTY_TABLE);
  }

//+------------------------------------------------------------------+
void CAKapexAppState::MarkDirty(const int flags)
  {
   m_dirty|=flags;
  }

//+------------------------------------------------------------------+
void CAKapexAppState::ClearDirty(const int flags)
  {
   m_dirty&=~flags;
  }

//+------------------------------------------------------------------+
void CAKapexAppState::ClearAllDirty()
  {
   m_dirty=(int)AKAPEX_DIRTY_NONE;
  }

//+------------------------------------------------------------------+
void CAKapexAppState::MarkAllDirty()
  {
   m_dirty=(int)AKAPEX_DIRTY_ALL;
  }

//+------------------------------------------------------------------+
bool CAKapexAppState::HasDirty()
  {
   return(m_dirty!=(int)AKAPEX_DIRTY_NONE);
  }

//+------------------------------------------------------------------+
bool CAKapexAppState::IsDirty(const int flags)
  {
   return((m_dirty&flags)!=0);
  }

//+------------------------------------------------------------------+
int CAKapexAppState::DirtyFlags()
  {
   return(m_dirty);
  }

#endif // AKAPEX_APP_STATE_MQH
//+------------------------------------------------------------------+
