//+------------------------------------------------------------------+
//|                                              GridMartingale.mqh   |
//|                                   Grid and Martingale Module      |
//+------------------------------------------------------------------+
#property copyright "ProTraderBot © 2024"
#property strict

//+------------------------------------------------------------------+
//| Input Parameters for Grid/Martingale                               |
//+------------------------------------------------------------------+
input group "═══════════ Grid/Martingale Settings ═══════════"
input double   InpGridStepPips = 20;              // Grid Step (pips)
input int      InpGridMaxLevels = 5;              // Max Grid Levels
input double   InpMartingaleMultiplier = 1.5;     // Martingale Multiplier
input double   InpGridTakeProfit = 50;            // Grid TP (pips)
input double   InpGridMaxLot = 1.0;               // Max Lot Size
input bool     InpUseAntiMartingale = false;      // Anti-Martingale Mode
input double   InpGridRecoveryTarget = 0;         // Recovery Target ($, 0=disable)

//+------------------------------------------------------------------+
//| Grid Position Structure                                            |
//+------------------------------------------------------------------+
struct GridPosition
{
    ulong    ticket;
    int      level;
    double   lotSize;
    double   openPrice;
    datetime openTime;
    ENUM_POSITION_TYPE type;
};

//+------------------------------------------------------------------+
//| Grid Manager Class                                                 |
//+------------------------------------------------------------------+
class CGridManager
{
private:
    GridPosition  m_Positions[];
    int           m_MaxLevels;
    double        m_StepPips;
    double        m_Multiplier;
    double        m_BaseLot;
    double        m_TakeProfit;
    double        m_MaxLot;
    int           m_MagicNumber;
    string        m_Symbol;
    double        m_PipValue;
    
    CTrade        m_Trade;
    CPositionInfo m_Position;
    CSymbolInfo   m_SymbolInfo;
    
public:
    //+------------------------------------------------------------------+
    //| Constructor                                                        |
    //+------------------------------------------------------------------+
    CGridManager()
    {
        ArrayResize(m_Positions, 0);
    }
    
    //+------------------------------------------------------------------+
    //| Initialize Grid Manager                                            |
    //+------------------------------------------------------------------+
    bool Initialize(string symbol, int magic, double baseLot, double stepPips, 
                    int maxLevels, double multiplier, double tp, double maxLot)
    {
        m_Symbol = symbol;
        m_MagicNumber = magic;
        m_BaseLot = baseLot;
        m_StepPips = stepPips;
        m_MaxLevels = maxLevels;
        m_Multiplier = multiplier;
        m_TakeProfit = tp;
        m_MaxLot = maxLot;
        
        if(!m_SymbolInfo.Name(m_Symbol))
            return false;
        
        m_PipValue = GetPipValue();
        
        m_Trade.SetExpertMagicNumber(m_MagicNumber);
        m_Trade.SetDeviationInPoints(10);
        
        return true;
    }
    
    //+------------------------------------------------------------------+
    //| Process Grid Logic                                                 |
    //+------------------------------------------------------------------+
    void Process()
    {
        // Refresh positions
        RefreshPositions();
        
        // Check if grid needs new level
        CheckForNewLevel();
        
        // Manage grid TP
        ManageGridTP();
    }
    
    //+------------------------------------------------------------------+
    //| Start New Grid                                                     |
    //+------------------------------------------------------------------+
    bool StartGrid(ENUM_ORDER_TYPE initialType)
    {
        if(GetGridLevels() > 0)
        {
            Print("⚠️ Grid already active");
            return false;
        }
        
        double price = (initialType == ORDER_TYPE_BUY) ? m_SymbolInfo.Ask() : m_SymbolInfo.Bid();
        double sl = 0; // Grid doesn't use individual SL
        double tp = 0; // Managed separately
        
        if(m_Trade.PositionOpen(m_Symbol, initialType, m_BaseLot, price, sl, tp, "Grid_L1"))
        {
            Print("✅ Grid started - Level 1");
            return true;
        }
        
        return false;
    }
    
    //+------------------------------------------------------------------+
    //| Close Entire Grid                                                  |
    //+------------------------------------------------------------------+
    void CloseGrid()
    {
        for(int i = PositionsTotal() - 1; i >= 0; i--)
        {
            if(m_Position.SelectByIndex(i))
            {
                if(m_Position.Magic() == m_MagicNumber && 
                   m_Position.Symbol() == m_Symbol &&
                   StringFind(m_Position.Comment(), "Grid_") >= 0)
                {
                    m_Trade.PositionClose(m_Position.Ticket());
                }
            }
        }
        
        ArrayResize(m_Positions, 0);
        Print("🔴 Grid closed");
    }
    
