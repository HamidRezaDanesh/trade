# ProTraderBot v2.0.0

<div align="center">

![ProTraderBot Logo](https://img.shields.io/badge/ProTraderBot-v2.0.0-blue?style=for-the-badge)
![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)
![Platform](https://img.shields.io/badge/Platform-MT5-orange?style=for-the-badge)
![Python](https://img.shields.io/badge/Python-3.10+-yellow?style=for-the-badge)
![Node.js](https://img.shields.io/badge/Node.js-18+-green?style=for-the-badge)

**Professional Forex Trading Robot with Machine Learning & Web Dashboard**

[Features](#-features) • [Installation](#-installation) • [Quick Start](#-quick-start) • [Documentation](#-documentation) • [Support](#-support)

</div>

---

## 📋 Overview

ProTraderBot is a comprehensive automated trading solution for MetaTrader 5, featuring:

- **Expert Advisor (EA)** - Multi-strategy automated trading robot
- **ML Prediction Service** - LSTM/Transformer-based price prediction
- **Web Dashboard** - Real-time monitoring and configuration
- **News Integration** - Economic calendar with impact filtering
- **Risk Management** - Advanced position sizing and drawdown control

## ✨ Features

### Trading Strategies
| Strategy | Description |
|----------|-------------|
| **MA Crossover** | Multiple moving average combinations (EMA/SMA) |
| **RSI + Stochastic** | Momentum-based entries with confirmation |
| **Bollinger Bands** | Volatility breakout and mean reversion |
| **Price Action** | Support/resistance with candlestick patterns |
| **Grid Trading** | Automated grid with dynamic spacing |
| **Martingale** | Progressive lot sizing (configurable) |
| **ML Prediction** | AI-powered entry signals via LSTM/Transformer |

### Risk Management
- ✅ Percentage-based position sizing
- ✅ Maximum daily loss limit
- ✅ Maximum drawdown protection
- ✅ Spread & slippage filtering
- ✅ Trailing stop loss
- ✅ Break-even automation
- ✅ Partial profit taking

### Dashboard Features
- 📊 Real-time account monitoring
- 📈 Equity curve & performance charts
- 📋 Trade history with filtering
- ⚙️ EA configuration interface
- 📰 Economic calendar integration
- 📝 Live log viewer
- 🖥️ VPS/System monitoring
- 🔙 Strategy backtesting

### Notifications
- 📱 Telegram alerts
- 📧 Email notifications
- 🔔 Trade open/close alerts
- ⚠️ Risk threshold warnings

## 🖥️ System Requirements

### Minimum Requirements
| Component | Requirement |
|-----------|-------------|
| OS | Windows 10/11, Linux, macOS |
| RAM | 4 GB |
| Storage | 500 MB |
| MetaTrader | MetaTrader 5 |
| Python | 3.10+ |
| Node.js | 18+ |

### Recommended (for ML)
| Component | Requirement |
|-----------|-------------|
| RAM | 8+ GB |
| GPU | NVIDIA with CUDA (optional) |
| Storage | SSD with 1+ GB free |

## 📦 Installation

### Quick Install (Windows)
```batch
cd Installer
install_windows.bat
```

### Quick Install (Linux/Mac)
```bash
cd Installer
chmod +x install_linux.sh
./install_linux.sh
```

### Manual Installation

1. **Clone/Download** the repository
2. **Install Backend**:
   ```bash
   cd Dashboard/backend
   python -m venv venv
   source venv/bin/activate  # Windows: venv\Scripts\activate
   pip install -r requirements.txt
   ```
3. **Install Frontend**:
   ```bash
   cd Dashboard/frontend
   npm install
   npm run build
   ```
4. **Copy EA Files** to MT5:
   - Copy `EA/ProTraderBot.mq5` to `MT5/MQL5/Experts/ProTraderBot/`
   - Copy `EA/Include/*.mqh` to `MT5/MQL5/Experts/ProTraderBot/Include/`
5. **Compile EA** in MetaEditor

📖 See [INSTALLATION.md](INSTALLATION.md) for detailed instructions.

## 🚀 Quick Start

### 1. Start the Dashboard

**Windows:**
```batch
start_all.bat
```

**Linux/Mac:**
```bash
./start_all.sh
```

### 2. Access the Dashboard
Open your browser and navigate to:
- **Dashboard**: http://localhost:5173
- **API Docs**: http://localhost:8000/docs

### 3. Attach EA to Chart
1. Open MetaTrader 5
2. Navigate to `Navigator > Expert Advisors > ProTraderBot`
3. Drag EA onto desired chart
4. Configure settings in popup
5. Click OK and enable AutoTrading

## 📁 Project Structure

```
ProTraderBot/
├── EA/                          # MetaTrader Expert Advisor
│   ├── ProTraderBot.mq5         # Main EA file
│   └── Include/
│       ├── GridMartingale.mqh   # Grid/Martingale module
│       └── MLPrediction.mqh     # ML integration module
├── Dashboard/
│   ├── backend/                 # FastAPI server
│   │   ├── main.py              # API endpoints
│   │   ├── ml_service.py        # ML prediction service
│   │   └── services/
│   │       └── news_alerts.py   # News & notification service
│   └── frontend/                # React dashboard
│       ├── src/
│       │   ├── pages/           # Dashboard pages
│       │   ├── components/      # React components
│       │   ├── hooks/           # Custom hooks
│       │   └── services/        # API services
│       └── package.json
├── Database/                    # SQLite database (runtime)
├── Docs/                        # Documentation
├── Installer/                   # Installation scripts
│   ├── install_windows.bat
│   └── install_linux.sh
└── Config/                      # Configuration files
```

## 📊 Dashboard Pages

| Page | Description |
|------|-------------|
| **Dashboard** | Real-time account metrics, equity curve, open positions |
| **Trades** | Complete trade history with search and filters |
| **Settings** | EA configuration (risk, strategies, notifications) |
| **News** | Economic calendar with impact filtering |
| **Logs** | Live log viewer with level filtering |
| **System** | VPS resource monitoring (CPU, RAM, disk) |
| **Backtest** | Strategy backtesting with performance metrics |

## ⚙️ Configuration

### EA Parameters
Configure via MT5 or Dashboard Settings page:

```mql5
// Risk Management
input double RiskPercent = 1.0;        // Risk per trade (%)
input double MaxDailyLoss = 5.0;       // Max daily loss (%)
input double MaxDrawdown = 10.0;       // Max drawdown (%)

// Trading
input int MagicNumber = 123456;        // EA identifier
input int MaxPositions = 5;            // Max simultaneous positions
input bool EnableML = true;            // Use ML predictions
```

### Environment Variables
Create `.env` in `Dashboard/backend/`:

```env
SECRET_KEY=your-secret-key
DATABASE_URL=sqlite:///./protrader.db
TELEGRAM_BOT_TOKEN=your-bot-token
TELEGRAM_CHAT_ID=your-chat-id
```

📖 See [EA_SETTINGS.md](EA_SETTINGS.md) for all parameters.

## 📡 API Reference

### Key Endpoints

| Method | Endpoint | Description |
|--------|----------|-------------|
| GET | `/api/ea/data` | Full EA data |
| GET | `/api/ea/positions` | Open positions |
| POST | `/api/ea/command` | Send command to EA |
| GET | `/api/history` | Trade history |
| GET | `/api/news` | Economic calendar |
| GET | `/api/settings` | Current settings |
| POST | `/api/settings` | Update settings |

📖 See [API_DOCS.md](API_DOCS.md) or visit http://localhost:8000/docs

## 🔒 Security

- JWT authentication for API
- Secure WebSocket connections
- Environment variable secrets
- Input validation on all endpoints
- Rate limiting protection

## 🐛 Troubleshooting

### EA Not Connecting
1. Ensure Dashboard is running (`start_all.bat`)
2. Check firewall allows port 8000
3. Verify API URL in EA settings
4. Enable "Allow WebRequest" in MT5

### ML Service Errors
1. Ensure TensorFlow is installed
2. Check GPU drivers (if using CUDA)
3. Verify model file exists
4. Check Python virtual environment

### Dashboard Not Loading
1. Ensure Node.js dependencies installed
2. Check for port conflicts (5173, 8000)
3. Clear browser cache
4. Check console for errors

📖 See [USER_MANUAL.md](USER_MANUAL.md) for more solutions.

## 📈 Performance Tips

1. **VPS Hosting** - Use low-latency VPS near broker servers
2. **SSD Storage** - Faster database operations
3. **Dedicated Resources** - Avoid running other apps
4. **Regular Updates** - Keep MT5 and dependencies updated
5. **Monitor Logs** - Check for errors regularly

## ⚠️ Risk Disclaimer

**Trading forex involves substantial risk of loss and is not suitable for all investors.**

- Past performance is not indicative of future results
- Only trade with money you can afford to lose
- This software is provided "as is" without warranty
- Always test on demo accounts first
- The developers are not responsible for any losses

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file.

## 🤝 Support

- 📖 [Documentation](Docs/)
- 🐛 [Issue Tracker](https://github.com/protraderbot/issues)
- 💬 [Telegram Group](https://t.me/protraderbot)
- 📧 Email: support@protraderbot.com

---

<div align="center">

**Made with ❤️ for Traders**

© 2024 ProTraderBot

</div>
