//+------------------------------------------------------------------+
//| AKapex_ObjectRegistry.mqh                                          |
//| Owns the AKAPEX namespace for one chart and removes only objects    |
//| that carry this instance's prefix.                                |
//+------------------------------------------------------------------+
#ifndef AKAPEX_OBJECT_REGISTRY_MQH
#define AKAPEX_OBJECT_REGISTRY_MQH

class CAKapexObjectRegistry
  {
private:
   long              m_chartId;
   string            m_prefix;
   string            m_names[];

   int               IndexOf(const string name);

public:
                     CAKapexObjectRegistry();
   bool              Init(const long chartId,const string prefix);
   string            MakeName(const string suffix);
   bool              Register(const string name);
   bool              Unregister(const string name);
   bool              Owns(const string name);
   bool              DeleteObject(const string name);
   void              DeleteAll();
   void              PurgeOrphans();
   int               Count();
   string            Prefix();
   long              ChartId();
  };

//+------------------------------------------------------------------+
CAKapexObjectRegistry::CAKapexObjectRegistry()
  {
   m_chartId=0;
   m_prefix="";
   ArrayResize(m_names,0);
  }

//+------------------------------------------------------------------+
bool CAKapexObjectRegistry::Init(const long chartId,const string prefix)
  {
   if(chartId==0 || prefix=="")
      return(false);

   m_chartId=chartId;
   m_prefix=prefix;
   ArrayResize(m_names,0);
   return(true);
  }

//+------------------------------------------------------------------+
string CAKapexObjectRegistry::MakeName(const string suffix)
  {
   return(m_prefix+suffix);
  }

//+------------------------------------------------------------------+
int CAKapexObjectRegistry::IndexOf(const string name)
  {
   const int total=ArraySize(m_names);
   for(int i=0; i<total; i++)
     {
      if(m_names[i]==name)
         return(i);
     }
   return(-1);
  }

//+------------------------------------------------------------------+
bool CAKapexObjectRegistry::Register(const string name)
  {
   if(name=="")
      return(false);
   if(IndexOf(name)>=0)
      return(true);

   const int index=ArraySize(m_names);
   ArrayResize(m_names,index+1);
   m_names[index]=name;
   return(true);
  }

//+------------------------------------------------------------------+
bool CAKapexObjectRegistry::Unregister(const string name)
  {
   const int index=IndexOf(name);
   if(index<0)
      return(false);

   const int last=ArraySize(m_names)-1;
   for(int i=index; i<last; i++)
      m_names[i]=m_names[i+1];
   ArrayResize(m_names,last);
   return(true);
  }

//+------------------------------------------------------------------+
bool CAKapexObjectRegistry::Owns(const string name)
  {
   return(IndexOf(name)>=0);
  }

//+------------------------------------------------------------------+
bool CAKapexObjectRegistry::DeleteObject(const string name)
  {
   if(!Owns(name))
      return(false);

   if(ObjectFind(m_chartId,name)>=0)
      ObjectDelete(m_chartId,name);
   Unregister(name);
   return(true);
  }

//+------------------------------------------------------------------+
void CAKapexObjectRegistry::DeleteAll()
  {
   for(int i=ArraySize(m_names)-1; i>=0; i--)
     {
      if(ObjectFind(m_chartId,m_names[i])>=0)
         ObjectDelete(m_chartId,m_names[i]);
     }
   ArrayResize(m_names,0);
  }

//+------------------------------------------------------------------+
//| Remove stale objects from a previous attach/crash that used the  |
//| same chart-specific prefix. This is a filtered sweep, not a      |
//| blanket chart cleanup.                                           |
//+------------------------------------------------------------------+
void CAKapexObjectRegistry::PurgeOrphans()
  {
   const int total=ObjectsTotal(m_chartId,-1);
   for(int i=total-1; i>=0; i--)
     {
      const string name=ObjectName(m_chartId,i,-1);
      if(StringFind(name,m_prefix,0)==0 ||
         StringFind(name,"AKAPEX_DS_",0)==0 ||
         StringFind(name,"APEX_DS_",0)==0)
         ObjectDelete(m_chartId,name);
     }
  }

//+------------------------------------------------------------------+
int CAKapexObjectRegistry::Count()
  {
   return(ArraySize(m_names));
  }

//+------------------------------------------------------------------+
string CAKapexObjectRegistry::Prefix()
  {
   return(m_prefix);
  }

//+------------------------------------------------------------------+
long CAKapexObjectRegistry::ChartId()
  {
   return(m_chartId);
  }

#endif // AKAPEX_OBJECT_REGISTRY_MQH
//+------------------------------------------------------------------+
