//+------------------------------------------------------------------+
//|                         Premium_Algo_Liquidity_Keys.mq5          |
//|                   Copyright 2026, TheGhostMachine Premium        |
//|                  https://github.com/raphaelhim123-stack          |
//|                                                                  |
//| FULL REAL DOWNLOAD LINK:                                         |
//| https://github.com/raphaelhim123-stack/Premium_Algo_Liquidity_Keys |
//|                                                                  |
//| 100% → PREMIUM                                                   |
//| PrevHigh + PrevLow Pin Point Liquidity Keys                      |
//| Full Premium Algo Calculations (EQ + Fib Premium Levels)         |
//| 100% Clean & Working on XAUUSD                                   |
//+------------------------------------------------------------------+
#property copyright "TheGhostMachine Premium Algo"
#property link      "https://github.com/raphaelhim123-stack/Premium_Algo_Liquidity_Keys"
#property version   "2.00"
#property description "PREMIUM Algo Liquidity Keys v2.00 - 100% Clean XAUUSD | PrevHigh/PrevLow Pin Points + Full Premium Calculations"
#property indicator_chart_window
#property indicator_buffers 5
#property indicator_plots   5

//--- plot PrevHigh
#property indicator_label1  "PrevHigh Liquidity Key"
#property indicator_type1   DRAW_LINE
#property indicator_color1  clrRed
#property indicator_style1  STYLE_SOLID
#property indicator_width1  2

//--- plot PrevLow
#property indicator_label2  "PrevLow Liquidity Key"
#property indicator_type2   DRAW_LINE
#property indicator_color2  clrLime
#property indicator_style2  STYLE_SOLID
#property indicator_width2  2

//--- plot EQ (50%)
#property indicator_label3  "EQ 50% Premium/Discount"
#property indicator_type3   DRAW_LINE
#property indicator_color3  clrGold
#property indicator_style3  STYLE_DOT
#property indicator_width3  1

//--- plot Premium 0.618
#property indicator_label4  "Premium 0.618"
#property indicator_type4   DRAW_LINE
#property indicator_color4  clrOrangeRed
#property indicator_style4  STYLE_DASH
#property indicator_width4  1

//--- plot Discount 0.382
#property indicator_label5  "Discount 0.382"
#property indicator_type5   DRAW_LINE
#property indicator_color5  clrDodgerBlue
#property indicator_style5  STYLE_DASH
#property indicator_width5  1

//--- inputs
input bool   InpShowLabels     = true;     // Show Pin Point Labels
input bool   InpShowComment    = true;     // Show Premium Panel
input bool   InpShowFibLevels  = true;     // Show 0.618 / 0.382 Premium Levels
input int    InpLabelFontSize  = 9;
input color  InpColorPH        = clrRed;
input color  InpColorPL        = clrLime;
input color  InpColorEQ        = clrGold;

//--- buffers
double PrevHighBuffer[];
double PrevLowBuffer[];
double EqBuffer[];
double Premium618Buffer[];
double Discount382Buffer[];

//--- cached levels
double g_prevHigh = 0.0;
double g_prevLow  = 0.0;
double g_eq       = 0.0;
double g_range    = 0.0;
double g_p618     = 0.0;
double g_d382     = 0.0;

