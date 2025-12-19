# ProTraderBot API Documentation

## Overview

ProTraderBot exposes a RESTful API for communication between the EA, Dashboard, and external services.

**Base URL:** `http://localhost:8000`
**API Documentation:** `http://localhost:8000/docs` (Swagger UI)
**Alternative Docs:** `http://localhost:8000/redoc` (ReDoc)

---

## Authentication

### JWT Token Authentication

Most endpoints require JWT authentication.

**Obtain Token:**
```http
POST /api/auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "yourpassword"
}
```

**Response:**
```json
{
  "access_token": "eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...",
  "token_type": "bearer",
  "expires_in": 86400
}
```

**Use Token:**
```http
GET /api/ea/data
Authorization: Bearer eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

---

## API Endpoints

### Authentication

#### Register User
```http
POST /api/auth/register
```

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "securepassword",
  "name": "John Doe"
}
```

**Response:** `201 Created`
```json
{
  "id": 1,
  "email": "user@example.com",
  "name": "John Doe",
  "created_at": "2024-12-15T10:30:00Z"
}
```

#### Login
```http
POST /api/auth/login
```

**Request Body:**
```json
{
  "email": "user@example.com",
  "password": "securepassword"
}
```

**Response:** `200 OK`
```json
{
  "access_token": "eyJ...",
  "token_type": "bearer",
  "expires_in": 86400,
  "user": {
    "id": 1,
    "email": "user@example.com",
    "name": "John Doe"
  }
}
```

#### Get Current User
```http
GET /api/auth/me
Authorization: Bearer {token}
```

**Response:** `200 OK`
```json
{
  "id": 1,
  "email": "user@example.com",
  "name": "John Doe",
  "created_at": "2024-12-15T10:30:00Z"
}
```

---

### EA Data

#### Get Full EA Data
```http
GET /api/ea/data
Authorization: Bearer {token}
```

**Response:** `200 OK`
```json
{
  "account": {
    "balance": 10000.00,
    "equity": 10150.50,
    "margin": 500.00,
    "free_margin": 9650.50,
    "margin_level": 2030.10,
    "profit": 150.50,
    "login": 12345678,
    "server": "Broker-Server",
    "leverage": 100,
    "currency": "USD"
  },
  "positions": [...],
  "statistics": {...},
  "settings": {...},
  "status": "connected",
  "last_update": "2024-12-15T10:30:00Z"
}
```

#### Get Account Info
```http
GET /api/ea/account
Authorization: Bearer {token}
```

**Response:** `200 OK`
```json
{
  "balance": 10000.00,
  "equity": 10150.50,
  "margin": 500.00,
  "free_margin": 9650.50,
  "margin_level": 2030.10,
  "profit": 150.50,
  "login": 12345678,
  "server": "Broker-Server",
  "leverage": 100,
  "currency": "USD"
}
```

#### Get Open Positions
```http
GET /api/ea/positions
Authorization: Bearer {token}
```

**Response:** `200 OK`
```json
{
  "positions": [
    {
      "ticket": 123456789,
      "symbol": "EURUSD",
      "type": "buy",
      "volume": 0.1,
      "open_price": 1.08500,
      "current_price": 1.08650,
      "stop_loss": 1.08200,
      "take_profit": 1.09000,
      "profit": 15.00,
      "swap": -0.50,
      "commission": -0.70,
      "open_time": "2024-12-15T08:30:00Z",
      "magic": 123456,
      "comment": "ProTraderBot MA"
    }
  ],
  "count": 1,
  "total_profit": 15.00
}
```

#### Get Statistics
```http
GET /api/ea/statistics
Authorization: Bearer {token}
```

**Response:** `200 OK`
```json
{
  "total_trades": 150,
  "winning_trades": 90,
  "losing_trades": 60,
  "win_rate": 60.0,
  "total_profit": 2500.00,
  "total_loss": 1200.00,
  "net_profit": 1300.00,
  "profit_factor": 2.08,
  "average_win": 27.78,
  "average_loss": 20.00,
  "largest_win": 150.00,
  "largest_loss": 75.00,
  "max_drawdown": 8.5,
  "max_drawdown_amount": 850.00,
  "sharpe_ratio": 1.45,
  "average_trade_duration": 240,
  "today_trades": 5,
  "today_profit": 75.50,
  "this_week_profit": 350.00,
  "this_month_profit": 1300.00
}
```

#### Send Command to EA
```http
POST /api/ea/command
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "command": "close_all",
  "params": {
    "symbol": "EURUSD"
  }
}
```

