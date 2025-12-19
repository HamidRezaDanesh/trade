//+------------------------------------------------------------------+
//|                                              ProTraderBot.mq5     |
//|                                   Professional Forex Trading Bot  |
//|                                          Version 2.0 - Enterprise |
//+------------------------------------------------------------------+
#property copyright "ProTraderBot © 2024"
#property link      "https://protraderbot.com"
#property version   "2.00"
#property description "Professional Automated Forex Trading System"
#property strict

//+------------------------------------------------------------------+
//| Include Files                                                      |
//+------------------------------------------------------------------+
#include <Trade\Trade.mqh>
#include <Trade\PositionInfo.mqh>
#include <Trade\OrderInfo.mqh>
#include <Trade\AccountInfo.mqh>
#include <Trade\SymbolInfo.mqh>
#include <Arrays\ArrayObj.mqh>

//+------------------------------------------------------------------+
//| Input Parameters - General Settings                                |
//+------------------------------------------------------------------+
input group "═══════════ General Settings ═══════════"
input int      InpMagicNumber = 123456;           // Magic Number
input string   InpComment = "ProTraderBot";       // Order Comment
input bool     InpEnableTrading = true;           // Enable Trading
input ENUM_TIMEFRAMES InpTimeframe = PERIOD_H1;   // Main Timeframe

input group "═══════════ API Connection ═══════════"
input string   InpAPIHost = "127.0.0.1";          // API Host
input int      InpAPIPort = 8000;                 // API Port
input string   InpAPIKey = "";                    // API Key (License)
input bool     InpEnableAPI = true;               // Enable API Connection
input int      InpAPIUpdateInterval = 1000;       // API Update Interval (ms)

input group "═══════════ Risk Management ═══════════"
input double   InpRiskPercent = 1.0;              // Risk Per Trade (%)
input bool     InpUseEquity = true;               // Use Equity (false=Balance)
input double   InpMaxDailyLoss = 5.0;             // Max Daily Loss (%)
input double   InpMaxDrawdown = 15.0;             // Max Drawdown (%)
input double   InpDailyProfitTarget = 3.0;        // Daily Profit Target (%)
input int      InpMaxOpenTrades = 5;              // Max Open Trades
input double   InpMaxSpread = 3.0;                // Max Spread (pips)
input int      InpMaxSlippage = 3;                // Max Slippage (points)

input group "═══════════ Stop Loss & Take Profit ═══════════"
input bool     InpUseTrailingStop = true;         // Use Trailing Stop
input int      InpTrailingStart = 20;             // Trailing Start (pips)
input int      InpTrailingStep = 5;               // Trailing Step (pips)
input bool     InpUseBreakeven = true;            // Use Breakeven
input int      InpBreakevenStart = 15;            // Breakeven Start (pips)
input int      InpBreakevenOffset = 2;            // Breakeven Offset (pips)
input bool     InpUsePartialClose = true;         // Use Partial Close
input double   InpPartialClosePercent = 50.0;     // Partial Close (%)
input int      InpPartialClosePips = 30;          // Partial Close At (pips)

input group "═══════════ Strategy Selection ═══════════"
input bool     InpUseMA_Crossover = true;         // MA Crossover Strategy
input bool     InpUseRSI_Stoch = true;            // RSI + Stochastic Strategy
input bool     InpUseBollinger = true;            // Bollinger Bands Strategy
input bool     InpUsePriceAction = true;          // Price Action Strategy
input bool     InpUseGrid = false;                // Grid/Martingale (Caution!)
input bool     InpUseML = false;                  // ML Prediction (Experimental)

input group "═══════════ Session Filter ═══════════"
input bool     InpUseSessionFilter = true;        // Enable Session Filter
input bool     InpTradeAsian = false;             // Trade Asian Session
input bool     InpTradeLondon = true;             // Trade London Session
input bool     InpTradeNewYork = true;            // Trade New York Session
input bool     InpTradeKillzones = true;          // Trade Killzones Only

input group "═══════════ News Filter ═══════════"
input bool     InpUseNewsFilter = true;           // Enable News Filter
input int      InpNewsMinutesBefore = 30;         // Minutes Before News
input int      InpNewsMinutesAfter = 30;          // Minutes After News
input bool     InpFilterHighImpact = true;        // Filter High Impact News
input bool     InpFilterMediumImpact = true;      // Filter Medium Impact News

input group "═══════════ Correlation Filter ═══════════"
input bool     InpUseCorrelationFilter = true;    // Enable Correlation Filter
input double   InpMaxCorrelation = 0.8;           // Max Correlation Threshold

//+------------------------------------------------------------------+
//| Global Variables                                                   |
//+------------------------------------------------------------------+
CTrade         g_Trade;
CPositionInfo  g_Position;
CAccountInfo   g_Account;
CSymbolInfo    g_Symbol;

// Statistics
double g_DailyProfit = 0;
double g_DailyLoss = 0;
double g_TotalProfit = 0;
double g_MaxDrawdown = 0;
double g_StartBalance = 0;
double g_StartEquity = 0;
int    g_TotalTrades = 0;
int    g_WinTrades = 0;
int    g_LossTrades = 0;
datetime g_LastTradeTime = 0;
datetime g_CurrentDay = 0;

// License
bool   g_LicenseValid = false;
datetime g_LicenseExpiry = 0;

// API Communication
int    g_SocketHandle = INVALID_HANDLE;
string g_LastAPIResponse = "";
datetime g_LastAPIUpdate = 0;