//+------------------------------------------------------------------+
int OnInit()
{
   SetIndexBuffer(0, PrevHighBuffer,     INDICATOR_DATA);
   SetIndexBuffer(1, PrevLowBuffer,      INDICATOR_DATA);
   SetIndexBuffer(2, EqBuffer,           INDICATOR_DATA);
   SetIndexBuffer(3, Premium618Buffer,   INDICATOR_DATA);
   SetIndexBuffer(4, Discount382Buffer,  INDICATOR_DATA);

   for(int i=0; i<5; i++)
   {
      PlotIndexSetInteger(i, PLOT_DRAW_BEGIN, 0);
      PlotIndexSetDouble(i, PLOT_EMPTY_VALUE, 0.0);
   }

   IndicatorSetString(INDICATOR_SHORTNAME, "Premium Algo Liquidity Keys v2.00");
   IndicatorSetInteger(INDICATOR_DIGITS, _Digits);

   if(StringFind(_Symbol, "XAU") < 0 && StringFind(_Symbol, "GOLD") < 0)
      Print("Premium Algo v2.00 → Optimized for XAUUSD | Current: ", _Symbol);

   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
int OnCalculate(const int rates_total,
                const int prev_calculated,
                const datetime &time[],
                const double &open[],
                const double &high[],
                const double &low[],
                const double &close[],
                const long &tick_volume[],
                const long &volume[],
                const int &spread[])
{
   if(rates_total < 1) return(0);

   //--- Clean Prev Day High / Low
   double prevHigh = iHigh(_Symbol, PERIOD_D1, 1);
   double prevLow  = iLow(_Symbol, PERIOD_D1, 1);

   //--- Safety guard (weekend / bad data / first load)
   if(prevHigh <= prevLow || prevHigh <= 1.0 || prevLow <= 1.0)
   {
      if(g_prevHigh > 0.0 && g_prevLow > 0.0)
      {
         prevHigh = g_prevHigh;
         prevLow  = g_prevLow;
      }
      else return(rates_total);
   }

   //--- Core levels
   g_prevHigh = prevHigh;
   g_prevLow  = prevLow;
   g_range    = prevHigh - prevLow;
   g_eq       = prevLow + g_range * 0.50;          // Equilibrium
   g_p618     = prevLow + g_range * 0.618;         // Premium 0.618
   g_d382     = prevLow + g_range * 0.382;         // Discount 0.382

   //--- Fill buffers
   int start = (prev_calculated > 0) ? prev_calculated - 1 : 0;
   for(int i = start; i < rates_total; i++)
   {
      PrevHighBuffer[i]    = g_prevHigh;
      PrevLowBuffer[i]     = g_prevLow;
      EqBuffer[i]          = g_eq;

      if(InpShowFibLevels)
      {
         Premium618Buffer[i]  = g_p618;
         Discount382Buffer[i] = g_d382;
      }
      else
      {
         Premium618Buffer[i]  = EMPTY_VALUE;
         Discount382Buffer[i] = EMPTY_VALUE;
      }
   }

   //--- Pin Point Labels
   if(InpShowLabels)
   {
      DrawPin("PH",  g_prevHigh, "PrevHigh Liquidity Key  " + DoubleToString(g_prevHigh, _Digits), InpColorPH);
      DrawPin("PL",  g_prevLow,  "PrevLow Liquidity Key   " + DoubleToString(g_prevLow,  _Digits), InpColorPL);
      DrawPin("EQ",  g_eq,       "EQ 50% Premium/Discount " + DoubleToString(g_eq,       _Digits), InpColorEQ);

      if(InpShowFibLevels)
      {
         DrawPin("P618", g_p618, "Premium 0.618  " + DoubleToString(g_p618, _Digits), clrOrangeRed);
         DrawPin("D382", g_d382, "Discount 0.382 " + DoubleToString(g_d382, _Digits), clrDodgerBlue);
      }
   }

   //--- Full Premium Panel
   if(InpShowComment)
   {
      string status = "";
      double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);

      if(bid > g_eq)       status = "IN PREMIUM ZONE";
      else if(bid < g_eq)  status = "IN DISCOUNT ZONE";
      else                 status = "AT EQUILIBRIUM";

      string panel = "";
      panel += "╔════════════════════════════════════════════╗\n";
      panel += "║     PREMIUM ALGO LIQUIDITY KEYS v2.00      ║\n";
      panel += "║              100% → PREMIUM                ║\n";
      panel += "╠════════════════════════════════════════════╣\n";
      panel += "║ Symbol        : " + _Symbol + "\n";
      panel += "║ PrevHigh Pin  : " + DoubleToString(g_prevHigh, _Digits) + "\n";
      panel += "║ PrevLow  Pin  : " + DoubleToString(g_prevLow,  _Digits) + "\n";
      panel += "║ Range         : " + DoubleToString(g_range,    _Digits) + "\n";
      panel += "║ Equilibrium   : " + DoubleToString(g_eq,       _Digits) + "\n";
      panel += "║ Premium 0.618 : " + DoubleToString(g_p618,     _Digits) + "\n";
      panel += "║ Discount 0.382: " + DoubleToString(g_d382,     _Digits) + "\n";
      panel += "╠════════════════════════════════════════════╣\n";
      panel += "║ Status        : " + status + "\n";
      panel += "║ Current Bid   : " + DoubleToString(bid, _Digits) + "\n";
      panel += "╠════════════════════════════════════════════╣\n";
      panel += "║ Full Real Download:                        ║\n";
      panel += "║ https://github.com/raphaelhim123-stack/Premium_Algo_Liquidity_Keys ║\n";
      panel += "╚════════════════════════════════════════════╝";
      Comment(panel);
   }

   return(rates_total);
}

//+------------------------------------------------------------------+
void DrawPin(const string id, const double price, const string text, const color clr)
{
   string name = "PremiumKey_" + id;
   if(ObjectFind(0, name) < 0)
   {
      ObjectCreate(0, name, OBJ_TEXT, 0, 0, 0);
      ObjectSetInteger(0, name, OBJPROP_COLOR, clr);
      ObjectSetInteger(0, name, OBJPROP_FONTSIZE, InpLabelFontSize);
      ObjectSetString(0, name, OBJPROP_FONT, "Consolas");
      ObjectSetInteger(0, name, OBJPROP_ANCHOR, ANCHOR_LEFT);
      ObjectSetInteger(0, name, OBJPROP_SELECTABLE, false);
      ObjectSetInteger(0, name, OBJPROP_HIDDEN, true);
   }
   ObjectSetInteger(0, name, OBJPROP_TIME, TimeCurrent() + PeriodSeconds()*3);
   ObjectSetDouble(0, name, OBJPROP_PRICE, price);
   ObjectSetString(0, name, OBJPROP_TEXT, "  " + text);
}

//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
   Comment("");
   ObjectsDeleteAll(0, "PremiumKey_");
}
//+------------------------------------------------------------------+
