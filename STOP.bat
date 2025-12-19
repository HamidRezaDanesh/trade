@echo off
echo Stopping ProTraderBot...
taskkill /FI "WINDOWTITLE eq ProTraderBot-Backend*" /F 2>nul
taskkill /FI "WINDOWTITLE eq ProTraderBot-Dashboard*" /F 2>nul
echo Done.
timeout /t 2 >nul
