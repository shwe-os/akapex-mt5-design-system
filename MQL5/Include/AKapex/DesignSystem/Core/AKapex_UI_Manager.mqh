//+------------------------------------------------------------------+
//| AKapex_UI_Manager.mqh                                            |
//| View layer: renders panel and POI overlays from app state/data.   |
//+------------------------------------------------------------------+
#ifndef AKAPEX_UI_MANAGER_MQH
#define AKAPEX_UI_MANAGER_MQH

#include <AKapex/DesignSystem/Core/AKapex_Types.mqh>
#include <AKapex/DesignSystem/Core/AKapex_ObjectRegistry.mqh>
#include <AKapex/DesignSystem/Theme/AKapex_Theme.mqh>
#include <AKapex/DesignSystem/Layout/AKapex_Layout.mqh>
#include <AKapex/DesignSystem/Chart/AKapex_ChartRenderer.mqh>
#include <AKapex/App/AKapex_AppState.mqh>
#include <AKapex/Data/AKapex_PoiRepository.mqh>
#include <AKapex/Data/AKapex_EventRepository.mqh>

class CAKapexUIManager
  {
private:
   long                    m_chartId;
   string                  m_prefix;
   bool                    m_initialized;
   bool                    m_showOverlays;

   CAKapexObjectRegistry   m_registry;
   CAKapexChartRenderer    m_chartRenderer;
   AKapexTheme             m_theme;
   AKapexLayoutMetrics     m_layout;

   CAKapexAppState        *m_state;
   CAKapexPoiRepository   *m_pois;
   CAKapexEventRepository *m_events;

   string                  m_rowKey[AKAPEX_CONTENT_ROWS];
   string                  m_rowValue[AKAPEX_CONTENT_ROWS];
   color                   m_rowAccent[AKAPEX_CONTENT_ROWS];
   color                   m_rowValueColor[AKAPEX_CONTENT_ROWS];
   long                    m_rowPoiId[AKAPEX_CONTENT_ROWS];
   int                     m_rowAction[AKAPEX_CONTENT_ROWS];
   int                     m_rowCount;

   AKapexPoi               m_cachedPois[];
   int                     m_cachedPoiCount;
   AKapexEvent             m_cachedEvents[];
   int                     m_cachedEventCount;
   string                  m_sourceText;

   int                     m_scrollHome;
   int                     m_scrollOverview;
   int                     m_scrollAtlas;
   int                     m_scrollEvents;
   int                     m_scrollSettings;
   int                     m_inspectorScroll;
   int                     m_inspectorVisibleRows;
   int                     m_inspectorX;
   int                     m_inspectorY;
   int                     m_inspectorW;
   int                     m_inspectorH;

   int                     m_visiblePoiCount;
   int                     m_pageSize;
   int                     m_totalPages;
   bool                    m_savedMouseWheelEvent;
   bool                    m_savedMouseScroll;
   bool                    m_savedOneClick;
   bool                    m_priceFocusActive;
   bool                    m_savedAutoScroll;
   bool                    m_savedScaleFix;
   int                     m_savedScale;
   double                  m_savedFixedMax;
   double                  m_savedFixedMin;

   bool                    EnsureRectLabel(const string suffix,const int zorder);
   bool                    EnsureLabel(const string suffix,const int zorder);
   bool                    EnsureButton(const string suffix,const int zorder);
   bool                    EnsureUIObjects();

   void                    SetRect(const string suffix,
                                   const int x,const int y,
                                   const int width,const int height,
                                   const color background,
                                   const color borderColor,
                                   const bool back);
   void                    SetLabel(const string suffix,
                                    const int x,const int y,
                                    const string text,
                                    const int fontSize,
                                    const color textColor,
                                    const ENUM_ANCHOR_POINT anchor);
   void                    SetButton(const string suffix,
                                    const int x,const int y,
                                    const int width,const int height,
                                    const string text,
                                    const color background,
                                    const color textColor,
                                    const color borderColor,
                                    const int fontSize);
   void                    SetTooltip(const string suffix,const string text);

   void                    ApplyVisualState();
   void                    ApplyPanel();
   void                    ApplyHeader();
   void                    ApplyRows();
   void                    ApplyFooter();
   void                    ApplyScrollbars();

   void                    ClearRows();
   void                    AddRow(const string key,
                                  const string value,
                                  const color accent,
                                  const color valueColor);
   void                    UpdateTabData();
   void                    UpdateVisibleRows();
   void                    BuildHomeRows();
   void                    BuildOverviewRows();
   void                    BuildAtlasRows();
   void                    BuildEventRows();
   void                    BuildSettingsRows();
   int                     CurrentContentScroll();
   void                    SetCurrentContentScroll(const int value);
   int                     CurrentContentTotal();
   void                    ClampContentScroll();
   void                    OpenWorkspace(const ENUM_AKAPEX_TAB tab);
   void                    SelectAtlasRow(const int index);
   bool                    PointInPanelContent(const int x,const int y);
   string                  WorkspaceTitle();
   string                  WorkspaceSummary();
   string                  SelectedPoiText(const AKapexPoi &pois[],const int count);
   string                  SourceSuffix(const int count,const int demoCount);
   string                  LineageText(const AKapexPoi &poi);

   string                  FilterTimeframeText();
   string                  FilterDirectionText();
   string                  FilterStatusText();
   void                    CycleTimeframeFilter();
   void                    CycleDirectionFilter();
   void                    CycleStatusFilter();
   void                    FocusPoi(const long poiId);
   void                    FitSelectedPoiPrice();
   void                    ResetPriceFocus();

   string                  FitText(const string text,
                                   const int pixelWidth,
                                   const int fontSize,
                                   const int hardLimit);
   string                  FitKey(const string text,
                                  const int pixelWidth,
                                  const int fontSize);
   void                    RecomputeLayout();
   bool                    RenderPois();

public:
                           CAKapexUIManager();
   bool                    Init(const long chartId,
                                CAKapexAppState &state,
                                CAKapexPoiRepository &pois,
                                CAKapexEventRepository &events,
                                const bool showDemoOverlays);
   void                    Destroy();
   void                    ApplyDirty();
   void                    HandleClick(const string objectName);
   void                    HandleChartClick(const int x,const int y);
   void                    HandleMouseWheel(const long lparam,const double dparam);
   void                    HandleKey(const long key);
   int                     OwnedObjectCount();
  };

//+------------------------------------------------------------------+
CAKapexUIManager::CAKapexUIManager()
  {
   m_chartId=0;
   m_prefix="";
   m_initialized=false;
   m_showOverlays=false;
   m_state=NULL;
   m_pois=NULL;
   m_events=NULL;
   m_rowCount=0;
   m_visiblePoiCount=0;
   m_pageSize=3;
   m_totalPages=0;
   m_savedMouseWheelEvent=false;
   m_savedMouseScroll=true;
   m_savedOneClick=false;
   m_priceFocusActive=false;
   m_savedAutoScroll=true;
   m_savedScaleFix=false;
   m_savedScale=0;
   m_savedFixedMax=0.0;
   m_savedFixedMin=0.0;
   m_cachedPoiCount=0;
   m_cachedEventCount=0;
   m_sourceText="";
   m_scrollHome=0;
   m_scrollOverview=0;
   m_scrollAtlas=0;
   m_scrollEvents=0;
   m_scrollSettings=0;
   m_inspectorScroll=0;
   m_inspectorVisibleRows=0;
   m_inspectorX=0;
   m_inspectorY=0;
   m_inspectorW=0;
   m_inspectorH=0;
   for(int i=0; i<AKAPEX_CONTENT_ROWS; i++)
     {
      m_rowPoiId[i]=0;
      m_rowAction[i]=0;
     }
  }

