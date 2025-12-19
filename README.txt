# ProTraderBot v2.0.0 - Quick Start

## Requirements
- Python 3.10+ (https://python.org)
- Node.js 18+ (https://nodejs.org)
- MetaTrader 5

## Installation (3 steps)

### Step 1: Extract
Extract this folder anywhere you want, for example:
- C:\ProTraderBot
- D:\Trading\ProTraderBot

### Step 2: Setup (one time only)
Double-click: SETUP.bat
Wait for it to finish installing dependencies.

### Step 3: Run
Double-click: START.bat

## URLs
- Dashboard: http://localhost:5173
- API: http://localhost:8000

## MetaTrader 5 Setup
1. Copy EA folder contents to: MT5\MQL5\Experts\ProTraderBot\
2. Open MetaEditor (F4) and compile ProTraderBot.mq5 (F7)
3. Drag EA to chart
4. Enable AutoTrading

## Folder Structure
```
ProTraderBot/
├── SETUP.bat          <- Run first (one time)
├── START.bat          <- Run to start bot
├── STOP.bat           <- Run to stop bot
├── EA/                <- Copy to MT5
├── Dashboard/
│   ├── backend/       <- Python API
│   └── frontend/      <- React Dashboard
├── Database/
├── Logs/
└── Docs/              <- Documentation
```

## Troubleshooting
- Make sure Python and Node.js are installed
- Run SETUP.bat again if dependencies are missing
- Check Docs/ folder for detailed guides
