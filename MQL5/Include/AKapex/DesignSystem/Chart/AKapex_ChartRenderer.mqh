//+------------------------------------------------------------------+
//| AKapex_ChartRenderer.mqh                                           |
//| Time/price-anchored demo POI bands for all standard timeframes.   |
//+------------------------------------------------------------------+
#ifndef AKAPEX_CHART_RENDERER_MQH
#define AKAPEX_CHART_RENDERER_MQH

#include <AKapex/DesignSystem/Core/AKapex_ObjectRegistry.mqh>
#include <AKapex/DesignSystem/Theme/AKapex_Theme.mqh>

#define AKAPEX_POI_COUNT 9

class CAKapexChartRenderer
  {
private:
   long              m_chartId;
   bool              m_visible;
   bool              m_created;
   ENUM_TIMEFRAMES   m_periods[AKAPEX_POI_COUNT];
   string            m_tfLabel[AKAPEX_POI_COUNT];
   string            m_zoneSuffix[AKAPEX_POI_COUNT];
   string            m_textSuffix[AKAPEX_POI_COUNT];

   bool              EnsureRectangle(CAKapexObjectRegistry &registry,
                                     const string suffix,
                                     const datetime time1,
                                     const double price1,
                                     const datetime time2,
                                     const double price2,
                                     const color lineColor,
                                     const int lineStyle,
                                     const int lineWidth);
   bool              EnsureText(CAKapexObjectRegistry &registry,
                                const string suffix,
                                const datetime time,
                                const double price,
                                const string text,
                                const color textColor,
                                const int fontSize);
   double            AnchorPrice();
   datetime          VisibleTime(const ENUM_TIMEFRAMES period,
                                 const int shift,
                                 const datetime fallbackEnd);

public:
                     CAKapexChartRenderer();
   bool              Init(const long chartId);
   void              SetVisible(const bool visible);
   bool              Refresh(CAKapexObjectRegistry &registry,
                             const AKapexTheme &theme,
                             const int fontSize);
   void              ApplyTheme(CAKapexObjectRegistry &registry,
                                const AKapexTheme &theme);
   void              Destroy(CAKapexObjectRegistry &registry);
   bool              Created();
  };

//+------------------------------------------------------------------+
CAKapexChartRenderer::CAKapexChartRenderer()
  {
   m_chartId=0;
   m_visible=false;
   m_created=false;

   m_periods[0]=PERIOD_M1;
   m_periods[1]=PERIOD_M5;
   m_periods[2]=PERIOD_M15;
   m_periods[3]=PERIOD_M30;
   m_periods[4]=PERIOD_H1;
   m_periods[5]=PERIOD_H4;
   m_periods[6]=PERIOD_D1;
   m_periods[7]=PERIOD_W1;
   m_periods[8]=PERIOD_MN1;

   m_tfLabel[0]="M1";
   m_tfLabel[1]="M5";
   m_tfLabel[2]="M15";
   m_tfLabel[3]="M30";
   m_tfLabel[4]="H1";
   m_tfLabel[5]="H4";
   m_tfLabel[6]="D1";
   m_tfLabel[7]="W1";
   m_tfLabel[8]="MN1";

   m_zoneSuffix[0]="poi_m1";
   m_zoneSuffix[1]="poi_m5";
   m_zoneSuffix[2]="poi_m15";
   m_zoneSuffix[3]="poi_m30";
   m_zoneSuffix[4]="poi_h1";
   m_zoneSuffix[5]="poi_h4";
   m_zoneSuffix[6]="poi_d1";
   m_zoneSuffix[7]="poi_w1";
   m_zoneSuffix[8]="poi_mn1";

   m_textSuffix[0]="poi_label_m1";
   m_textSuffix[1]="poi_label_m5";
   m_textSuffix[2]="poi_label_m15";
   m_textSuffix[3]="poi_label_m30";
   m_textSuffix[4]="poi_label_h1";
   m_textSuffix[5]="poi_label_h4";
   m_textSuffix[6]="poi_label_d1";
   m_textSuffix[7]="poi_label_w1";
   m_textSuffix[8]="poi_label_mn1";
  }

//+------------------------------------------------------------------+
bool CAKapexChartRenderer::Init(const long chartId)
  {
   if(chartId==0)
      return(false);
   m_chartId=chartId;
   m_visible=true;
   m_created=false;
   return(true);
  }

//+------------------------------------------------------------------+
void CAKapexChartRenderer::SetVisible(const bool visible)
  {
   m_visible=visible;
  }

//+------------------------------------------------------------------+
double CAKapexChartRenderer::AnchorPrice()
  {
   const string symbol=ChartSymbol(m_chartId);
   double price=SymbolInfoDouble(symbol,SYMBOL_BID);
   if(price<=0.0)
      price=iClose(symbol,ChartPeriod(m_chartId),0);
   if(price<=0.0)
      price=1.0;
   return(price);
  }