**Available Commands:**
| Command | Description | Params |
|---------|-------------|--------|
| `close_all` | Close all positions | `symbol` (optional) |
| `close_position` | Close specific position | `ticket` |
| `modify_position` | Modify SL/TP | `ticket`, `sl`, `tp` |
| `pause_trading` | Pause EA | - |
| `resume_trading` | Resume EA | - |
| `refresh_data` | Force data refresh | - |

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Command sent successfully",
  "command_id": "cmd_123456"
}
```

#### Close Position
```http
POST /api/ea/close-position/{ticket}
Authorization: Bearer {token}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Position 123456789 closed",
  "profit": 15.50
}
```

#### Close All Positions
```http
POST /api/ea/close-all
Authorization: Bearer {token}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "closed_count": 3,
  "total_profit": 45.75
}
```

---

### Trade History

#### Get Trade History
```http
GET /api/history
Authorization: Bearer {token}
```

**Query Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| `page` | int | Page number (default: 1) |
| `limit` | int | Items per page (default: 20) |
| `symbol` | string | Filter by symbol |
| `type` | string | Filter by type (buy/sell) |
| `start_date` | string | Start date (ISO format) |
| `end_date` | string | End date (ISO format) |
| `min_profit` | float | Minimum profit |
| `max_profit` | float | Maximum profit |
| `sort_by` | string | Sort field |
| `sort_order` | string | asc/desc |

**Example:**
```http
GET /api/history?symbol=EURUSD&start_date=2024-12-01&limit=50
```

**Response:** `200 OK`
```json
{
  "trades": [
    {
      "id": 1,
      "ticket": 123456789,
      "symbol": "EURUSD",
      "type": "buy",
      "volume": 0.1,
      "open_price": 1.08500,
      "close_price": 1.08650,
      "stop_loss": 1.08200,
      "take_profit": 1.09000,
      "profit": 15.00,
      "swap": -0.50,
      "commission": -0.70,
      "open_time": "2024-12-15T08:30:00Z",
      "close_time": "2024-12-15T12:45:00Z",
      "duration_minutes": 255,
      "magic": 123456,
      "comment": "ProTraderBot MA",
      "close_reason": "take_profit"
    }
  ],
  "pagination": {
    "page": 1,
    "limit": 20,
    "total": 150,
    "pages": 8
  },
  "summary": {
    "total_profit": 1300.00,
    "total_trades": 150,
    "win_rate": 60.0
  }
}
```

#### Export Trade History
```http
GET /api/history/export
Authorization: Bearer {token}
```

**Query Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| `format` | string | csv/json/xlsx |
| `start_date` | string | Start date |
| `end_date` | string | End date |

**Response:** File download

---

### Settings

#### Get Current Settings
```http
GET /api/settings
Authorization: Bearer {token}
```

**Response:** `200 OK`
```json
{
  "risk_management": {
    "risk_percent": 1.0,
    "max_daily_loss": 5.0,
    "max_drawdown": 10.0,
    "profit_target": 0,
    "max_spread": 3.0,
    "max_slippage": 2.0
  },
  "position_management": {
    "trailing_stop_enabled": true,
    "trailing_start": 20,
    "trailing_step": 10,
    "break_even_enabled": true,
    "break_even_trigger": 15,
    "break_even_offset": 1,
    "partial_close_enabled": false,
    "partial_close_percent": 50,
    "partial_close_pips": 30
  },
  "strategies": {
    "enable_ma": true,
    "enable_rsi": true,
    "enable_bollinger": false,
    "enable_price_action": false,
    "enable_grid": false,
    "enable_martingale": false,
    "enable_ml": false
  },
  "sessions": {
    "trade_asian": false,
    "trade_london": true,
    "trade_newyork": true,
    "asian_start": "00:00",
    "asian_end": "09:00",
    "london_start": "08:00",
    "london_end": "17:00",
    "newyork_start": "13:00",
    "newyork_end": "22:00"
  },
  "news_filter": {
    "enabled": true,
    "minutes_before": 30,
    "minutes_after": 30,
    "filter_high": true,
    "filter_medium": false,
    "filter_low": false,
    "currencies": ["USD", "EUR", "GBP"]
  },
  "notifications": {
    "telegram_enabled": false,
    "telegram_token": "",
    "telegram_chat_id": "",
    "email_enabled": false,
    "email_address": "",
    "alert_trade_open": true,
    "alert_trade_close": true,
    "alert_daily_report": true,
    "alert_risk_warning": true
  },
  "advanced": {
    "magic_number": 123456,
    "max_positions": 5,
    "comment": "ProTraderBot"
  }
}
```

#### Update Settings
```http
POST /api/settings
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:** (partial update supported)
```json
{
  "risk_management": {
    "risk_percent": 1.5,
    "max_daily_loss": 3.0
  },
  "strategies": {
    "enable_ml": true
  }
}
```

