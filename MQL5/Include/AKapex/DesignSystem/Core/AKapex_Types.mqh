//+------------------------------------------------------------------+
//| AKapex_Types.mqh                                                   |
//| Shared enums and small conversion helpers for the AKAPEX UI.       |
//+------------------------------------------------------------------+
#ifndef AKAPEX_TYPES_MQH
#define AKAPEX_TYPES_MQH

//--- Visual theme selection.
enum ENUM_AKAPEX_THEME
  {
   AKAPEX_THEME_DARK = 0,
   AKAPEX_THEME_LIGHT = 1
  };

//--- Top-level panel tabs.
enum ENUM_AKAPEX_TAB
  {
   AKAPEX_TAB_OVERVIEW = 0,
   AKAPEX_TAB_ATLAS = 1,
   AKAPEX_TAB_EVENTS = 2,
   AKAPEX_TAB_STRATEGY = 3,
   AKAPEX_TAB_RISK = 4,
   AKAPEX_TAB_SETTINGS = 5
  };

//+------------------------------------------------------------------+
//| Human-readable labels.                                           |
//+------------------------------------------------------------------+
string AKapexThemeName(const ENUM_AKAPEX_THEME theme)
  {
   return(theme==AKAPEX_THEME_LIGHT ? "LIGHT" : "DARK");
  }

string AKapexTabName(const ENUM_AKAPEX_TAB tab)
  {
   switch(tab)
     {
      case AKAPEX_TAB_ATLAS:  return("Atlas");
      case AKAPEX_TAB_EVENTS: return("Events");
      case AKAPEX_TAB_SETTINGS: return("Settings");
      default:              return("Overview");
     }
  }

//+------------------------------------------------------------------+
//| "PERIOD_H1" -> "H1". Keeps the UI free of terminal enum noise.  |
//+------------------------------------------------------------------+
string AKapexTimeframeName(const ENUM_TIMEFRAMES timeframe)
  {
   string name=EnumToString(timeframe);
   if(StringFind(name,"PERIOD_",0)==0)
      name=StringSubstr(name,7);
   return(name);
  }

//+------------------------------------------------------------------+
//| Clamp helpers avoid repeated casts in layout calculations.       |
//+------------------------------------------------------------------+
int AKapexClampInt(const int value,const int minimum,const int maximum)
  {
   if(value<minimum) return(minimum);
   if(value>maximum) return(maximum);
   return(value);
  }

double AKapexClampDouble(const double value,const double minimum,const double maximum)
  {
   if(value<minimum) return(minimum);
   if(value>maximum) return(maximum);
   return(value);
  }

#endif // AKAPEX_TYPES_MQH
//+------------------------------------------------------------------+