//+------------------------------------------------------------------+
bool CAKapexUIManager::Init(const long chartId,
                            CAKapexAppState &state,
                            CAKapexPoiRepository &pois,
                            CAKapexEventRepository &events,
                            const bool showDemoOverlays)
  {
   if(m_initialized)
      Destroy();

   m_chartId=(chartId>0 ? chartId : ChartID());
   if(m_chartId==0)
      return(false);

   m_state=GetPointer(state);
   m_pois=GetPointer(pois);
   m_events=GetPointer(events);
   m_showOverlays=showDemoOverlays;

   m_prefix="AKAPEX_DS_"+IntegerToString(m_chartId)+"_";
   if(!m_registry.Init(m_chartId,m_prefix))
      return(false);

   m_savedMouseWheelEvent=(ChartGetInteger(m_chartId,CHART_EVENT_MOUSE_WHEEL,0)!=0);
   ChartSetInteger(m_chartId,CHART_EVENT_MOUSE_WHEEL,true);
   m_savedMouseScroll=(ChartGetInteger(m_chartId,CHART_MOUSE_SCROLL,0)!=0);
   ChartSetInteger(m_chartId,CHART_MOUSE_SCROLL,false);
   m_savedOneClick=(ChartGetInteger(m_chartId,CHART_SHOW_ONE_CLICK,0)!=0);
   ChartSetInteger(m_chartId,CHART_SHOW_ONE_CLICK,false);

   m_registry.PurgeOrphans();
   AKapexBuildTheme(m_state.darkTheme ? AKAPEX_THEME_DARK : AKAPEX_THEME_LIGHT,m_theme);
   RecomputeLayout();

   //--- POIs first, panel afterwards: panel remains above the POI layer.
   if(m_showOverlays)
     {
      if(!m_chartRenderer.Init(m_chartId))
        {
         Destroy();
         return(false);
        }
      if(!RenderPois())
        {
         Destroy();
         return(false);
        }
     }

   if(!EnsureUIObjects())
     {
      Destroy();
      return(false);
     }

   UpdateTabData();
   ApplyVisualState();

   m_state.ClearAllDirty();
   ChartRedraw(m_chartId);

   m_initialized=true;
   return(true);
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::Destroy()
  {
   if(m_chartId==0)
      return;

   m_chartRenderer.Destroy(m_registry);
   m_registry.DeleteAll();
   ChartSetInteger(m_chartId,CHART_EVENT_MOUSE_WHEEL,m_savedMouseWheelEvent);
   ChartSetInteger(m_chartId,CHART_MOUSE_SCROLL,m_savedMouseScroll);
   ChartSetInteger(m_chartId,CHART_SHOW_ONE_CLICK,m_savedOneClick);

   if(m_initialized)
      ChartRedraw(m_chartId);

   m_initialized=false;
  }

//+------------------------------------------------------------------+
int CAKapexUIManager::OwnedObjectCount()
  {
   return(m_registry.Count());
  }

//+------------------------------------------------------------------+
//| Dirty-state update pass. One visual batch, one redraw.            |
//+------------------------------------------------------------------+
void CAKapexUIManager::ApplyDirty()
  {
   if(!m_initialized || m_state==NULL)
      return;

   const int dirty=m_state.DirtyFlags();
   if(dirty==(int)AKAPEX_DIRTY_NONE)
      return;

   if((dirty&(int)AKAPEX_DIRTY_THEME)!=0)
      AKapexBuildTheme(m_state.darkTheme ? AKAPEX_THEME_DARK : AKAPEX_THEME_LIGHT,m_theme);

   if((dirty&(int)AKAPEX_DIRTY_LAYOUT)!=0)
      RecomputeLayout();

   if((dirty&((int)AKAPEX_DIRTY_TABLE|(int)AKAPEX_DIRTY_THEME|
              (int)AKAPEX_DIRTY_LAYOUT))!=0)
      UpdateTabData();
   else if((dirty&(int)AKAPEX_DIRTY_SCROLL)!=0)
      UpdateVisibleRows();

   ApplyVisualState();

   if(m_showOverlays &&
      (dirty&((int)AKAPEX_DIRTY_POI_OVERLAY|(int)AKAPEX_DIRTY_THEME))!=0)
      RenderPois();

   m_state.ClearAllDirty();
   ChartRedraw(m_chartId);
  }

//+------------------------------------------------------------------+
bool CAKapexUIManager::RenderPois()
  {
   if(!m_showOverlays || m_pois==NULL || m_state==NULL)
      return(true);

   AKapexPoi all[];
   const int count=m_pois.CopyFilteredPois(all,
                                           m_state.GetFilterSymbol(),
                                           m_state.GetFilterTimeframe(),
                                           m_state.GetFilterDirection(),
                                           m_state.GetFilterStatus());
   return(m_chartRenderer.Render(m_registry,all,count,
                                 m_state.selectedPoiId,m_theme,
                                 m_layout.smallFont));
  }

//+------------------------------------------------------------------+
//| Object creation helpers. Names are tracked by the registry.      |
//+------------------------------------------------------------------+
bool CAKapexUIManager::EnsureRectLabel(const string suffix,const int zorder)
  {
   const string name=m_registry.MakeName(suffix);
   if(ObjectFind(m_chartId,name)<0)
     {
      if(!ObjectCreate(m_chartId,name,OBJ_RECTANGLE_LABEL,0,0,0))
         return(false);
      m_registry.Register(name);
     }

   ObjectSetInteger(m_chartId,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetInteger(m_chartId,name,OBJPROP_BACK,false);
   ObjectSetInteger(m_chartId,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(m_chartId,name,OBJPROP_SELECTED,false);
   ObjectSetInteger(m_chartId,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(m_chartId,name,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(m_chartId,name,OBJPROP_ZORDER,zorder);
   return(true);
  }

//+------------------------------------------------------------------+
bool CAKapexUIManager::EnsureLabel(const string suffix,const int zorder)
  {
   const string name=m_registry.MakeName(suffix);
   if(ObjectFind(m_chartId,name)<0)
     {
      if(!ObjectCreate(m_chartId,name,OBJ_LABEL,0,0,0))
         return(false);
      m_registry.Register(name);
     }

   ObjectSetInteger(m_chartId,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetString(m_chartId,name,OBJPROP_FONT,"Segoe UI");
   ObjectSetInteger(m_chartId,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(m_chartId,name,OBJPROP_SELECTED,false);
   ObjectSetInteger(m_chartId,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(m_chartId,name,OBJPROP_ZORDER,zorder);
   return(true);
  }

//+------------------------------------------------------------------+
bool CAKapexUIManager::EnsureButton(const string suffix,const int zorder)
  {
   const string name=m_registry.MakeName(suffix);
   if(ObjectFind(m_chartId,name)<0)
     {
      if(!ObjectCreate(m_chartId,name,OBJ_BUTTON,0,0,0))
         return(false);
      m_registry.Register(name);
     }

   ObjectSetInteger(m_chartId,name,OBJPROP_CORNER,CORNER_LEFT_UPPER);
   ObjectSetString(m_chartId,name,OBJPROP_FONT,"Segoe UI");
   ObjectSetInteger(m_chartId,name,OBJPROP_BORDER_TYPE,BORDER_FLAT);
   ObjectSetInteger(m_chartId,name,OBJPROP_STATE,false);
   ObjectSetInteger(m_chartId,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(m_chartId,name,OBJPROP_SELECTED,false);
   ObjectSetInteger(m_chartId,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(m_chartId,name,OBJPROP_ZORDER,zorder);
   return(true);
  }

//+------------------------------------------------------------------+
bool CAKapexUIManager::EnsureUIObjects()
  {
   if(!EnsureRectLabel("panel_bg",0))           return(false);
   if(!EnsureRectLabel("accent",1))            return(false);
   if(!EnsureRectLabel("footer_line",1))       return(false);
   if(!EnsureButton("btn_filter_tf",3))        return(false);
   if(!EnsureButton("btn_filter_dir",3))       return(false);
   if(!EnsureButton("btn_filter_status",3))    return(false);

   if(!EnsureButton("btn_back",3))             return(false);
   if(!EnsureLabel("workspace_title",3))       return(false);
   if(!EnsureLabel("workspace_summary",3))     return(false);

   for(int i=0; i<4; i++)
     {
      const string index=IntegerToString(i);
      if(!EnsureRectLabel("nav_bg_"+index,1))    return(false);
      if(!EnsureLabel("nav_arrow_"+index,3))     return(false);
     }

   if(!EnsureRectLabel("content_scroll_track",2)) return(false);
   if(!EnsureRectLabel("content_scroll_thumb",2)) return(false);

   for(int i=0; i<AKAPEX_CONTENT_ROWS; i++)
     {
      const string index=IntegerToString(i);
      if(!EnsureRectLabel("row_bullet_"+index,2)) return(false);
      if(!EnsureLabel("row_key_"+index,2))        return(false);
      if(!EnsureLabel("row_value_"+index,2))      return(false);
     }

   return(true);
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::SetRect(const string suffix,
                               const int x,const int y,
                               const int width,const int height,
                               const color background,
                               const color borderColor,
                               const bool back)
  {
   const string name=m_registry.MakeName(suffix);
   ObjectSetInteger(m_chartId,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(m_chartId,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(m_chartId,name,OBJPROP_XSIZE,MathMax(0,width));
   ObjectSetInteger(m_chartId,name,OBJPROP_YSIZE,MathMax(0,height));
   ObjectSetInteger(m_chartId,name,OBJPROP_BGCOLOR,background);
   ObjectSetInteger(m_chartId,name,OBJPROP_COLOR,borderColor);
   ObjectSetInteger(m_chartId,name,OBJPROP_WIDTH,1);
   ObjectSetInteger(m_chartId,name,OBJPROP_BACK,back);
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::SetLabel(const string suffix,
                                const int x,const int y,
                                const string text,
                                const int fontSize,
                                const color textColor,
                                const ENUM_ANCHOR_POINT anchor)
  {
   const string name=m_registry.MakeName(suffix);
   ObjectSetInteger(m_chartId,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(m_chartId,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(m_chartId,name,OBJPROP_FONTSIZE,MathMax(7,fontSize));
   ObjectSetInteger(m_chartId,name,OBJPROP_COLOR,textColor);
   ObjectSetInteger(m_chartId,name,OBJPROP_ANCHOR,anchor);
   ObjectSetString(m_chartId,name,OBJPROP_TEXT,(text=="" ? " " : text));
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::SetButton(const string suffix,
                                 const int x,const int y,
                                 const int width,const int height,
                                 const string text,
                                 const color background,
                                 const color textColor,
                                 const color borderColor,
                                 const int fontSize)
  {
   const string name=m_registry.MakeName(suffix);
   ObjectSetInteger(m_chartId,name,OBJPROP_XDISTANCE,x);
   ObjectSetInteger(m_chartId,name,OBJPROP_YDISTANCE,y);
   ObjectSetInteger(m_chartId,name,OBJPROP_XSIZE,MathMax(1,width));
   ObjectSetInteger(m_chartId,name,OBJPROP_YSIZE,MathMax(1,height));
   ObjectSetInteger(m_chartId,name,OBJPROP_BGCOLOR,background);
   ObjectSetInteger(m_chartId,name,OBJPROP_COLOR,textColor);
   ObjectSetInteger(m_chartId,name,OBJPROP_BORDER_COLOR,borderColor);
   ObjectSetInteger(m_chartId,name,OBJPROP_FONTSIZE,MathMax(7,fontSize));
   ObjectSetInteger(m_chartId,name,OBJPROP_STATE,false);
   ObjectSetString(m_chartId,name,OBJPROP_TEXT,text);
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::SetTooltip(const string suffix,const string text)
  {
   ObjectSetString(m_chartId,m_registry.MakeName(suffix),OBJPROP_TOOLTIP,text);
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::ApplyVisualState()
  {
   if(m_chartId==0 || m_state==NULL)
      return;

   ApplyPanel();
   ApplyHeader();
   ApplyRows();
   ApplyFooter();
   ApplyScrollbars();
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::ApplyPanel()
  {
   SetRect("panel_bg",m_layout.x,m_layout.y,m_layout.width,m_layout.height,
           m_theme.panelBg,m_theme.border,false);

   const int accentWidth=AKapexClampInt(m_layout.padding/6,2,4);
   SetRect("accent",m_layout.x,m_layout.y,accentWidth,m_layout.height,
           m_theme.accent,m_theme.accent,false);
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::ApplyHeader()
  {
   const int contentX=m_layout.x+m_layout.padding;
   const int contentWidth=m_layout.width-(m_layout.padding*2);
   const int headerY=m_layout.tabsTop;
   const int headerH=m_layout.tabsHeight;
   const int titleY=headerY+1;
   const int titlePixels=AKapexFontPixels(m_layout.bodyFont,m_layout.dpi);
   const int smallPixels=AKapexFontPixels(m_layout.smallFont,m_layout.dpi);
   const int subtitleY=headerY+MathMax(titlePixels+2,headerH-smallPixels-2);

   if(m_state.homeView)
     {
      SetButton("btn_back",0,0,0,0,"",m_theme.panelBg,m_theme.panelBg,
                m_theme.panelBg,m_layout.smallFont);
      SetLabel("workspace_title",contentX,titleY,"AKAPEX",
               m_layout.bodyFont,m_theme.textPrimary,ANCHOR_LEFT_UPPER);
      SetLabel("workspace_summary",contentX,subtitleY,"Select a workspace",
               m_layout.smallFont,m_theme.textSecondary,ANCHOR_LEFT_UPPER);
      return;
     }

   const int backW=AKapexClampInt(m_layout.width/5,46,60);
   const int backH=MathMax(20,headerH-6);
   const int backY=headerY+3;
   SetButton("btn_back",contentX,backY,backW,backH,"< Back",
             m_theme.buttonBg,m_theme.buttonText,m_theme.border,
             m_layout.smallFont);
   SetTooltip("btn_back","Back to navigation home");

   const int titleX=contentX+backW+m_layout.gap;
   const int titleWidth=(contentX+contentWidth)-titleX;
   SetLabel("workspace_title",titleX,titleY,
            FitText(WorkspaceTitle(),titleWidth,m_layout.bodyFont,24),
            m_layout.bodyFont,m_theme.textPrimary,ANCHOR_LEFT_UPPER);
   SetLabel("workspace_summary",titleX,subtitleY,
            FitText(WorkspaceSummary(),titleWidth,m_layout.smallFont,48),
            m_layout.smallFont,m_theme.textSecondary,ANCHOR_LEFT_UPPER);
  }

//+------------------------------------------------------------------+
string CAKapexUIManager::WorkspaceTitle()
  {
   if(m_state==NULL)
      return("");
   return(AKapexTabName(m_state.activeTab));
  }

//+------------------------------------------------------------------+
string CAKapexUIManager::WorkspaceSummary()
  {
   if(m_state==NULL)
      return("");

   const string countText=IntegerToString(m_visiblePoiCount)+" POIs";

   if(m_state.activeTab==AKAPEX_TAB_OVERVIEW)
      return(countText+" · "+m_sourceText);

   if(m_state.activeTab==AKAPEX_TAB_ATLAS)
     {
      string text=countText;
      const bool filtered=(m_state.GetFilterTimeframe()!=PERIOD_CURRENT ||
                           m_state.GetFilterDirection()>=0 ||
                           m_state.GetFilterStatus()>=0);
      if(filtered)
         text+=" · filtered";
      return(text);
     }

   if(m_state.activeTab==AKAPEX_TAB_EVENTS)
      return(IntegerToString(m_cachedEventCount)+" sample events");

   if(m_state.activeTab==AKAPEX_TAB_SETTINGS)
      return("Theme and panel options");

   return("");
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::ApplyRows()
  {
   const int contentX=m_layout.x+m_layout.padding;
   const int contentWidth=m_layout.width-(m_layout.padding*2);
   const int columnGap=MathMax(5,m_layout.gap/2);
   const bool isHome=m_state.homeView;
   int rowY=m_layout.contentTop;

   if(isHome)
     {
      const int gridGap=m_layout.gap;
      const int cellW=MathMax(80,(contentWidth-gridGap)/2);
      const int cellH=m_layout.rowHeight;

      for(int i=0; i<4; i++)
        {
         const string index=IntegerToString(i);
         const int col=i%2;
         const int gridRow=i/2;
         const int cellX=contentX+col*(cellW+gridGap);
         const int cellY=m_layout.contentTop+gridRow*(cellH+m_layout.rowGap);
         const bool hasRow=(i<m_rowCount && gridRow<m_layout.contentRows);
         const color accent=(hasRow ? m_rowAccent[i] : m_theme.panelBg);

         SetRect("nav_bg_"+index,cellX,cellY,hasRow ? cellW : 0,
                 hasRow ? cellH : 0,
                 m_theme.panelBgAlt,m_theme.panelBgAlt,false);

         SetRect("row_bullet_"+index,
                 cellX+1,cellY+4,
                 hasRow ? 3 : 0,
                 hasRow ? MathMax(2,cellH-8) : 0,
                 accent,accent,false);
         SetLabel("row_key_"+index,cellX+10,cellY+(cellH/2),
                  hasRow ? FitKey(m_rowKey[i],cellW-24,m_layout.bodyFont) : "",
                  m_layout.bodyFont,m_theme.textPrimary,ANCHOR_LEFT);
         SetLabel("row_value_"+index,0,0,"",
                  m_layout.smallFont,m_theme.textSecondary,ANCHOR_LEFT);
         SetLabel("nav_arrow_"+index,cellX+cellW-6,cellY+(cellH/2),
                  hasRow ? ">" : "",
                  m_layout.smallFont,m_theme.textMuted,ANCHOR_RIGHT);

         ObjectSetInteger(m_chartId,m_registry.MakeName("row_key_"+index),
                          OBJPROP_SELECTABLE,false);
         ObjectSetInteger(m_chartId,m_registry.MakeName("row_value_"+index),
                          OBJPROP_SELECTABLE,false);
        }

      for(int i=4; i<AKAPEX_CONTENT_ROWS; i++)
        {
         const string index=IntegerToString(i);
         SetRect("nav_bg_"+index,0,0,0,0,m_theme.panelBg,m_theme.panelBg,false);
         SetLabel("nav_arrow_"+index,0,0,"",m_layout.smallFont,m_theme.textMuted,ANCHOR_RIGHT);
         SetRect("row_bullet_"+index,0,0,0,0,m_theme.panelBg,m_theme.panelBg,false);
         SetLabel("row_key_"+index,0,0,"",m_layout.bodyFont,m_theme.textPrimary,ANCHOR_LEFT);
         SetLabel("row_value_"+index,0,0,"",m_layout.bodyFont,m_theme.textPrimary,ANCHOR_LEFT);
        }
      return;
     }

   //--- Workspace rows.
   for(int i=0; i<4; i++)
     {
      const string index=IntegerToString(i);
      SetRect("nav_bg_"+index,0,0,0,0,m_theme.panelBg,m_theme.panelBg,false);
      SetLabel("nav_arrow_"+index,0,0,"",m_layout.smallFont,m_theme.textMuted,ANCHOR_RIGHT);
     }

   const int bulletX=m_layout.x+m_layout.padding;
   int maxKeyLength=0;
   for(int i=0; i<m_rowCount; i++)
     {
      const int length=StringLen(m_rowKey[i]);
      if(length>maxKeyLength)
         maxKeyLength=length;
     }

   int keyWidth=(int)MathRound((double)maxKeyLength*
                               (double)AKapexFontPixels(m_layout.bodyFont,m_layout.dpi)*0.56)+6;
   keyWidth=AKapexClampInt(keyWidth,24,m_layout.keyWidth);

   const int keyX=bulletX+m_layout.bulletSize+columnGap;
   const int valueX=keyX+keyWidth+columnGap;
   int valueWidth=(m_layout.x+m_layout.width-m_layout.padding)-valueX;
   if(m_layout.scrollable)
      valueWidth-=4;

   for(int i=0; i<AKAPEX_CONTENT_ROWS; i++)
     {
      const string index=IntegerToString(i);
      const bool visible=(i<m_layout.contentRows);
      const bool hasRow=(visible && i<m_rowCount);
      const color accent=(hasRow ? m_rowAccent[i] : m_theme.panelBg);

      SetRect("row_bullet_"+index,
              bulletX,rowY+(m_layout.rowHeight-m_layout.bulletSize)/2,
              hasRow ? m_layout.bulletSize : 0,
              hasRow ? m_layout.bulletSize : 0,
              accent,accent,false);

      const string keyText=(hasRow ? FitKey(m_rowKey[i],keyWidth,m_layout.bodyFont) : "");
      const string valueText=(hasRow ? FitText(m_rowValue[i],valueWidth,m_layout.bodyFont,48) : "");

      const int textY=rowY+(m_layout.rowHeight/2);
      SetLabel("row_key_"+index,keyX,textY,keyText,
               m_layout.bodyFont,m_theme.textSecondary,ANCHOR_LEFT);
      SetLabel("row_value_"+index,valueX,textY,valueText,
               m_layout.bodyFont,(hasRow ? m_rowValueColor[i] : m_theme.textPrimary),ANCHOR_LEFT);

      const bool clickable=(!m_state.homeView &&
                            m_state.activeTab==AKAPEX_TAB_ATLAS &&
                            hasRow && m_rowPoiId[i]>0);
      ObjectSetInteger(m_chartId,m_registry.MakeName("row_key_"+index),
                       OBJPROP_SELECTABLE,clickable);
      ObjectSetInteger(m_chartId,m_registry.MakeName("row_value_"+index),
                       OBJPROP_SELECTABLE,clickable);

      if(visible)
         rowY+=m_layout.rowHeight+m_layout.rowGap;
     }
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::ApplyFooter()
  {
   const int contentX=m_layout.x+m_layout.padding;
   const int contentWidth=m_layout.width-(m_layout.padding*2);

   if(m_layout.footerHeight<=0)
     {
      SetRect("footer_line",0,0,0,0,m_theme.panelBg,m_theme.panelBg,false);
      SetButton("btn_filter_tf",0,0,0,0,"",m_theme.panelBg,m_theme.panelBg,
                m_theme.panelBg,m_layout.buttonFont);
      SetButton("btn_filter_dir",0,0,0,0,"",m_theme.panelBg,m_theme.panelBg,
                m_theme.panelBg,m_layout.buttonFont);
      SetButton("btn_filter_status",0,0,0,0,"",m_theme.panelBg,m_theme.panelBg,
                m_theme.panelBg,m_layout.buttonFont);
      return;
     }

   const int buttonY=m_layout.footerTop+(m_layout.footerHeight-m_layout.buttonHeight);
   SetRect("footer_line",contentX,m_layout.footerTop,contentWidth,1,
           m_theme.border,m_theme.border,false);

   if(!m_state.homeView && m_state.activeTab==AKAPEX_TAB_ATLAS)
     {
      const int filterGap=m_layout.gap;
      int filterWidth=(contentWidth-2*filterGap)/3;
      if(filterWidth<36)
         filterWidth=36;

      const bool compactFilters=(filterWidth<56);
      const int filterFont=(compactFilters ? m_layout.smallFont : m_layout.buttonFont);
      const string tfLabel=(compactFilters ? "T:" : "TF:")+FilterTimeframeText();
      const string dirLabel=(compactFilters ? "D:" : "DIR:")+FilterDirectionText();
      const string statusLabel=(compactFilters ? "S:" : "STAT:")+FilterStatusText();

      SetButton("btn_filter_tf",contentX,buttonY,filterWidth,m_layout.buttonHeight,
                tfLabel,
                m_theme.buttonBg,m_theme.buttonText,m_theme.border,
                filterFont);
      SetTooltip("btn_filter_tf","Cycle timeframe filter");
      SetButton("btn_filter_dir",contentX+filterWidth+filterGap,buttonY,
                filterWidth,m_layout.buttonHeight,
                dirLabel,
                m_theme.buttonBg,m_theme.buttonText,m_theme.border,
                filterFont);
      SetTooltip("btn_filter_dir","Cycle direction filter");
      SetButton("btn_filter_status",contentX+2*(filterWidth+filterGap),buttonY,
                filterWidth,m_layout.buttonHeight,
                statusLabel,
                m_theme.buttonBg,m_theme.buttonText,m_theme.border,
                filterFont);
      SetTooltip("btn_filter_status","Cycle status filter");
     }
   else
     {
      SetButton("btn_filter_tf",0,0,0,0,"",m_theme.panelBg,m_theme.panelBg,
                m_theme.panelBg,m_layout.buttonFont);
      SetButton("btn_filter_dir",0,0,0,0,"",m_theme.panelBg,m_theme.panelBg,
                m_theme.panelBg,m_layout.buttonFont);
      SetButton("btn_filter_status",0,0,0,0,"",m_theme.panelBg,m_theme.panelBg,
                m_theme.panelBg,m_layout.buttonFont);
     }
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::ApplyScrollbars()
  {
   const int contentX=m_layout.x+m_layout.padding;
   const int contentWidth=m_layout.width-(m_layout.padding*2);
   const int total=CurrentContentTotal();
   const int visible=m_layout.contentRows;
   const bool contentScroll=(total>visible && visible>0);

   if(contentScroll)
     {
      const int trackW=3;
      const int trackX=contentX+contentWidth-trackW;
      const int trackY=m_layout.contentTop;
      const int pitch=m_layout.rowHeight+m_layout.rowGap;
      const int trackH=MathMax(8,(visible*pitch)-m_layout.rowGap);
      const int thumbH=MathMax(14,(int)MathRound((double)trackH*
                                  (double)visible/(double)total));
      const int maxScroll=total-visible;
      const int scroll=AKapexClampInt(CurrentContentScroll(),0,maxScroll);
      const int thumbY=trackY+((trackH-thumbH)*scroll/(maxScroll>0 ? maxScroll : 1));

      SetRect("content_scroll_track",trackX,trackY,trackW,trackH,
              m_theme.border,m_theme.border,false);
      SetRect("content_scroll_thumb",trackX,thumbY,trackW,thumbH,
              m_theme.borderStrong,m_theme.borderStrong,false);
     }
   else
     {
      SetRect("content_scroll_track",0,0,0,0,m_theme.panelBg,m_theme.panelBg,false);
      SetRect("content_scroll_thumb",0,0,0,0,m_theme.panelBg,m_theme.panelBg,false);
     }
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::ClearRows()
  {
   m_rowCount=0;
   for(int i=0; i<AKAPEX_CONTENT_ROWS; i++)
     {
      m_rowKey[i]="";
      m_rowValue[i]="";
      m_rowAccent[i]=m_theme.textMuted;
      m_rowValueColor[i]=m_theme.textPrimary;
      m_rowPoiId[i]=0;
      m_rowAction[i]=0;
     }
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::AddRow(const string key,
                              const string value,
                              const color accent,
                              const color valueColor)
  {
   if(m_rowCount>=AKAPEX_CONTENT_ROWS)
      return;

   m_rowKey[m_rowCount]=key;
   m_rowValue[m_rowCount]=value;
   m_rowAccent[m_rowCount]=accent;
   m_rowValueColor[m_rowCount]=valueColor;
   m_rowPoiId[m_rowCount]=0;
   m_rowAction[m_rowCount]=0;
   m_rowCount++;
  }

//+------------------------------------------------------------------+
string CAKapexUIManager::SelectedPoiText(const AKapexPoi &pois[],const int count)
  {
   if(m_state==NULL || m_state.selectedPoiId<=0)
      return("None");

   for(int i=0; i<count; i++)
     {
      if(pois[i].id==m_state.selectedPoiId)
         return(AKapexPoiTimeframeText(pois[i].timeframe)+" "+
                AKapexPoiTypeText(pois[i].type));
     }
   return("None");
  }

//+------------------------------------------------------------------+
string CAKapexUIManager::SourceSuffix(const int count,const int demoCount)
  {
   if(count<=0)
      return("");
   if(demoCount==count)
      return(" demo");
   if(demoCount==0)
      return(" live");
   return(" mixed");
  }

//+------------------------------------------------------------------+
string CAKapexUIManager::FilterTimeframeText()
  {
   if(m_state==NULL || m_state.GetFilterTimeframe()==PERIOD_CURRENT)
      return("ALL");
   return(AKapexPoiTimeframeText(m_state.GetFilterTimeframe()));
  }

//+------------------------------------------------------------------+
string CAKapexUIManager::FilterDirectionText()
  {
   if(m_state==NULL || m_state.GetFilterDirection()<0)
      return("ALL");
   switch((ENUM_AKAPEX_DIRECTION)m_state.GetFilterDirection())
     {
      case AKAPEX_DIRECTION_BULLISH: return("BULL");
      case AKAPEX_DIRECTION_BEARISH: return("BEAR");
      case AKAPEX_DIRECTION_MIXED:   return("MIX");
      default:                       return("NEUT");
     }
  }

//+------------------------------------------------------------------+
string CAKapexUIManager::FilterStatusText()
  {
   if(m_state==NULL || m_state.GetFilterStatus()<0)
      return("ALL");
   switch((ENUM_AKAPEX_POI_STATUS)m_state.GetFilterStatus())
     {
      case AKAPEX_POI_STATUS_ACTIVE:      return("ACT");
      case AKAPEX_POI_STATUS_TOUCHED:     return("TOUCH");
      case AKAPEX_POI_STATUS_MITIGATED:   return("MIT");
      case AKAPEX_POI_STATUS_INVALIDATED: return("INVAL");
      case AKAPEX_POI_STATUS_EXPIRED:     return("EXP");
      case AKAPEX_POI_STATUS_ARCHIVED:    return("ARCH");
      default:                            return("DISC");
     }
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::CycleTimeframeFilter()
  {
   if(m_state==NULL)
      return;
   const ENUM_TIMEFRAMES options[10]=
     {
      PERIOD_CURRENT,PERIOD_M1,PERIOD_M5,PERIOD_M15,PERIOD_M30,
      PERIOD_H1,PERIOD_H4,PERIOD_D1,PERIOD_W1,PERIOD_MN1
     };
   int index=0;
   for(int i=0; i<10; i++)
     {
      if(options[i]==m_state.GetFilterTimeframe())
        {
         index=i;
         break;
        }
     }
   index=(index+1)%10;
   m_state.SetFilterTimeframe(options[index]);
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::CycleDirectionFilter()
  {
   if(m_state==NULL)
      return;
   const int options[5]={-1,0,1,2,3};
   int index=0;
   for(int i=0; i<5; i++)
     {
      if(options[i]==m_state.GetFilterDirection())
        {
         index=i;
         break;
        }
     }
   index=(index+1)%5;
   m_state.SetFilterDirection(options[index]);
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::CycleStatusFilter()
  {
   if(m_state==NULL)
      return;
   const int options[8]={-1,0,2,3,4,5,6,1};
   int index=0;
   for(int i=0; i<8; i++)
     {
      if(options[i]==m_state.GetFilterStatus())
        {
         index=i;
         break;
        }
     }
   index=(index+1)%8;
   m_state.SetFilterStatus(options[index]);
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::FocusPoi(const long poiId)
  {
   if(m_pois==NULL || m_state==NULL || poiId<=0)
      return;

   AKapexPoi poi;
   if(!m_pois.GetPoiById(poiId,poi))
      return;

   int visibleBars=(int)ChartGetInteger(m_chartId,CHART_VISIBLE_BARS,0);
   if(visibleBars<10)
      visibleBars=50;

   int shift=iBarShift(m_state.symbol,m_state.timeframe,poi.timeStart,false);
   if(shift<0)
      shift=0;

   const int navigation=shift-(visibleBars/2);
   if(navigation>0)
      ChartNavigate(m_chartId,CHART_CURRENT_POS,navigation);
   else
      ChartNavigate(m_chartId,CHART_END,0);
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::FitSelectedPoiPrice()
  {
   if(m_pois==NULL || m_state==NULL || m_state.selectedPoiId<=0)
      return;

   AKapexPoi poi;
   if(!m_pois.GetPoiById(m_state.selectedPoiId,poi))
      return;

   const double height=poi.priceHigh-poi.priceLow;
   if(height<=0.0)
      return;

   const double buffer=height*0.35;
   if(!m_priceFocusActive)
     {
      m_savedAutoScroll=(ChartGetInteger(m_chartId,CHART_AUTOSCROLL,0)!=0);
      m_savedScale=(int)ChartGetInteger(m_chartId,CHART_SCALE,0);
      m_savedScaleFix=(ChartGetInteger(m_chartId,CHART_SCALEFIX,0)!=0);
      m_savedFixedMax=ChartGetDouble(m_chartId,CHART_FIXED_MAX,0);
      m_savedFixedMin=ChartGetDouble(m_chartId,CHART_FIXED_MIN,0);
     }
   ChartSetInteger(m_chartId,CHART_AUTOSCROLL,false);
   const bool maxOk=ChartSetDouble(m_chartId,CHART_FIXED_MAX,poi.priceHigh+buffer);
   const bool minOk=ChartSetDouble(m_chartId,CHART_FIXED_MIN,poi.priceLow-buffer);
   if(maxOk && minOk)
     {
      ChartSetInteger(m_chartId,CHART_SCALEFIX,true);
      m_priceFocusActive=true;
     }
   else
      ChartSetInteger(m_chartId,CHART_AUTOSCROLL,m_savedAutoScroll);

   ChartRedraw(m_chartId);
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::ResetPriceFocus()
  {
   if(!m_priceFocusActive)
      return;

   ChartSetInteger(m_chartId,CHART_SCALEFIX,false);
   ChartSetDouble(m_chartId,CHART_FIXED_MAX,0.0);
   ChartSetDouble(m_chartId,CHART_FIXED_MIN,0.0);
   if(m_savedScaleFix)
     {
      ChartSetDouble(m_chartId,CHART_FIXED_MAX,m_savedFixedMax);
      ChartSetDouble(m_chartId,CHART_FIXED_MIN,m_savedFixedMin);
      ChartSetInteger(m_chartId,CHART_SCALEFIX,true);
     }
   ChartSetInteger(m_chartId,CHART_AUTOSCROLL,m_savedAutoScroll);
   if(m_savedScale>0)
      ChartSetInteger(m_chartId,CHART_SCALE,m_savedScale);

   m_priceFocusActive=false;
   ChartRedraw(m_chartId);
  }

//+------------------------------------------------------------------+
string CAKapexUIManager::LineageText(const AKapexPoi &poi)
  {
   string chain=AKapexPoiTimeframeText(poi.timeframe);
   long parentId=poi.parentId;
   int depth=0;

   while(parentId>0 && depth<8 && m_pois!=NULL)
     {
      AKapexPoi parent;
      if(!m_pois.GetPoiById(parentId,parent))
         break;
      chain=AKapexPoiTimeframeText(parent.timeframe)+" > "+chain;
      parentId=parent.parentId;
      depth++;
     }

   if(depth==0)
      chain=chain+" (Root)";
   return(chain);
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::UpdateTabData()
  {
   if(m_state==NULL || m_pois==NULL)
      return;

   m_cachedPoiCount=m_pois.CopyFilteredPois(m_cachedPois,
                                            m_state.GetFilterSymbol(),
                                            m_state.GetFilterTimeframe(),
                                            m_state.GetFilterDirection(),
                                            m_state.GetFilterStatus());
   m_visiblePoiCount=m_cachedPoiCount;

   if(m_state.selectedPoiId>0)
     {
      bool selectedVisible=false;
      for(int i=0; i<m_cachedPoiCount; i++)
        {
         if(m_cachedPois[i].id==m_state.selectedPoiId)
           {
            selectedVisible=true;
            break;
           }
        }
      if(!selectedVisible)
         m_state.SetSelectedPoiId(0);
     }

   int demoCount=0;
   for(int i=0; i<m_cachedPoiCount; i++)
     {
      if(m_cachedPois[i].isDemoData)
         demoCount++;
     }
   if(m_cachedPoiCount<=0)
      m_sourceText="No POIs";
   else if(demoCount==0)
      m_sourceText="Live detector";
   else if(demoCount==m_cachedPoiCount)
      m_sourceText="Demo repository";
   else
      m_sourceText="Mixed data";

   m_cachedEventCount=0;
   if(m_events!=NULL)
      m_cachedEventCount=m_events.CopyAll(m_cachedEvents);

   ClampContentScroll();
   UpdateVisibleRows();
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::UpdateVisibleRows()
  {
   ClearRows();
   if(m_state==NULL)
      return;

   if(m_state.homeView)
     {
      BuildHomeRows();
      return;
     }

   if(m_state.activeTab==AKAPEX_TAB_OVERVIEW)
      BuildOverviewRows();
   else if(m_state.activeTab==AKAPEX_TAB_ATLAS)
      BuildAtlasRows();
   else if(m_state.activeTab==AKAPEX_TAB_EVENTS)
      BuildEventRows();
   else if(m_state.activeTab==AKAPEX_TAB_SETTINGS)
      BuildSettingsRows();
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::BuildHomeRows()
  {
   const string titles[4]={"Overview","Atlas","Events","Settings"};
   const color accents[4]={m_theme.info,m_theme.accent,m_theme.warning,m_theme.textMuted};
   const ENUM_AKAPEX_TAB tabs[4]={AKAPEX_TAB_OVERVIEW,AKAPEX_TAB_ATLAS,
                                  AKAPEX_TAB_EVENTS,AKAPEX_TAB_SETTINGS};

   for(int i=0; i<4; i++)
     {
      AddRow(titles[i],"",accents[i],m_theme.textPrimary);
      m_rowAction[m_rowCount-1]=(int)tabs[i];
     }
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::BuildOverviewRows()
  {
   const string keys[4]={"POI map","Bands","Selected","Source"};
   const string values[4]=
     {
      "M1 - MN1",
      IntegerToString(m_visiblePoiCount),
      SelectedPoiText(m_cachedPois,m_cachedPoiCount),
      m_sourceText
     };
   const color accents[4]={m_theme.accent,m_theme.info,m_theme.info,m_theme.info};
   const int total=4;
   const int visible=m_layout.contentRows;
   m_scrollOverview=AKapexClampInt(m_scrollOverview,0,MathMax(0,total-visible));

   for(int i=0; i<visible && i<total; i++)
     {
      const int index=m_scrollOverview+i;
      AddRow(keys[index],values[index],accents[index],m_theme.textPrimary);
     }
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::BuildAtlasRows()
  {
   const int count=m_cachedPoiCount;
   if(count<=0)
     {
      m_totalPages=0;
      m_pageSize=0;
      m_scrollAtlas=0;
      AddRow("No POIs","Adjust filters",m_theme.textMuted,m_theme.textMuted);
      return;
     }

   AKapexPoi poi;
   const bool hasPoi=(m_state.selectedPoiId>0 &&
                      m_pois!=NULL &&
                      m_pois.GetPoiById(m_state.selectedPoiId,poi));
   const int detailCount=(hasPoi ? 7 : 0); // title + six detail rows

   const int total=count+detailCount;
   const int visible=m_layout.contentRows;
   m_scrollAtlas=AKapexClampInt(m_scrollAtlas,0,MathMax(0,total-visible));

   int digits=5;
   if(hasPoi)
     {
      digits=(int)SymbolInfoInteger(poi.symbol,SYMBOL_DIGITS);
      if(digits<=0)
         digits=5;
     }

   for(int i=0; i<visible; i++)
     {
      const int dataIndex=m_scrollAtlas+i;
      if(dataIndex>=total)
         break;

      if(dataIndex<count)
        {
         color accent=m_theme.info;
         if(m_cachedPois[dataIndex].direction==AKAPEX_DIRECTION_BULLISH)
            accent=m_theme.bull;
         else if(m_cachedPois[dataIndex].direction==AKAPEX_DIRECTION_BEARISH)
            accent=m_theme.bear;
         else if(m_cachedPois[dataIndex].direction==AKAPEX_DIRECTION_MIXED)
            accent=m_theme.warning;

         const bool selected=(m_cachedPois[dataIndex].id==m_state.selectedPoiId);
         const string key=AKapexPoiTimeframeText(m_cachedPois[dataIndex].timeframe);
         string value=AKapexPoiTypeText(m_cachedPois[dataIndex].type)+" · "+
                      AKapexPoiStatusText(m_cachedPois[dataIndex].status)+
                      (m_cachedPois[dataIndex].isDemoData ? " · DEMO" : " · LIVE");
         if(selected)
            value="> "+value;

         AddRow(key,value,selected ? m_theme.accent : accent,
                selected ? m_theme.accent : m_theme.textPrimary);
         m_rowPoiId[m_rowCount-1]=m_cachedPois[dataIndex].id;
        }
      else if(hasPoi)
        {
         const int detailIndex=dataIndex-count;
         if(detailIndex==0)
           {
            AddRow("POI #"+IntegerToString(poi.id),"Details",
                   m_theme.accent,m_theme.textSecondary);
           }
         else if(detailIndex==1)
            AddRow("Symbol",poi.symbol+" · "+AKapexPoiTimeframeText(poi.timeframe),
                   m_theme.info,m_theme.textPrimary);
         else if(detailIndex==2)
            AddRow("Type",AKapexPoiTypeText(poi.type),
                   m_theme.info,m_theme.textPrimary);
         else if(detailIndex==3)
            AddRow("Dir",AKapexDirectionText(poi.direction)+" · "+
                   AKapexPoiStatusText(poi.status)+(poi.isDemoData ? " · DEMO" : " · LIVE"),
                   m_theme.info,m_theme.textPrimary);
         else if(detailIndex==4)
            AddRow("Price",DoubleToString(poi.priceHigh,digits)+" / "+
                   DoubleToString(poi.priceLow,digits),
                   m_theme.info,m_theme.textPrimary);
         else if(detailIndex==5)
            AddRow("Mid",DoubleToString(poi.Midpoint(),digits),
                   m_theme.info,m_theme.textPrimary);
         else
            AddRow("Lineage",LineageText(poi),m_theme.info,m_theme.textPrimary);
        }
     }
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::BuildEventRows()
  {
   if(m_cachedEventCount<=0)
     {
      AddRow("Events","None",m_theme.textMuted,m_theme.textMuted);
      return;
     }

   const int total=m_cachedEventCount;
   const int visible=m_layout.contentRows;
   m_scrollEvents=AKapexClampInt(m_scrollEvents,0,MathMax(0,total-visible));

   for(int i=0; i<visible; i++)
     {
      const int index=m_scrollEvents+i;
      if(index>=total)
         break;

      const string timeText=TimeToString(m_cachedEvents[index].timestamp,TIME_MINUTES);
      const string title=m_cachedEvents[index].title+" - sample";
      color accent=m_theme.info;
      if(m_cachedEvents[index].category=="liquidity")
         accent=m_theme.warning;
      else if(m_cachedEvents[index].category=="structure")
         accent=m_theme.accent;
      AddRow(timeText,title,accent,m_theme.textPrimary);
     }
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::BuildSettingsRows()
  {
   const int total=4;
   const int visible=m_layout.contentRows;
   m_scrollSettings=AKapexClampInt(m_scrollSettings,0,MathMax(0,total-visible));

   const string keys[4]={"Theme","Panel","Scale","Home"};
   const string values[4]=
     {
      (m_state.darkTheme ? "DARK" : "LIGHT"),
      "Compact",
      "DPI auto",
      "2-column"
     };
   const color accents[4]={m_theme.accent,m_theme.info,m_theme.info,m_theme.textMuted};

   for(int i=0; i<visible && i<total; i++)
     {
      const int index=m_scrollSettings+i;
      AddRow(keys[index],values[index],accents[index],m_theme.textPrimary);
     }
  }

//+------------------------------------------------------------------+
int CAKapexUIManager::CurrentContentTotal()
  {
   if(m_state==NULL)
      return(0);
   if(m_state.homeView)
      return(0);
   if(m_state.activeTab==AKAPEX_TAB_OVERVIEW)
      return(4);
   if(m_state.activeTab==AKAPEX_TAB_ATLAS)
      return(m_cachedPoiCount+(m_state.selectedPoiId>0 ? 7 : 0));
   if(m_state.activeTab==AKAPEX_TAB_EVENTS)
      return(m_cachedEventCount);
   if(m_state.activeTab==AKAPEX_TAB_SETTINGS)
      return(4);
   return(0);
  }

//+------------------------------------------------------------------+
int CAKapexUIManager::CurrentContentScroll()
  {
   if(m_state==NULL)
      return(0);
   if(m_state.homeView)
      return(m_scrollHome);
   if(m_state.activeTab==AKAPEX_TAB_OVERVIEW)
      return(m_scrollOverview);
   if(m_state.activeTab==AKAPEX_TAB_ATLAS)
      return(m_scrollAtlas);
   if(m_state.activeTab==AKAPEX_TAB_EVENTS)
      return(m_scrollEvents);
   if(m_state.activeTab==AKAPEX_TAB_SETTINGS)
      return(m_scrollSettings);
   return(0);
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::SetCurrentContentScroll(const int value)
  {
   if(m_state==NULL)
      return;
   if(m_state.homeView)
      m_scrollHome=value;
   else if(m_state.activeTab==AKAPEX_TAB_OVERVIEW)
      m_scrollOverview=value;
   else if(m_state.activeTab==AKAPEX_TAB_ATLAS)
      m_scrollAtlas=value;
   else if(m_state.activeTab==AKAPEX_TAB_EVENTS)
      m_scrollEvents=value;
   else if(m_state.activeTab==AKAPEX_TAB_SETTINGS)
      m_scrollSettings=value;
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::ClampContentScroll()
  {
   const int total=CurrentContentTotal();
   const int maxScroll=MathMax(0,total-m_layout.contentRows);
   SetCurrentContentScroll(AKapexClampInt(CurrentContentScroll(),0,maxScroll));
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::OpenWorkspace(const ENUM_AKAPEX_TAB tab)
  {
   if(m_state==NULL)
      return;
   m_state.SetActiveTab(tab);
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::SelectAtlasRow(const int index)
  {
   if(m_state==NULL || index<0 || index>=m_rowCount)
      return;
   if(m_rowPoiId[index]<=0)
      return;
   if(m_state.selectedPoiId!=m_rowPoiId[index])
     {
      m_inspectorScroll=0;
      m_state.SetSelectedPoiId(m_rowPoiId[index]);
      FocusPoi(m_rowPoiId[index]);
     }
  }

//+------------------------------------------------------------------+
string CAKapexUIManager::FitText(const string text,
                                 const int pixelWidth,
                                 const int fontSize,
                                 const int hardLimit)
  {
   if(text=="")
      return("");

   int maxChars=(int)MathFloor((double)(pixelWidth-6)/(MathMax(7,fontSize)*1.08));
   if(maxChars>hardLimit)
      maxChars=hardLimit;
   if(maxChars<4)
      maxChars=4;

   if(StringLen(text)<=maxChars)
      return(text);

   return(StringSubstr(text,0,MathMax(1,maxChars-3))+"...");
  }

//+------------------------------------------------------------------+
string CAKapexUIManager::FitKey(const string text,
                                const int pixelWidth,
                                const int fontSize)
  {
   if(text=="")
      return("");

   int maxChars=(int)MathFloor((double)(pixelWidth-2)/
                               (MathMax(7.0,(double)AKapexFontPixels(fontSize,m_layout.dpi))*0.58));
   if(maxChars<3)
      maxChars=3;

   if(StringLen(text)<=maxChars)
      return(text);

   return(StringSubstr(text,0,MathMax(1,maxChars-3))+"...");
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::RecomputeLayout()
  {
   int desiredRows=4;
   bool showFooter=false;
   if(m_state!=NULL)
     {
      if(m_state.homeView)
         desiredRows=2;
      else if(m_state.activeTab==AKAPEX_TAB_EVENTS)
         desiredRows=AKapexClampInt(MathMax(4,m_cachedEventCount),4,AKAPEX_CONTENT_ROWS);
      else if(m_state.activeTab==AKAPEX_TAB_ATLAS)
        {
         desiredRows=AKAPEX_CONTENT_ROWS;
         showFooter=true;
        }
     }

   AKapexComputeLayout(m_chartId,desiredRows,showFooter,m_layout);
   if(CurrentContentTotal()>m_layout.contentRows)
      m_layout.scrollable=true;
   ClampContentScroll();
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::HandleClick(const string objectName)
  {
   if(m_state==NULL)
      return;

   bool handled=false;

   if(objectName==m_registry.MakeName("btn_back"))
     {
      m_state.ShowHome();
      handled=true;
     }
   else if(objectName==m_registry.MakeName("btn_filter_tf"))
     {
      if(!m_state.homeView && m_state.activeTab==AKAPEX_TAB_ATLAS)
         CycleTimeframeFilter();
      handled=true;
     }
   else if(objectName==m_registry.MakeName("btn_filter_dir"))
     {
      if(!m_state.homeView && m_state.activeTab==AKAPEX_TAB_ATLAS)
         CycleDirectionFilter();
      handled=true;
     }
   else if(objectName==m_registry.MakeName("btn_filter_status"))
     {
      if(!m_state.homeView && m_state.activeTab==AKAPEX_TAB_ATLAS)
         CycleStatusFilter();
      handled=true;
     }
   else
     {
      for(int i=0; i<AKAPEX_CONTENT_ROWS; i++)
        {
         const string index=IntegerToString(i);
         const bool rowObject=(objectName==m_registry.MakeName("row_key_"+index) ||
                               objectName==m_registry.MakeName("row_value_"+index) ||
                               objectName==m_registry.MakeName("nav_bg_"+index) ||
                               objectName==m_registry.MakeName("row_bullet_"+index));

         if(!rowObject)
            continue;

         if(m_state.homeView && i<m_rowCount)
           {
            OpenWorkspace((ENUM_AKAPEX_TAB)m_rowAction[i]);
            handled=true;
           }
         else if(!m_state.homeView && m_state.activeTab==AKAPEX_TAB_ATLAS)
           {
            SelectAtlasRow(i);
            handled=true;
           }
         else if(!m_state.homeView && m_state.activeTab==AKAPEX_TAB_SETTINGS && i==0)
           {
            m_state.ToggleTheme();
            handled=true;
           }
         break;
        }
     }

   if(handled)
      ObjectSetInteger(m_chartId,objectName,OBJPROP_STATE,false);
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::HandleChartClick(const int x,const int y)
  {
   if(m_state==NULL)
      return;

   const int contentLeft=m_layout.x+m_layout.padding;
   const int contentRight=m_layout.x+m_layout.width-m_layout.padding;
   if(x<contentLeft || x>contentRight)
      return;

   if(!m_state.homeView)
     {
      const int backW=AKapexClampInt(m_layout.width/5,46,60);
      const int backH=MathMax(20,m_layout.tabsHeight-6);
      const int backX=contentLeft;
      const int backY=m_layout.tabsTop+3;
      if(x>=backX && x<=backX+backW && y>=backY && y<=backY+backH)
        {
         m_state.ShowHome();
         return;
        }
     }

   const int total=CurrentContentTotal();
   if(total>m_layout.contentRows)
     {
      const int trackX=contentRight-6;
      const int trackY=m_layout.contentTop;
      const int pitch=m_layout.rowHeight+m_layout.rowGap;
      const int trackH=MathMax(8,(m_layout.contentRows*pitch)-m_layout.rowGap);
      if(x>=trackX && y>=trackY && y<=trackY+trackH)
        {
         const int maxScroll=total-m_layout.contentRows;
         int scroll=(int)MathRound((double)(y-trackY)/(double)trackH*(double)maxScroll);
         scroll=AKapexClampInt(scroll,0,maxScroll);
         SetCurrentContentScroll(scroll);
         m_state.MarkDirty((int)AKAPEX_DIRTY_SCROLL);
         return;
        }
     }

   if(m_state.homeView)
     {
      const int contentWidth=m_layout.width-(m_layout.padding*2);
      const int gridGap=m_layout.gap;
      const int cellW=MathMax(80,(contentWidth-gridGap)/2);
      const int pitch=m_layout.rowHeight+m_layout.rowGap;

      const int gridRow=(y-m_layout.contentTop)/pitch;
      const int col=(x-contentLeft)/(cellW+gridGap);
      if(gridRow<0 || gridRow>=m_layout.contentRows || col<0 || col>1)
         return;

      const int cellX=contentLeft+col*(cellW+gridGap);
      if(x>cellX+cellW)
         return;

      const int index=gridRow*2+col;
      if(index<4 && index<m_rowCount)
         OpenWorkspace((ENUM_AKAPEX_TAB)m_rowAction[index]);
      return;
     }

   if(!m_state.homeView && m_state.activeTab==AKAPEX_TAB_SETTINGS)
     {
      const int rowTop=m_layout.contentTop;
      if(y>=rowTop && y<=rowTop+m_layout.rowHeight)
         m_state.ToggleTheme();
      return;
     }

   const int rowCount=(m_state.activeTab==AKAPEX_TAB_ATLAS ? m_rowCount : 0);
   if(rowCount<=0)
      return;

   for(int i=0; i<rowCount && i<m_layout.contentRows; i++)
     {
      const int rowTop=m_layout.contentTop+i*(m_layout.rowHeight+m_layout.rowGap);
      if(y<rowTop || y>rowTop+m_layout.rowHeight)
         continue;

      SelectAtlasRow(i);
      return;
     }
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::HandleMouseWheel(const long lparam,const double dparam)
  {
   if(m_state==NULL)
      return;

   const int x=(int)(short)lparam;
   const int y=(int)(short)(lparam>>16);
   const int delta=(int)dparam;
   if(delta==0)
      return;

   const int direction=(delta>0 ? -1 : 1);

   if(!PointInPanelContent(x,y))
      return;

   const int total=CurrentContentTotal();
   if(total<=m_layout.contentRows)
      return;

   const int maxScroll=total-m_layout.contentRows;
   const int next=AKapexClampInt(CurrentContentScroll()+direction,0,maxScroll);
   if(next!=CurrentContentScroll())
     {
      SetCurrentContentScroll(next);
      m_state.MarkDirty((int)AKAPEX_DIRTY_SCROLL);
     }
  }

//+------------------------------------------------------------------+
bool CAKapexUIManager::PointInPanelContent(const int x,const int y)
  {
   const int left=m_layout.x+m_layout.padding;
   const int right=m_layout.x+m_layout.width-m_layout.padding;
   const int top=m_layout.contentTop;
   const int bottom=top+(m_layout.contentRows*(m_layout.rowHeight+m_layout.rowGap));

   return(x>=left && x<=right && y>=top && y<=bottom);
  }


//+------------------------------------------------------------------+
void CAKapexUIManager::HandleKey(const long key)
  {
   if(m_state==NULL)
      return;

   if(key==84)          // T
      m_state.ToggleTheme();
   else if(key==49)     // 1
      m_state.SetActiveTab(AKAPEX_TAB_OVERVIEW);
   else if(key==50)     // 2
      m_state.SetActiveTab(AKAPEX_TAB_ATLAS);
   else if(key==51)     // 3
      m_state.SetActiveTab(AKAPEX_TAB_EVENTS);
   else if(key==52)     // 4
      m_state.SetActiveTab(AKAPEX_TAB_SETTINGS);
   else if(key==27 || key==8) // Esc / Backspace
      m_state.ShowHome();
   else if(!m_state.homeView && m_state.activeTab==AKAPEX_TAB_ATLAS)
     {
      if(key==70)       // F
         CycleTimeframeFilter();
      else if(key==71)  // G
         CycleDirectionFilter();
      else if(key==72)  // H
         CycleStatusFilter();
      else if(key==82)  // R
         m_state.ResetFilters();
      else if(key==89)  // Y
         FitSelectedPoiPrice();
      else if(key==85)  // U
         ResetPriceFocus();
     }
  }

#endif // AKAPEX_UI_MANAGER_MQH
//+------------------------------------------------------------------+