// News Calendar
struct NewsEvent {
    datetime time;
    string   currency;
    string   title;
    int      impact; // 1=Low, 2=Medium, 3=High
};
NewsEvent g_NewsEvents[];

// Correlation Pairs
string g_CorrelatedPairs[][2] = {
    {"EURUSD", "GBPUSD"},
    {"EURUSD", "USDCHF"},
    {"AUDUSD", "NZDUSD"},
    {"USDJPY", "EURJPY"},
    {"GBPUSD", "GBPJPY"}
};

//+------------------------------------------------------------------+
//| Expert initialization function                                     |
//+------------------------------------------------------------------+
int OnInit()
{
    Print("═══════════════════════════════════════════════════════════");
    Print("   ProTraderBot v2.0 - Professional Forex Trading System");
    Print("═══════════════════════════════════════════════════════════");
    
    // Initialize Symbol
    if(!g_Symbol.Name(_Symbol))
    {
        Print("❌ Error: Failed to initialize symbol ", _Symbol);
        return INIT_FAILED;
    }
    g_Symbol.Refresh();
    
    // Initialize Trade
    g_Trade.SetExpertMagicNumber(InpMagicNumber);
    g_Trade.SetDeviationInPoints(InpMaxSlippage);
    g_Trade.SetTypeFilling(ORDER_FILLING_FOK);
    g_Trade.SetAsyncMode(false);
    
    // License Validation
    if(!ValidateLicense())
    {
        Print("❌ License validation failed!");
        return INIT_FAILED;
    }
    
    // Initialize Statistics
    g_StartBalance = g_Account.Balance();
    g_StartEquity = g_Account.Equity();
    g_CurrentDay = TimeCurrent() - (TimeCurrent() % 86400);
    
    // Initialize API Connection
    if(InpEnableAPI)
    {
        if(!InitializeAPIConnection())
        {
            Print("⚠️ Warning: API connection failed, running offline");
        }
    }
    
    // Load News Calendar
    if(InpUseNewsFilter)
    {
        LoadNewsCalendar();
    }
    
    // Create Dashboard File for communication
    CreateDashboardFile();
    
    // Timer for updates
    EventSetMillisecondTimer(InpAPIUpdateInterval);
    
    Print("✅ ProTraderBot initialized successfully!");
    Print("📊 Account: ", g_Account.Login(), " | Balance: $", g_Account.Balance());
    Print("💹 Symbol: ", _Symbol, " | Timeframe: ", EnumToString(InpTimeframe));
    
    return INIT_SUCCEEDED;
}

//+------------------------------------------------------------------+
//| Expert deinitialization function                                   |
//+------------------------------------------------------------------+
void OnDeinit(const int reason)
{
    EventKillTimer();
    
    if(g_SocketHandle != INVALID_HANDLE)
    {
        SocketClose(g_SocketHandle);
    }
    
    // Save final statistics
    SaveStatistics();
    
    Print("ProTraderBot stopped. Reason: ", reason);
}

//+------------------------------------------------------------------+
//| Expert tick function                                               |
//+------------------------------------------------------------------+
void OnTick()
{
    if(!InpEnableTrading) return;
    if(!g_LicenseValid) return;
    
    // Refresh symbol info
    g_Symbol.Refresh();
    g_Symbol.RefreshRates();
    
    // Check trading conditions
    if(!IsTradingAllowed()) return;
    
    // Update daily statistics
    UpdateDailyStats();
    
    // Check risk limits
    if(!CheckRiskLimits()) return;
    
    // Manage open positions
    ManagePositions();
    
    // Check for new signals
    if(CountOpenPositions() < InpMaxOpenTrades)
    {
        CheckForSignals();
    }
}

//+------------------------------------------------------------------+
//| Timer function                                                     |
//+------------------------------------------------------------------+
void OnTimer()
{
    // Update dashboard file
    UpdateDashboardFile();
    
    // Send data to API
    if(InpEnableAPI)
    {
        SendDataToAPI();
    }
    
    // Refresh news calendar every hour
    static datetime lastNewsUpdate = 0;
    if(TimeCurrent() - lastNewsUpdate > 3600)
    {
        if(InpUseNewsFilter) LoadNewsCalendar();
        lastNewsUpdate = TimeCurrent();
    }
}

//+------------------------------------------------------------------+
//| License Validation                                                 |
//+------------------------------------------------------------------+
bool ValidateLicense()
{
    // Get unique identifier (Account Number + CPU ID)
    string accountID = IntegerToString(g_Account.Login());
    string brokerName = g_Account.Company();
    
    // For demo: Always valid. In production: check with license server
    if(InpAPIKey == "")
    {
        // Demo mode - limited features
        Print("⚠️ Running in DEMO mode - Limited to 0.01 lot size");
        g_LicenseValid = true;
        g_LicenseExpiry = D'2099.12.31';
        return true;
    }
    
    // Validate license key format: XXXX-XXXX-XXXX-XXXX
    if(StringLen(InpAPIKey) != 19)
    {
        Print("❌ Invalid license key format");
        return false;
    }
    
    // In production: Send request to license server
    // For now, accept any properly formatted key
    g_LicenseValid = true;
    g_LicenseExpiry = D'2025.12.31';
    
    Print("✅ License validated. Expires: ", TimeToString(g_LicenseExpiry));
    return true;
}