    //+------------------------------------------------------------------+
    //| Get Total Grid Profit                                              |
    //+------------------------------------------------------------------+
    double GetGridProfit()
    {
        double profit = 0;
        
        for(int i = 0; i < PositionsTotal(); i++)
        {
            if(m_Position.SelectByIndex(i))
            {
                if(m_Position.Magic() == m_MagicNumber && 
                   m_Position.Symbol() == m_Symbol &&
                   StringFind(m_Position.Comment(), "Grid_") >= 0)
                {
                    profit += m_Position.Profit() + m_Position.Swap() + m_Position.Commission();
                }
            }
        }
        
        return profit;
    }
    
    //+------------------------------------------------------------------+
    //| Get Grid Levels Count                                              |
    //+------------------------------------------------------------------+
    int GetGridLevels()
    {
        return ArraySize(m_Positions);
    }
    
    //+------------------------------------------------------------------+
    //| Get Total Lots in Grid                                             |
    //+------------------------------------------------------------------+
    double GetTotalLots()
    {
        double lots = 0;
        for(int i = 0; i < ArraySize(m_Positions); i++)
        {
            lots += m_Positions[i].lotSize;
        }
        return lots;
    }
    
private:
    //+------------------------------------------------------------------+
    //| Refresh Grid Positions                                             |
    //+------------------------------------------------------------------+
    void RefreshPositions()
    {
        ArrayResize(m_Positions, 0);
        
        for(int i = 0; i < PositionsTotal(); i++)
        {
            if(m_Position.SelectByIndex(i))
            {
                if(m_Position.Magic() == m_MagicNumber && 
                   m_Position.Symbol() == m_Symbol &&
                   StringFind(m_Position.Comment(), "Grid_") >= 0)
                {
                    int size = ArraySize(m_Positions);
                    ArrayResize(m_Positions, size + 1);
                    
                    m_Positions[size].ticket = m_Position.Ticket();
                    m_Positions[size].lotSize = m_Position.Volume();
                    m_Positions[size].openPrice = m_Position.PriceOpen();
                    m_Positions[size].openTime = m_Position.Time();
                    m_Positions[size].type = m_Position.PositionType();
                    
                    // Extract level from comment
                    string comment = m_Position.Comment();
                    int levelPos = StringFind(comment, "_L");
                    if(levelPos >= 0)
                    {
                        m_Positions[size].level = (int)StringToInteger(StringSubstr(comment, levelPos + 2));
                    }
                }
            }
        }
    }
    
    //+------------------------------------------------------------------+
    //| Check if New Grid Level Needed                                     |
    //+------------------------------------------------------------------+
    void CheckForNewLevel()
    {
        if(ArraySize(m_Positions) == 0) return;
        if(ArraySize(m_Positions) >= m_MaxLevels) return;
        
        // Get last position
        GridPosition lastPos = m_Positions[ArraySize(m_Positions) - 1];
        
        m_SymbolInfo.Refresh();
        m_SymbolInfo.RefreshRates();
        
        double currentPrice = (lastPos.type == POSITION_TYPE_BUY) ? 
                              m_SymbolInfo.Bid() : m_SymbolInfo.Ask();
        
        double priceDiff = MathAbs(currentPrice - lastPos.openPrice);
        double stepPoints = m_StepPips * m_PipValue;
        
        // Check if price moved against position by grid step
        bool needNewLevel = false;
        
        if(lastPos.type == POSITION_TYPE_BUY && currentPrice < lastPos.openPrice - stepPoints)
        {
            needNewLevel = true;
        }
        else if(lastPos.type == POSITION_TYPE_SELL && currentPrice > lastPos.openPrice + stepPoints)
        {
            needNewLevel = true;
        }
        
        if(needNewLevel)
        {
            OpenNewGridLevel(lastPos);
        }
    }
    
