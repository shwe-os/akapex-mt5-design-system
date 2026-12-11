//+------------------------------------------------------------------+
//| AKapex_PoiLifecycle.mqh                                          |
//| Evaluates touched / mitigated / invalidated POI states.           |
//+------------------------------------------------------------------+
#ifndef AKAPEX_POI_LIFECYCLE_MQH
#define AKAPEX_POI_LIFECYCLE_MQH

#include <AKapex/Domain/AKapex_PoiModel.mqh>

class CAKapexPoiLifecycle
  {
public:
   int               Evaluate(AKapexPoi &pois[],
                              const int count,
                              const string symbol);
  };

//+------------------------------------------------------------------+
int CAKapexPoiLifecycle::Evaluate(AKapexPoi &pois[],
                                  const int count,
                                  const string symbol)
  {
   int changed=0;
   double bid=SymbolInfoDouble(symbol,SYMBOL_BID);
   double ask=SymbolInfoDouble(symbol,SYMBOL_ASK);
   if(bid<=0.0)
      bid=ask;
   if(ask<=0.0)
      ask=bid;

   for(int i=0; i<count; i++)
     {
      if(pois[i].isDemoData)
         continue;
      if(pois[i].status==AKAPEX_POI_STATUS_INVALIDATED ||
         pois[i].status==AKAPEX_POI_STATUS_ARCHIVED ||
         pois[i].status==AKAPEX_POI_STATUS_EXPIRED)
         continue;

      const datetime barTime=iTime(symbol,pois[i].timeframe,1);
      if(barTime<=0)
         continue;

      const double lastHigh=iHigh(symbol,pois[i].timeframe,1);
      const double lastLow=iLow(symbol,pois[i].timeframe,1);
      const double lastClose=iClose(symbol,pois[i].timeframe,1);
      if(lastHigh<=0.0 || lastLow<=0.0)
         continue;

      const double zoneHeight=pois[i].priceHigh-pois[i].priceLow;
      double buffer=zoneHeight*0.10;
      if(buffer<=0.0)
         buffer=SymbolInfoDouble(symbol,SYMBOL_POINT)*2.0;

      const bool entered=(lastHigh>=pois[i].priceLow && lastLow<=pois[i].priceHigh) ||
                         (bid>=pois[i].priceLow && bid<=pois[i].priceHigh) ||
                         (ask>=pois[i].priceLow && ask<=pois[i].priceHigh);

      bool filled=false;
      bool invalidated=false;
      if(pois[i].direction==AKAPEX_DIRECTION_BULLISH)
        {
         filled=(lastLow<=pois[i].priceLow);
         invalidated=(lastClose<pois[i].priceLow-buffer);
        }
      else if(pois[i].direction==AKAPEX_DIRECTION_BEARISH)
        {
         filled=(lastHigh>=pois[i].priceHigh);
         invalidated=(lastClose>pois[i].priceHigh+buffer);
        }

      ENUM_AKAPEX_POI_STATUS next=pois[i].status;

      if(invalidated)
         next=AKAPEX_POI_STATUS_INVALIDATED;
      else if(pois[i].status==AKAPEX_POI_STATUS_MITIGATED)
         next=AKAPEX_POI_STATUS_MITIGATED;
      else if(filled)
         next=AKAPEX_POI_STATUS_MITIGATED;
      else if(entered)
         next=AKAPEX_POI_STATUS_TOUCHED;
      else if(pois[i].status==AKAPEX_POI_STATUS_TOUCHED)
         next=AKAPEX_POI_STATUS_TOUCHED;
      else
         next=AKAPEX_POI_STATUS_ACTIVE;

      if(next!=pois[i].status)
        {
         pois[i].status=next;
         changed++;
        }
     }

   return(changed);
  }

#endif // AKAPEX_POI_LIFECYCLE_MQH
//+------------------------------------------------------------------+
