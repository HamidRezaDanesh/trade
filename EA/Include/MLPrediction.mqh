//+------------------------------------------------------------------+
//|                                              MLPrediction.mqh     |
//|                                   Machine Learning Prediction      |
//+------------------------------------------------------------------+
#property copyright "ProTraderBot © 2024"
#property strict

//+------------------------------------------------------------------+
//| ML Input Parameters                                                |
//+------------------------------------------------------------------+
input group "═══════════ ML Settings ═══════════"
input int      InpMLLookback = 100;               // Lookback Period
input double   InpMLConfidenceMin = 0.65;         // Minimum Confidence
input int      InpMLPredictionHours = 4;          // Prediction Horizon (hours)
input bool     InpMLUseVolume = true;             // Include Volume Data
input bool     InpMLUseSentiment = false;         // Use Market Sentiment
input string   InpMLModelPath = "ProTraderBot\\ml_model.onnx"; // Model File

//+------------------------------------------------------------------+
//| ML Signal Structure                                                |
//+------------------------------------------------------------------+
struct MLSignal
{
    int       direction;     // 1=Buy, -1=Sell, 0=Neutral
    double    confidence;    // 0.0 to 1.0
    double    targetPrice;   // Predicted price
    datetime  validUntil;    // Signal expiry
    string    modelVersion;  // Model version used
};

//+------------------------------------------------------------------+
//| Feature Data Structure                                             |
//+------------------------------------------------------------------+
struct FeatureData
{
    double closes[];
    double highs[];
    double lows[];
    double opens[];
    double volumes[];
    double rsi[];
    double macd[];
    double macdSignal[];
    double atr[];
    double bollUpper[];
    double bollLower[];
    double ema20[];
    double ema50[];
    double sma200[];
};

//+------------------------------------------------------------------+
//| ML Predictor Class                                                 |
//+------------------------------------------------------------------+
class CMLPredictor
{
private:
    string       m_Symbol;
    ENUM_TIMEFRAMES m_Timeframe;
    int          m_Lookback;
    double       m_MinConfidence;
    string       m_ModelPath;
    bool         m_ModelLoaded;
    
    // Indicator handles
    int          m_RSI_Handle;
    int          m_MACD_Handle;
    int          m_ATR_Handle;
    int          m_BB_Handle;
    int          m_EMA20_Handle;
    int          m_EMA50_Handle;
    int          m_SMA200_Handle;
    
    FeatureData  m_Features;
    MLSignal     m_LastSignal;
    datetime     m_LastPrediction;
    
public:
    //+------------------------------------------------------------------+
    //| Constructor                                                        |
    //+------------------------------------------------------------------+
    CMLPredictor()
    {
        m_ModelLoaded = false;
        m_LastPrediction = 0;
    }
    
    //+------------------------------------------------------------------+
    //| Destructor                                                         |
    //+------------------------------------------------------------------+
    ~CMLPredictor()
    {
        ReleaseIndicators();
    }
    
    //+------------------------------------------------------------------+
    //| Initialize ML Predictor                                            |
    //+------------------------------------------------------------------+
    bool Initialize(string symbol, ENUM_TIMEFRAMES tf, int lookback, double minConf, string modelPath)
    {
        m_Symbol = symbol;
        m_Timeframe = tf;
        m_Lookback = lookback;
        m_MinConfidence = minConf;
        m_ModelPath = modelPath;
        
        // Initialize indicators
        m_RSI_Handle = iRSI(m_Symbol, m_Timeframe, 14, PRICE_CLOSE);
        m_MACD_Handle = iMACD(m_Symbol, m_Timeframe, 12, 26, 9, PRICE_CLOSE);
        m_ATR_Handle = iATR(m_Symbol, m_Timeframe, 14);
        m_BB_Handle = iBands(m_Symbol, m_Timeframe, 20, 0, 2.0, PRICE_CLOSE);
        m_EMA20_Handle = iMA(m_Symbol, m_Timeframe, 20, 0, MODE_EMA, PRICE_CLOSE);
        m_EMA50_Handle = iMA(m_Symbol, m_Timeframe, 50, 0, MODE_EMA, PRICE_CLOSE);
        m_SMA200_Handle = iMA(m_Symbol, m_Timeframe, 200, 0, MODE_SMA, PRICE_CLOSE);
        
        if(m_RSI_Handle == INVALID_HANDLE || m_MACD_Handle == INVALID_HANDLE)
        {
            Print("❌ ML: Failed to create indicators");
            return false;
        }
        
        // Try to load model (from Python service)
        m_ModelLoaded = CheckModelAvailable();
        
        if(!m_ModelLoaded)
        {
            Print("⚠️ ML: Model not loaded - Using fallback prediction");
        }
        else
        {
            Print("✅ ML: Model loaded successfully");
        }
        
        return true;
    }
    