    //+------------------------------------------------------------------+
    //| Open New Grid Level                                                |
    //+------------------------------------------------------------------+
    void OpenNewGridLevel(GridPosition& lastPos)
    {
        int newLevel = lastPos.level + 1;
        double newLot = 0;
        
        if(InpUseAntiMartingale)
        {
            // Anti-Martingale: Decrease lot size
            newLot = lastPos.lotSize / m_Multiplier;
        }
        else
        {
            // Martingale: Increase lot size
            newLot = lastPos.lotSize * m_Multiplier;
        }
        
        // Apply lot limits
        double minLot = m_SymbolInfo.LotsMin();
        double lotStep = m_SymbolInfo.LotsStep();
        
        newLot = MathFloor(newLot / lotStep) * lotStep;
        newLot = MathMax(minLot, MathMin(m_MaxLot, newLot));
        
        // Check total lots
        if(GetTotalLots() + newLot > m_MaxLot * m_MaxLevels)
        {
            Print("⚠️ Max grid lot size reached");
            return;
        }
        
        ENUM_ORDER_TYPE orderType = (lastPos.type == POSITION_TYPE_BUY) ? 
                                    ORDER_TYPE_BUY : ORDER_TYPE_SELL;
        
        double price = (orderType == ORDER_TYPE_BUY) ? m_SymbolInfo.Ask() : m_SymbolInfo.Bid();
        string comment = "Grid_L" + IntegerToString(newLevel);
        
        if(m_Trade.PositionOpen(m_Symbol, orderType, newLot, price, 0, 0, comment))
        {
            Print("✅ Grid Level ", newLevel, " opened - Lot: ", newLot);
        }
    }
    
    //+------------------------------------------------------------------+
    //| Manage Grid Take Profit                                            |
    //+------------------------------------------------------------------+
    void ManageGridTP()
    {
        if(ArraySize(m_Positions) == 0) return;
        
        double totalProfit = GetGridProfit();
        
        // Check recovery target
        if(InpGridRecoveryTarget > 0 && totalProfit >= InpGridRecoveryTarget)
        {
            Print("🎯 Grid recovery target reached: $", totalProfit);
            CloseGrid();
            return;
        }
        
        // Check TP in pips based on average entry
        double avgPrice = CalculateAveragePrice();
        double currentPrice = (m_Positions[0].type == POSITION_TYPE_BUY) ? 
                              m_SymbolInfo.Bid() : m_SymbolInfo.Ask();
        
        double profitPips = 0;
        if(m_Positions[0].type == POSITION_TYPE_BUY)
        {
            profitPips = (currentPrice - avgPrice) / m_PipValue;
        }
        else
        {
            profitPips = (avgPrice - currentPrice) / m_PipValue;
        }
        
        if(profitPips >= m_TakeProfit)
        {
            Print("🎯 Grid TP reached: ", profitPips, " pips");
            CloseGrid();
        }
    }
    
    //+------------------------------------------------------------------+
    //| Calculate Average Entry Price                                      |
    //+------------------------------------------------------------------+
    double CalculateAveragePrice()
    {
        double totalValue = 0;
        double totalLots = 0;
        
        for(int i = 0; i < ArraySize(m_Positions); i++)
        {
            totalValue += m_Positions[i].openPrice * m_Positions[i].lotSize;
            totalLots += m_Positions[i].lotSize;
        }
        
        if(totalLots == 0) return 0;
        return totalValue / totalLots;
    }
    
    //+------------------------------------------------------------------+
    //| Get Pip Value                                                      |
    //+------------------------------------------------------------------+
    double GetPipValue()
    {
        int digits = m_SymbolInfo.Digits();
        if(digits == 3 || digits == 5)
        {
            return m_SymbolInfo.Point() * 10;
        }
        return m_SymbolInfo.Point();
    }
};

//+------------------------------------------------------------------+
//| Hedging Grid Manager Class                                         |
//+------------------------------------------------------------------+
class CHedgeGridManager
{
private:
    CGridManager m_BuyGrid;
    CGridManager m_SellGrid;
    
public:
    bool Initialize(string symbol, int magic, double baseLot, double stepPips,
                    int maxLevels, double multiplier, double tp, double maxLot)
    {
        bool buyInit = m_BuyGrid.Initialize(symbol, magic, baseLot, stepPips, maxLevels, multiplier, tp, maxLot);
        bool sellInit = m_SellGrid.Initialize(symbol, magic + 1, baseLot, stepPips, maxLevels, multiplier, tp, maxLot);
        return buyInit && sellInit;
    }
    
    void StartHedgeGrid()
    {
        m_BuyGrid.StartGrid(ORDER_TYPE_BUY);
        m_SellGrid.StartGrid(ORDER_TYPE_SELL);
    }
    
    void Process()
    {
        m_BuyGrid.Process();
        m_SellGrid.Process();
    }
    
    void CloseAll()
    {
        m_BuyGrid.CloseGrid();
        m_SellGrid.CloseGrid();
    }
    
    double GetTotalProfit()
    {
        return m_BuyGrid.GetGridProfit() + m_SellGrid.GetGridProfit();
    }
};
//+------------------------------------------------------------------+