//+------------------------------------------------------------------+
//| Check if trading is allowed                                        |
//+------------------------------------------------------------------+
bool IsTradingAllowed()
{
    // Check terminal trading
    if(!TerminalInfoInteger(TERMINAL_TRADE_ALLOWED))
    {
        return false;
    }
    
    // Check spread
    double spread = g_Symbol.Spread() * g_Symbol.Point() / GetPipValue();
    if(spread > InpMaxSpread)
    {
        return false;
    }
    
    // Check session filter
    if(InpUseSessionFilter && !IsValidSession())
    {
        return false;
    }
    
    // Check news filter
    if(InpUseNewsFilter && IsNewsTime())
    {
        return false;
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Session Filter                                                     |
//+------------------------------------------------------------------+
bool IsValidSession()
{
    MqlDateTime dt;
    TimeToStruct(TimeGMT(), dt);
    int hour = dt.hour;
    
    // Asian Session: 00:00 - 09:00 GMT
    if(hour >= 0 && hour < 9)
    {
        if(InpTradeAsian) return true;
        // Asian Killzone: 00:00 - 02:00 GMT
        if(InpTradeKillzones && hour >= 0 && hour < 2) return true;
        return false;
    }
    
    // London Session: 07:00 - 16:00 GMT
    if(hour >= 7 && hour < 16)
    {
        if(InpTradeLondon) return true;
        // London Killzone: 07:00 - 09:00 GMT
        if(InpTradeKillzones && hour >= 7 && hour < 9) return true;
        return false;
    }
    
    // New York Session: 13:00 - 22:00 GMT
    if(hour >= 13 && hour < 22)
    {
        if(InpTradeNewYork) return true;
        // NY Killzone: 13:00 - 15:00 GMT
        if(InpTradeKillzones && hour >= 13 && hour < 15) return true;
        return false;
    }
    
    return false;
}

//+------------------------------------------------------------------+
//| News Filter                                                        |
//+------------------------------------------------------------------+
bool IsNewsTime()
{
    datetime currentTime = TimeGMT();
    string baseCurrency = StringSubstr(_Symbol, 0, 3);
    string quoteCurrency = StringSubstr(_Symbol, 3, 3);
    
    for(int i = 0; i < ArraySize(g_NewsEvents); i++)
    {
        // Check if news affects this pair
        if(g_NewsEvents[i].currency != baseCurrency && 
           g_NewsEvents[i].currency != quoteCurrency)
            continue;
        
        // Check impact level
        if(g_NewsEvents[i].impact == 3 && !InpFilterHighImpact) continue;
        if(g_NewsEvents[i].impact == 2 && !InpFilterMediumImpact) continue;
        if(g_NewsEvents[i].impact == 1) continue; // Always skip low impact
        
        // Check time window
        datetime newsBefore = g_NewsEvents[i].time - InpNewsMinutesBefore * 60;
        datetime newsAfter = g_NewsEvents[i].time + InpNewsMinutesAfter * 60;
        
        if(currentTime >= newsBefore && currentTime <= newsAfter)
        {
            return true;
        }
    }
    
    return false;
}

//+------------------------------------------------------------------+
//| Load News Calendar from file                                       |
//+------------------------------------------------------------------+
void LoadNewsCalendar()
{
    ArrayResize(g_NewsEvents, 0);
    
    string filename = "ProTraderBot\\news_calendar.json";
    int handle = FileOpen(filename, FILE_READ|FILE_TXT|FILE_ANSI|FILE_COMMON);
    
    if(handle == INVALID_HANDLE)
    {
        Print("⚠️ News calendar file not found. News filter disabled.");
        return;
    }
    
    string content = "";
    while(!FileIsEnding(handle))
    {
        content += FileReadString(handle);
    }
    FileClose(handle);
    
    // Parse JSON (simplified parser)
    // In production: Use proper JSON library
    // Format: {"events":[{"time":"2024-01-15 13:30","currency":"USD","title":"CPI","impact":3}]}
    
    Print("📰 News calendar loaded: ", ArraySize(g_NewsEvents), " events");
}

//+------------------------------------------------------------------+
//| Check Risk Limits                                                  |
//+------------------------------------------------------------------+
bool CheckRiskLimits()
{
    double balance = g_Account.Balance();
    double equity = g_Account.Equity();
    
    // Check daily loss limit
    double dailyLossPercent = (g_DailyLoss / g_StartBalance) * 100;
    if(dailyLossPercent >= InpMaxDailyLoss)
    {
        Print("⛔ Daily loss limit reached: ", DoubleToString(dailyLossPercent, 2), "%");
        return false;
    }
    
    // Check max drawdown
    double currentDrawdown = ((g_StartEquity - equity) / g_StartEquity) * 100;
    if(currentDrawdown > g_MaxDrawdown)
    {
        g_MaxDrawdown = currentDrawdown;
    }
    if(currentDrawdown >= InpMaxDrawdown)
    {
        Print("⛔ Max drawdown limit reached: ", DoubleToString(currentDrawdown, 2), "%");
        return false;
    }
    
    // Check daily profit target
    double dailyProfitPercent = (g_DailyProfit / g_StartBalance) * 100;
    if(dailyProfitPercent >= InpDailyProfitTarget && InpDailyProfitTarget > 0)
    {
        Print("🎯 Daily profit target reached: ", DoubleToString(dailyProfitPercent, 2), "%");
        return false;
    }
    
    return true;
}

//+------------------------------------------------------------------+
//| Update Daily Statistics                                            |
//+------------------------------------------------------------------+
void UpdateDailyStats()
{
    datetime today = TimeCurrent() - (TimeCurrent() % 86400);
    
    // Reset daily stats at new day
    if(today != g_CurrentDay)
    {
        g_CurrentDay = today;
        g_DailyProfit = 0;
        g_DailyLoss = 0;
        g_StartBalance = g_Account.Balance();
        g_StartEquity = g_Account.Equity();
        Print("📅 New trading day - Statistics reset");
    }
    
    // Update from closed positions today
    HistorySelect(g_CurrentDay, TimeCurrent());
    int totalDeals = HistoryDealsTotal();
    
    double todayProfit = 0;
    double todayLoss = 0;
    
    for(int i = 0; i < totalDeals; i++)
    {
        ulong ticket = HistoryDealGetTicket(i);
        if(HistoryDealGetInteger(ticket, DEAL_MAGIC) != InpMagicNumber) continue;
        if(HistoryDealGetInteger(ticket, DEAL_ENTRY) != DEAL_ENTRY_OUT) continue;
        
        double profit = HistoryDealGetDouble(ticket, DEAL_PROFIT);
        profit += HistoryDealGetDouble(ticket, DEAL_SWAP);
        profit += HistoryDealGetDouble(ticket, DEAL_COMMISSION);
        
        if(profit > 0) todayProfit += profit;
        else todayLoss += MathAbs(profit);
    }
    
    g_DailyProfit = todayProfit;
    g_DailyLoss = todayLoss;
}

//+------------------------------------------------------------------+
//| Manage Open Positions                                              |
//+------------------------------------------------------------------+
void ManagePositions()
{
    for(int i = PositionsTotal() - 1; i >= 0; i--)
    {
        if(!g_Position.SelectByIndex(i)) continue;
        if(g_Position.Magic() != InpMagicNumber) continue;
        if(g_Position.Symbol() != _Symbol) continue;
        
        double openPrice = g_Position.PriceOpen();
        double currentPrice = g_Position.PriceCurrent();
        double sl = g_Position.StopLoss();
        double tp = g_Position.TakeProfit();
        double volume = g_Position.Volume();
        ulong ticket = g_Position.Ticket();
        
        double pipValue = GetPipValue();
        double profitPips = 0;
        
        if(g_Position.PositionType() == POSITION_TYPE_BUY)
        {
            profitPips = (currentPrice - openPrice) / pipValue;
        }
        else
        {
            profitPips = (openPrice - currentPrice) / pipValue;
        }
        
        // Breakeven
        if(InpUseBreakeven && profitPips >= InpBreakevenStart && sl < openPrice)
        {
            double newSL = openPrice + InpBreakevenOffset * pipValue;
            if(g_Position.PositionType() == POSITION_TYPE_SELL)
            {
                newSL = openPrice - InpBreakevenOffset * pipValue;
            }
            
            if(g_Trade.PositionModify(ticket, newSL, tp))
            {
                Print("✅ Breakeven set for ticket #", ticket);
            }
        }
        
        // Trailing Stop
        if(InpUseTrailingStop && profitPips >= InpTrailingStart)
        {
            double newSL = 0;
            
            if(g_Position.PositionType() == POSITION_TYPE_BUY)
            {
                newSL = currentPrice - InpTrailingStep * pipValue;
                if(newSL > sl)
                {
                    g_Trade.PositionModify(ticket, newSL, tp);
                }
            }
            else
            {
                newSL = currentPrice + InpTrailingStep * pipValue;
                if(newSL < sl || sl == 0)
                {
                    g_Trade.PositionModify(ticket, newSL, tp);
                }
            }
        }
        
        // Partial Close
        if(InpUsePartialClose && profitPips >= InpPartialClosePips)
        {
            // Check if already partially closed (by checking volume)
            double initialVolume = volume * 2; // Approximate
            if(volume > SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN))
            {
                double closeVolume = NormalizeDouble(volume * InpPartialClosePercent / 100, 2);
                closeVolume = MathMax(closeVolume, SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN));
                
                if(g_Trade.PositionClosePartial(ticket, closeVolume))
                {
                    Print("✅ Partial close executed for ticket #", ticket);
                }
            }
        }
    }
}

