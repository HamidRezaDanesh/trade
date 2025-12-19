# ProTraderBot User Manual

## Table of Contents
1. [Getting Started](#getting-started)
2. [Dashboard Overview](#dashboard-overview)
3. [Trading Strategies](#trading-strategies)
4. [Risk Management](#risk-management)
5. [News Filter](#news-filter)
6. [ML Predictions](#ml-predictions)
7. [Notifications](#notifications)
8. [Backtesting](#backtesting)
9. [Best Practices](#best-practices)
10. [FAQ](#faq)

---

## Getting Started

### First-Time Setup

1. **Start the Dashboard**
   - Windows: Double-click `start_all.bat`
   - Linux/Mac: Run `./start_all.sh`

2. **Create Account**
   - Open http://localhost:5173
   - Click "Register"
   - Enter email and password
   - Login with credentials

3. **Connect EA**
   - Open MetaTrader 5
   - Drag ProTraderBot EA onto chart
   - Configure initial settings
   - Enable AutoTrading

### Dashboard Login

```
URL: http://localhost:5173
Default credentials: Create your own during registration
```

---

## Dashboard Overview

### Main Dashboard

The main dashboard displays:

| Section | Description |
|---------|-------------|
| **Account Summary** | Balance, equity, margin, P&L |
| **Equity Curve** | 30-day performance graph |
| **Win/Loss Ratio** | Pie chart of trade outcomes |
| **Open Positions** | Current active trades |
| **Quick Stats** | Win rate, total trades, profit factor |

### Navigation Menu

| Page | Function |
|------|----------|
| 📊 Dashboard | Real-time account overview |
| 📈 Trades | Complete trade history |
| ⚙️ Settings | EA configuration |
| 📰 News | Economic calendar |
| 📝 Logs | Live log viewer |
| 🖥️ System | VPS monitoring |
| 🔙 Backtest | Strategy testing |

---

## Trading Strategies

### MA Crossover

Moving Average crossover strategy using EMA and SMA combinations.

**Settings:**
| Parameter | Description | Default |
|-----------|-------------|---------|
| Fast MA Period | Fast moving average period | 10 |
| Slow MA Period | Slow moving average period | 20 |
| MA Type | EMA or SMA | EMA |
| Signal Confirmation | Require price above/below MA | Yes |

**Entry Rules:**
- **Buy**: Fast MA crosses above Slow MA
- **Sell**: Fast MA crosses below Slow MA

**Exit Rules:**
- Opposite signal
- Stop loss / Take profit hit
- Trailing stop triggered

### RSI + Stochastic

Momentum strategy combining RSI and Stochastic oscillators.

**Settings:**
| Parameter | Description | Default |
|-----------|-------------|---------|
| RSI Period | RSI calculation period | 14 |
| RSI Oversold | Buy zone threshold | 30 |
| RSI Overbought | Sell zone threshold | 70 |
| Stoch K Period | Stochastic %K period | 14 |
| Stoch D Period | Stochastic %D period | 3 |

**Entry Rules:**
- **Buy**: RSI < 30 AND Stochastic < 20
- **Sell**: RSI > 70 AND Stochastic > 80

### Bollinger Bands

Volatility-based strategy using Bollinger Bands.

**Settings:**
| Parameter | Description | Default |
|-----------|-------------|---------|
| BB Period | Bollinger period | 20 |
| BB Deviation | Standard deviations | 2.0 |
| Trade Type | Breakout or Reversal | Reversal |

**Reversal Entry Rules:**
- **Buy**: Price touches lower band
- **Sell**: Price touches upper band

**Breakout Entry Rules:**
- **Buy**: Price closes above upper band
- **Sell**: Price closes below lower band

### Price Action

Support/resistance with candlestick pattern recognition.

**Settings:**
| Parameter | Description | Default |
|-----------|-------------|---------|
| SR Lookback | Bars for S/R calculation | 50 |
| Min Distance | Minimum pips to S/R | 10 |
| Pattern Type | Pin bar, engulfing, etc. | All |

**Patterns Detected:**
- Pin Bar (Hammer/Shooting Star)
- Engulfing (Bullish/Bearish)
- Inside Bar
- Morning/Evening Star

### Grid Trading

Automated grid trading with configurable parameters.

**Settings:**
| Parameter | Description | Default |
|-----------|-------------|---------|
| Grid Size | Pips between levels | 20 |
| Grid Levels | Number of levels | 5 |
| Lot Size | Volume per level | 0.01 |
| Max Grid Trades | Maximum open grid positions | 10 |

**How It Works:**
1. Places buy/sell orders at fixed intervals
2. Takes profit at opposite grid level
3. Continues until profit target or max levels

⚠️ **Warning**: Grid trading can result in significant drawdown

### Martingale

Progressive lot sizing on losing trades.

**Settings:**
| Parameter | Description | Default |
|-----------|-------------|---------|
| Multiplier | Lot increase factor | 2.0 |
| Max Steps | Maximum multiplications | 4 |
| Reset on Win | Reset after winning trade | Yes |

**Lot Progression:**
```
Trade 1: 0.01 lot (loss)
Trade 2: 0.02 lot (loss)
Trade 3: 0.04 lot (loss)
Trade 4: 0.08 lot (win - reset)
Trade 5: 0.01 lot
```

⚠️ **Warning**: Martingale can lead to account blow-up. Use with strict risk limits.

### ML Prediction

AI-powered trading signals using LSTM/Transformer models.

**Settings:**
| Parameter | Description | Default |
|-----------|-------------|---------|
| Model Type | LSTM or Transformer | LSTM |
| Confidence Threshold | Minimum prediction confidence | 0.65 |
| Features | Technical indicators to use | All |
| Lookback Period | Historical bars for prediction | 60 |

**How It Works:**
1. Collects price and indicator data
2. Sends to ML service for prediction
3. Returns buy/sell/hold signal with confidence
4. Executes trade if confidence > threshold

---

## Risk Management

### Position Sizing

**Risk Per Trade:**
Calculate lot size based on account risk percentage.

```
Lot Size = (Account Balance × Risk%) / (Stop Loss Pips × Pip Value)
```

**Example:**
- Balance: $10,000
- Risk: 1%
- Stop Loss: 50 pips
- Pip Value: $10

```
Lot Size = (10,000 × 0.01) / (50 × 10) = 0.2 lots
```

### Stop Loss Types

| Type | Description |
|------|-------------|
| **Fixed** | Static pips from entry |
| **ATR-Based** | Dynamic based on volatility |
| **Swing** | Previous swing high/low |
| **Support/Resistance** | Key price levels |

### Trailing Stop

Automatically moves stop loss as trade moves in profit.

**Settings:**
| Parameter | Description | Default |
|-----------|-------------|---------|
| Trailing Start | Pips profit before activation | 20 |
| Trailing Step | Pips to trail behind price | 10 |

### Break-Even

Moves stop loss to entry price after specified profit.

**Settings:**
| Parameter | Description | Default |
|-----------|-------------|---------|
| Break-Even Trigger | Pips profit to activate | 15 |
| Break-Even Offset | Pips above/below entry | 1 |

### Partial Close

Takes partial profit at specified levels.

**Settings:**
| Parameter | Description | Default |
|-----------|-------------|---------|
| Partial Close % | Position percentage to close | 50% |
| Partial Close Pips | Pips profit for partial | 30 |

### Risk Limits

| Limit | Description | Recommended |
|-------|-------------|-------------|
| **Max Daily Loss** | Stop trading if exceeded | 3-5% |
| **Max Drawdown** | Emergency stop | 10-20% |
| **Max Daily Trades** | Prevent overtrading | 5-10 |
| **Max Open Positions** | Limit exposure | 3-5 |

---

## News Filter

### Overview

The news filter prevents trading during high-impact economic events.

### Configuration

| Setting | Description | Default |
|---------|-------------|---------|
| Minutes Before | Stop trading X minutes before news | 30 |
| Minutes After | Resume trading X minutes after | 30 |
| High Impact | Filter high impact events | Yes |
| Medium Impact | Filter medium impact events | No |
| Low Impact | Filter low impact events | No |

### Currency Filters

Select which currencies' news to filter:

- ✅ USD (US Dollar)
- ✅ EUR (Euro)
- ✅ GBP (British Pound)
- ✅ JPY (Japanese Yen)
- ☐ CHF (Swiss Franc)
- ☐ AUD (Australian Dollar)
- ☐ CAD (Canadian Dollar)
- ☐ NZD (New Zealand Dollar)

### Impact Levels

| Level | Examples |
|-------|----------|
| 🔴 **High** | NFP, FOMC, GDP, CPI |
| 🟠 **Medium** | Retail Sales, PMI |
| 🟡 **Low** | Housing data, minor reports |

---

## ML Predictions

### How ML Works

1. **Data Collection**: Gathers OHLCV and indicator data
2. **Feature Engineering**: Calculates technical features
3. **Model Inference**: Runs through trained neural network
4. **Signal Generation**: Outputs buy/sell/hold with confidence

### Features Used

| Category | Indicators |
|----------|------------|
| **Trend** | EMA, SMA, ADX |
| **Momentum** | RSI, Stochastic, MACD |
| **Volatility** | ATR, Bollinger Bands |
| **Volume** | OBV, Volume MA |
| **Price** | OHLC, Returns, Range |

### Model Types

**LSTM (Long Short-Term Memory):**
- Better for capturing long-term patterns
- More stable predictions
- Lower computational cost

**Transformer:**
- Better for complex patterns
- Higher accuracy potential
- Higher computational cost

### Confidence Interpretation

| Confidence | Meaning | Action |
|------------|---------|--------|
| > 0.80 | Very Strong | Execute with full size |
| 0.70 - 0.80 | Strong | Execute with reduced size |
| 0.65 - 0.70 | Moderate | Execute with caution |
| < 0.65 | Weak | Skip trade |

---

## Notifications

### Telegram Setup

1. **Create Bot:**
   - Open Telegram, search `@BotFather`
   - Send `/newbot`
   - Follow prompts to create bot
   - Copy the API token

2. **Get Chat ID:**
   - Search your bot and send `/start`
   - Visit: `https://api.telegram.org/bot<TOKEN>/getUpdates`
   - Find your chat ID in the response

3. **Configure:**
   - Go to Dashboard > Settings > Notifications
   - Enter Bot Token and Chat ID
   - Save settings

### Email Setup

1. **Gmail Setup:**
   - Enable 2-Factor Authentication
   - Generate App Password: Google Account > Security > App Passwords
   - Use App Password (not regular password)

2. **Configure:**
   - SMTP Host: smtp.gmail.com
   - SMTP Port: 587
   - Username: your-email@gmail.com
   - Password: your-app-password

### Alert Types

| Alert | Description |
|-------|-------------|
| **Trade Open** | New position opened |
| **Trade Close** | Position closed |
| **Daily Report** | End of day summary |
| **Risk Warning** | Drawdown/loss limit approaching |
| **System Alert** | Connection issues, errors |

---

## Backtesting

### Running a Backtest

1. Go to **Backtest** page
2. Configure settings:
   - Symbol (e.g., EURUSD)
   - Timeframe (e.g., H1)
   - Date range
   - Initial balance
   - Strategy

3. Click **Run Backtest**
4. Wait for completion
5. Review results

### Understanding Results

**Key Metrics:**

| Metric | Description | Good Value |
|--------|-------------|------------|
| **Total Profit** | Net P&L | Positive |
| **Win Rate** | Winning trades % | > 50% |
| **Profit Factor** | Gross profit / Gross loss | > 1.5 |
| **Max Drawdown** | Largest peak-to-trough decline | < 20% |
| **Sharpe Ratio** | Risk-adjusted return | > 1.0 |
| **Recovery Factor** | Net profit / Max drawdown | > 2.0 |

**Equity Curve:**
- Should show consistent upward trend
- Avoid deep valleys (large drawdowns)
- Look for smooth, steady growth

### Optimization Tips

1. **Avoid Over-fitting:**
   - Test on out-of-sample data
   - Use walk-forward analysis
   - Keep parameters reasonable

2. **Consider Costs:**
   - Include spread in backtests
   - Account for slippage
   - Consider commission if applicable

3. **Validate Results:**
   - Forward test on demo account
   - Compare to live trading
   - Allow for market changes

---

## Best Practices

### Risk Management Rules

1. **Never risk more than 1-2% per trade**
2. **Set maximum daily loss limit (3-5%)**
3. **Use stop loss on every trade**
4. **Diversify across strategies/pairs**
5. **Keep leverage conservative**

### Trading Sessions

Best trading times by session:

| Session | Time (UTC) | Best Pairs |
|---------|------------|------------|
| **Asian** | 00:00 - 09:00 | JPY pairs |
| **London** | 08:00 - 17:00 | EUR, GBP pairs |
| **New York** | 13:00 - 22:00 | USD pairs |
| **Overlap** | 13:00 - 17:00 | All majors |

### Monitoring Checklist

Daily:
- [ ] Check open positions
- [ ] Review P&L
- [ ] Check for errors in logs
- [ ] Verify EA is running

Weekly:
- [ ] Review trade history
- [ ] Analyze win rate
- [ ] Adjust settings if needed
- [ ] Check VPS resources

Monthly:
- [ ] Full performance review
- [ ] Strategy assessment
- [ ] Update ML models if needed
- [ ] Backup configuration

### Common Mistakes to Avoid

1. ❌ Trading without stop loss
2. ❌ Over-leveraging
3. ❌ Ignoring news events
4. ❌ Not testing on demo first
5. ❌ Changing settings too frequently
6. ❌ Emotional interference
7. ❌ Neglecting system monitoring

---

## FAQ

### General

**Q: Is ProTraderBot profitable?**
A: Past performance doesn't guarantee future results. Success depends on market conditions, settings, and risk management.

**Q: Which broker should I use?**
A: Any MT5-compatible broker. Look for low spreads, fast execution, and regulatory compliance.

**Q: Can I run multiple instances?**
A: Yes, use different Magic Numbers for each instance.

### Technical

**Q: EA not connecting to Dashboard?**
A: 
1. Ensure Dashboard is running
2. Check firewall settings
3. Verify WebRequest is enabled in MT5
4. Check API URL in EA settings

**Q: Trades not opening?**
A:
1. Check AutoTrading is enabled
2. Verify sufficient margin
3. Check spread filter settings
4. Review logs for errors

**Q: High CPU usage?**
A:
1. Reduce log level
2. Disable unused strategies
3. Increase calculation intervals
4. Check for infinite loops

### Trading

**Q: What's the best timeframe?**
A: H1 and H4 are generally most reliable. Lower timeframes have more noise.

**Q: Should I use ML predictions?**
A: ML can improve accuracy but requires proper training data. Test thoroughly before live use.

**Q: How many pairs should I trade?**
A: Start with 1-3 pairs you understand well. Diversify gradually.

### Support

**Q: Where can I get help?**
A:
- Documentation: `/Docs/` folder
- Telegram: @protraderbot
- Email: support@protraderbot.com

**Q: How do I report a bug?**
A: Create issue on GitHub with:
- Description of problem
- Steps to reproduce
- EA/Dashboard logs
- System information

---

## Glossary

| Term | Definition |
|------|------------|
| **EA** | Expert Advisor - automated trading program |
| **Lot** | Trading volume unit (1 lot = 100,000 units) |
| **Pip** | Smallest price movement (0.0001 for most pairs) |
| **Spread** | Difference between bid and ask price |
| **Slippage** | Difference between expected and executed price |
| **Drawdown** | Peak-to-trough decline in account value |
| **Magic Number** | Unique identifier for EA trades |
| **Trailing Stop** | Stop loss that follows price movement |
| **Take Profit** | Target price to close profitable trade |

---

*Last Updated: December 2024*
*ProTraderBot v2.0.0*
