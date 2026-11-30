@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul

REM ============================================================================
REM HumanitZ Dedicated Server 啟動腳本 (Windows)
REM 支援自動偵測不同版本資料夾下的執行檔名稱
REM ============================================================================

set "REPO_ROOT=%~dp0.."
for %%I in ("%REPO_ROOT%") do set "REPO_ROOT=%%~fI"
set "SERVER_DIR=%REPO_ROOT%\server"

set "GAME_PORT=7777"
set "QUERY_PORT=27015"
set "SERVER_EXE="

if exist "%SERVER_DIR%\HumanitZServer.exe" (
    set "SERVER_EXE=%SERVER_DIR%\HumanitZServer.exe"
) else if exist "%SERVER_DIR%\TSSGameServer.exe" (
    set "SERVER_EXE=%SERVER_DIR%\TSSGameServer.exe"
) else if exist "%SERVER_DIR%\HumanitZServer\Binaries\Win64\HumanitZServer-Win64-Shipping.exe" (
    set "SERVER_EXE=%SERVER_DIR%\HumanitZServer\Binaries\Win64\HumanitZServer-Win64-Shipping.exe"
)

if "%SERVER_EXE%"=="" (
    echo [錯誤] 在 "%SERVER_DIR%" 找不到伺服端執行檔。
    echo 請確認已執行 scripts\install_or_update.bat，或將 Steam 下載的伺服端路徑調整為 "%SERVER_DIR%"。
    if /i not "%CI%"=="true" if /i not "%NO_PAUSE%"=="1" pause
    exit /b 1
)

set "REF_INI=%SERVER_DIR%\HumanitZServer\REF_GameServerSettings.ini"
set "ACTIVE_INI=%SERVER_DIR%\HumanitZServer\GameServerSettings.ini"
if exist "%REF_INI%" (
    if not exist "%ACTIVE_INI%" (
        echo [初始化] 找不到 GameServerSettings.ini，自動從 REF_GameServerSettings.ini 建立並將 MaxPlayers 設為 8...
        powershell -NoProfile -Command "$c = [System.IO.File]::ReadAllText($env:REF_INI); $c = [regex]::Replace($c, '(?m)^MaxPlayers=\d+', 'MaxPlayers=8'); [System.IO.File]::WriteAllText($env:ACTIVE_INI, $c)"
    )
)

echo ============================================================================
echo 正在啟動 HumanitZ Dedicated Server...
echo 執行檔: "%SERVER_EXE%"
echo 遊戲埠: %GAME_PORT% (UDP) / Steam 查詢埠: %QUERY_PORT% (UDP)
echo 請等待伺服器初始化完成再進行連線。
echo ============================================================================

"%SERVER_EXE%" -log -port=%GAME_PORT% -queryport=%QUERY_PORT%

echo.
echo 伺服器已停止運行。
if /i not "%CI%"=="true" if /i not "%NO_PAUSE%"=="1" pause
