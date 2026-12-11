//+------------------------------------------------------------------+
//| AKapex_PoiDetector.mqh                                           |
//| Bar-driven deterministic POI detector for the AKapex engine.     |
//+------------------------------------------------------------------+
#ifndef AKAPEX_POI_DETECTOR_MQH
#define AKAPEX_POI_DETECTOR_MQH

#include <AKapex/Domain/AKapex_PoiModel.mqh>

#define AKAPEX_SCAN_TF_COUNT 5

class CAKapexPoiDetector
  {
private:
   ENUM_TIMEFRAMES   m_periods[AKAPEX_SCAN_TF_COUNT];
   int               m_maxBars;
   int               m_maxPerTimeframe;

   int               TimeframeCode(const ENUM_TIMEFRAMES tf);
   int               TimeframePriority(const ENUM_TIMEFRAMES tf);
   long              BuildId(const string symbol,
                             const ENUM_TIMEFRAMES tf,
                             const ENUM_AKAPEX_POI_TYPE type,
                             const datetime anchorTime);
   void              Append(AKapexPoi &out[],const AKapexPoi &poi);
   void              LinkHierarchy(AKapexPoi &pois[],const int count);

public:
                     CAKapexPoiDetector();
   int               ScanAll(const string symbol,AKapexPoi &out[]);
  };

//+------------------------------------------------------------------+
CAKapexPoiDetector::CAKapexPoiDetector()
  {
   m_periods[0]=PERIOD_H4;
   m_periods[1]=PERIOD_H1;
   m_periods[2]=PERIOD_M15;
   m_periods[3]=PERIOD_M5;
   m_periods[4]=PERIOD_M1;
   m_maxBars=300;
   m_maxPerTimeframe=4;
  }

//+------------------------------------------------------------------+
int CAKapexPoiDetector::TimeframeCode(const ENUM_TIMEFRAMES tf)
  {
   switch(tf)
     {
      case PERIOD_M1:  return(1);
      case PERIOD_M5:  return(2);
      case PERIOD_M15: return(3);
      case PERIOD_M30: return(4);
      case PERIOD_H1:  return(5);
      case PERIOD_H4:  return(6);
      case PERIOD_D1:  return(7);
      case PERIOD_W1:  return(8);
      case PERIOD_MN1: return(9);
      default:         return(0);
     }
  }

//+------------------------------------------------------------------+
int CAKapexPoiDetector::TimeframePriority(const ENUM_TIMEFRAMES tf)
  {
   switch(tf)
     {
      case PERIOD_M1:  return(1);
      case PERIOD_M5:  return(2);
      case PERIOD_M15: return(3);
      case PERIOD_M30: return(4);
      case PERIOD_H1:  return(5);
      case PERIOD_H4:  return(6);
      case PERIOD_D1:  return(7);
      case PERIOD_W1:  return(8);
      case PERIOD_MN1: return(9);
      default:         return(0);
     }
  }

//+------------------------------------------------------------------+
//| Stable ID: symbol hash + timeframe + type + anchor timestamp.    |
//+------------------------------------------------------------------+
long CAKapexPoiDetector::BuildId(const string symbol,
                                 const ENUM_TIMEFRAMES tf,
                                 const ENUM_AKAPEX_POI_TYPE type,
                                 const datetime anchorTime)
  {
   ulong hash=1469598103934665603;
   const int length=StringLen(symbol);
   for(int i=0; i<length; i++)
     {
      hash^=(ulong)StringGetCharacter(symbol,i);
      hash*=1099511628211;
     }

   const ulong symbolPart=(hash & 0x7FFF);
   const ulong tfPart=(ulong)(TimeframeCode(tf) & 0xFF);
   const ulong typePart=(ulong)((int)type & 0x0F);
   const ulong timePart=(ulong)(anchorTime & 0xFFFFFFFFF);

   const ulong id=(symbolPart<<48)|(tfPart<<40)|(typePart<<36)|timePart;
   return((long)id);
  }

//+------------------------------------------------------------------+
void CAKapexPoiDetector::Append(AKapexPoi &out[],const AKapexPoi &poi)
  {
   const int index=ArraySize(out);
   ArrayResize(out,index+1);
   out[index]=poi;
  }

