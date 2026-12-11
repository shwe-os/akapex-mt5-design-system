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
   int                     m_rowCount;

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
   void                    ApplyTabs();
   void                    ApplyRows();
   void                    ApplyFooter();

   void                    ClearRows();
   void                    AddRow(const string key,
                                  const string value,
                                  const color accent,
                                  const color valueColor);
   void                    UpdateTabData();
   string                  SelectedPoiText(const AKapexPoi &pois[],const int count);
   string                  SourceSuffix(const int count,const int demoCount);

   string                  FitText(const string text,
                                   const int pixelWidth,
                                   const int fontSize,
                                   const int hardLimit);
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
   const int count=m_pois.CopyFilteredPois(all,"",PERIOD_CURRENT,-1,-1);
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
   if(!EnsureButton("btn_theme",3))            return(false);

   if(!EnsureButton("tab_overview",3))         return(false);
   if(!EnsureButton("tab_atlas",3))            return(false);
   if(!EnsureButton("tab_events",3))           return(false);
   if(!EnsureRectLabel("tab_indicator",4))     return(false);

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
   ObjectSetString(m_chartId,name,OBJPROP_TEXT,text);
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
   ApplyTabs();
   ApplyRows();
   ApplyFooter();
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
void CAKapexUIManager::ApplyTabs()
  {
   const int tabsY=m_layout.tabsTop;
   const int tabHeight=MathMax(20,m_layout.tabsHeight-2);
   const int baseX=m_layout.x+m_layout.padding;
   const string labels[3]={"OVERVIEW","ATLAS","EVENTS"};
   const ENUM_AKAPEX_TAB tabs[3]={AKAPEX_TAB_OVERVIEW,AKAPEX_TAB_ATLAS,AKAPEX_TAB_EVENTS};
   const string suffixes[3]={"tab_overview","tab_atlas","tab_events"};

   for(int i=0; i<3; i++)
     {
      const int tabX=baseX+i*(m_layout.tabWidth+m_layout.tabGap);
      const bool active=(tabs[i]==m_state.activeTab);
      SetButton(suffixes[i],tabX,tabsY,m_layout.tabWidth,tabHeight,
                labels[i],
                active ? m_theme.tabActiveBg : m_theme.tabBg,
                active ? m_theme.tabActiveText : m_theme.tabText,
                active ? m_theme.borderStrong : m_theme.border,
                m_layout.tabFont);
     }

   const int activeIndex=(int)m_state.activeTab;
   const int indicatorHeight=AKapexClampInt(m_layout.padding/8,2,3);
   if(activeIndex>=0 && activeIndex<3)
     {
      const int indicatorX=baseX+activeIndex*(m_layout.tabWidth+m_layout.tabGap);
      SetRect("tab_indicator",
              indicatorX,tabsY+tabHeight-indicatorHeight,
              m_layout.tabWidth,indicatorHeight,
              m_theme.accent,m_theme.accent,false);
     }
   else
      SetRect("tab_indicator",0,0,0,0,m_theme.panelBg,m_theme.panelBg,false);
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::ApplyRows()
  {
   const int bulletX=m_layout.x+m_layout.padding;
   const int keyX=bulletX+m_layout.bulletSize+m_layout.gap;
   int rowY=m_layout.contentTop;

   for(int i=0; i<AKAPEX_CONTENT_ROWS; i++)
     {
      const string index=IntegerToString(i);
      const bool hasRow=(i<m_rowCount);
      const color accent=(hasRow ? m_rowAccent[i] : m_theme.panelBg);

      SetRect("row_bullet_"+index,
              bulletX,rowY+(m_layout.rowHeight-m_layout.bulletSize)/2,
              hasRow ? m_layout.bulletSize : 0,
              hasRow ? m_layout.bulletSize : 0,
              accent,accent,false);

      const string keyText=(hasRow ? FitText(m_rowKey[i],m_layout.keyWidth,m_layout.bodyFont,18) : "");
      const string valueText=(hasRow ? FitText(m_rowValue[i],m_layout.valueWidth,m_layout.bodyFont,48) : "");

      const int textY=rowY+(m_layout.rowHeight/2);
      SetLabel("row_key_"+index,keyX,textY,keyText,
               m_layout.bodyFont,m_theme.textSecondary,ANCHOR_LEFT);
      SetLabel("row_value_"+index,m_layout.valueX,textY,valueText,
               m_layout.bodyFont,(hasRow ? m_rowValueColor[i] : m_theme.textPrimary),ANCHOR_LEFT);

      rowY+=m_layout.rowHeight+m_layout.rowGap;
     }
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::ApplyFooter()
  {
   const int contentX=m_layout.x+m_layout.padding;
   const int contentWidth=m_layout.width-(m_layout.padding*2);
   const int buttonY=m_layout.footerTop+(m_layout.footerHeight-m_layout.buttonHeight);
   const int buttonX=m_layout.x+m_layout.width-m_layout.padding-m_layout.themeButtonWidth;

   SetRect("footer_line",contentX,m_layout.footerTop,contentWidth,1,
           m_theme.border,m_theme.border,false);

   SetButton("btn_theme",
             buttonX,buttonY,
             m_layout.themeButtonWidth,m_layout.buttonHeight,
             (m_state.darkTheme ? "DARK" : "LIGHT"),
             m_theme.buttonBg,m_theme.buttonText,m_theme.border,
             m_layout.buttonFont);
   SetTooltip("btn_theme",
              m_state.darkTheme ? "Switch to light theme" : "Switch to dark theme");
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
void CAKapexUIManager::UpdateTabData()
  {
   ClearRows();
   if(m_state==NULL || m_pois==NULL)
      return;

   AKapexPoi pois[];
   const int count=m_pois.CopyFilteredPois(pois,
                                           m_state.filterSymbol,
                                           m_state.filterTimeframe,
                                           m_state.filterDirection,
                                           m_state.filterStatus);

   if(m_state.activeTab==AKAPEX_TAB_OVERVIEW)
     {
      int demoCount=0;
      for(int i=0; i<count; i++)
        {
         if(pois[i].isDemoData)
            demoCount++;
        }
      string source="No POIs";
      if(count>0 && demoCount==0)
         source="Live detector";
      else if(count>0 && demoCount==count)
         source="Demo repository";
      else if(count>0)
         source="Mixed data";

      AddRow("POI map","M1 - MN1",m_theme.accent,m_theme.textPrimary);
      AddRow("Bands",IntegerToString(count),m_theme.info,m_theme.textPrimary);
      AddRow("Selected",SelectedPoiText(pois,count),m_theme.info,m_theme.textPrimary);
      AddRow("Source",source,m_theme.info,m_theme.textPrimary);
      return;
     }

   if(m_state.activeTab==AKAPEX_TAB_ATLAS)
     {
      int shortCount=0;
      int shortDemo=0;
      int intradayCount=0;
      int intradayDemo=0;
      int higherCount=0;
      int higherDemo=0;
      for(int i=0; i<count; i++)
        {
         const ENUM_TIMEFRAMES tf=pois[i].timeframe;
         if(tf==PERIOD_M1 || tf==PERIOD_M5 || tf==PERIOD_M15)
           {
            shortCount++;
            if(pois[i].isDemoData)
               shortDemo++;
           }
         else if(tf==PERIOD_M30 || tf==PERIOD_H1 || tf==PERIOD_H4)
           {
            intradayCount++;
            if(pois[i].isDemoData)
               intradayDemo++;
           }
         else
           {
            higherCount++;
            if(pois[i].isDemoData)
               higherDemo++;
           }
        }

      AddRow("Short",IntegerToString(shortCount)+SourceSuffix(shortCount,shortDemo),
             m_theme.info,m_theme.textPrimary);
      AddRow("Intraday",IntegerToString(intradayCount)+SourceSuffix(intradayCount,intradayDemo),
             m_theme.info,m_theme.textPrimary);
      AddRow("Higher",IntegerToString(higherCount)+SourceSuffix(higherCount,higherDemo),
             m_theme.info,m_theme.textPrimary);
      AddRow("Selected",SelectedPoiText(pois,count),m_theme.accent,m_theme.textPrimary);
      return;
     }

   AKapexEvent events[];
   int eventCount=0;
   if(m_events!=NULL)
      eventCount=m_events.CopyAll(events);

   if(eventCount<=0)
     {
      AddRow("Events","None",m_theme.textMuted,m_theme.textMuted);
      return;
     }

   const int rows=(eventCount<AKAPEX_CONTENT_ROWS ? eventCount : AKAPEX_CONTENT_ROWS);
   for(int i=0; i<rows; i++)
     {
      const string timeText=TimeToString(events[i].timestamp,TIME_MINUTES);
      const string title=events[i].title+" - sample";
      color accent=m_theme.info;
      if(events[i].category=="liquidity")
         accent=m_theme.warning;
      else if(events[i].category=="structure")
         accent=m_theme.accent;
      AddRow(timeText,title,accent,m_theme.textPrimary);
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

   int maxChars=(int)MathFloor((double)pixelWidth/(MathMax(7,fontSize)*0.58));
   if(maxChars>hardLimit)
      maxChars=hardLimit;
   if(maxChars<4)
      maxChars=4;

   if(StringLen(text)<=maxChars)
      return(text);

   return(StringSubstr(text,0,MathMax(1,maxChars-3))+"...");
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::RecomputeLayout()
  {
   AKapexComputeLayout(m_chartId,m_layout);
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::HandleClick(const string objectName)
  {
   if(m_state==NULL)
      return;

   bool handled=false;

   if(objectName==m_registry.MakeName("btn_theme"))
     {
      m_state.ToggleTheme();
      handled=true;
     }
   else if(objectName==m_registry.MakeName("tab_overview"))
     {
      m_state.SetActiveTab(AKAPEX_TAB_OVERVIEW);
      handled=true;
     }
   else if(objectName==m_registry.MakeName("tab_atlas"))
     {
      m_state.SetActiveTab(AKAPEX_TAB_ATLAS);
      handled=true;
     }
   else if(objectName==m_registry.MakeName("tab_events"))
     {
      m_state.SetActiveTab(AKAPEX_TAB_EVENTS);
      handled=true;
     }

   if(handled)
      ObjectSetInteger(m_chartId,objectName,OBJPROP_STATE,false);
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
  }

#endif // AKAPEX_UI_MANAGER_MQH
//+------------------------------------------------------------------+
