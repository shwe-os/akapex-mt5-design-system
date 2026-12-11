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
   int                     m_rowCount;
   int                     m_visiblePoiCount;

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
   void                    ApplyInspector();

   void                    ClearRows();
   void                    AddRow(const string key,
                                  const string value,
                                  const color accent,
                                  const color valueColor);
   void                    UpdateTabData();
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
   for(int i=0; i<AKAPEX_CONTENT_ROWS; i++)
      m_rowPoiId[i]=0;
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
   const int count=m_pois.CopyFilteredPois(all,
                                           m_state.filterSymbol,
                                           m_state.filterTimeframe,
                                           m_state.filterDirection,
                                           m_state.filterStatus);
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
   if(!EnsureButton("btn_filter_tf",3))        return(false);
   if(!EnsureButton("btn_filter_dir",3))       return(false);
   if(!EnsureButton("btn_filter_status",3))    return(false);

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

   if(!EnsureRectLabel("insp_bg",1))           return(false);
   if(!EnsureLabel("insp_title",2))            return(false);
   for(int i=0; i<6; i++)
     {
      const string index=IntegerToString(i);
      if(!EnsureLabel("insp_key_"+index,2))     return(false);
      if(!EnsureLabel("insp_val_"+index,2))     return(false);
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
   ApplyInspector();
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
   const string labels[3]={"OVERVIEW","ATLAS "+IntegerToString(m_visiblePoiCount),"EVENTS"};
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
   const int columnGap=MathMax(5,m_layout.gap/2);
   int rowY=m_layout.contentTop;

   int maxKeyLength=0;
   for(int i=0; i<m_rowCount; i++)
     {
      const int length=StringLen(m_rowKey[i]);
      if(length>maxKeyLength)
         maxKeyLength=length;
     }

   int keyWidth=(int)MathRound((double)maxKeyLength*
                               (double)m_layout.bodyFont*0.85)+4;
   keyWidth=AKapexClampInt(keyWidth,24,m_layout.keyWidth);

   const int keyX=bulletX+m_layout.bulletSize+columnGap;
   const int valueX=keyX+keyWidth+columnGap;
   const int valueWidth=(m_layout.x+m_layout.width-m_layout.padding)-valueX;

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

      const string keyText=(hasRow ? FitKey(m_rowKey[i],keyWidth,m_layout.bodyFont) : "");
      const string valueText=(hasRow ? FitText(m_rowValue[i],valueWidth,m_layout.bodyFont,48) : "");

      const int textY=rowY+(m_layout.rowHeight/2);
      SetLabel("row_key_"+index,keyX,textY,keyText,
               m_layout.bodyFont,m_theme.textSecondary,ANCHOR_LEFT);
      SetLabel("row_value_"+index,valueX,textY,valueText,
               m_layout.bodyFont,(hasRow ? m_rowValueColor[i] : m_theme.textPrimary),ANCHOR_LEFT);

      const bool clickable=(m_state.activeTab==AKAPEX_TAB_ATLAS &&
                            hasRow && m_rowPoiId[i]>0);
      ObjectSetInteger(m_chartId,m_registry.MakeName("row_key_"+index),
                       OBJPROP_SELECTABLE,clickable);
      ObjectSetInteger(m_chartId,m_registry.MakeName("row_value_"+index),
                       OBJPROP_SELECTABLE,clickable);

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

   if(m_state.activeTab==AKAPEX_TAB_ATLAS)
     {
      const int filterRight=buttonX-m_layout.gap;
      const int filterGap=m_layout.gap;
      int filterWidth=(filterRight-contentX-2*filterGap)/3;
      if(filterWidth<36)
         filterWidth=36;

      SetButton("btn_filter_tf",contentX,buttonY,filterWidth,m_layout.buttonHeight,
                "TF:"+FilterTimeframeText(),
                m_theme.buttonBg,m_theme.buttonText,m_theme.border,
                m_layout.buttonFont);
      SetTooltip("btn_filter_tf","Cycle timeframe filter");
      SetButton("btn_filter_dir",contentX+filterWidth+filterGap,buttonY,
                filterWidth,m_layout.buttonHeight,
                "DIR:"+FilterDirectionText(),
                m_theme.buttonBg,m_theme.buttonText,m_theme.border,
                m_layout.buttonFont);
      SetTooltip("btn_filter_dir","Cycle direction filter");
      SetButton("btn_filter_status",contentX+2*(filterWidth+filterGap),buttonY,
                filterWidth,m_layout.buttonHeight,
                "STAT:"+FilterStatusText(),
                m_theme.buttonBg,m_theme.buttonText,m_theme.border,
                m_layout.buttonFont);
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
void CAKapexUIManager::ApplyInspector()
  {
   if(m_state==NULL || m_pois==NULL ||
      m_state.activeTab!=AKAPEX_TAB_ATLAS || m_state.selectedPoiId<=0)
     {
      SetRect("insp_bg",0,0,0,0,m_theme.panelBg,m_theme.panelBg,false);
      SetLabel("insp_title",0,0,"",m_layout.bodyFont,m_theme.textPrimary,ANCHOR_LEFT_UPPER);
      for(int i=0; i<6; i++)
        {
         const string index=IntegerToString(i);
         SetLabel("insp_key_"+index,0,0,"",m_layout.bodyFont,m_theme.textSecondary,ANCHOR_LEFT);
         SetLabel("insp_val_"+index,0,0,"",m_layout.bodyFont,m_theme.textPrimary,ANCHOR_LEFT);
        }
      return;
     }

   AKapexPoi poi;
   if(!m_pois.GetPoiById(m_state.selectedPoiId,poi))
      return;

   const int padding=m_layout.padding;
   const int rowHeight=m_layout.rowHeight;
   const int rowGap=m_layout.rowGap;
   const int titleHeight=m_layout.bodyFont;
   int inspectorHeight=padding*2+titleHeight+m_layout.gap+
                       (6*rowHeight)+(5*rowGap);

   int inspectorX=m_layout.x;
   int inspectorY=m_layout.y+m_layout.height+m_layout.gap;
   const int chartHeight=(int)ChartGetInteger(m_chartId,CHART_HEIGHT_IN_PIXELS,0);
   if(chartHeight>0 && inspectorY+inspectorHeight>chartHeight-m_layout.margin)
     {
      const int fallbackY=chartHeight-m_layout.margin-inspectorHeight;
      if(fallbackY>=m_layout.margin)
         inspectorY=fallbackY;
     }

   const int width=MathMax(220,m_layout.width-(m_layout.padding*2));
   SetRect("insp_bg",inspectorX,inspectorY,width,inspectorHeight,
           m_theme.panelBgAlt,m_theme.border,false);

   SetLabel("insp_title",inspectorX+padding,inspectorY+padding,
            "POI #"+IntegerToString(poi.id),
            m_layout.bodyFont,m_theme.textPrimary,ANCHOR_LEFT_UPPER);

   int digits=(int)SymbolInfoInteger(poi.symbol,SYMBOL_DIGITS);
   if(digits<=0)
      digits=5;

   const string keys[6]={"Symbol","Type","Dir","Price","Mid","Lineage"};
   const string values[6]=
     {
      poi.symbol+" · "+AKapexPoiTimeframeText(poi.timeframe),
      AKapexPoiTypeText(poi.type),
      AKapexDirectionText(poi.direction)+" · "+
      AKapexPoiStatusText(poi.status)+(poi.isDemoData ? " · DEMO" : " · LIVE"),
      DoubleToString(poi.priceHigh,digits)+" / "+DoubleToString(poi.priceLow,digits),
      DoubleToString(poi.Midpoint(),digits),
      LineageText(poi)
     };

   int inspectorKeyWidth=0;
   for(int i=0; i<6; i++)
     {
      const int length=StringLen(keys[i]);
      if(length>inspectorKeyWidth)
         inspectorKeyWidth=length;
     }
   const int columnGap=MathMax(8,m_layout.gap);
   int keyWidth=(int)MathRound((double)inspectorKeyWidth*
                               (double)m_layout.bodyFont*0.85)+4;
   keyWidth=AKapexClampInt(keyWidth,58,m_layout.keyWidth);
   const int valueX=inspectorX+padding+keyWidth+columnGap;
   const int valueWidth=width-(padding*2)-keyWidth-columnGap;
   int rowY=inspectorY+padding+titleHeight+m_layout.gap;

   for(int i=0; i<6; i++)
     {
      const string index=IntegerToString(i);
      const int textY=rowY+(rowHeight/2);
      SetLabel("insp_key_"+index,inspectorX+padding,textY,
               FitKey(keys[i],keyWidth,m_layout.bodyFont),
               m_layout.bodyFont,m_theme.textSecondary,ANCHOR_LEFT);
      SetLabel("insp_val_"+index,valueX,textY,
               FitText(values[i],valueWidth,m_layout.bodyFont,48),
               m_layout.bodyFont,m_theme.textPrimary,ANCHOR_LEFT);
      rowY+=rowHeight+rowGap;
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
string CAKapexUIManager::FilterTimeframeText()
  {
   if(m_state==NULL || m_state.filterTimeframe==PERIOD_CURRENT)
      return("ALL");
   return(AKapexPoiTimeframeText(m_state.filterTimeframe));
  }

//+------------------------------------------------------------------+
string CAKapexUIManager::FilterDirectionText()
  {
   if(m_state==NULL || m_state.filterDirection<0)
      return("ALL");
   switch((ENUM_AKAPEX_DIRECTION)m_state.filterDirection)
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
   if(m_state==NULL || m_state.filterStatus<0)
      return("ALL");
   switch((ENUM_AKAPEX_POI_STATUS)m_state.filterStatus)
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
      if(options[i]==m_state.filterTimeframe)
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
      if(options[i]==m_state.filterDirection)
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
      if(options[i]==m_state.filterStatus)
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

   const int shift=iBarShift(m_state.symbol,m_state.timeframe,poi.timeStart,false);
   if(shift<0)
      return;

   const int navigation=shift-(visibleBars/2);
   if(navigation>0)
      ChartNavigate(m_chartId,CHART_CURRENT_POS,navigation);
   else
      ChartNavigate(m_chartId,CHART_END,0);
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
   ClearRows();
   if(m_state==NULL || m_pois==NULL)
      return;

   AKapexPoi pois[];
   const int count=m_pois.CopyFilteredPois(pois,
                                           m_state.filterSymbol,
                                           m_state.filterTimeframe,
                                           m_state.filterDirection,
                                           m_state.filterStatus);
   m_visiblePoiCount=count;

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
      if(count<=0)
        {
         AddRow("No POIs","Adjust filters",m_theme.textMuted,m_theme.textMuted);
         return;
        }

      const int rows=(count<AKAPEX_CONTENT_ROWS ? count : AKAPEX_CONTENT_ROWS);

      int selectedIndex=-1;
      for(int i=0; i<count; i++)
        {
         if(pois[i].id==m_state.selectedPoiId)
           {
            selectedIndex=i;
            break;
           }
        }
      if(selectedIndex>0)
        {
         AKapexPoi swap=pois[0];
         pois[0]=pois[selectedIndex];
         pois[selectedIndex]=swap;
        }

      for(int i=0; i<rows; i++)
        {
         color accent=m_theme.info;
         if(pois[i].direction==AKAPEX_DIRECTION_BULLISH)
            accent=m_theme.bull;
         else if(pois[i].direction==AKAPEX_DIRECTION_BEARISH)
            accent=m_theme.bear;
         else if(pois[i].direction==AKAPEX_DIRECTION_MIXED)
            accent=m_theme.warning;

         const bool selected=(pois[i].id==m_state.selectedPoiId);
         const string key=AKapexPoiTimeframeText(pois[i].timeframe);
         string value=AKapexPoiTypeText(pois[i].type)+" · "+
                      AKapexPoiStatusText(pois[i].status)+
                      (pois[i].isDemoData ? " · DEMO" : " · LIVE");
         if(selected)
            value="> "+value;

         AddRow(key,value,selected ? m_theme.accent : accent,
                selected ? m_theme.accent : m_theme.textPrimary);
         m_rowPoiId[m_rowCount-1]=pois[i].id;
        }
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
                               (MathMax(7,fontSize)*0.72));
   if(maxChars<3)
      maxChars=3;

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
   else if(objectName==m_registry.MakeName("btn_filter_tf"))
     {
      CycleTimeframeFilter();
      handled=true;
     }
   else if(objectName==m_registry.MakeName("btn_filter_dir"))
     {
      CycleDirectionFilter();
      handled=true;
     }
   else if(objectName==m_registry.MakeName("btn_filter_status"))
     {
      CycleStatusFilter();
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
   else
     {
      for(int i=0; i<AKAPEX_CONTENT_ROWS; i++)
        {
         const string index=IntegerToString(i);
         if(objectName==m_registry.MakeName("row_key_"+index) ||
            objectName==m_registry.MakeName("row_value_"+index))
           {
            if(m_state.activeTab==AKAPEX_TAB_ATLAS && m_rowPoiId[i]>0)
              {
               m_state.SetSelectedPoiId(m_rowPoiId[i]);
               FocusPoi(m_rowPoiId[i]);
               handled=true;
              }
            break;
           }
        }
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
   else if(key==70)     // F
      CycleTimeframeFilter();
   else if(key==71)     // G
      CycleDirectionFilter();
   else if(key==72)     // H
      CycleStatusFilter();
   else if(key==82)     // R
      m_state.ResetFilters();
  }

#endif // AKAPEX_UI_MANAGER_MQH
//+------------------------------------------------------------------+