//+------------------------------------------------------------------+
void CAKapexPoiDetector::LinkHierarchy(AKapexPoi &pois[],const int count)
  {
   for(int i=0; i<count; i++)
     {
      const int childPriority=TimeframePriority(pois[i].timeframe);
      int bestPriority=1000;
      long bestId=0;
      double bestDistance=0.0;
      const double childMid=pois[i].Midpoint();

      for(int j=0; j<count; j++)
        {
         if(i==j)
            continue;
         const int parentPriority=TimeframePriority(pois[j].timeframe);
         if(parentPriority<=childPriority)
            continue;

         const bool priceOverlap=(pois[i].priceHigh>=pois[j].priceLow &&
                                  pois[i].priceLow<=pois[j].priceHigh);
         const bool timeOverlap=(pois[i].timeStart<=pois[j].timeEnd &&
                                 pois[i].timeEnd>=pois[j].timeStart);
         if(!priceOverlap || !timeOverlap)
            continue;

         const double distance=MathAbs(childMid-pois[j].Midpoint());
         if(parentPriority<bestPriority ||
            (parentPriority==bestPriority && distance<bestDistance))
           {
            bestPriority=parentPriority;
            bestDistance=distance;
            bestId=pois[j].id;
           }
        }

      pois[i].parentId=bestId;
     }
  }

