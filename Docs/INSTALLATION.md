# ProTraderBot Installation Guide

## Table of Contents
1. [Prerequisites](#prerequisites)
2. [Windows Installation](#windows-installation)
3. [Linux Installation](#linux-installation)
4. [macOS Installation](#macos-installation)
5. [Manual Installation](#manual-installation)
6. [MetaTrader 5 Setup](#metatrader-5-setup)
7. [Configuration](#configuration)
8. [Verification](#verification)
9. [Troubleshooting](#troubleshooting)

---

## Prerequisites

Before installing ProTraderBot, ensure you have the following:

### Required Software

| Software | Version | Download Link |
|----------|---------|---------------|
| MetaTrader 5 | Latest | [MetaQuotes](https://www.metatrader5.com/en/download) |
| Python | 3.10+ | [Python.org](https://www.python.org/downloads/) |
| Node.js | 18+ | [NodeJS.org](https://nodejs.org/) |

### System Requirements

**Minimum:**
- CPU: Dual-core 2.0 GHz
- RAM: 4 GB
- Storage: 500 MB free
- Internet: Stable connection

**Recommended:**
- CPU: Quad-core 2.5+ GHz
- RAM: 8+ GB
- Storage: SSD with 2+ GB free
- GPU: NVIDIA with CUDA (for ML acceleration)

---

## Windows Installation

### Automatic Installation

1. **Download** ProTraderBot package
2. **Extract** to a folder (e.g., `C:\ProTraderBot-Setup`)
3. **Run** the installer:
   ```batch
   cd C:\ProTraderBot-Setup\Installer
   install_windows.bat
   ```
4. **Follow** the on-screen prompts
5. **Choose** installation directory (default: `%USERPROFILE%\ProTraderBot`)

### What the Installer Does

- ✅ Checks for Python and Node.js
- ✅ Creates directory structure
- ✅ Copies EA files
- ✅ Installs Python dependencies
- ✅ Installs Node.js dependencies
- ✅ Creates configuration files
- ✅ Creates startup scripts
- ✅ Creates desktop shortcut

### Post-Installation (Windows)

1. **Start Dashboard:**
   - Double-click `ProTraderBot` shortcut on desktop
   - Or run `start_all.bat` in installation folder

2. **Copy EA to MT5:**
   ```
   Copy from: C:\Users\YourName\ProTraderBot\EA\
   Copy to:   C:\Program Files\MetaTrader 5\MQL5\Experts\ProTraderBot\
   ```

---

## Linux Installation

### Automatic Installation

1. **Download** ProTraderBot package
2. **Extract** and make installer executable:
   ```bash
   tar -xzf protraderbot-v2.0.0.tar.gz
   cd protraderbot/Installer
   chmod +x install_linux.sh
   ./install_linux.sh
   ```
3. **Follow** prompts (default: `~/ProTraderBot`)

### Install Dependencies (if needed)

**Ubuntu/Debian:**
```bash
# Python
sudo apt update
sudo apt install python3.10 python3-pip python3-venv

# Node.js (via NodeSource)
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
sudo apt install nodejs
```

**Fedora:**
```bash
sudo dnf install python3 python3-pip nodejs npm
```

**Arch Linux:**
```bash
sudo pacman -S python python-pip nodejs npm
```

### Running MT5 on Linux

MetaTrader 5 runs via Wine:

```bash
# Install Wine
sudo apt install wine64 wine32

# Download and install MT5
wget https://download.mql5.com/cdn/web/metaquotes.software.corp/mt5/mt5setup.exe
wine mt5setup.exe
```

**EA Location with Wine:**
```
~/.wine/drive_c/Program Files/MetaTrader 5/MQL5/Experts/
```

---

## macOS Installation

### Prerequisites

Install Homebrew if not present:
```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

Install required software:
```bash
brew install python@3.10 node
```

### Installation

```bash
cd protraderbot/Installer
chmod +x install_linux.sh
./install_linux.sh
```

### Running MT5 on macOS

Use CrossOver or Parallels Desktop:
1. Install CrossOver from [CodeWeavers](https://www.codeweavers.com/)
2. Create a new bottle
3. Install MetaTrader 5

---

## Manual Installation

If automatic installation fails, follow these steps:

### Step 1: Create Directory Structure

```bash
mkdir -p ~/ProTraderBot/{EA/Include,Dashboard/{backend,frontend},Database,Logs,Config}
```

### Step 2: Copy Files

```bash
# Copy EA files
cp EA/ProTraderBot.mq5 ~/ProTraderBot/EA/
cp EA/Include/*.mqh ~/ProTraderBot/EA/Include/

# Copy Dashboard
cp -r Dashboard/backend/* ~/ProTraderBot/Dashboard/backend/
cp -r Dashboard/frontend/* ~/ProTraderBot/Dashboard/frontend/
```

### Step 3: Install Backend

```bash
cd ~/ProTraderBot/Dashboard/backend

# Create virtual environment
python3 -m venv venv

# Activate (Linux/Mac)
source venv/bin/activate

# Activate (Windows)
# venv\Scripts\activate

# Install dependencies
pip install --upgrade pip
pip install -r requirements.txt
```

**requirements.txt contents:**
```
fastapi>=0.104.0
uvicorn[standard]>=0.24.0
python-jose[cryptography]>=3.3.0
passlib[bcrypt]>=1.7.4
python-multipart>=0.0.6
sqlalchemy>=2.0.0
aiosqlite>=0.19.0
httpx>=0.25.0
websockets>=12.0
python-dotenv>=1.0.0
pydantic>=2.5.0
pydantic-settings>=2.1.0
tensorflow>=2.15.0
numpy>=1.24.0
pandas>=2.0.0
scikit-learn>=1.3.0
ta-lib>=0.4.28
apscheduler>=3.10.0
aiofiles>=23.2.0
```

### Step 4: Install Frontend

```bash
cd ~/ProTraderBot/Dashboard/frontend
npm install
```

**Check package.json has these dependencies:**
```json
{
  "dependencies": {
    "react": "^18.2.0",
    "react-dom": "^18.2.0",
    "react-router-dom": "^6.21.0",
    "@reduxjs/toolkit": "^2.0.1",
    "react-redux": "^9.0.4",
    "axios": "^1.6.2",
    "socket.io-client": "^4.7.2",
    "recharts": "^2.10.3",
    "lucide-react": "^0.303.0",
    "date-fns": "^3.0.6",
    "react-hot-toast": "^2.4.1",
    "i18next": "^23.7.0",
    "react-i18next": "^14.0.0"
  }
}
```

### Step 5: Create Configuration

Create `Dashboard/backend/.env`:
```env
HOST=0.0.0.0
PORT=8000
SECRET_KEY=your-secret-key-here
DATABASE_URL=sqlite:///./protrader.db
MT5_FILES_PATH=/path/to/mt5/MQL5/Files
```

Create `Dashboard/frontend/.env`:
```env
VITE_API_URL=http://localhost:8000
VITE_WS_URL=ws://localhost:8000
```

### Step 6: Build Frontend (Production)

```bash
cd ~/ProTraderBot/Dashboard/frontend
npm run build
```

---

## MetaTrader 5 Setup

### Step 1: Copy EA Files

**Windows Default Path:**
```
C:\Program Files\MetaTrader 5\MQL5\Experts\ProTraderBot\
```

**Copy these files:**
```
ProTraderBot.mq5
Include/
├── GridMartingale.mqh
└── MLPrediction.mqh
```

### Step 2: Compile EA

1. Open **MetaEditor** (F4 in MT5)
2. Navigate to `Experts > ProTraderBot > ProTraderBot.mq5`
3. Press **F7** to compile
4. Check for errors in output

### Step 3: Enable Web Requests

1. In MT5, go to **Tools > Options**
2. Select **Expert Advisors** tab
3. Check **"Allow WebRequest for listed URL"**
4. Add: `http://localhost:8000`
5. Click **OK**

### Step 4: Attach EA to Chart

1. Open desired chart (e.g., EURUSD M15)
2. In Navigator (Ctrl+N), expand **Expert Advisors**
3. Drag **ProTraderBot** onto chart
4. Configure settings in popup dialog
5. Click **OK**
6. Enable **AutoTrading** button in toolbar

---

## Configuration

### Backend Configuration

Edit `Dashboard/backend/.env`:

```env
# Server
HOST=0.0.0.0
PORT=8000
DEBUG=false

# Security
SECRET_KEY=change-this-to-random-string
JWT_ALGORITHM=HS256
JWT_EXPIRATION_HOURS=24

# Database
DATABASE_URL=sqlite:///./protrader.db

# MT5 Communication
MT5_FILES_PATH=C:/Users/YourName/AppData/Roaming/MetaQuotes/Terminal/YOUR_TERMINAL_ID/MQL5/Files

# Telegram (optional)
TELEGRAM_BOT_TOKEN=your-bot-token
TELEGRAM_CHAT_ID=your-chat-id

# Email (optional)
SMTP_HOST=smtp.gmail.com
SMTP_PORT=587
SMTP_USER=your-email@gmail.com
SMTP_PASSWORD=your-app-password
```

### Finding MT5 Files Path

1. In MT5, go to **File > Open Data Folder**
2. Navigate to `MQL5/Files`
3. Copy the full path

### EA Configuration

Configure via Dashboard Settings page or MT5 EA parameters:

| Parameter | Default | Description |
|-----------|---------|-------------|
| RiskPercent | 1.0 | Risk per trade (%) |
| MaxDailyLoss | 5.0 | Max daily loss (%) |
| MaxDrawdown | 10.0 | Max drawdown (%) |
| EnableMA | true | MA Crossover strategy |
| EnableRSI | true | RSI+Stochastic strategy |
| EnableBollinger | false | Bollinger Bands strategy |
| EnableML | false | ML predictions |
| MagicNumber | 123456 | EA identifier |

---

## Verification

### Test Backend

```bash
cd Dashboard/backend
source venv/bin/activate  # or venv\Scripts\activate on Windows
python -m uvicorn main:app --reload

# Should see:
# INFO:     Uvicorn running on http://0.0.0.0:8000
```

Visit http://localhost:8000/docs to see API documentation.

### Test Frontend

```bash
cd Dashboard/frontend
npm run dev

# Should see:
# VITE ready in xxx ms
# Local: http://localhost:5173/
```

Visit http://localhost:5173 to see dashboard.

### Test EA Connection

1. Start Dashboard (both backend and frontend)
2. Attach EA to chart in MT5
3. Check Experts tab in MT5 for connection messages
4. Check Dashboard for live data

---

## Troubleshooting

### Python Errors

**"pip not found":**
```bash
python -m ensurepip --upgrade
```

**"Module not found":**
```bash
pip install --upgrade -r requirements.txt
```

**TensorFlow GPU issues:**
```bash
pip install tensorflow-cpu  # Use CPU version instead
```

### Node.js Errors

**"npm command not found":**
Reinstall Node.js from [nodejs.org](https://nodejs.org)

**"EACCES permission denied":**
```bash
sudo chown -R $(whoami) ~/.npm
npm cache clean --force
npm install
```

### EA Compilation Errors

**"'xxx' - undeclared identifier":**
- Ensure all Include files are in correct folder
- Check file paths in #include statements

**"Cannot open file":**
- Verify file exists in Include folder
- Check file permissions

### Connection Issues

**EA not connecting to Dashboard:**
1. Verify Dashboard is running on port 8000
2. Check Windows Firewall allows port 8000
3. Add `http://localhost:8000` to MT5 WebRequest URLs
4. Check EA logs in MT5 Experts tab

**WebSocket disconnecting:**
1. Check network stability
2. Verify no proxy blocking WebSocket
3. Try increasing reconnection timeout

### Dashboard Issues

**Blank page:**
1. Clear browser cache
2. Check browser console (F12) for errors
3. Verify API URL in frontend `.env`

**API errors:**
1. Check backend logs
2. Verify database file exists
3. Check SECRET_KEY is set

---

## Updating

### Update Backend

```bash
cd Dashboard/backend
source venv/bin/activate
pip install --upgrade -r requirements.txt
```

### Update Frontend

```bash
cd Dashboard/frontend
npm update
npm run build
```

### Update EA

1. Replace `.mq5` and `.mqh` files
2. Recompile in MetaEditor
3. Remove EA from chart
4. Re-attach EA to chart

---

## Uninstallation

### Windows
```batch
rmdir /s /q "%USERPROFILE%\ProTraderBot"
del "%USERPROFILE%\Desktop\ProTraderBot.lnk"
```

### Linux/Mac
```bash
rm -rf ~/ProTraderBot
rm ~/.local/share/applications/protraderbot.desktop
```

### Remove from MT5
Delete folder: `MT5/MQL5/Experts/ProTraderBot/`

---

## Next Steps

After successful installation:
1. Read the [User Manual](USER_MANUAL.md)
2. Configure EA settings for your strategy
3. Test on demo account first
4. Set up notifications (Telegram/Email)
5. Monitor via Dashboard

**Need help?** See [README.md](README.md) for support options.
