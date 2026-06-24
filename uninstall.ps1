# Claude RGB Notify 一键卸载脚本
# 用法: pwsh -NoProfile -ExecutionPolicy Bypass -File uninstall.ps1

$ErrorActionPreference = 'Stop'

$hooksDir     = "$env:USERPROFILE\.claude\hooks"
$targetFile   = "$hooksDir\claude-notify.ps1"
$settingsFile = "$env:USERPROFILE\.claude\settings.json"

# 1. 删除脚本文件
if (Test-Path $targetFile) {
    Remove-Item $targetFile -Force
    Write-Host "✅ 已删除: $targetFile" -ForegroundColor Green
} else {
    Write-Host "⚠️  脚本文件不存在，跳过" -ForegroundColor Yellow
}

# 2. 从 settings.json 中移除 hook 配置
if (Test-Path $settingsFile) {
    $settings = Get-Content $settingsFile -Raw | ConvertFrom-Json

    if ($settings.hooks.Stop) {
        $before = $settings.hooks.Stop.Count
        $settings.hooks.Stop = @($settings.hooks.Stop | Where-Object {
            -not ($_.hooks | Where-Object { $_.command -like '*claude-notify.ps1*' })
        })
        $after = $settings.hooks.Stop.Count

        if ($before -ne $after) {
            $settings | ConvertTo-Json -Depth 10 | Set-Content $settingsFile -Encoding UTF8
            Write-Host "✅ 已从 settings.json 移除 Stop hook 配置" -ForegroundColor Green
        } else {
            Write-Host "⚠️  settings.json 中未找到 claude-notify 配置，跳过" -ForegroundColor Yellow
        }
    }
}

Write-Host "`n🗑️  卸载完成！" -ForegroundColor Cyan