**Response:** `200 OK`
```json
{
  "success": true,
  "message": "Settings updated",
  "settings": {...}
}
```

---

### News/Economic Calendar

#### Get Economic Events
```http
GET /api/news
Authorization: Bearer {token}
```

**Query Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| `date` | string | Date (YYYY-MM-DD) |
| `currencies` | string | Comma-separated currencies |
| `impact` | string | high,medium,low |

**Example:**
```http
GET /api/news?date=2024-12-15&currencies=USD,EUR&impact=high
```

**Response:** `200 OK`
```json
{
  "events": [
    {
      "id": "evt_123",
      "title": "Non-Farm Payrolls",
      "currency": "USD",
      "country": "United States",
      "date": "2024-12-15",
      "time": "13:30",
      "datetime": "2024-12-15T13:30:00Z",
      "impact": "high",
      "forecast": "200K",
      "previous": "180K",
      "actual": null,
      "is_upcoming": true
    }
  ],
  "count": 15,
  "date": "2024-12-15"
}
```

---

### Logs

#### Get Log Entries
```http
GET /api/logs
Authorization: Bearer {token}
```

**Query Parameters:**
| Parameter | Type | Description |
|-----------|------|-------------|
| `level` | string | error,warning,info,debug |
| `source` | string | EA,API,ML,News |
| `search` | string | Search text |
| `limit` | int | Max entries |
| `since` | string | Entries after timestamp |

**Response:** `200 OK`
```json
{
  "logs": [
    {
      "id": 1,
      "timestamp": "2024-12-15T10:30:00Z",
      "level": "info",
      "source": "EA",
      "message": "Position opened: EURUSD Buy 0.1 @ 1.08500",
      "details": {
        "ticket": 123456789,
        "symbol": "EURUSD"
      }
    }
  ],
  "count": 100
}
```

---

### System/VPS Monitoring

#### Get System Status
```http
GET /api/system/status
Authorization: Bearer {token}
```

**Response:** `200 OK`
```json
{
  "cpu": {
    "percent": 35.5,
    "cores": 4,
    "frequency": 2400
  },
  "memory": {
    "percent": 62.3,
    "total": 8589934592,
    "used": 5348769792,
    "available": 3241164800
  },
  "disk": {
    "percent": 45.2,
    "total": 107374182400,
    "used": 48544854016,
    "free": 58829328384
  },
  "network": {
    "bytes_sent": 1234567890,
    "bytes_recv": 9876543210,
    "ping_broker": 25,
    "ping_api": 5
  },
  "services": {
    "mt5": {
      "status": "running",
      "latency": 25
    },
    "api": {
      "status": "running",
      "latency": 5
    },
    "ml": {
      "status": "running",
      "latency": 150
    }
  },
  "uptime": 86400,
  "last_update": "2024-12-15T10:30:00Z"
}
```

---

### ML Predictions

#### Get ML Prediction
```http
POST /api/ml/predict
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "symbol": "EURUSD",
  "timeframe": "H1",
  "bars": 100
}
```

**Response:** `200 OK`
```json
{
  "symbol": "EURUSD",
  "timeframe": "H1",
  "prediction": {
    "signal": "buy",
    "confidence": 0.78,
    "predicted_change": 0.0015,
    "predicted_direction": 1,
    "features_used": ["rsi", "macd", "ema", "atr"]
  },
  "model": {
    "type": "lstm",
    "version": "2.0.0",
    "accuracy": 0.65
  },
  "timestamp": "2024-12-15T10:30:00Z"
}
```

#### Get ML Model Status
```http
GET /api/ml/status
Authorization: Bearer {token}
```

**Response:** `200 OK`
```json
{
  "status": "ready",
  "model_loaded": true,
  "model_type": "lstm",
  "last_training": "2024-12-01T00:00:00Z",
  "accuracy": 0.65,
  "symbols_supported": ["EURUSD", "GBPUSD", "USDJPY"]
}
```

---

### Backtesting

#### Run Backtest
```http
POST /api/backtest/run
Authorization: Bearer {token}
Content-Type: application/json
```

