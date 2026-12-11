//+------------------------------------------------------------------+
//| AKapex_UI_Manager.mqh                                              |
//| Native chart-object panel, interaction, and render orchestration. |
//+------------------------------------------------------------------+
#ifndef AKAPEX_UI_MANAGER_MQH
#define AKAPEX_UI_MANAGER_MQH

#include <AKapex/DesignSystem/Core/AKapex_Types.mqh>
#include <AKapex/DesignSystem/Core/AKapex_ObjectRegistry.mqh>
#include <AKapex/DesignSystem/Theme/AKapex_Theme.mqh>
#include <AKapex/DesignSystem/Layout/AKapex_Layout.mqh>
#include <AKapex/DesignSystem/Chart/AKapex_ChartRenderer.mqh>

class CAKapexUIManager
  {
private:
   long                    m_chartId;
   string                  m_prefix;
   bool                    m_initialized;
   bool                    m_showOverlays;

   CAKapexObjectRegistry     m_registry;
   CAKapexChartRenderer      m_chartRenderer;

   AKapexTheme               m_theme;
   ENUM_AKAPEX_THEME         m_themeMode;
   ENUM_AKAPEX_TAB           m_tab;
   AKapexLayoutMetrics       m_layout;

   int                     m_lastWidth;
   int                     m_lastHeight;
   int                     m_lastDpi;
   string                  m_lastSymbol;
   ENUM_TIMEFRAMES         m_lastPeriod;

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

   string                  FitText(const string text,
                                   const int pixelWidth,
                                   const int fontSize,
                                   const int hardLimit);
   void                    RecomputeLayout();
   void                    Redraw();

   void                    SetTab(const ENUM_AKAPEX_TAB tab);
   void                    ToggleTheme();
   void                    HandleClick(const string objectName);
   void                    HandleChartChange();
   void                    RefreshContext();

public:
                           CAKapexUIManager();
   bool                    Init(const long chartId,
                                const ENUM_AKAPEX_THEME initialTheme,
                                const bool showDemoOverlays);
   void                    Destroy();
   void                    OnChartEvent(const int id,
                                        const long &lparam,
                                        const double &dparam,
                                        const string &sparam);
   int                     OwnedObjectCount();
  };

//+------------------------------------------------------------------+
CAKapexUIManager::CAKapexUIManager()
  {
   m_chartId=0;
   m_prefix="";
   m_initialized=false;
   m_showOverlays=false;

   m_themeMode=AKAPEX_THEME_DARK;
   m_tab=AKAPEX_TAB_OVERVIEW;
   m_rowCount=0;

   m_lastWidth=0;
   m_lastHeight=0;
   m_lastDpi=0;
   m_lastSymbol="";
   m_lastPeriod=PERIOD_CURRENT;
  }

//+------------------------------------------------------------------+
bool CAKapexUIManager::Init(const long chartId,
                          const ENUM_AKAPEX_THEME initialTheme,
                          const bool showDemoOverlays)
  {
   if(m_initialized)
      Destroy();

   m_chartId=(chartId>0 ? chartId : ChartID());
   if(m_chartId==0)
      return(false);

   m_themeMode=initialTheme;
   m_tab=AKAPEX_TAB_OVERVIEW;
   m_showOverlays=showDemoOverlays;

   m_prefix="AKAPEX_DS_"+IntegerToString(m_chartId)+"_";
   if(!m_registry.Init(m_chartId,m_prefix))
      return(false);

   //--- Remove only leftovers carrying this chart's AKAPEX prefix.
   m_registry.PurgeOrphans();

   AKapexBuildTheme(m_themeMode,m_theme);
   RefreshContext();
   RecomputeLayout();

   //--- Create chart POIs first; the panel is created afterwards so it
   //--- stays above the POI layer (creation order + z-order).
   if(m_showOverlays)
     {
      if(!m_chartRenderer.Init(m_chartId))
        {
         Destroy();
         return(false);
        }
      if(!m_chartRenderer.Refresh(m_registry,m_theme,m_layout.smallFont))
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

   //--- One visual update group, including the final object count.
   ApplyVisualState();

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
//| One visual update group, one redraw.                             |
//+------------------------------------------------------------------+
void CAKapexUIManager::ApplyVisualState()
  {
   if(m_chartId==0)
      return;

   ApplyPanel();
   ApplyTabs();
   ApplyRows();
   ApplyFooter();
   ChartRedraw(m_chartId);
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
      const bool active=(tabs[i]==m_tab);
      SetButton(suffixes[i],tabX,tabsY,m_layout.tabWidth,tabHeight,
                labels[i],
                active ? m_theme.tabActiveBg : m_theme.tabBg,
                active ? m_theme.tabActiveText : m_theme.tabText,
                active ? m_theme.borderStrong : m_theme.border,
                m_layout.tabFont);
     }

   const int activeIndex=(int)m_tab;
   const int indicatorX=baseX+activeIndex*(m_layout.tabWidth+m_layout.tabGap);
   const int indicatorHeight=AKapexClampInt(m_layout.padding/8,2,3);
   SetRect("tab_indicator",
           indicatorX,tabsY+tabHeight-indicatorHeight,
           m_layout.tabWidth,indicatorHeight,
           m_theme.accent,m_theme.accent,false);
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
             AKapexThemeName(m_themeMode),
             m_theme.buttonBg,m_theme.buttonText,m_theme.border,
             m_layout.buttonFont);
   SetTooltip("btn_theme",
              m_themeMode==AKAPEX_THEME_DARK ? "Switch to light theme" : "Switch to dark theme");
  }

