//+------------------------------------------------------------------+
//| AKapex_Layout.mqh                                                |
//| Compact, DPI-aware pixel metrics for the AKapex panel.           |
//+------------------------------------------------------------------+
#ifndef AKAPEX_LAYOUT_MQH
#define AKAPEX_LAYOUT_MQH

#include <AKapex/DesignSystem/Core/AKapex_Types.mqh>

#define AKAPEX_CONTENT_ROWS 4

struct AKapexLayoutMetrics
  {
   int    dpi;
   int    scalePercent;

   int    margin;
   int    x;
   int    y;
   int    width;
   int    height;

   int    padding;
   int    gap;

   int    bodyFont;
   int    smallFont;
   int    buttonFont;
   int    tabFont;

   int    buttonHeight;
   int    themeButtonWidth;

   int    tabsTop;
   int    tabsHeight;
   int    tabGap;
   int    tabWidth;

   int    contentTop;
   int    rowHeight;
   int    rowGap;
   int    contentHeight;
   int    contentRows;

   int    footerHeight;
   int    footerTop;

   int    bulletSize;
   int    keyWidth;
   int    valueX;
   int    valueWidth;
  };

//+------------------------------------------------------------------+
//| Convert a point-based font size to approximate pixel height.     |
//+------------------------------------------------------------------+
int AKapexFontPixels(const int fontPoints,const int dpi)
  {
   return((int)MathRound((double)fontPoints*(double)dpi/72.0));
  }

//+------------------------------------------------------------------+
//| Compact geometry. Density is intentionally fixed to Compact.     |
//+------------------------------------------------------------------+
void AKapexFillMetrics(const double scale,
                       const int dpi,
                       const int chartWidth,
                       const int chartHeight,
                       AKapexLayoutMetrics &m)
  {
   const double s=MathMax(0.45,scale);

   //--- Deliberately small text; the panel is a compact overlay.
   m.bodyFont       = 8;
   m.smallFont      = 7;
   m.buttonFont     = 8;
   m.tabFont        = 8;

   const int bodyPixels=AKapexFontPixels(m.bodyFont,dpi);
   const int smallPixels=AKapexFontPixels(m.smallFont,dpi);
   const int buttonPixels=AKapexFontPixels(m.buttonFont,dpi);
   const int tabPixels=AKapexFontPixels(m.tabFont,dpi);

   m.margin         = AKapexClampInt((int)MathRound(10.0*s),6,20);
   m.padding        = AKapexClampInt((int)MathRound(12.0*s),8,24);
   m.gap            = AKapexClampInt((int)MathRound(6.0*s),4,12);

   m.buttonHeight   = MathMax(buttonPixels+(int)MathRound(10.0*s),
                              (int)MathRound(24.0*s));
   m.tabsHeight     = MathMax(tabPixels+(int)MathRound(8.0*s),
                              (int)MathRound(26.0*s));
   m.tabGap         = AKapexClampInt((int)MathRound(4.0*s),3,8);
   m.rowHeight      = MathMax(bodyPixels+(int)MathRound(8.0*s),
                              (int)MathRound(22.0*s));
   m.rowGap         = AKapexClampInt((int)MathRound(3.0*s),2,6);
   m.footerHeight   = m.buttonHeight+(int)MathRound(4.0*s);
   m.bulletSize     = AKapexClampInt((int)MathRound(5.0*s),4,8);

   m.contentRows    = AKAPEX_CONTENT_ROWS;

   //--- Width: compact panel; never take more than 32% of the chart.
   const int availableWidth=chartWidth-2*m.margin;
   const int preferredCap=(int)MathRound((double)chartWidth*0.32);
   int widthCap=MathMin(availableWidth,preferredCap);
   if(widthCap<220)
      widthCap=availableWidth;

   int desiredWidth=(int)MathRound(300.0*s);
   m.width=MathMin(desiredWidth,widthCap);
   if(m.width<200 && availableWidth>=200)
      m.width=200;
   if(m.width>availableWidth)
      m.width=MathMax(110,availableWidth);

   m.x=m.margin;
   m.y=m.margin;

   const int tabsWidth=m.width-2*m.padding;
   m.tabWidth=(tabsWidth-2*m.tabGap)/3;
   if(m.tabWidth<16)
      m.tabWidth=16;

   m.themeButtonWidth=AKapexClampInt((int)MathRound(58.0*s),56,90);
   m.tabsTop=m.y+m.padding;
   m.contentTop=m.tabsTop+m.tabsHeight+(int)MathRound(10.0*s);

   m.contentHeight=(m.contentRows*m.rowHeight)+
                   ((m.contentRows-1)*m.rowGap);

   const int contentBottomGap=(int)MathRound(10.0*s);
   m.height=m.padding+
            m.tabsHeight+
            (int)MathRound(10.0*s)+
            m.contentHeight+
            contentBottomGap+
            m.footerHeight;

   m.footerTop=m.y+m.height-m.footerHeight;

   //--- Row columns.
   const int rowTextX=m.x+m.padding+m.bulletSize+m.gap;
   m.keyWidth=AKapexClampInt((int)MathRound((double)(m.width-2*m.padding)*0.38),60,150);
   m.valueX=rowTextX+m.keyWidth+m.gap;
   m.valueWidth=(m.x+m.width-m.padding)-m.valueX;
  }

//+------------------------------------------------------------------+
void AKapexComputeLayout(const long chartId,AKapexLayoutMetrics &m)
  {
   int chartWidth=(int)ChartGetInteger(chartId,CHART_WIDTH_IN_PIXELS,0);
   int chartHeight=(int)ChartGetInteger(chartId,CHART_HEIGHT_IN_PIXELS,0);
   if(chartWidth<=0)  chartWidth=1280;
   if(chartHeight<=0) chartHeight=720;

   int dpi=(int)TerminalInfoInteger(TERMINAL_SCREEN_DPI);
   if(dpi<72 || dpi>480)
      dpi=96;
   const double dpiScale=(double)dpi/96.0;

   //--- Always compact.
   double scale=dpiScale*0.86;
   AKapexFillMetrics(scale,dpi,chartWidth,chartHeight,m);

   //--- Reduce geometry on short charts so price action stays visible.
   const int maxHeight=MathMax(140,(int)MathRound((double)chartHeight*0.70));
   for(int attempt=0; attempt<10 && m.height>maxHeight; attempt++)
     {
      scale*=0.90;
      if(scale<0.45)
         break;
      AKapexFillMetrics(scale,dpi,chartWidth,chartHeight,m);
     }

   m.dpi=dpi;
   m.scalePercent=(int)MathRound(scale*100.0);
  }

#endif // AKAPEX_LAYOUT_MQH
//+------------------------------------------------------------------+
