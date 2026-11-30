
@echo off
setlocal

set LOG=C:\Users\mkoni\LCResearchFeed\scheduler_log.txt
set PROJECT=C:\Users\mkoni\LCResearchFeed

echo Starting Long COVID research session...

powershell -Command "Add-Content '%LOG%' ('[' + (Get-Date) + '] Starting session')"
powershell -Command "Add-Content '%LOG%' ('Session: ' + $env:SESSIONNAME)"

REM --------------------------------
REM Load Qwen in LM Studio
REM --------------------------------

echo Loading Qwen2.5 7B...

echo Loading Qwen2.5 7B... >> "%LOG%"

lms load qwen2.5-7b-instruct >> "%LOG%" 2>&1

if errorlevel 1 (
    echo ERROR: Qwen failed to load.
    echo ERROR: Qwen failed to load. >> "%LOG%"
    pause
    exit /b 1
)

echo Qwen loaded successfully.
echo Qwen loaded successfully. >> "%LOG%"

REM --------------------------------
REM Start local API server
REM --------------------------------

lms server start >> "%LOG%" 2>&1

REM --------------------------------
REM Start paper scraper
REM --------------------------------

cd /d "%PROJECT%"

echo Starting Long COVID scraper...

powershell -Command "python lc_scraper.py 2>&1 | Tee-Object -FilePath '%LOG%' -Append"

REM --------------------------------
REM Finish
REM --------------------------------

powershell -Command "Add-Content '%LOG%' ('Session finished: ' + (Get-Date))"
powershell -Command "Add-Content '%LOG%' '------------------------------'"

endlocal