//+------------------------------------------------------------------+
//| Bounded lookback scan. Designed to run on new-bar events only.   |
//+------------------------------------------------------------------+
int CAKapexPoiDetector::ScanAll(const string symbol,AKapexPoi &out[])
  {
   ArrayResize(out,0);

   for(int p=0; p<AKAPEX_SCAN_TF_COUNT; p++)
     {
      const ENUM_TIMEFRAMES tf=m_periods[p];
      const int bars=Bars(symbol,tf);
      if(bars<60)
         continue;

      const int wanted=MathMin(m_maxBars,bars-2);
      MqlRates rates[];
      const int copied=CopyRates(symbol,tf,0,wanted,rates);
      if(copied<40)
         continue;

      ArraySetAsSeries(rates,true);

      double averageRange=0.0;
      for(int i=1; i<copied; i++)
         averageRange+=(rates[i].high-rates[i].low);
      averageRange/=(double)(copied-1);
      if(averageRange<=0.0)
         continue;

      const datetime endTime=rates[1].time;
      if(endTime<=0)
         continue;

      int added=0;

      //--- Order blocks: opposite candle before a displacement impulse.
      bool foundBullOb=false;
      bool foundBearOb=false;
      for(int i=2; i<copied-2 && added<m_maxPerTimeframe; i++)
        {
         const MqlRates origin=rates[i+1];
         const MqlRates impulse=rates[i];
         const double body=MathAbs(impulse.close-impulse.open);

         if(!foundBullOb &&
            origin.close<origin.open &&
            impulse.close>impulse.open &&
            impulse.close>origin.high &&
            body>averageRange*1.2)
           {
            AKapexPoi poi;
            poi.Reset();
            poi.id=BuildId(symbol,tf,AKAPEX_POI_TYPE_ORDER_BLOCK,origin.time);
            poi.symbol=symbol;
            poi.timeframe=tf;
            poi.type=AKAPEX_POI_TYPE_ORDER_BLOCK;
            poi.timeStart=origin.time;
            poi.timeEnd=endTime;
            poi.priceLow=origin.low;
            poi.priceHigh=origin.high;
            poi.direction=AKAPEX_DIRECTION_BULLISH;
            poi.status=AKAPEX_POI_STATUS_ACTIVE;
            poi.isDemoData=false;
            Append(out,poi);
            foundBullOb=true;
            added++;
           }
         else if(!foundBearOb &&
                 origin.close>origin.open &&
                 impulse.close<impulse.open &&
                 impulse.close<origin.low &&
                 body>averageRange*1.2)
           {
            AKapexPoi poi;
            poi.Reset();
            poi.id=BuildId(symbol,tf,AKAPEX_POI_TYPE_ORDER_BLOCK,origin.time);
            poi.symbol=symbol;
            poi.timeframe=tf;
            poi.type=AKAPEX_POI_TYPE_ORDER_BLOCK;
            poi.timeStart=origin.time;
            poi.timeEnd=endTime;
            poi.priceLow=origin.low;
            poi.priceHigh=origin.high;
            poi.direction=AKAPEX_DIRECTION_BEARISH;
            poi.status=AKAPEX_POI_STATUS_ACTIVE;
            poi.isDemoData=false;
            Append(out,poi);
            foundBearOb=true;
            added++;
           }

         if(foundBullOb && foundBearOb)
            break;
        }

      if(added>=m_maxPerTimeframe)
         continue;

      //--- Fair value gaps: three-candle imbalance.
      bool foundBullFvg=false;
      bool foundBearFvg=false;
      const double point=SymbolInfoDouble(symbol,SYMBOL_POINT);
      const double minGap=MathMax(averageRange*0.15,point*10.0);

      for(int i=2; i<copied-2 && added<m_maxPerTimeframe; i++)
        {
         const MqlRates older=rates[i+2];
         const MqlRates newer=rates[i];

         if(!foundBullFvg && newer.low>older.high+minGap)
           {
            AKapexPoi poi;
            poi.Reset();
            poi.id=BuildId(symbol,tf,AKAPEX_POI_TYPE_FVG,newer.time);
            poi.symbol=symbol;
            poi.timeframe=tf;
            poi.type=AKAPEX_POI_TYPE_FVG;
            poi.timeStart=older.time;
            poi.timeEnd=endTime;
            poi.priceLow=older.high;
            poi.priceHigh=newer.low;
            poi.direction=AKAPEX_DIRECTION_BULLISH;
            poi.status=AKAPEX_POI_STATUS_ACTIVE;
            poi.isDemoData=false;
            Append(out,poi);
            foundBullFvg=true;
            added++;
           }
         else if(!foundBearFvg && newer.high<older.low-minGap)
           {
            AKapexPoi poi;
            poi.Reset();
            poi.id=BuildId(symbol,tf,AKAPEX_POI_TYPE_FVG,newer.time);
            poi.symbol=symbol;
            poi.timeframe=tf;
            poi.type=AKAPEX_POI_TYPE_FVG;
            poi.timeStart=older.time;
            poi.timeEnd=endTime;
            poi.priceLow=newer.high;
            poi.priceHigh=older.low;
            poi.direction=AKAPEX_DIRECTION_BEARISH;
            poi.status=AKAPEX_POI_STATUS_ACTIVE;
            poi.isDemoData=false;
            Append(out,poi);
            foundBearFvg=true;
            added++;
           }

         if(foundBullFvg && foundBearFvg)
            break;
        }

      if(added>=m_maxPerTimeframe)
         continue;

      //--- Swing highs/lows.
      bool foundSwingHigh=false;
      bool foundSwingLow=false;
      const double swingBuffer=averageRange*0.06;

      for(int i=3; i<copied-3 && added<m_maxPerTimeframe; i++)
        {
         bool isSwingHigh=true;
         bool isSwingLow=true;

         for(int k=1; k<=3; k++)
           {
            if(rates[i].high<=rates[i-k].high || rates[i].high<=rates[i+k].high)
               isSwingHigh=false;
            if(rates[i].low>=rates[i-k].low || rates[i].low>=rates[i+k].low)
               isSwingLow=false;
           }

         if(!foundSwingHigh && isSwingHigh)
           {
            AKapexPoi poi;
            poi.Reset();
            poi.id=BuildId(symbol,tf,AKAPEX_POI_TYPE_SWING_HIGH,rates[i].time);
            poi.symbol=symbol;
            poi.timeframe=tf;
            poi.type=AKAPEX_POI_TYPE_SWING_HIGH;
            poi.timeStart=rates[i].time;
            poi.timeEnd=endTime;
            poi.priceLow=rates[i].high-swingBuffer;
            poi.priceHigh=rates[i].high+swingBuffer;
            poi.direction=AKAPEX_DIRECTION_BEARISH;
            poi.status=AKAPEX_POI_STATUS_ACTIVE;
            poi.isDemoData=false;
            Append(out,poi);
            foundSwingHigh=true;
            added++;
           }

         if(!foundSwingLow && isSwingLow)
           {
            AKapexPoi poi;
            poi.Reset();
            poi.id=BuildId(symbol,tf,AKAPEX_POI_TYPE_SWING_LOW,rates[i].time);
            poi.symbol=symbol;
            poi.timeframe=tf;
            poi.type=AKAPEX_POI_TYPE_SWING_LOW;
            poi.timeStart=rates[i].time;
            poi.timeEnd=endTime;
            poi.priceLow=rates[i].low-swingBuffer;
            poi.priceHigh=rates[i].low+swingBuffer;
            poi.direction=AKAPEX_DIRECTION_BULLISH;
            poi.status=AKAPEX_POI_STATUS_ACTIVE;
            poi.isDemoData=false;
            Append(out,poi);
            foundSwingLow=true;
            added++;
           }

         if(foundSwingHigh && foundSwingLow)
            break;
        }
     }

   const int count=ArraySize(out);
   if(count>0)
      LinkHierarchy(out,count);
   return(count);
  }

#endif // AKAPEX_POI_DETECTOR_MQH
//+------------------------------------------------------------------+
