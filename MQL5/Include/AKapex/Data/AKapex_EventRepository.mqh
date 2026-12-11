//+------------------------------------------------------------------+
//| AKapex_EventRepository.mqh                                       |
//| In-memory demo event repository linked to sample POIs.            |
//+------------------------------------------------------------------+
#ifndef AKAPEX_EVENT_REPOSITORY_MQH
#define AKAPEX_EVENT_REPOSITORY_MQH

#include <AKapex/Domain/AKapex_EventModel.mqh>

class CAKapexEventRepository
  {
private:
   AKapexEvent       m_events[];

public:
                     CAKapexEventRepository();
   void              Clear();
   int               Count();
   bool              AddEvent(const AKapexEvent &event);
   int               CopyAll(AKapexEvent &out[]);
   void              LoadDemoEvents(const string symbol,
                                    const ENUM_TIMEFRAMES timeframe,
                                    const datetime anchorTime);
  };

//+------------------------------------------------------------------+
CAKapexEventRepository::CAKapexEventRepository()
  {
   ArrayResize(m_events,0);
  }

//+------------------------------------------------------------------+
void CAKapexEventRepository::Clear()
  {
   ArrayResize(m_events,0);
  }

//+------------------------------------------------------------------+
int CAKapexEventRepository::Count()
  {
   return(ArraySize(m_events));
  }

//+------------------------------------------------------------------+
bool CAKapexEventRepository::AddEvent(const AKapexEvent &event)
  {
   if(event.id<=0)
      return(false);

   const int index=ArraySize(m_events);
   ArrayResize(m_events,index+1);
   m_events[index]=event;
   return(true);
  }

//+------------------------------------------------------------------+
int CAKapexEventRepository::CopyAll(AKapexEvent &out[])
  {
   const int total=ArraySize(m_events);
   ArrayResize(out,total);
   for(int i=0; i<total; i++)
      out[i]=m_events[i];
   return(total);
  }

//+------------------------------------------------------------------+
void CAKapexEventRepository::LoadDemoEvents(const string symbol,
                                             const ENUM_TIMEFRAMES timeframe,
                                             const datetime anchorTime)
  {
   Clear();

   for(int i=0; i<3; i++)
     {
      AKapexEvent event;
      event.Reset();
      event.id=i+1;
      event.symbol=symbol;
      event.timeframe=timeframe;
      event.timestamp=anchorTime-(datetime)((3-i)*3600);
      event.isDemoData=true;

      if(i==0)
        {
         event.linkedPoiId=3;
         event.category="session";
         event.title="London open";
         event.detail="Session transition sample";
        }
      else if(i==1)
        {
         event.linkedPoiId=5;
         event.category="liquidity";
         event.title="Liquidity sweep";
         event.detail="Liquidity event sample";
        }
      else
        {
         event.linkedPoiId=6;
         event.category="structure";
         event.title="Structure shift";
         event.detail="Structure event sample";
        }

      AddEvent(event);
     }
  }

#endif // AKAPEX_EVENT_REPOSITORY_MQH
//+------------------------------------------------------------------+
