# ProTraderBot Quick Start Guide

## 5-Minute Setup

### Step 1: Install (2 minutes)

1. Make sure you have installed:
   - [Python 3.10+](https://python.org) - Check "Add to PATH" during install
   - [Node.js 18+](https://nodejs.org)
   - [MetaTrader 5](https://www.metatrader5.com/en/download)

2. Run the installer:
   - Double-click `Installer\Setup.bat`
   - Or right-click `Installer\Setup.ps1` → "Run with PowerShell"

3. Follow the prompts (press Enter to accept defaults)

### Step 2: Start Dashboard (30 seconds)

1. Double-click `ProTraderBot` shortcut on your Desktop
2. Two windows will open (Backend & Frontend)
3. Wait for both to initialize

### Step 3: Open Dashboard (10 seconds)

Open your browser and go to:
```
http://localhost:5173
```

Default login:
- Username: `admin`
- Password: `admin123`

### Step 4: Setup EA in MT5 (2 minutes)

1. **Open MetaTrader 5**

2. **Copy EA Files:**
   - Press `File` → `Open Data Folder`
   - Navigate to `MQL5\Experts`
   - Create folder `ProTraderBot`
   - Copy files from your installation:
     - `ProTraderBot.mq5` → `MQL5\Experts\ProTraderBot\`
     - `Include\*.mqh` → `MQL5\Experts\ProTraderBot\Include\`

3. **Compile EA:**
   - Press `F4` to open MetaEditor
   - Open `ProTraderBot.mq5`
   - Press `F7` to compile
   - Close MetaEditor

4. **Enable Web Requests:**
   - In MT5, go to `Tools` → `Options`
   - Select `Expert Advisors` tab
   - Check ✅ "Allow WebRequest for listed URL"
   - Add: `http://localhost:8000`
   - Click `OK`

5. **Attach EA to Chart:**
   - Press `Ctrl+N` to open Navigator
   - Expand `Expert Advisors`
   - Drag `ProTraderBot` onto a chart
   - Configure settings and click `OK`
   - Click `AutoTrading` button in toolbar (enable it)

### Step 5: Verify Connection

1. Check MT5 `Experts` tab for "Connected to Dashboard"
2. Check Dashboard for live account data
3. You're ready to trade!

---

## Quick Reference

| Action | How To |
|--------|--------|
| Start Bot | Double-click `ProTraderBot` on Desktop |
| Stop Bot | Run `StopProTraderBot.bat` |
| Open Dashboard | http://localhost:5173 |
| View API Docs | http://localhost:8000/docs |
| Edit Settings | Dashboard → Settings page |
| View Trades | Dashboard → Trades page |
| View Logs | Dashboard → Logs page |

---

## First-Time Configuration

### Recommended Settings for Beginners

```
Risk Management:
├── Risk per Trade: 1%
├── Max Daily Loss: 3%
├── Max Drawdown: 5%
└── Max Open Positions: 3

Strategies (start with these):
├── MA Crossover: ✅ Enabled
├── RSI + Stochastic: ✅ Enabled
└── Others: ❌ Disabled (enable later)

Sessions:
├── London: ✅
├── New York: ✅
└── Asian: ❌ (optional)

News Filter:
└── High Impact: ✅ (avoid news events)
```

---

## Troubleshooting

### Dashboard won't start?
1. Check if Python and Node.js are installed
2. Run installer again
3. Check Windows Firewall

### EA won't connect?
1. Make sure Dashboard is running first
2. Add `http://localhost:8000` to MT5 WebRequest URLs
3. Check if port 8000 is not blocked

### No trades opening?
1. Enable AutoTrading in MT5
2. Check if market is open
3. Verify spread is within limits
4. Check EA settings are correct

---

## Need More Help?

- Full Documentation: `Docs\` folder
- Installation Guide: `Docs\INSTALLATION.md`
- User Manual: `Docs\USER_MANUAL.md`
- API Reference: `Docs\API_DOCS.md`

---

**Happy Trading!** 🚀