    //+------------------------------------------------------------------+
    //| Get ML Prediction                                                  |
    //+------------------------------------------------------------------+
    MLSignal GetPrediction()
    {
        MLSignal signal;
        signal.direction = 0;
        signal.confidence = 0;
        signal.targetPrice = 0;
        signal.validUntil = 0;
        signal.modelVersion = "1.0";
        
        // Only predict every N minutes to avoid overtrading
        int predictionInterval = PeriodSeconds(m_Timeframe);
        if(TimeCurrent() - m_LastPrediction < predictionInterval)
        {
            return m_LastSignal;
        }
        
        // Collect features
        if(!CollectFeatures())
        {
            Print("⚠️ ML: Failed to collect features");
            return signal;
        }
        
        // Get prediction from Python service or use fallback
        if(m_ModelLoaded)
        {
            signal = GetPythonPrediction();
        }
        else
        {
            signal = GetFallbackPrediction();
        }
        
        // Validate signal
        if(signal.confidence >= m_MinConfidence)
        {
            m_LastSignal = signal;
            m_LastPrediction = TimeCurrent();
        }
        else
        {
            signal.direction = 0; // No signal if confidence too low
        }
        
        return signal;
    }
    
    //+------------------------------------------------------------------+
    //| Get Signal as Integer (for strategy)                               |
    //+------------------------------------------------------------------+
    int GetSignal()
    {
        MLSignal signal = GetPrediction();
        if(signal.confidence >= m_MinConfidence)
        {
            return signal.direction;
        }
        return 0;
    }
    
private:
    //+------------------------------------------------------------------+
    //| Release Indicator Handles                                          |
    //+------------------------------------------------------------------+
    void ReleaseIndicators()
    {
        if(m_RSI_Handle != INVALID_HANDLE) IndicatorRelease(m_RSI_Handle);
        if(m_MACD_Handle != INVALID_HANDLE) IndicatorRelease(m_MACD_Handle);
        if(m_ATR_Handle != INVALID_HANDLE) IndicatorRelease(m_ATR_Handle);
        if(m_BB_Handle != INVALID_HANDLE) IndicatorRelease(m_BB_Handle);
        if(m_EMA20_Handle != INVALID_HANDLE) IndicatorRelease(m_EMA20_Handle);
        if(m_EMA50_Handle != INVALID_HANDLE) IndicatorRelease(m_EMA50_Handle);
        if(m_SMA200_Handle != INVALID_HANDLE) IndicatorRelease(m_SMA200_Handle);
    }
    
    //+------------------------------------------------------------------+
    //| Check if Model is Available                                        |
    //+------------------------------------------------------------------+
    bool CheckModelAvailable()
    {
        // Check for prediction file from Python service
        string filename = "ProTraderBot\\ml_status.json";
        int handle = FileOpen(filename, FILE_READ|FILE_TXT|FILE_ANSI|FILE_COMMON);
        
        if(handle == INVALID_HANDLE)
        {
            return false;
        }
        
        string content = FileReadString(handle);
        FileClose(handle);
        
        // Simple check - in production parse JSON properly
        return StringFind(content, "\"ready\":true") >= 0;
    }
    