//+------------------------------------------------------------------+
//| Content model. All values are explicitly sample data.            |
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
void CAKapexUIManager::UpdateTabData()
  {
   ClearRows();

   if(m_tab==AKAPEX_TAB_OVERVIEW)
     {
      AddRow("POI map","M1 - MN1",m_theme.accent,m_theme.textPrimary);
      AddRow("Bands","9",m_theme.info,m_theme.textPrimary);
      AddRow("Anchor","Time / price",m_theme.info,m_theme.textPrimary);
      AddRow("Style","Solid outline",m_theme.info,m_theme.textPrimary);
      return;
     }

   if(m_tab==AKAPEX_TAB_ATLAS)
     {
      AddRow("Short","M1 / M5 / M15",m_theme.info,m_theme.textPrimary);
      AddRow("Intraday","M30 / H1 / H4",m_theme.info,m_theme.textPrimary);
      AddRow("Higher","D1 / W1 / MN1",m_theme.info,m_theme.textPrimary);
      AddRow("Anchor","Time / price",m_theme.info,m_theme.textPrimary);
      return;
     }

   AddRow("09:30","London open - sample",m_theme.info,m_theme.textPrimary);
   AddRow("10:15","Liquidity sweep - sample",m_theme.warning,m_theme.textPrimary);
   AddRow("11:00","Structure shift - sample",m_theme.accent,m_theme.textPrimary);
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
void CAKapexUIManager::Redraw()
  {
   if(m_chartId!=0)
      ChartRedraw(m_chartId);
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::SetTab(const ENUM_AKAPEX_TAB tab)
  {
   if(m_tab!=tab)
     {
      m_tab=tab;
      UpdateTabData();
     }
   ApplyVisualState();
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::ToggleTheme()
  {
   m_themeMode=(m_themeMode==AKAPEX_THEME_DARK ? AKAPEX_THEME_LIGHT : AKAPEX_THEME_DARK);
   AKapexBuildTheme(m_themeMode,m_theme);

   if(m_showOverlays && m_chartRenderer.Created())
      m_chartRenderer.ApplyTheme(m_registry,m_theme);

   UpdateTabData();
   ApplyVisualState();
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::HandleClick(const string objectName)
  {
   bool handled=false;

   if(objectName==m_registry.MakeName("btn_theme"))
     {
      ToggleTheme();
      handled=true;
     }
   else if(objectName==m_registry.MakeName("tab_overview"))
     {
      SetTab(AKAPEX_TAB_OVERVIEW);
      handled=true;
     }
   else if(objectName==m_registry.MakeName("tab_atlas"))
     {
      SetTab(AKAPEX_TAB_ATLAS);
      handled=true;
     }
   else if(objectName==m_registry.MakeName("tab_events"))
     {
      SetTab(AKAPEX_TAB_EVENTS);
      handled=true;
     }

   if(handled)
     {
      ObjectSetInteger(m_chartId,objectName,OBJPROP_STATE,false);
      Redraw();
     }
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::RefreshContext()
  {
   m_lastWidth=(int)ChartGetInteger(m_chartId,CHART_WIDTH_IN_PIXELS,0);
   m_lastHeight=(int)ChartGetInteger(m_chartId,CHART_HEIGHT_IN_PIXELS,0);
   m_lastDpi=(int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   m_lastSymbol=ChartSymbol(m_chartId);
   m_lastPeriod=ChartPeriod(m_chartId);
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::HandleChartChange()
  {
   const int width=(int)ChartGetInteger(m_chartId,CHART_WIDTH_IN_PIXELS,0);
   const int height=(int)ChartGetInteger(m_chartId,CHART_HEIGHT_IN_PIXELS,0);
   const int dpi=(int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   const string symbol=ChartSymbol(m_chartId);
   const ENUM_TIMEFRAMES period=ChartPeriod(m_chartId);

   const bool layoutChanged=(width!=m_lastWidth ||
                             height!=m_lastHeight ||
                             dpi!=m_lastDpi);
   const bool contextChanged=(symbol!=m_lastSymbol ||
                              period!=m_lastPeriod);

   if(!layoutChanged && !contextChanged)
      return;

   m_lastWidth=width;
   m_lastHeight=height;
   m_lastDpi=dpi;

   if(contextChanged)
     {
      m_lastSymbol=symbol;
      m_lastPeriod=period;
      UpdateTabData();
     }

   if(layoutChanged)
      RecomputeLayout();

   //--- Refresh time/price overlays once, with the final font metrics.
   if((contextChanged || layoutChanged) && m_showOverlays)
      m_chartRenderer.Refresh(m_registry,m_theme,m_layout.smallFont);

   ApplyVisualState();
  }

//+------------------------------------------------------------------+
void CAKapexUIManager::OnChartEvent(const int id,
                                  const long &lparam,
                                  const double &dparam,
                                  const string &sparam)
  {
   if(id==CHARTEVENT_KEYDOWN)
     {
      //--- Keyboard shortcuts: T = theme, 1/2/3 = tabs.
      if(lparam==84)
        {
         ToggleTheme();
         return;
        }
      if(lparam==49)
        {
         SetTab(AKAPEX_TAB_OVERVIEW);
         return;
        }
      if(lparam==50)
        {
         SetTab(AKAPEX_TAB_ATLAS);
         return;
        }
      if(lparam==51)
        {
         SetTab(AKAPEX_TAB_EVENTS);
         return;
        }
     }

   if(id==CHARTEVENT_OBJECT_CLICK)
     {
      HandleClick(sparam);
      return;
     }

   if(id==CHARTEVENT_CHART_CHANGE)
      HandleChartChange();
  }

#endif // AKAPEX_UI_MANAGER_MQH
//+------------------------------------------------------------------+