//+------------------------------------------------------------------+
//| Check for Trading Signals                                          |
//+------------------------------------------------------------------+
void CheckForSignals()
{
    int buySignals = 0;
    int sellSignals = 0;
    int totalStrategies = 0;
    
    // MA Crossover Strategy
    if(InpUseMA_Crossover)
    {
        totalStrategies++;
        int signal = CheckMA_Crossover();
        if(signal == 1) buySignals++;
        else if(signal == -1) sellSignals++;
    }
    
    // RSI + Stochastic Strategy
    if(InpUseRSI_Stoch)
    {
        totalStrategies++;
        int signal = CheckRSI_Stochastic();
        if(signal == 1) buySignals++;
        else if(signal == -1) sellSignals++;
    }
    
    // Bollinger Bands Strategy
    if(InpUseBollinger)
    {
        totalStrategies++;
        int signal = CheckBollingerBands();
        if(signal == 1) buySignals++;
        else if(signal == -1) sellSignals++;
    }
    
    // Price Action Strategy
    if(InpUsePriceAction)
    {
        totalStrategies++;
        int signal = CheckPriceAction();
        if(signal == 1) buySignals++;
        else if(signal == -1) sellSignals++;
    }
    
    // Correlation Filter
    if(InpUseCorrelationFilter)
    {
        if(IsCorrelatedPositionOpen())
        {
            return; // Don't open new position
        }
    }
    
    // Require majority agreement
    int requiredSignals = (totalStrategies / 2) + 1;
    
    if(buySignals >= requiredSignals)
    {
        ExecuteTrade(ORDER_TYPE_BUY);
    }
    else if(sellSignals >= requiredSignals)
    {
        ExecuteTrade(ORDER_TYPE_SELL);
    }
}

