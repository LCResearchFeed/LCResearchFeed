
@echo off
setlocal EnableExtensions

REM ==========================================
REM LONG COVID RESEARCH FEED
REM Automatic LM Studio + Qwen + Scraper
REM ==========================================

set "LOG=C:\Users\mkoni\LCResearchFeed\scheduler_log.txt"
set "PROJECT=C:\Users\mkoni\LCResearchFeed"
set "MODEL=qwen2.5-7b-instruct"

echo ========================================== >> "%LOG%"
echo [%DATE% %TIME%] Starting research session >> "%LOG%"

REM ------------------------------------------
REM 1. Start LM Studio
REM ------------------------------------------

echo Starting LM Studio...

lms server start >> "%LOG%" 2>&1

timeout /t 5 /nobreak >nul

REM ------------------------------------------
REM 2. Load Qwen
REM ------------------------------------------

echo Loading Qwen2.5 7B...

echo [%TIME%] Loading %MODEL%... >> "%LOG%"

lms load "%MODEL%" >> "%LOG%" 2>&1

if errorlevel 1 (
    echo ERROR: Qwen failed to load.
    echo [%TIME%] ERROR: Qwen failed to load. >> "%LOG%"
    goto SHUTDOWN
)

echo Qwen loaded successfully.
echo [%TIME%] Qwen loaded successfully. >> "%LOG%"

REM ------------------------------------------
REM 3. Start API server
REM ------------------------------------------

echo Starting LM Studio API server...

lms server start >> "%LOG%" 2>&1

REM ------------------------------------------
REM 4. Run Long COVID scraper
REM ------------------------------------------

echo Starting Long COVID scraper...

cd /d "%PROJECT%"

if errorlevel 1 (
    echo ERROR: Project directory not found.
    echo [%TIME%] ERROR: Project directory not found. >> "%LOG%"
    goto SHUTDOWN
)

powershell -NoProfile -Command "python -u lc_scraper.py 2>&1 | Tee-Object -FilePath '%LOG%' -Append"

set "SCRAPER_EXIT=%ERRORLEVEL%"

echo [%TIME%] Scraper finished. Exit code: %SCRAPER_EXIT% >> "%LOG%"

REM ------------------------------------------
REM 5. Shut down Qwen and LM Studio
REM ------------------------------------------

:SHUTDOWN

echo.
echo Shutting down Qwen...

echo [%TIME%] Unloading models... >> "%LOG%"

lms unload --all >> "%LOG%" 2>&1

echo Stopping LM Studio API server...

lms server stop >> "%LOG%" 2>&1

echo Closing LM Studio application...

echo [%TIME%] Closing LM Studio... >> "%LOG%"

REM Gracefully close LM Studio windows

powershell -NoProfile -Command ^
 "$procs = Get-CimInstance Win32_Process | Where-Object { $_.Name -match 'LM Studio' }; ^
 foreach ($item in $procs) { ^
     $p = Get-Process -Id $item.ProcessId -ErrorAction SilentlyContinue; ^
     if ($p) { $null = $p.CloseMainWindow() } ^
 }; ^
 Start-Sleep -Seconds 5; ^
 $remaining = Get-CimInstance Win32_Process | Where-Object { $_.Name -match 'LM Studio' }; ^
 foreach ($item in $remaining) { ^
     Stop-Process -Id $item.ProcessId -Force -ErrorAction SilentlyContinue ^
 }"

REM ------------------------------------------
REM 6. Record completion
REM ------------------------------------------

echo [%DATE% %TIME%] LM Studio shutdown completed. >> "%LOG%"
echo [%DATE% %TIME%] Research session completed. >> "%LOG%"
echo ------------------------------------------ >> "%LOG%"

echo.
echo ==========================================
echo Long COVID research session completed.
echo LM Studio shutdown requested.
echo ==========================================

endlocal
exit /b
