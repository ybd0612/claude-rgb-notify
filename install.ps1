# Claude RGB Notify 一键安装脚本
# 用法: pwsh -NoProfile -ExecutionPolicy Bypass -File install.ps1

$ErrorActionPreference = 'Stop'

$hooksDir   = "$env:USERPROFILE\.claude\hooks"
$targetFile = "$hooksDir\claude-notify.ps1"
$settingsFile = "$env:USERPROFILE\.claude\settings.json"
$sourceFile = "$PSScriptRoot\claude-notify.ps1"

# 1. 创建 hooks 目录
if (-not (Test-Path $hooksDir)) {
    New-Item -ItemType Directory -Force -Path $hooksDir | Out-Null
    Write-Host "✅ 创建目录: $hooksDir" -ForegroundColor Green
}

# 2. 复制脚本
Copy-Item $sourceFile $targetFile -Force
Write-Host "✅ 安装脚本: $targetFile" -ForegroundColor Green

# 3. 写入 settings.json
$settings = @{}
if (Test-Path $settingsFile) {
    $settings = Get-Content $settingsFile -Raw | ConvertFrom-Json
}

# 确保 hooks 结构存在
if (-not $settings.hooks)          { $settings | Add-Member -NotePropertyName 'hooks' -NotePropertyValue @{} -Force }
if (-not $settings.hooks.Stop)     { $settings.hooks | Add-Member -NotePropertyName 'Stop' -NotePropertyValue @() -Force }

# 检查是否已配置（避免重复添加）
$command = "pwsh -NoProfile -ExecutionPolicy Bypass -File ~/.claude/hooks/claude-notify.ps1"
$exists = $settings.hooks.Stop | Where-Object {
    $_.hooks | Where-Object { $_.command -like '*claude-notify.ps1*' }
}

if ($exists) {
    Write-Host "⚠️  hooks.Stop 中已存在 claude-notify 配置，跳过写入" -ForegroundColor Yellow
} else {
    $hookEntry = @{
        matcher = ""
        hooks   = @(@{ type = "command"; command = $command })
    }
    $settings.hooks.Stop += $hookEntry
    Write-Host "✅ 已添加 Stop hook 到 settings.json" -ForegroundColor Green
}

$settings | ConvertTo-Json -Depth 10 | Set-Content $settingsFile -Encoding UTF8
Write-Host "`n🎉 安装完成！在 Claude Code 中执行任务即可看到效果。" -ForegroundColor Cyan