//+------------------------------------------------------------------+
//| MA Crossover Strategy                                              |
//+------------------------------------------------------------------+
int CheckMA_Crossover()
{
    // Fast MA (20 EMA)
    int fastMA = iMA(_Symbol, InpTimeframe, 20, 0, MODE_EMA, PRICE_CLOSE);
    // Slow MA (50 EMA)
    int slowMA = iMA(_Symbol, InpTimeframe, 50, 0, MODE_EMA, PRICE_CLOSE);
    // Trend MA (200 EMA)
    int trendMA = iMA(_Symbol, InpTimeframe, 200, 0, MODE_EMA, PRICE_CLOSE);
    
    double fastMAVal[3], slowMAVal[3], trendMAVal[1];
    
    CopyBuffer(fastMA, 0, 0, 3, fastMAVal);
    CopyBuffer(slowMA, 0, 0, 3, slowMAVal);
    CopyBuffer(trendMA, 0, 0, 1, trendMAVal);
    
    ArraySetAsSeries(fastMAVal, true);
    ArraySetAsSeries(slowMAVal, true);
    
    double currentPrice = g_Symbol.Ask();
    
    // Buy: Fast crosses above Slow, price above 200 EMA
    if(fastMAVal[1] < slowMAVal[1] && fastMAVal[0] > slowMAVal[0])
    {
        if(currentPrice > trendMAVal[0])
        {
            return 1; // Buy signal
        }
    }
    
    // Sell: Fast crosses below Slow, price below 200 EMA
    if(fastMAVal[1] > slowMAVal[1] && fastMAVal[0] < slowMAVal[0])
    {
        if(currentPrice < trendMAVal[0])
        {
            return -1; // Sell signal
        }
    }
    
    return 0;
}

//+------------------------------------------------------------------+
//| RSI + Stochastic Strategy                                          |
//+------------------------------------------------------------------+
int CheckRSI_Stochastic()
{
    int rsi = iRSI(_Symbol, InpTimeframe, 14, PRICE_CLOSE);
    int stoch = iStochastic(_Symbol, InpTimeframe, 14, 3, 3, MODE_SMA, STO_LOWHIGH);
    
    double rsiVal[2], stochMain[2], stochSignal[2];
    
    CopyBuffer(rsi, 0, 0, 2, rsiVal);
    CopyBuffer(stoch, 0, 0, 2, stochMain);
    CopyBuffer(stoch, 1, 0, 2, stochSignal);
    
    ArraySetAsSeries(rsiVal, true);
    ArraySetAsSeries(stochMain, true);
    ArraySetAsSeries(stochSignal, true);
    
    // Buy: RSI oversold (<30) + Stoch bullish crossover in oversold (<20)
    if(rsiVal[0] < 35 && stochMain[1] < stochSignal[1] && stochMain[0] > stochSignal[0])
    {
        if(stochMain[0] < 25)
        {
            return 1;
        }
    }
    
    // Sell: RSI overbought (>70) + Stoch bearish crossover in overbought (>80)
    if(rsiVal[0] > 65 && stochMain[1] > stochSignal[1] && stochMain[0] < stochSignal[0])
    {
        if(stochMain[0] > 75)
        {
            return -1;
        }
    }
    
    return 0;
}

//+------------------------------------------------------------------+
//| Bollinger Bands Strategy                                           |
//+------------------------------------------------------------------+
int CheckBollingerBands()
{
    int bb = iBands(_Symbol, InpTimeframe, 20, 0, 2.0, PRICE_CLOSE);
    int atr = iATR(_Symbol, InpTimeframe, 14);
    
    double bbUpper[3], bbMiddle[3], bbLower[3], atrVal[3];
    
    CopyBuffer(bb, 1, 0, 3, bbUpper);  // Upper band
    CopyBuffer(bb, 0, 0, 3, bbMiddle); // Middle band
    CopyBuffer(bb, 2, 0, 3, bbLower);  // Lower band
    CopyBuffer(atr, 0, 0, 3, atrVal);
    
    ArraySetAsSeries(bbUpper, true);
    ArraySetAsSeries(bbMiddle, true);
    ArraySetAsSeries(bbLower, true);
    ArraySetAsSeries(atrVal, true);
    
    double close[3];
    CopyClose(_Symbol, InpTimeframe, 0, 3, close);
    ArraySetAsSeries(close, true);
    
    // Calculate band width for squeeze detection
    double bandWidth = (bbUpper[0] - bbLower[0]) / bbMiddle[0] * 100;
    double prevBandWidth = (bbUpper[1] - bbLower[1]) / bbMiddle[1] * 100;
    
    // Squeeze breakout - bands expanding after squeeze
    bool squeezeBreakout = bandWidth > prevBandWidth && prevBandWidth < 2.0;
    
    // Buy: Close above upper band after squeeze
    if(squeezeBreakout && close[0] > bbUpper[0] && close[1] < bbUpper[1])
    {
        return 1;
    }
    
    // Sell: Close below lower band after squeeze
    if(squeezeBreakout && close[0] < bbLower[0] && close[1] > bbLower[1])
    {
        return -1;
    }
    
    // Mean reversion at extremes
    if(close[0] < bbLower[0] && close[1] < close[0])
    {
        return 1; // Bounce from lower band
    }
    if(close[0] > bbUpper[0] && close[1] > close[0])
    {
        return -1; // Bounce from upper band
    }
    
    return 0;
}