    //+------------------------------------------------------------------+
    //| Collect Feature Data                                               |
    //+------------------------------------------------------------------+
    bool CollectFeatures()
    {
        // Resize arrays
        ArrayResize(m_Features.closes, m_Lookback);
        ArrayResize(m_Features.highs, m_Lookback);
        ArrayResize(m_Features.lows, m_Lookback);
        ArrayResize(m_Features.opens, m_Lookback);
        ArrayResize(m_Features.volumes, m_Lookback);
        ArrayResize(m_Features.rsi, m_Lookback);
        ArrayResize(m_Features.macd, m_Lookback);
        ArrayResize(m_Features.macdSignal, m_Lookback);
        ArrayResize(m_Features.atr, m_Lookback);
        ArrayResize(m_Features.bollUpper, m_Lookback);
        ArrayResize(m_Features.bollLower, m_Lookback);
        ArrayResize(m_Features.ema20, m_Lookback);
        ArrayResize(m_Features.ema50, m_Lookback);
        ArrayResize(m_Features.sma200, m_Lookback);
        
        // Copy OHLCV data
        if(CopyClose(m_Symbol, m_Timeframe, 0, m_Lookback, m_Features.closes) < m_Lookback) return false;
        if(CopyHigh(m_Symbol, m_Timeframe, 0, m_Lookback, m_Features.highs) < m_Lookback) return false;
        if(CopyLow(m_Symbol, m_Timeframe, 0, m_Lookback, m_Features.lows) < m_Lookback) return false;
        if(CopyOpen(m_Symbol, m_Timeframe, 0, m_Lookback, m_Features.opens) < m_Lookback) return false;
        if(CopyTickVolume(m_Symbol, m_Timeframe, 0, m_Lookback, m_Features.volumes) < m_Lookback) return false;
        
        // Copy indicator data
        CopyBuffer(m_RSI_Handle, 0, 0, m_Lookback, m_Features.rsi);
        CopyBuffer(m_MACD_Handle, 0, 0, m_Lookback, m_Features.macd);
        CopyBuffer(m_MACD_Handle, 1, 0, m_Lookback, m_Features.macdSignal);
        CopyBuffer(m_ATR_Handle, 0, 0, m_Lookback, m_Features.atr);
        CopyBuffer(m_BB_Handle, 1, 0, m_Lookback, m_Features.bollUpper);
        CopyBuffer(m_BB_Handle, 2, 0, m_Lookback, m_Features.bollLower);
        CopyBuffer(m_EMA20_Handle, 0, 0, m_Lookback, m_Features.ema20);
        CopyBuffer(m_EMA50_Handle, 0, 0, m_Lookback, m_Features.ema50);
        CopyBuffer(m_SMA200_Handle, 0, 0, m_Lookback, m_Features.sma200);
        
        // Set as series
        ArraySetAsSeries(m_Features.closes, true);
        ArraySetAsSeries(m_Features.highs, true);
        ArraySetAsSeries(m_Features.lows, true);
        ArraySetAsSeries(m_Features.opens, true);
        ArraySetAsSeries(m_Features.volumes, true);
        ArraySetAsSeries(m_Features.rsi, true);
        ArraySetAsSeries(m_Features.macd, true);
        ArraySetAsSeries(m_Features.macdSignal, true);
        ArraySetAsSeries(m_Features.atr, true);
        ArraySetAsSeries(m_Features.bollUpper, true);
        ArraySetAsSeries(m_Features.bollLower, true);
        ArraySetAsSeries(m_Features.ema20, true);
        ArraySetAsSeries(m_Features.ema50, true);
        ArraySetAsSeries(m_Features.sma200, true);
        
        // Save features for Python
        SaveFeaturesForPython();
        
        return true;
    }
    
    //+------------------------------------------------------------------+
    //| Save Features for Python Service                                   |
    //+------------------------------------------------------------------+
    void SaveFeaturesForPython()
    {
        string filename = "ProTraderBot\\ml_features.json";
        int handle = FileOpen(filename, FILE_WRITE|FILE_TXT|FILE_ANSI|FILE_COMMON);
        
        if(handle == INVALID_HANDLE) return;
        
        string json = "{\"symbol\":\"" + m_Symbol + "\",";
        json += "\"timeframe\":\"" + EnumToString(m_Timeframe) + "\",";
        json += "\"lookback\":" + IntegerToString(m_Lookback) + ",";
        json += "\"features\":{";
        
        // Add latest values
        json += "\"close\":" + DoubleToString(m_Features.closes[0], 5) + ",";
        json += "\"rsi\":" + DoubleToString(m_Features.rsi[0], 2) + ",";
        json += "\"macd\":" + DoubleToString(m_Features.macd[0], 5) + ",";
        json += "\"macdSignal\":" + DoubleToString(m_Features.macdSignal[0], 5) + ",";
        json += "\"atr\":" + DoubleToString(m_Features.atr[0], 5) + ",";
        json += "\"ema20\":" + DoubleToString(m_Features.ema20[0], 5) + ",";
        json += "\"ema50\":" + DoubleToString(m_Features.ema50[0], 5) + ",";
        json += "\"sma200\":" + DoubleToString(m_Features.sma200[0], 5);
        
        json += "},\"timestamp\":\"" + TimeToString(TimeCurrent()) + "\"}";
        
        FileWriteString(handle, json);
        FileClose(handle);
    }
    
