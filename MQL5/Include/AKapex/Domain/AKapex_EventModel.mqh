//+------------------------------------------------------------------+
//| AKapex_EventModel.mqh                                            |
//| Lightweight domain event model for the Events tab.               |
//+------------------------------------------------------------------+
#ifndef AKAPEX_EVENT_MODEL_MQH
#define AKAPEX_EVENT_MODEL_MQH

struct AKapexEvent
  {
   long             id;
   long             linkedPoiId;
   string           symbol;
   ENUM_TIMEFRAMES  timeframe;
   datetime         timestamp;
   string           category;
   string           title;
   string           detail;
   bool             isDemoData;

   void Reset()
     {
      id=0;
      linkedPoiId=0;
      symbol="";
      timeframe=PERIOD_CURRENT;
      timestamp=0;
      category="";
      title="";
      detail="";
      isDemoData=false;
     }
  };

#endif // AKAPEX_EVENT_MODEL_MQH
//+------------------------------------------------------------------+
