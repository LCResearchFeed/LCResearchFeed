
@echo off
setlocal

REM ==========================================
REM LONG COVID RESEARCH FEED
REM Startup, Qwen loading, scraping and shutdown
REM ==========================================

set "LOG=C:\Users\mkoni\LCResearchFeed\scheduler_log.txt"
set "PROJECT=C:\Users\mkoni\LCResearchFeed"

echo ========================================== >> "%LOG%"
echo [%DATE% %TIME%] Starting research session >> "%LOG%"

REM ------------------------------------------
REM 1. Load Qwen in LM Studio
REM ------------------------------------------

echo Starting Qwen2.5 7B...
echo [%TIME%] Loading Qwen2.5 7B... >> "%LOG%"

lms load qwen2.5-7b-instruct >> "%LOG%" 2>&1

if errorlevel 1 (
    echo ERROR: Qwen failed to load.
    echo [%TIME%] ERROR: Qwen failed to load. >> "%LOG%"
    goto SHUTDOWN
)

echo Qwen loaded successfully.
echo [%TIME%] Qwen loaded successfully. >> "%LOG%"

REM ------------------------------------------
REM 2. Start LM Studio API server
REM ------------------------------------------

echo Starting LM Studio API server...
echo [%TIME%] Starting API server... >> "%LOG%"

lms server start >> "%LOG%" 2>&1

REM ------------------------------------------
REM 3. Run Long COVID paper scraper
REM ------------------------------------------

echo Starting Long COVID scraper...
echo [%TIME%] Starting scraper... >> "%LOG%"

cd /d "%PROJECT%"

powershell -NoProfile -Command "python -u lc_scraper.py 2>&1 | Tee-Object -FilePath '%LOG%' -Append"

set "SCRAPER_EXIT=%ERRORLEVEL%"

echo [%TIME%] Scraper finished with exit code %SCRAPER_EXIT%. >> "%LOG%"

REM ------------------------------------------
REM 4. Shut down Qwen and LM Studio
REM ------------------------------------------

:SHUTDOWN

echo.
echo Shutting down LM Studio...

echo [%TIME%] Unloading models... >> "%LOG%"

lms unload --all >> "%LOG%" 2>&1

echo [%TIME%] Stopping LM Studio server... >> "%LOG%"

lms server stop >> "%LOG%" 2>&1

echo [%TIME%] Closing LM Studio application... >> "%LOG%"

taskkill /IM "LM Studio.exe" /T /F >> "%LOG%" 2>&1

REM ------------------------------------------
REM 5. Finish
REM ------------------------------------------

echo [%DATE% %TIME%] Session completed >> "%LOG%"
echo ------------------------------------------ >> "%LOG%"

echo.
echo Long COVID research session completed.
echo LM Studio has been shut down.
echo.

endlocal
exit /b
