# Claude RGB Notify

[![PowerShell 7+](https://img.shields.io/badge/PowerShell-7+-5391FE?logo=powershell)](https://github.com/PowerShell/PowerShell)
[![Windows 10/11](https://img.shields.io/badge/Windows-10%2F11-0078D4?logo=windows)](https://www.microsoft.com/windows)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg)](LICENSE)

> Claude Code 任务完成时的 RGB 跑马灯屏幕边框通知 🌈

当 Claude Code 完成一个任务（Stop hook 触发）时，屏幕四周边缘会出现一圈彩虹色跑马灯特效，同时弹出系统通知气泡和提示音。

```
┌──────────────────────────────────────────────┐
│▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓│
│▓                                            ▓│
│▓   🌈  彩虹光带沿屏幕四条边顺时针流动        ▓│
│▓   ✨  外边缘最亮，往内逐渐透明              ▓│
│▓   💫  呼吸效果：整体亮度柔和脉动            ▓│
│▓   🖱️  鼠标完全穿透，不影响操作              ▓│
│▓   ⏱️  默认 10 秒后自动淡出                  ▓│
│▓   🔔  Windows 通知气泡 + 系统提示音         ▓│
│▓                                            ▓│
│▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓▓│
└──────────────────────────────────────────────┘
```

## 效果

- 彩虹色 RGB 光带沿屏幕四条边顺时针流动
- 外边缘最亮，往内逐渐透明（渐变衰减）
- 呼吸效果：整体亮度柔和脉动
- 鼠标完全穿透：特效期间不影响任何操作
- 默认持续 10 秒后自动淡出消失
- 伴随 Windows 通知气泡 + 系统提示音

## 系统要求

- Windows 10 / 11
- PowerShell 7+（pwsh）
- Claude Code CLI

## 安装

一键安装（自动复制脚本 + 写入 settings.json）：

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File install.ps1
```

> 安装脚本会自动创建 hooks 目录、复制脚本、在 `~/.claude/settings.json` 中添加 Stop hook，已有的配置不会被覆盖。
>
> ⚠️ 注意：安装/卸载脚本会重写 `settings.json`（JSON 格式，不含注释）。如果你的 `settings.json` 中有特殊格式或注释，建议手动编辑。

### 验证

在 Claude Code 中执行任意任务，等待任务完成后应看到屏幕边缘出现跑马灯特效。

## 自定义参数

修改 `settings.json` 中的 `command` 字段可以调整效果：

```json
"command": "pwsh -NoProfile -ExecutionPolicy Bypass -File ~/.claude/hooks/claude-notify.ps1 -GlowDuration 15 -GlowThickness 28"
```

| 参数 | 默认值 | 说明 |
|------|--------|------|
| `-GlowDuration` | `10` | 特效持续秒数 |
| `-GlowThickness` | `40` | 边框厚度（像素） |

## 手动测试

不通过 Claude Code，直接在终端运行：

```powershell
# 默认效果（10 秒）
pwsh -NoProfile -ExecutionPolicy Bypass -File claude-notify.ps1

# 自定义参数
pwsh -NoProfile -ExecutionPolicy Bypass -File claude-notify.ps1 -GlowDuration 5 -GlowThickness 20
```

## 卸载

```powershell
pwsh -NoProfile -ExecutionPolicy Bypass -File uninstall.ps1
```

## 实现原理

1. 主进程被 Claude Code 的 Stop hook 调用，通过 `Start-Process` 启动一个独立的 PowerShell 子进程运行 WPF 特效
2. 子进程创建一个全屏透明置顶窗口，在四条边缘绘制彩色矩形
3. 使用 `DispatcherTimer` 以 ~60fps 刷新渐变画刷，实现颜色循环 + 位置偏移的跑马灯效果
4. Win32 扩展样式 `WS_EX_TRANSPARENT` 确保窗口完全鼠标穿透
5. 持续时间到达后自动淡出关闭

## 相关项目

- [Claude Code Hooks 文档](https://docs.anthropic.com/en/docs/claude-code/hooks) — 官方 hooks 配置说明
- [PowerShell](https://github.com/PowerShell/PowerShell) — 跨平台 PowerShell

## Contributing

欢迎提交 Issue 和 PR！

1. Fork 本仓库
2. 创建功能分支 (`git checkout -b feature/xxx`)
3. 提交更改
4. 推送到分支 (`git push origin feature/xxx`)
5. 创建 Pull Request

## License

[MIT](LICENSE)
