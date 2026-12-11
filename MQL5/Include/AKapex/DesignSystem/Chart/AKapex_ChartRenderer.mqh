//+------------------------------------------------------------------+
//| AKapex_ChartRenderer.mqh                                         |
//| Model-driven time/price POI renderer.                             |
//+------------------------------------------------------------------+
#ifndef AKAPEX_CHART_RENDERER_MQH
#define AKAPEX_CHART_RENDERER_MQH

#include <AKapex/DesignSystem/Core/AKapex_ObjectRegistry.mqh>
#include <AKapex/DesignSystem/Theme/AKapex_Theme.mqh>
#include <AKapex/Domain/AKapex_PoiModel.mqh>

class CAKapexChartRenderer
  {
private:
   long              m_chartId;
   bool              m_visible;
   bool              m_created;
   long              m_renderedIds[];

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
   color             PoiColor(const AKapexPoi &poi,const AKapexTheme &theme);
   int               PoiWidth(const AKapexPoi &poi,const long selectedPoiId,
                              const bool isEntry);
   int               PoiLineStyle(const AKapexPoi &poi,
                                  const bool hasChildren);
   bool              HasChildren(const AKapexPoi &pois[],
                                 const int count,
                                 const long id);

public:
                     CAKapexChartRenderer();
   bool              Init(const long chartId);
   void              SetVisible(const bool visible);
   bool              Render(CAKapexObjectRegistry &registry,
                            const AKapexPoi &pois[],
                            const int count,
                            const long selectedPoiId,
                            const AKapexTheme &theme,
                            const int fontSize);
   void              Destroy(CAKapexObjectRegistry &registry);
   bool              Created();
  };

//+------------------------------------------------------------------+
CAKapexChartRenderer::CAKapexChartRenderer()
  {
   m_chartId=0;
   m_visible=false;
   m_created=false;
   ArrayResize(m_renderedIds,0);
  }

//+------------------------------------------------------------------+
bool CAKapexChartRenderer::Init(const long chartId)
  {
   if(chartId==0)
      return(false);
   m_chartId=chartId;
   m_visible=true;
   m_created=false;
   ArrayResize(m_renderedIds,0);
   return(true);
  }

//+------------------------------------------------------------------+
void CAKapexChartRenderer::SetVisible(const bool visible)
  {
   m_visible=visible;
  }

//+------------------------------------------------------------------+
color CAKapexChartRenderer::PoiColor(const AKapexPoi &poi,const AKapexTheme &theme)
  {
   if(poi.status==AKAPEX_POI_STATUS_INVALIDATED ||
      poi.status==AKAPEX_POI_STATUS_EXPIRED ||
      poi.status==AKAPEX_POI_STATUS_ARCHIVED)
      return(theme.poiInvalidated);

   if(poi.status==AKAPEX_POI_STATUS_MITIGATED)
      return(theme.poiMitigated);

   if(poi.status==AKAPEX_POI_STATUS_TOUCHED)
      return(theme.poiTouched);

   switch(poi.direction)
     {
      case AKAPEX_DIRECTION_BULLISH: return(theme.bull);
      case AKAPEX_DIRECTION_BEARISH: return(theme.bear);
      case AKAPEX_DIRECTION_MIXED:   return(theme.warning);
      default:                       return(theme.info);
     }
  }

//+------------------------------------------------------------------+
int CAKapexChartRenderer::PoiWidth(const AKapexPoi &poi,
                                   const long selectedPoiId,
                                   const bool isEntry)
  {
   if(poi.id==selectedPoiId)
      return(3);
   if(poi.status==AKAPEX_POI_STATUS_ACTIVE || isEntry)
      return(2);
   return(1);
  }

//+------------------------------------------------------------------+
int CAKapexChartRenderer::PoiLineStyle(const AKapexPoi &poi,
                                       const bool hasChildren)
  {
   if(poi.status==AKAPEX_POI_STATUS_INVALIDATED ||
      poi.status==AKAPEX_POI_STATUS_EXPIRED ||
      poi.status==AKAPEX_POI_STATUS_ARCHIVED ||
      poi.status==AKAPEX_POI_STATUS_MITIGATED)
      return(STYLE_DOT);

   if(poi.status==AKAPEX_POI_STATUS_TOUCHED)
      return(STYLE_DASHDOT);

   //--- HTF parent zones use a dashed outline; children use solid.
   if(hasChildren && poi.parentId==0)
      return(STYLE_DASH);

   return(STYLE_SOLID);
  }

//+------------------------------------------------------------------+
bool CAKapexChartRenderer::HasChildren(const AKapexPoi &pois[],
                                       const int count,
                                       const long id)
  {
   for(int i=0; i<count; i++)
     {
      if(pois[i].parentId==id && pois[i].id!=id)
         return(true);
     }
   return(false);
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
   if(!registry.Owns(name))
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
   if(!registry.Owns(name))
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
   ObjectSetInteger(m_chartId,name,OBJPROP_ANCHOR,ANCHOR_LEFT_LOWER);
   ObjectSetInteger(m_chartId,name,OBJPROP_BACK,false);
   ObjectSetInteger(m_chartId,name,OBJPROP_SELECTABLE,false);
   ObjectSetInteger(m_chartId,name,OBJPROP_SELECTED,false);
   ObjectSetInteger(m_chartId,name,OBJPROP_HIDDEN,true);
   ObjectSetInteger(m_chartId,name,OBJPROP_ZORDER,1);
   ObjectSetInteger(m_chartId,name,OBJPROP_TIMEFRAMES,OBJ_ALL_PERIODS);
   return(true);
  }

