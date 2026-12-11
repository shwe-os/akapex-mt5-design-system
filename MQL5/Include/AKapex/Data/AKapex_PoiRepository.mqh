//+------------------------------------------------------------------+
//| AKapex_PoiRepository.mqh                                         |
//| In-memory POI repository and explicit demo-data provider.         |
//+------------------------------------------------------------------+
#ifndef AKAPEX_POI_REPOSITORY_MQH
#define AKAPEX_POI_REPOSITORY_MQH

#include <AKapex/Domain/AKapex_PoiModel.mqh>

class CAKapexPoiRepository
  {
private:
   AKapexPoi         m_pois[];

public:
                     CAKapexPoiRepository();
   void              Clear();
   int               Count();
   bool              AddPoi(const AKapexPoi &poi);
   bool              GetPoiById(const long id,AKapexPoi &out);
   int               CopyAll(AKapexPoi &out[]);
   void              ReplaceAll(const AKapexPoi &pois[],const int count);
   int               CopyFilteredPois(AKapexPoi &out[],
                                      const string filterSymbol="",
                                      const ENUM_TIMEFRAMES filterTimeframe=PERIOD_CURRENT,
                                      const int filterDirection=-1,
                                      const int filterStatus=-1);
   void              LoadDemoPois(const string symbol,
                                  const ENUM_TIMEFRAMES chartPeriod,
                                  const datetime startTime,
                                  const datetime endTime,
                                  const double priceLow,
                                  const double priceHigh);
  };

//+------------------------------------------------------------------+
CAKapexPoiRepository::CAKapexPoiRepository()
  {
   ArrayResize(m_pois,0);
  }

//+------------------------------------------------------------------+
void CAKapexPoiRepository::Clear()
  {
   ArrayResize(m_pois,0);
  }

//+------------------------------------------------------------------+
int CAKapexPoiRepository::Count()
  {
   return(ArraySize(m_pois));
  }

//+------------------------------------------------------------------+
bool CAKapexPoiRepository::AddPoi(const AKapexPoi &poi)
  {
   if(poi.id<=0)
      return(false);

   const int index=ArraySize(m_pois);
   ArrayResize(m_pois,index+1);
   m_pois[index]=poi;
   return(true);
  }

//+------------------------------------------------------------------+
bool CAKapexPoiRepository::GetPoiById(const long id,AKapexPoi &out)
  {
   out.Reset();
   const int total=ArraySize(m_pois);
   for(int i=0; i<total; i++)
     {
      if(m_pois[i].id==id)
        {
         out=m_pois[i];
         return(true);
        }
     }
   return(false);
  }

//+------------------------------------------------------------------+
int CAKapexPoiRepository::CopyAll(AKapexPoi &out[])
  {
   const int total=ArraySize(m_pois);
   ArrayResize(out,total);
   for(int i=0; i<total; i++)
      out[i]=m_pois[i];
   return(total);
  }

//+------------------------------------------------------------------+
void CAKapexPoiRepository::ReplaceAll(const AKapexPoi &pois[],const int count)
  {
   ArrayResize(m_pois,MathMax(0,count));
   for(int i=0; i<count; i++)
      m_pois[i]=pois[i];
  }

//+------------------------------------------------------------------+
int CAKapexPoiRepository::CopyFilteredPois(AKapexPoi &out[],
                                           const string filterSymbol,
                                           const ENUM_TIMEFRAMES filterTimeframe,
                                           const int filterDirection,
                                           const int filterStatus)
  {
   ArrayResize(out,0);
   const int total=ArraySize(m_pois);
   int found=0;

   for(int i=0; i<total; i++)
     {
      const AKapexPoi poi=m_pois[i];
      if(filterSymbol!="" && poi.symbol!=filterSymbol)
         continue;
      if(filterTimeframe!=PERIOD_CURRENT && poi.timeframe!=filterTimeframe)
         continue;
      if(filterDirection>=0 && (int)poi.direction!=filterDirection)
         continue;
      if(filterStatus>=0 && (int)poi.status!=filterStatus)
         continue;

      ArrayResize(out,found+1);
      out[found]=poi;
      found++;
     }

   return(found);
  }

//+------------------------------------------------------------------+
//| Explicit demo provider. Demo data is always tagged.              |
//+------------------------------------------------------------------+
void CAKapexPoiRepository::LoadDemoPois(const string symbol,
                                        const ENUM_TIMEFRAMES chartPeriod,
                                        const datetime startTime,
                                        const datetime endTime,
                                        const double priceLow,
                                        const double priceHigh)
  {
   Clear();

   ENUM_TIMEFRAMES timeframes[9]=
     {
      PERIOD_M1,PERIOD_M5,PERIOD_M15,PERIOD_M30,PERIOD_H1,
      PERIOD_H4,PERIOD_D1,PERIOD_W1,PERIOD_MN1
     };

   ENUM_AKAPEX_POI_TYPE types[9]=
     {
      AKAPEX_POI_TYPE_ORDER_BLOCK,
      AKAPEX_POI_TYPE_FVG,
      AKAPEX_POI_TYPE_BREAKER_BLOCK,
      AKAPEX_POI_TYPE_MITIGATION_BLOCK,
      AKAPEX_POI_TYPE_LIQUIDITY_ZONE,
      AKAPEX_POI_TYPE_ORDER_BLOCK,
      AKAPEX_POI_TYPE_FVG,
      AKAPEX_POI_TYPE_SWING_HIGH,
      AKAPEX_POI_TYPE_SWING_LOW
     };

   ENUM_AKAPEX_DIRECTION directions[9]=
     {
      AKAPEX_DIRECTION_BULLISH,
      AKAPEX_DIRECTION_BEARISH,
      AKAPEX_DIRECTION_NEUTRAL,
      AKAPEX_DIRECTION_MIXED,
      AKAPEX_DIRECTION_BULLISH,
      AKAPEX_DIRECTION_BEARISH,
      AKAPEX_DIRECTION_NEUTRAL,
      AKAPEX_DIRECTION_BULLISH,
      AKAPEX_DIRECTION_BEARISH
     };

   datetime t1=startTime;
   datetime t2=endTime;
   if(t2<=t1)
      t2=t1+(datetime)(9*PeriodSeconds(chartPeriod));

   double low=priceLow;
   double high=priceHigh;
   if(high<=low)
     {
      low=1.0;
      high=1.01;
     }

   const double step=(high-low)/10.0;
   const double halfBand=step*0.32;

   for(int i=0; i<9; i++)
     {
      AKapexPoi poi;
      poi.Reset();
      poi.id=i+1;
      poi.parentId=0;
      if(timeframes[i]==PERIOD_M15)
         poi.parentId=5;   // H1
      else if(timeframes[i]==PERIOD_H1)
         poi.parentId=6;   // H4

      poi.symbol=symbol;
      poi.timeframe=timeframes[i];
      poi.type=types[i];
      poi.timeStart=t1;
      poi.timeEnd=t2;
      const double center=low+(step*(i+1));
      poi.priceLow=center-halfBand;
      poi.priceHigh=center+halfBand;
      poi.direction=directions[i];
      if(timeframes[i]==chartPeriod)
         poi.status=AKAPEX_POI_STATUS_ACTIVE;
      else if(i%4==0)
         poi.status=AKAPEX_POI_STATUS_TOUCHED;
      else
         poi.status=AKAPEX_POI_STATUS_DISCOVERED;
      poi.isDemoData=true;
      AddPoi(poi);
     }
  }

#endif // AKAPEX_POI_REPOSITORY_MQH
//+------------------------------------------------------------------+