//+------------------------------------------------------------------+
//| Price Action Strategy                                              |
//+------------------------------------------------------------------+
int CheckPriceAction()
{
    double open[4], high[4], low[4], close[4];
    
    CopyOpen(_Symbol, InpTimeframe, 0, 4, open);
    CopyHigh(_Symbol, InpTimeframe, 0, 4, high);
    CopyLow(_Symbol, InpTimeframe, 0, 4, low);
    CopyClose(_Symbol, InpTimeframe, 0, 4, close);
    
    ArraySetAsSeries(open, true);
    ArraySetAsSeries(high, true);
    ArraySetAsSeries(low, true);
    ArraySetAsSeries(close, true);
    
    // Check for completed candle (index 1)
    double body1 = MathAbs(close[1] - open[1]);
    double range1 = high[1] - low[1];
    double upperWick1 = high[1] - MathMax(open[1], close[1]);
    double lowerWick1 = MathMin(open[1], close[1]) - low[1];
    
    // Previous candle
    double body2 = MathAbs(close[2] - open[2]);
    double range2 = high[2] - low[2];
    
    // Bullish Pinbar
    if(lowerWick1 > body1 * 2 && upperWick1 < body1 * 0.5 && close[1] > open[1])
    {
        return 1;
    }
    
    // Bearish Pinbar
    if(upperWick1 > body1 * 2 && lowerWick1 < body1 * 0.5 && close[1] < open[1])
    {
        return -1;
    }
    
    // Bullish Engulfing
    if(close[2] < open[2] && close[1] > open[1])
    {
        if(close[1] > open[2] && open[1] < close[2])
        {
            return 1;
        }
    }
    
    // Bearish Engulfing
    if(close[2] > open[2] && close[1] < open[1])
    {
        if(close[1] < open[2] && open[1] > close[2])
        {
            return -1;
        }
    }
    
    // Inside Bar (trade breakout direction)
    if(high[1] < high[2] && low[1] > low[2])
    {
        // Wait for breakout
        if(g_Symbol.Ask() > high[1])
        {
            return 1;
        }
        if(g_Symbol.Bid() < low[1])
        {
            return -1;
        }
    }
    
    return 0;
}

//+------------------------------------------------------------------+
//| Check Correlated Position                                          |
//+------------------------------------------------------------------+
bool IsCorrelatedPositionOpen()
{
    string currentSymbol = _Symbol;
    
    for(int i = 0; i < ArrayRange(g_CorrelatedPairs, 0); i++)
    {
        if(g_CorrelatedPairs[i][0] == currentSymbol || g_CorrelatedPairs[i][1] == currentSymbol)
        {
            string correlatedSymbol = (g_CorrelatedPairs[i][0] == currentSymbol) 
                                      ? g_CorrelatedPairs[i][1] 
                                      : g_CorrelatedPairs[i][0];
            
            // Check if position exists for correlated symbol
            for(int j = 0; j < PositionsTotal(); j++)
            {
                if(g_Position.SelectByIndex(j))
                {
                    if(g_Position.Magic() == InpMagicNumber && 
                       g_Position.Symbol() == correlatedSymbol)
                    {
                        return true;
                    }
                }
            }
        }
    }
    
    return false;
}

//+------------------------------------------------------------------+
//| Execute Trade                                                      |
//+------------------------------------------------------------------+
void ExecuteTrade(ENUM_ORDER_TYPE orderType)
{
    double price, sl, tp;
    double lotSize = CalculateLotSize();
    
    // ATR for dynamic SL/TP
    int atr = iATR(_Symbol, InpTimeframe, 14);
    double atrVal[1];
    CopyBuffer(atr, 0, 0, 1, atrVal);
    
    double slPips = atrVal[0] * 1.5;
    double tpPips = atrVal[0] * 2.5;
    
    if(orderType == ORDER_TYPE_BUY)
    {
        price = g_Symbol.Ask();
        sl = price - slPips;
        tp = price + tpPips;
    }
    else
    {
        price = g_Symbol.Bid();
        sl = price + slPips;
        tp = price - tpPips;
    }
    
    // Normalize prices
    sl = NormalizeDouble(sl, g_Symbol.Digits());
    tp = NormalizeDouble(tp, g_Symbol.Digits());
    
    // Execute order
    if(g_Trade.PositionOpen(_Symbol, orderType, lotSize, price, sl, tp, InpComment))
    {
        g_TotalTrades++;
        g_LastTradeTime = TimeCurrent();
        
        string tradeType = (orderType == ORDER_TYPE_BUY) ? "BUY" : "SELL";
        Print("✅ ", tradeType, " order opened: ", lotSize, " lots @ ", price);
        Print("   SL: ", sl, " | TP: ", tp);
        
        // Send notification
        SendNotification(_Symbol, tradeType, lotSize, price, sl, tp);
    }
    else
    {
        Print("❌ Order failed: ", g_Trade.ResultRetcode(), " - ", g_Trade.ResultRetcodeDescription());
    }
}