//+------------------------------------------------------------------+
bool CAKapexChartRenderer::Render(CAKapexObjectRegistry &registry,
                                  const AKapexPoi &pois[],
                                  const int count,
                                  const long selectedPoiId,
                                  const AKapexTheme &theme,
                                  const int fontSize)
  {
   if(!m_visible)
      return(true);
   if(m_chartId==0)
      return(false);

   long currentIds[];
   ArrayResize(currentIds,count);
   for(int i=0; i<count; i++)
      currentIds[i]=pois[i].id;

   //--- Remove objects for POIs that disappeared in the latest scan.
   const int previousCount=ArraySize(m_renderedIds);
   for(int p=0; p<previousCount; p++)
     {
      bool stillExists=false;
      for(int c=0; c<count; c++)
        {
         if(currentIds[c]==m_renderedIds[p])
           {
            stillExists=true;
            break;
           }
        }
      if(!stillExists)
        {
         const string oldId=IntegerToString(m_renderedIds[p]);
         registry.DeleteObject(registry.MakeName("poi_"+oldId));
         registry.DeleteObject(registry.MakeName("poi_label_"+oldId));
        }
     }

   double visibleLow=ChartGetDouble(m_chartId,CHART_PRICE_MIN,0);
   double visibleHigh=ChartGetDouble(m_chartId,CHART_PRICE_MAX,0);
   if(visibleHigh<=visibleLow || visibleLow<=0.0)
     {
      visibleLow=0.0;
      visibleHigh=0.0;
      for(int p=0; p<count; p++)
        {
         if(pois[p].id<=0)
            continue;
         if(visibleLow==0.0 || pois[p].priceLow<visibleLow)
            visibleLow=pois[p].priceLow;
         if(pois[p].priceHigh>visibleHigh)
            visibleHigh=pois[p].priceHigh;
        }
     }

   double minLabelGap=(visibleHigh-visibleLow)*0.03;
   if(minLabelGap<=0.0)
      minLabelGap=SymbolInfoDouble(ChartSymbol(m_chartId),SYMBOL_POINT)*10.0;

   double usedLabelPrices[];
   int usedLabelCount=0;

   for(int i=0; i<count; i++)
     {
      const AKapexPoi poi=pois[i];
      if(poi.id<=0 || poi.timeEnd<=poi.timeStart || poi.priceHigh<=poi.priceLow)
         continue;

      const string id=IntegerToString(poi.id);
      const bool hasChildren=HasChildren(pois,count,poi.id);
      const bool isEntry=(poi.parentId>0 && !hasChildren);
      const color lineColor=PoiColor(poi,theme);
      const int lineStyle=PoiLineStyle(poi,hasChildren);
      const int lineWidth=PoiWidth(poi,selectedPoiId,isEntry);

      if(!EnsureRectangle(registry,"poi_"+id,
                          poi.timeStart,poi.priceLow,
                          poi.timeEnd,poi.priceHigh,
                          lineColor,lineStyle,lineWidth))
         return(false);

      datetime labelTime=poi.timeEnd;
      if(labelTime<=poi.timeStart)
         labelTime=poi.timeStart;

      double labelPrice=poi.priceHigh;
      bool conflict=true;
      int guard=0;
      while(conflict && guard<24)
        {
         conflict=false;
         for(int j=0; j<usedLabelCount; j++)
           {
            if(MathAbs(labelPrice-usedLabelPrices[j])<minLabelGap)
              {
               labelPrice=usedLabelPrices[j]-minLabelGap;
               conflict=true;
               break;
              }
           }
         guard++;
        }
      if(visibleLow>0.0 && labelPrice<visibleLow)
         labelPrice=visibleLow+((double)(usedLabelCount%5)*minLabelGap);

      ArrayResize(usedLabelPrices,usedLabelCount+1);
      usedLabelPrices[usedLabelCount]=labelPrice;
      usedLabelCount++;

      string text=AKapexPoiTimeframeText(poi.timeframe);
      if(isEntry)
         text="E "+text;
      if(poi.id==selectedPoiId)
         text=text+" *";

      if(!EnsureText(registry,"poi_label_"+id,
                     labelTime,labelPrice,
                     text,lineColor,fontSize))
         return(false);
     }

   ArrayResize(m_renderedIds,count);
   for(int i=0; i<count; i++)
      m_renderedIds[i]=currentIds[i];

   m_created=true;
   return(true);
  }

//+------------------------------------------------------------------+
void CAKapexChartRenderer::Destroy(CAKapexObjectRegistry &registry)
  {
   m_created=false;
   ArrayResize(m_renderedIds,0);
  }

//+------------------------------------------------------------------+
bool CAKapexChartRenderer::Created()
  {
   return(m_created);
  }

#endif // AKAPEX_CHART_RENDERER_MQH
//+------------------------------------------------------------------+
