@echo off
setlocal EnableDelayedExpansion

if "%~1"=="" (
    echo Fehler: Server-URL fehlt.
    echo Aufruf:
    echo   %~nx0 https://192.168.0.100:10443
    exit /b 1
)

set "SERVER_URL=%~1"
set "SCRIPT_DIR=%~dp0"
set "LOG_DIR=%SCRIPT_DIR%..\..\..\..\data\log"

REM Log-Verzeichnis sicherstellen
if not exist "%LOG_DIR%" mkdir "%LOG_DIR%"

REM Aktuelles Datum im Format YYYY-MM-DD ermitteln
for /f %%i in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd"') do set "LOG_DATE=%%i"

REM Tagesbezogene Logdatei mit dynamischem Skriptnamen
set "LOGFILE=%LOG_DIR%\%~nx0.%LOG_DATE%.log"

REM Logdateien löschen, die älter als 7 Tage sind
powershell -NoProfile -Command ^
    "Get-ChildItem -Path '%LOG_DIR%' -Filter '%~nx0.*.log' -File | Where-Object { $_.LastWriteTime -lt (Get-Date).AddDays(-7) } | Remove-Item -Force"

echo logfile: %LOGFILE%

(
    echo ==================================================
    echo Start: %DATE% %TIME%

    curl -k "%SERVER_URL%/doku.php?id=start&do=kanboard_sync"

    echo.
    echo ExitCode: !ERRORLEVEL!
    echo Ende: %DATE% %TIME%
    echo.
) >> "%LOGFILE%" 2>&1

endlocal
