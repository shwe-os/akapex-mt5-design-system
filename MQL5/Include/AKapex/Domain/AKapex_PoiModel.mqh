//+------------------------------------------------------------------+
//| AKapex_PoiModel.mqh                                              |
//| Pure domain model for POIs. No UI or trading dependencies.       |
//+------------------------------------------------------------------+
#ifndef AKAPEX_POI_MODEL_MQH
#define AKAPEX_POI_MODEL_MQH

enum ENUM_AKAPEX_DIRECTION
  {
   AKAPEX_DIRECTION_BULLISH = 0,
   AKAPEX_DIRECTION_BEARISH = 1,
   AKAPEX_DIRECTION_NEUTRAL = 2,
   AKAPEX_DIRECTION_MIXED   = 3
  };

enum ENUM_AKAPEX_POI_STATUS
  {
   AKAPEX_POI_STATUS_DISCOVERED = 0,
   AKAPEX_POI_STATUS_ACTIVE     = 1,
   AKAPEX_POI_STATUS_TOUCHED    = 2,
   AKAPEX_POI_STATUS_MITIGATED  = 3,
   AKAPEX_POI_STATUS_INVALIDATED= 4,
   AKAPEX_POI_STATUS_EXPIRED    = 5,
   AKAPEX_POI_STATUS_ARCHIVED   = 6
  };

enum ENUM_AKAPEX_POI_TYPE
  {
   AKAPEX_POI_TYPE_ORDER_BLOCK = 0,
   AKAPEX_POI_TYPE_FVG = 1,
   AKAPEX_POI_TYPE_BREAKER_BLOCK = 2,
   AKAPEX_POI_TYPE_MITIGATION_BLOCK = 3,
   AKAPEX_POI_TYPE_LIQUIDITY_ZONE = 4,
   AKAPEX_POI_TYPE_EQUAL_HIGH = 5,
   AKAPEX_POI_TYPE_EQUAL_LOW = 6,
   AKAPEX_POI_TYPE_SWING_HIGH = 7,
   AKAPEX_POI_TYPE_SWING_LOW = 8
  };

struct AKapexPoi
  {
   long                    id;
   long                    parentId;
   string                  symbol;
   ENUM_TIMEFRAMES         timeframe;
   ENUM_AKAPEX_POI_TYPE    type;
   datetime                timeStart;
   datetime                timeEnd;
   double                  priceHigh;
   double                  priceLow;
   ENUM_AKAPEX_DIRECTION   direction;
   ENUM_AKAPEX_POI_STATUS  status;
   bool                    isDemoData;

   void Reset()
     {
      id=0;
      parentId=0;
      symbol="";
      timeframe=PERIOD_CURRENT;
      type=AKAPEX_POI_TYPE_ORDER_BLOCK;
      timeStart=0;
      timeEnd=0;
      priceHigh=0.0;
      priceLow=0.0;
      direction=AKAPEX_DIRECTION_NEUTRAL;
      status=AKAPEX_POI_STATUS_DISCOVERED;
      isDemoData=false;
     }

   double Midpoint() const
     {
      return((priceHigh+priceLow)*0.5);
     }
  };

string AKapexDirectionText(const ENUM_AKAPEX_DIRECTION direction)
  {
   switch(direction)
     {
      case AKAPEX_DIRECTION_BULLISH: return("BULLISH");
      case AKAPEX_DIRECTION_BEARISH: return("BEARISH");
      case AKAPEX_DIRECTION_MIXED:   return("MIXED");
      default:                       return("NEUTRAL");
     }
  }

string AKapexPoiStatusText(const ENUM_AKAPEX_POI_STATUS status)
  {
   switch(status)
     {
      case AKAPEX_POI_STATUS_ACTIVE:      return("ACTIVE");
      case AKAPEX_POI_STATUS_TOUCHED:     return("TOUCHED");
      case AKAPEX_POI_STATUS_MITIGATED:   return("MITIGATED");
      case AKAPEX_POI_STATUS_INVALIDATED: return("INVALIDATED");
      case AKAPEX_POI_STATUS_EXPIRED:     return("EXPIRED");
      case AKAPEX_POI_STATUS_ARCHIVED:    return("ARCHIVED");
      default:                            return("DISCOVERED");
     }
  }

string AKapexPoiTypeText(const ENUM_AKAPEX_POI_TYPE type)
  {
   switch(type)
     {
      case AKAPEX_POI_TYPE_FVG:               return("FVG");
      case AKAPEX_POI_TYPE_BREAKER_BLOCK:     return("BREAKER");
      case AKAPEX_POI_TYPE_MITIGATION_BLOCK:  return("MITIGATION");
      case AKAPEX_POI_TYPE_LIQUIDITY_ZONE:    return("LIQUIDITY");
      case AKAPEX_POI_TYPE_EQUAL_HIGH:        return("EQUAL HIGH");
      case AKAPEX_POI_TYPE_EQUAL_LOW:         return("EQUAL LOW");
      case AKAPEX_POI_TYPE_SWING_HIGH:        return("SWING HIGH");
      case AKAPEX_POI_TYPE_SWING_LOW:         return("SWING LOW");
      default:                                return("ORDER BLOCK");
     }
  }

//+------------------------------------------------------------------+
//| Local timeframe label for domain/UI consumers.                   |
//+------------------------------------------------------------------+
string AKapexPoiTimeframeText(const ENUM_TIMEFRAMES timeframe)
  {
   string text=EnumToString(timeframe);
   if(StringFind(text,"PERIOD_",0)==0)
      text=StringSubstr(text,7);
   return(text);
  }

#endif // AKAPEX_POI_MODEL_MQH
//+------------------------------------------------------------------+