//+------------------------------------------------------------------+
datetime CAKapexChartRenderer::VisibleTime(const ENUM_TIMEFRAMES period,
                                           const int shift,
                                           const datetime fallbackEnd)
  {
   datetime time=iTime(ChartSymbol(m_chartId),period,shift);
   if(time<=0)
     {
      const int seconds=PeriodSeconds(period);
      time=fallbackEnd-(datetime)(shift*seconds);
     }
   return(time);
  }

//+------------------------------------------------------------------+
bool CAKapexChartRenderer::EnsureRectangle(CAKapexObjectRegistry &registry,
                                           const string suffix,
                                           const datetime time1,
                                           const double price1,
                                           const datetime time2,
                                           const double price2,
                                           const color lineColor,
                                           const int lineStyle,
                                           const int lineWidth)
  {
   const string name=registry.MakeName(suffix);
   if(ObjectFind(m_chartId,name)<0)
     {
      if(!ObjectCreate(m_chartId,name,OBJ_RECTANGLE,0,time1,price1,time2,price2))
         return(false);
      registry.Register(name);
     }

   ObjectMove(m_chartId,name,0,time1,price1);
   ObjectMove(m_chartId,name,1,time2,price2);

   ObjectSetInteger(m_chartId,name,OBJPROP_COLOR,lineColor);
   ObjectSetInteger(m_chartId,name,OBJPROP_STYLE,lineStyle);
   ObjectSetInteger(m_chartId,name,OBJPROP_WIDTH,lineWidth);
   //--- Outlines only: POI bands must not hide price action.
   ObjectSetInteger(m_chartId,name,OBJPROP_FILL,false);
   ObjectSetInteger(m_chartId,name,OBJPROP_BACK,true);
   ObjectSetInteger(m_chartId,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(m_chartId,name,OBJPROP_SELECTED,false);
   ObjectSetInteger(m_chartId,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(m_chartId,name,OBJPROP_ZORDER,0);
   ObjectSetInteger(m_chartId,name,OBJPROP_TIMEFRAMES,OBJ_ALL_PERIODS);
   return(true);
  }

//+------------------------------------------------------------------+
bool CAKapexChartRenderer::EnsureText(CAKapexObjectRegistry &registry,
                                      const string suffix,
                                      const datetime time,
                                      const double price,
                                      const string text,
                                      const color textColor,
                                      const int fontSize)
  {
   const string name=registry.MakeName(suffix);
   if(ObjectFind(m_chartId,name)<0)
     {
      if(!ObjectCreate(m_chartId,name,OBJ_TEXT,0,time,price))
         return(false);
      registry.Register(name);
     }

   ObjectMove(m_chartId,name,0,time,price);
   ObjectSetString(m_chartId,name,OBJPROP_TEXT,text);
   ObjectSetString(m_chartId,name,OBJPROP_FONT,"Segoe UI");
   ObjectSetInteger(m_chartId,name,OBJPROP_FONTSIZE,MathMax(7,fontSize));
   ObjectSetInteger(m_chartId,name,OBJPROP_COLOR,textColor);
   ObjectSetInteger(m_chartId,name,OBJPROP_ANCHOR,ANCHOR_RIGHT_LOWER);
   ObjectSetInteger(m_chartId,name,OBJPROP_BACK,false);
   ObjectSetInteger(m_chartId,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(m_chartId,name,OBJPROP_SELECTED,false);
   ObjectSetInteger(m_chartId,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(m_chartId,name,OBJPROP_ZORDER,1);
   ObjectSetInteger(m_chartId,name,OBJPROP_TIMEFRAMES,OBJ_ALL_PERIODS);
   return(true);
  }

//+------------------------------------------------------------------+
bool CAKapexChartRenderer::Refresh(CAKapexObjectRegistry &registry,
                                   const AKapexTheme &theme,
                                   const int fontSize)
  {
   if(!m_visible)
      return(true);
   if(m_chartId==0)
      return(false);

   const string symbol=ChartSymbol(m_chartId);
   const ENUM_TIMEFRAMES chartPeriod=ChartPeriod(m_chartId);
   const double bid=AnchorPrice();
   const datetime now=TimeCurrent();

   //--- Use the chart's visible price scale so all nine bands stay on
   //--- screen at the current zoom level. Fall back to bar extremes.
   double high=ChartGetDouble(m_chartId,CHART_PRICE_MAX,0);
   double low=ChartGetDouble(m_chartId,CHART_PRICE_MIN,0);

   if(high<=low || high<=0.0 || low<=0.0)
     {
      const int scanBars=120;
      const int highestIndex=iHighest(symbol,chartPeriod,MODE_HIGH,scanBars,1);
      const int lowestIndex=iLowest(symbol,chartPeriod,MODE_LOW,scanBars,1);
      high=(highestIndex>=0 ? iHigh(symbol,chartPeriod,highestIndex) : 0.0);
      low=(lowestIndex>=0 ? iLow(symbol,chartPeriod,lowestIndex) : 0.0);
     }

   if(high<=low || high<=0.0 || low<=0.0)
     {
      const double fallbackRange=MathMax(bid*0.0060,0.0001);
      high=bid+fallbackRange;
      low=bid-fallbackRange;
     }

   //--- Keep a small margin from the chart edges.
   const double padding=(high-low)*0.02;
   high-=padding;
   low+=padding;
   if(high<=low)
     {
      high=bid*1.0010;
      low=bid*0.9990;
     }

   const double step=(high-low)/(AKAPEX_POI_COUNT+1);
   const double halfBand=step*0.32;

   //--- All bands share a recent right edge, but each starts further
   //--- back. This makes the nested timeframe map readable on any chart.
   datetime rightEdge=VisibleTime(chartPeriod,1,now);
   if(rightEdge<=0)
      rightEdge=now;

   datetime labelTime=VisibleTime(chartPeriod,2,rightEdge);

   //--- The compact panel occupies the left side. Start the POI bands
   //--- just to the right of it so no line can cross the panel.
   datetime panelTime=0;
   const int chartWidth=(int)ChartGetInteger(m_chartId,CHART_WIDTH_IN_PIXELS,0);
   const int firstBar=(int)ChartGetInteger(m_chartId,CHART_FIRST_VISIBLE_BAR,0);
   const int visibleBars=(int)ChartGetInteger(m_chartId,CHART_VISIBLE_BARS,0);
   if(chartWidth>0 && firstBar>0 && visibleBars>1)
     {
      int panelBar=firstBar-(int)MathRound((double)visibleBars*0.42);
      if(panelBar<0)
         panelBar=0;
      if(panelBar>firstBar)
         panelBar=firstBar;
      panelTime=iTime(symbol,chartPeriod,panelBar);
      if(panelTime>=rightEdge)
         panelTime=0;
     }

   for(int i=0; i<AKAPEX_POI_COUNT; i++)
     {
      const int shift=8+(i*6);
      datetime leftEdge=VisibleTime(chartPeriod,shift,rightEdge);
      if(panelTime>0 && leftEdge<panelTime)
         leftEdge=panelTime;
      if(leftEdge>=rightEdge)
         leftEdge=rightEdge-(datetime)(MathMax(shift,1)*PeriodSeconds(chartPeriod));

      const double center=low+(step*(i+1));
      const bool isActive=(m_periods[i]==chartPeriod);
      const color lineColor=(isActive ? theme.accent : theme.info);
      const int lineWidth=(isActive ? 2 : 1);

      if(!EnsureRectangle(registry,m_zoneSuffix[i],
                          leftEdge,center-halfBand,
                          rightEdge,center+halfBand,
                          lineColor,STYLE_SOLID,lineWidth))
         return(false);

      const string text=(isActive ? m_tfLabel[i]+" ACTIVE" : m_tfLabel[i]+" POI");
      if(!EnsureText(registry,m_textSuffix[i],
                     labelTime,center+halfBand,
                     text,lineColor,fontSize))
         return(false);
     }

   m_created=true;
   return(true);
  }

//+------------------------------------------------------------------+
void CAKapexChartRenderer::ApplyTheme(CAKapexObjectRegistry &registry,
                                      const AKapexTheme &theme)
  {
   if(!m_created)
      return;

   const ENUM_TIMEFRAMES chartPeriod=ChartPeriod(m_chartId);
   for(int i=0; i<AKAPEX_POI_COUNT; i++)
     {
      const bool isActive=(m_periods[i]==chartPeriod);
      const color lineColor=(isActive ? theme.accent : theme.info);

      const string zoneName=registry.MakeName(m_zoneSuffix[i]);
      if(ObjectFind(m_chartId,zoneName)>=0)
         ObjectSetInteger(m_chartId,zoneName,OBJPROP_COLOR,lineColor);

      const string textName=registry.MakeName(m_textSuffix[i]);
      if(ObjectFind(m_chartId,textName)>=0)
         ObjectSetInteger(m_chartId,textName,OBJPROP_COLOR,lineColor);
     }
  }

//+------------------------------------------------------------------+
void CAKapexChartRenderer::Destroy(CAKapexObjectRegistry &registry)
  {
   for(int i=0; i<AKAPEX_POI_COUNT; i++)
     {
      registry.DeleteObject(registry.MakeName(m_zoneSuffix[i]));
      registry.DeleteObject(registry.MakeName(m_textSuffix[i]));
     }
   m_created=false;
  }

//+------------------------------------------------------------------+
bool CAKapexChartRenderer::Created()
  {
   return(m_created);
  }

#endif // AKAPEX_CHART_RENDERER_MQH
//+------------------------------------------------------------------+