    //+------------------------------------------------------------------+
    //| Get Prediction from Python Service                                 |
    //+------------------------------------------------------------------+
    MLSignal GetPythonPrediction()
    {
        MLSignal signal;
        signal.direction = 0;
        signal.confidence = 0;
        signal.targetPrice = 0;
        signal.validUntil = TimeCurrent() + InpMLPredictionHours * 3600;
        signal.modelVersion = "Python-LSTM-1.0";
        
        // Read prediction from Python service
        string filename = "ProTraderBot\\ml_prediction.json";
        int handle = FileOpen(filename, FILE_READ|FILE_TXT|FILE_ANSI|FILE_COMMON);
        
        if(handle == INVALID_HANDLE)
        {
            return signal;
        }
        
        string content = "";
        while(!FileIsEnding(handle))
        {
            content += FileReadString(handle);
        }
        FileClose(handle);
        
        // Parse prediction (simple parsing - use proper JSON in production)
        // Format: {"direction":1,"confidence":0.75,"target":1.0850}
        
        int dirPos = StringFind(content, "\"direction\":");
        int confPos = StringFind(content, "\"confidence\":");
        int targetPos = StringFind(content, "\"target\":");
        
        if(dirPos >= 0)
        {
            string dirStr = StringSubstr(content, dirPos + 12, 2);
            signal.direction = (int)StringToInteger(dirStr);
        }
        
        if(confPos >= 0)
        {
            string confStr = StringSubstr(content, confPos + 13, 4);
            signal.confidence = StringToDouble(confStr);
        }
        
        if(targetPos >= 0)
        {
            string targetStr = StringSubstr(content, targetPos + 9, 7);
            signal.targetPrice = StringToDouble(targetStr);
        }
        
        return signal;
    }
    
    //+------------------------------------------------------------------+
    //| Fallback Prediction (Simple Technical)                             |
    //+------------------------------------------------------------------+
    MLSignal GetFallbackPrediction()
    {
        MLSignal signal;
        signal.direction = 0;
        signal.confidence = 0;
        signal.targetPrice = 0;
        signal.validUntil = TimeCurrent() + InpMLPredictionHours * 3600;
        signal.modelVersion = "Fallback-Technical-1.0";
        
        int buyScore = 0;
        int sellScore = 0;
        int totalFactors = 5;
        
        // Factor 1: Trend (EMA 20 vs 50)
        if(m_Features.ema20[0] > m_Features.ema50[0]) buyScore++;
        else sellScore++;
        
        // Factor 2: Long-term trend (Price vs SMA 200)
        if(m_Features.closes[0] > m_Features.sma200[0]) buyScore++;
        else sellScore++;
        
        // Factor 3: RSI
        if(m_Features.rsi[0] < 30) buyScore++;
        else if(m_Features.rsi[0] > 70) sellScore++;
        
        // Factor 4: MACD
        if(m_Features.macd[0] > m_Features.macdSignal[0]) buyScore++;
        else sellScore++;
        
        // Factor 5: Momentum (close vs open of last 3 bars)
        double momentum = (m_Features.closes[0] - m_Features.opens[2]) / m_Features.atr[0];
        if(momentum > 0.5) buyScore++;
        else if(momentum < -0.5) sellScore++;
        
        // Determine direction and confidence
        if(buyScore > sellScore)
        {
            signal.direction = 1;
            signal.confidence = (double)buyScore / totalFactors;
            signal.targetPrice = m_Features.closes[0] + m_Features.atr[0] * 2;
        }
        else if(sellScore > buyScore)
        {
            signal.direction = -1;
            signal.confidence = (double)sellScore / totalFactors;
            signal.targetPrice = m_Features.closes[0] - m_Features.atr[0] * 2;
        }
        else
        {
            signal.direction = 0;
            signal.confidence = 0.5;
            signal.targetPrice = m_Features.closes[0];
        }
        
        return signal;
    }
};
//+------------------------------------------------------------------+
