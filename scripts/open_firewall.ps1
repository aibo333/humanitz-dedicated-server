# ============================================================================
# HumanitZ Dedicated Server Windows 防火牆放行腳本
# 請以「系統管理員身分」開啟 PowerShell 後執行此檔案
# ============================================================================

$ErrorActionPreference = "Stop"

$Ports = @(7777, 27015)
$RuleName = "HumanitZ-Dedicated-Server-UDP"

$Existing = Get-NetFirewallRule -DisplayName $RuleName -ErrorAction SilentlyContinue
if ($Existing) {
    Write-Host "移除舊規則: $RuleName"
    Remove-NetFirewallRule -DisplayName $RuleName
}

New-NetFirewallRule `
    -DisplayName $RuleName `
    -Direction Inbound `
    -LocalPort $Ports `
    -Protocol UDP `
    -Action Allow `
    -Profile Any

Write-Host "[完成] 已在 Windows 防火牆放行 UDP 連接埠: $($Ports -join ', ')"
