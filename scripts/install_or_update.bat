@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul

REM ============================================================================
REM HumanitZ Dedicated Server 安裝與更新腳本 (Windows / SteamCMD)
REM Steam App ID: 2728330
REM ============================================================================

set "REPO_ROOT=%~dp0.."
for %%I in ("%REPO_ROOT%") do set "REPO_ROOT=%%~fI"

set "STEAMCMD_DIR=%REPO_ROOT%\steamcmd"
set "SERVER_DIR=%REPO_ROOT%\server"
set "APP_ID=2728330"

echo [1/3] 檢查 SteamCMD 路徑: "%STEAMCMD_DIR%"
if not exist "%STEAMCMD_DIR%\steamcmd.exe" (
    echo [錯誤] 找不到 "%STEAMCMD_DIR%\steamcmd.exe"
    echo 請先下載 Valve 官方 SteamCMD 並解壓縮到 "%STEAMCMD_DIR%"：
    echo https://steamcdn-a.akamaihd.net/client/installer/steamcmd.zip
    if /i not "%CI%"=="true" if /i not "%NO_PAUSE%"=="1" pause
    exit /b 1
)

if not exist "%SERVER_DIR%" (
    mkdir "%SERVER_DIR%"
)

echo [2/3] 開始下載 / 更新 HumanitZ Dedicated Server (AppID: %APP_ID%)...
"%STEAMCMD_DIR%\steamcmd.exe" +force_install_dir "%SERVER_DIR%" +login anonymous +app_update %APP_ID% validate +quit

if errorlevel 1 (
    echo [提示] 第一次執行 SteamCMD 可能正在進行自我更新，自動重試一次...
    "%STEAMCMD_DIR%\steamcmd.exe" +force_install_dir "%SERVER_DIR%" +login anonymous +app_update %APP_ID% validate +quit
)

if errorlevel 1 (
    echo [錯誤] SteamCMD 執行失敗，請檢查網路連線或磁碟空間。
    if /i not "%CI%"=="true" if /i not "%NO_PAUSE%"=="1" pause
    exit /b 1
)

echo [3/3] 完成！伺服端檔案已安裝／更新至 "%SERVER_DIR%"
if /i not "%CI%"=="true" if /i not "%NO_PAUSE%"=="1" pause