**Request Body:**
```json
{
  "symbol": "EURUSD",
  "timeframe": "H1",
  "start_date": "2024-01-01",
  "end_date": "2024-12-01",
  "initial_balance": 10000,
  "strategy": "ma_crossover",
  "settings": {
    "fast_ma": 10,
    "slow_ma": 20,
    "risk_percent": 1.0
  }
}
```

**Response:** `202 Accepted`
```json
{
  "backtest_id": "bt_123456",
  "status": "running",
  "progress": 0,
  "estimated_time": 120
}
```

#### Get Backtest Status
```http
GET /api/backtest/{backtest_id}
Authorization: Bearer {token}
```

**Response:** `200 OK`
```json
{
  "backtest_id": "bt_123456",
  "status": "completed",
  "progress": 100,
  "results": {
    "total_profit": 2500.00,
    "total_trades": 150,
    "winning_trades": 90,
    "losing_trades": 60,
    "win_rate": 60.0,
    "profit_factor": 2.08,
    "max_drawdown": 8.5,
    "sharpe_ratio": 1.45,
    "equity_curve": [...],
    "monthly_returns": [...]
  }
}
```

---

## WebSocket API

### Connection
```javascript
const ws = new WebSocket('ws://localhost:8000/ws');

ws.onopen = () => {
  // Authenticate
  ws.send(JSON.stringify({
    type: 'auth',
    token: 'your-jwt-token'
  }));
};
```

### Events

#### Subscribe to Events
```json
{
  "type": "subscribe",
  "channels": ["account", "positions", "trades", "logs"]
}
```

#### Account Update
```json
{
  "type": "account_update",
  "data": {
    "balance": 10000.00,
    "equity": 10150.50,
    "profit": 150.50
  }
}
```

#### Position Update
```json
{
  "type": "position_update",
  "data": {
    "ticket": 123456789,
    "profit": 15.50,
    "action": "modified"
  }
}
```

#### New Trade
```json
{
  "type": "trade_opened",
  "data": {
    "ticket": 123456789,
    "symbol": "EURUSD",
    "type": "buy",
    "volume": 0.1
  }
}
```

#### Trade Closed
```json
{
  "type": "trade_closed",
  "data": {
    "ticket": 123456789,
    "profit": 15.50,
    "close_reason": "take_profit"
  }
}
```

#### Log Entry
```json
{
  "type": "log",
  "data": {
    "level": "info",
    "message": "Position opened",
    "timestamp": "2024-12-15T10:30:00Z"
  }
}
```

---

## Error Responses

### Error Format
```json
{
  "error": {
    "code": "ERROR_CODE",
    "message": "Human readable message",
    "details": {}
  }
}
```

### Error Codes

| Code | HTTP Status | Description |
|------|-------------|-------------|
| `UNAUTHORIZED` | 401 | Invalid or missing token |
| `FORBIDDEN` | 403 | Insufficient permissions |
| `NOT_FOUND` | 404 | Resource not found |
| `VALIDATION_ERROR` | 422 | Invalid request data |
| `EA_NOT_CONNECTED` | 503 | EA is not connected |
| `RATE_LIMITED` | 429 | Too many requests |
| `INTERNAL_ERROR` | 500 | Server error |

---

## Rate Limiting

| Endpoint Category | Limit |
|-------------------|-------|
| Authentication | 5/minute |
| Read Operations | 60/minute |
| Write Operations | 30/minute |
| WebSocket | 100 messages/minute |

---

## SDKs & Examples

### Python
```python
import requests

BASE_URL = "http://localhost:8000"
TOKEN = "your-jwt-token"

headers = {"Authorization": f"Bearer {TOKEN}"}

# Get account info
response = requests.get(f"{BASE_URL}/api/ea/account", headers=headers)
account = response.json()
print(f"Balance: {account['balance']}")
```

### JavaScript
```javascript
const API_URL = 'http://localhost:8000';
const TOKEN = 'your-jwt-token';

async function getAccount() {
  const response = await fetch(`${API_URL}/api/ea/account`, {
    headers: { 'Authorization': `Bearer ${TOKEN}` }
  });
  return response.json();
}
```

### cURL
```bash
# Get account info
curl -X GET "http://localhost:8000/api/ea/account" \
  -H "Authorization: Bearer your-jwt-token"

# Close position
curl -X POST "http://localhost:8000/api/ea/close-position/123456789" \
  -H "Authorization: Bearer your-jwt-token"
```

---

*API Version: 2.0.0*
*Last Updated: December 2024*
