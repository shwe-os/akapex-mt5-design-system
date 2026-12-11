//+------------------------------------------------------------------+
//| AKapex_Theme.mqh                                                   |
//| Semantic color tokens. Names are identical in both themes.       |
//+------------------------------------------------------------------+
#ifndef AKAPEX_THEME_MQH
#define AKAPEX_THEME_MQH

#include <AKapex/DesignSystem/Core/AKapex_Types.mqh>

//--- All colors are semantic. Do not use raw colors in UI code.
struct AKapexTheme
  {
   color appBg;
   color panelBg;
   color panelBgAlt;
   color border;
   color borderStrong;

   color textPrimary;
   color textSecondary;
   color textMuted;

   color accent;
   color success;
   color warning;
   color error;
   color info;

   //--- Reserved for market direction only.
   color bull;
   color bear;

   color buttonBg;
   color buttonBgActive;
   color buttonText;
   color buttonTextActive;

   color tabBg;
   color tabActiveBg;
   color tabText;
   color tabActiveText;

   //--- Chart-anchored demo zones (time/price objects).
   color zoneBull;
   color zoneBear;
   color zoneNeutral;

   //--- POI lifecycle states.
   color poiTouched;
   color poiMitigated;
   color poiInvalidated;
  };

//+------------------------------------------------------------------+
//| Dark terminal theme.                                             |
//+------------------------------------------------------------------+
void AKapexThemeDark(AKapexTheme &theme)
  {
   theme.appBg            = C'16,18,22';
   theme.panelBg          = C'24,27,33';
   theme.panelBgAlt       = C'31,35,42';
   theme.border           = C'48,54,64';
   theme.borderStrong     = C'72,81,95';

   theme.textPrimary      = C'231,235,241';
   theme.textSecondary    = C'163,172,184';
   theme.textMuted        = C'116,126,140';

   theme.accent           = C'79,140,230';
   theme.success          = C'58,180,118';
   theme.warning          = C'226,167,66';
   theme.error            = C'224,92,92';
   theme.info             = C'86,156,214';

   theme.bull             = C'44,166,110';
   theme.bear             = C'222,104,104';

   theme.buttonBg         = C'37,42,51';
   theme.buttonBgActive   = C'50,57,69';
   theme.buttonText       = C'226,231,238';
   theme.buttonTextActive = C'255,255,255';

   theme.tabBg            = C'24,27,33';
   theme.tabActiveBg      = C'40,46,56';
   theme.tabText          = C'143,153,167';
   theme.tabActiveText    = C'240,244,249';

   theme.zoneBull         = C'20,66,48';
   theme.zoneBear         = C'78,34,36';
   theme.zoneNeutral      = C'34,46,62';

   theme.poiTouched       = C'226,167,66';
   theme.poiMitigated     = C'163,172,184';
   theme.poiInvalidated   = C'116,126,140';
  }

//+------------------------------------------------------------------+
//| Light terminal theme.                                            |
//+------------------------------------------------------------------+
void AKapexThemeLight(AKapexTheme &theme)
  {
   theme.appBg            = C'240,242,246';
   theme.panelBg          = C'252,253,255';
   theme.panelBgAlt       = C'244,246,250';
   theme.border           = C'208,214,223';
   theme.borderStrong     = C'170,180,194';

   theme.textPrimary      = C'30,34,41';
   theme.textSecondary    = C'82,92,106';
   theme.textMuted        = C'124,134,148';

   theme.accent           = C'32,105,196';
   theme.success          = C'31,137,85';
   theme.warning          = C'168,110,14';
   theme.error            = C'188,48,48';
   theme.info             = C'31,116,178';

   theme.bull             = C'20,122,75';
   theme.bear             = C'182,52,52';

   theme.buttonBg         = C'238,241,246';
   theme.buttonBgActive   = C'226,232,240';
   theme.buttonText       = C'38,44,53';
   theme.buttonTextActive = C'20,24,30';

   theme.tabBg            = C'252,253,255';
   theme.tabActiveBg      = C'232,237,244';
   theme.tabText          = C'100,110,124';
   theme.tabActiveText    = C'22,28,36';

   theme.zoneBull         = C'198,229,212';
   theme.zoneBear         = C'241,207,207';
   theme.zoneNeutral      = C'214,222,234';

   theme.poiTouched       = C'168,110,14';
   theme.poiMitigated     = C'82,92,106';
   theme.poiInvalidated   = C'124,134,148';
  }

//+------------------------------------------------------------------+
//| Resolve a theme selection into concrete semantic tokens.         |
//+------------------------------------------------------------------+
void AKapexBuildTheme(const ENUM_AKAPEX_THEME mode,AKapexTheme &theme)
  {
   if(mode==AKAPEX_THEME_LIGHT)
      AKapexThemeLight(theme);
   else
      AKapexThemeDark(theme);
  }

#endif // AKAPEX_THEME_MQH
//+------------------------------------------------------------------+