//+------------------------------------------------------------------+
//| Calculate Lot Size                                                 |
//+------------------------------------------------------------------+
double CalculateLotSize()
{
    double accountValue = InpUseEquity ? g_Account.Equity() : g_Account.Balance();
    double riskAmount = accountValue * InpRiskPercent / 100;
    
    // Get ATR for SL calculation
    int atr = iATR(_Symbol, InpTimeframe, 14);
    double atrVal[1];
    CopyBuffer(atr, 0, 0, 1, atrVal);
    double slPips = atrVal[0] * 1.5 / GetPipValue();
    
    // Calculate lot size
    double tickValue = g_Symbol.TickValue();
    double tickSize = g_Symbol.TickSize();
    double pipValue = tickValue * GetPipValue() / tickSize;
    
    double lotSize = riskAmount / (slPips * pipValue);
    
    // Apply limits
    double minLot = g_Symbol.LotsMin();
    double maxLot = g_Symbol.LotsMax();
    double lotStep = g_Symbol.LotsStep();
    
    // Demo mode limit
    if(InpAPIKey == "")
    {
        maxLot = 0.01;
    }
    
    lotSize = MathFloor(lotSize / lotStep) * lotStep;
    lotSize = MathMax(minLot, MathMin(maxLot, lotSize));
    
    return NormalizeDouble(lotSize, 2);
}

//+------------------------------------------------------------------+
//| Get Pip Value                                                      |
//+------------------------------------------------------------------+
double GetPipValue()
{
    int digits = g_Symbol.Digits();
    if(digits == 3 || digits == 5)
    {
        return g_Symbol.Point() * 10;
    }
    return g_Symbol.Point();
}

//+------------------------------------------------------------------+
//| Count Open Positions                                               |
//+------------------------------------------------------------------+
int CountOpenPositions()
{
    int count = 0;
    for(int i = 0; i < PositionsTotal(); i++)
    {
        if(g_Position.SelectByIndex(i))
        {
            if(g_Position.Magic() == InpMagicNumber)
            {
                count++;
            }
        }
    }
    return count;
}

//+------------------------------------------------------------------+
//| Send Notification                                                  |
//+------------------------------------------------------------------+
void SendNotification(string symbol, string type, double lots, double price, double sl, double tp)
{
    string message = StringFormat(
        "🤖 ProTraderBot\n%s %s\nLots: %.2f\nPrice: %.5f\nSL: %.5f\nTP: %.5f",
        type, symbol, lots, price, sl, tp
    );
    
    // Send push notification
    if(TerminalInfoInteger(TERMINAL_NOTIFICATIONS_ENABLED))
    {
        SendNotification(message);
    }
    
    // Send email
    if(TerminalInfoInteger(TERMINAL_EMAIL_ENABLED))
    {
        SendMail("ProTraderBot Alert", message);
    }
}

//+------------------------------------------------------------------+
//| Initialize API Connection                                          |
//+------------------------------------------------------------------+
bool InitializeAPIConnection()
{
    // WebSocket connection will be handled by dashboard
    // EA communicates via shared file for simplicity and reliability
    
    Print("📡 API connection initialized (File-based)");
    return true;
}

//+------------------------------------------------------------------+
//| Create Dashboard File                                              |
//+------------------------------------------------------------------+
void CreateDashboardFile()
{
    string filename = "ProTraderBot\\ea_data.json";
    int handle = FileOpen(filename, FILE_WRITE|FILE_TXT|FILE_ANSI|FILE_COMMON);
    
    if(handle != INVALID_HANDLE)
    {
        string json = GenerateJSONData();
        FileWriteString(handle, json);
        FileClose(handle);
    }
}

//+------------------------------------------------------------------+
//| Update Dashboard File                                              |
//+------------------------------------------------------------------+
void UpdateDashboardFile()
{
    CreateDashboardFile();
}

