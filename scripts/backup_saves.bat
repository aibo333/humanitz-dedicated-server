@echo off
setlocal enabledelayedexpansion
chcp 65001 >nul

REM ============================================================================
REM HumanitZ Dedicated Server 存檔與設定檔備份腳本 (Windows)
REM 建議在更新伺服端或修改 GameServerSettings.ini 前執行一次
REM ============================================================================

set "REPO_ROOT=%~dp0.."
for %%I in ("%REPO_ROOT%") do set "REPO_ROOT=%%~fI"
set "SERVER_DIR=%REPO_ROOT%\server"

for /f %%I in ('powershell -NoProfile -Command "Get-Date -Format yyyy-MM-dd_HHmmss"') do set "STAMP=%%I"
set "BACKUP_DIR=%REPO_ROOT%\backups\%STAMP%"

mkdir "%BACKUP_DIR%"

set "COPIED=0"

if exist "%SERVER_DIR%\TSSGame\Saved" (
    echo 備份 TSSGame\Saved...
    xcopy /E /I /Y "%SERVER_DIR%\TSSGame\Saved" "%BACKUP_DIR%\TSSGame\Saved" >nul
    set "COPIED=1"
)

if exist "%SERVER_DIR%\HumanitZServer\Saved" (
    echo 備份 HumanitZServer\Saved...
    xcopy /E /I /Y "%SERVER_DIR%\HumanitZServer\Saved" "%BACKUP_DIR%\HumanitZServer\Saved" >nul
    set "COPIED=1"
)

if exist "%SERVER_DIR%\HumanitZServer\GameServerSettings.ini" (
    copy /Y "%SERVER_DIR%\HumanitZServer\GameServerSettings.ini" "%BACKUP_DIR%\GameServerSettings.ini" >nul
    set "COPIED=1"
)

if "%COPIED%"=="0" (
    echo [提示] 在 "%SERVER_DIR%" 找不到存檔或設定檔，尚未備份任何資料。
    rmdir "%BACKUP_DIR%" 2>nul
) else (
    echo [完成] 已備份至: "%BACKUP_DIR%"
)

if /i not "%CI%"=="true" if /i not "%NO_PAUSE%"=="1" pause