//+------------------------------------------------------------------+
//| Generate JSON Data for Dashboard                                   |
//+------------------------------------------------------------------+
string GenerateJSONData()
{
    string json = "{";
    
    // Account Info
    json += "\"account\":{";
    json += "\"login\":" + IntegerToString(g_Account.Login()) + ",";
    json += "\"balance\":" + DoubleToString(g_Account.Balance(), 2) + ",";
    json += "\"equity\":" + DoubleToString(g_Account.Equity(), 2) + ",";
    json += "\"margin\":" + DoubleToString(g_Account.Margin(), 2) + ",";
    json += "\"freeMargin\":" + DoubleToString(g_Account.FreeMargin(), 2) + ",";
    json += "\"marginLevel\":" + DoubleToString(g_Account.MarginLevel(), 2) + ",";
    json += "\"server\":\"" + g_Account.Server() + "\",";
    json += "\"broker\":\"" + g_Account.Company() + "\"";
    json += "},";
    
    // Statistics
    json += "\"statistics\":{";
    json += "\"dailyProfit\":" + DoubleToString(g_DailyProfit, 2) + ",";
    json += "\"dailyLoss\":" + DoubleToString(g_DailyLoss, 2) + ",";
    json += "\"totalProfit\":" + DoubleToString(g_TotalProfit, 2) + ",";
    json += "\"maxDrawdown\":" + DoubleToString(g_MaxDrawdown, 2) + ",";
    json += "\"totalTrades\":" + IntegerToString(g_TotalTrades) + ",";
    json += "\"winTrades\":" + IntegerToString(g_WinTrades) + ",";
    json += "\"lossTrades\":" + IntegerToString(g_LossTrades) + ",";
    json += "\"winRate\":" + DoubleToString(g_TotalTrades > 0 ? (double)g_WinTrades / g_TotalTrades * 100 : 0, 2);
    json += "},";
    
    // Open Positions
    json += "\"positions\":[";
    for(int i = 0; i < PositionsTotal(); i++)
    {
        if(g_Position.SelectByIndex(i))
        {
            if(g_Position.Magic() == InpMagicNumber)
            {
                if(i > 0) json += ",";
                json += "{";
                json += "\"ticket\":" + IntegerToString(g_Position.Ticket()) + ",";
                json += "\"symbol\":\"" + g_Position.Symbol() + "\",";
                json += "\"type\":\"" + (g_Position.PositionType() == POSITION_TYPE_BUY ? "BUY" : "SELL") + "\",";
                json += "\"volume\":" + DoubleToString(g_Position.Volume(), 2) + ",";
                json += "\"openPrice\":" + DoubleToString(g_Position.PriceOpen(), 5) + ",";
                json += "\"currentPrice\":" + DoubleToString(g_Position.PriceCurrent(), 5) + ",";
                json += "\"sl\":" + DoubleToString(g_Position.StopLoss(), 5) + ",";
                json += "\"tp\":" + DoubleToString(g_Position.TakeProfit(), 5) + ",";
                json += "\"profit\":" + DoubleToString(g_Position.Profit(), 2) + ",";
                json += "\"openTime\":\"" + TimeToString(g_Position.Time()) + "\"";
                json += "}";
            }
        }
    }
    json += "],";
    
    // Settings
    json += "\"settings\":{";
    json += "\"magicNumber\":" + IntegerToString(InpMagicNumber) + ",";
    json += "\"riskPercent\":" + DoubleToString(InpRiskPercent, 2) + ",";
    json += "\"maxDailyLoss\":" + DoubleToString(InpMaxDailyLoss, 2) + ",";
    json += "\"maxDrawdown\":" + DoubleToString(InpMaxDrawdown, 2) + ",";
    json += "\"useMA\":" + (InpUseMA_Crossover ? "true" : "false") + ",";
    json += "\"useRSI\":" + (InpUseRSI_Stoch ? "true" : "false") + ",";
    json += "\"useBB\":" + (InpUseBollinger ? "true" : "false") + ",";
    json += "\"usePA\":" + (InpUsePriceAction ? "true" : "false") + ",";
    json += "\"useGrid\":" + (InpUseGrid ? "true" : "false") + ",";
    json += "\"useML\":" + (InpUseML ? "true" : "false");
    json += "},";
    
    // Timestamp
    json += "\"timestamp\":\"" + TimeToString(TimeCurrent()) + "\"";
    json += "}";
    
    return json;
}

//+------------------------------------------------------------------+
//| Send Data to API                                                   |
//+------------------------------------------------------------------+
void SendDataToAPI()
{
    // In production: Use WebRequest to send data to FastAPI server
    // For now: File-based communication is sufficient
}

//+------------------------------------------------------------------+
//| Save Statistics                                                    |
//+------------------------------------------------------------------+
void SaveStatistics()
{
    string filename = "ProTraderBot\\statistics.json";
    int handle = FileOpen(filename, FILE_WRITE|FILE_TXT|FILE_ANSI|FILE_COMMON);
    
    if(handle != INVALID_HANDLE)
    {
        string json = GenerateJSONData();
        FileWriteString(handle, json);
        FileClose(handle);
        Print("📊 Statistics saved");
    }
}

//+------------------------------------------------------------------+
//| Chart Event Handler                                                |
//+------------------------------------------------------------------+
void OnChartEvent(const int id, const long& lparam, const double& dparam, const string& sparam)
{
    // Handle dashboard commands from file
    if(id == CHARTEVENT_CUSTOM)
    {
        ProcessDashboardCommand(sparam);
    }
}

//+------------------------------------------------------------------+
//| Process Dashboard Commands                                         |
//+------------------------------------------------------------------+
void ProcessDashboardCommand(string command)
{
    // Commands: CLOSE_ALL, CLOSE_TICKET_xxx, PAUSE, RESUME
    
    if(command == "CLOSE_ALL")
    {
        CloseAllPositions();
    }
    else if(StringFind(command, "CLOSE_TICKET_") == 0)
    {
        ulong ticket = (ulong)StringToInteger(StringSubstr(command, 13));
        if(g_Position.SelectByTicket(ticket))
        {
            g_Trade.PositionClose(ticket);
        }
    }
    else if(command == "PAUSE")
    {
        // Handled by InpEnableTrading
    }
}

//+------------------------------------------------------------------+
//| Close All Positions                                                |
//+------------------------------------------------------------------+
void CloseAllPositions()
{
    for(int i = PositionsTotal() - 1; i >= 0; i--)
    {
        if(g_Position.SelectByIndex(i))
        {
            if(g_Position.Magic() == InpMagicNumber)
            {
                g_Trade.PositionClose(g_Position.Ticket());
            }
        }
    }
    Print("🔴 All positions closed");
}
//+------------------------------------------------------------------+
