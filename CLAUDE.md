# Claude RGB Notify

Claude Code 的 Stop hook 插件 — 任务完成时触发屏幕边缘 RGB 跑马灯特效。

## 项目结构

```
claude-notify.ps1   # 主脚本（PowerShell 7+，WPF 渲染）
install.ps1         # 一键安装（复制脚本 + 写入 settings.json）
uninstall.ps1       # 一键卸载（删除脚本 + 清理 settings.json）
README.md           # 用户文档
```

## 技术栈

- PowerShell 7+ (pwsh)
- WPF (PresentationFramework) — 全屏透明窗口 + 渐变画刷动画
- Win32 API (user32.dll) — 窗口样式控制（鼠标穿透、不抢焦点）

## 开发注意事项

- 脚本通过 `-Glow` 参数区分主进程和子进程：主进程负责通知弹窗和提示音，子进程负责 WPF 特效
- WPF 窗口必须在独立进程中创建（`Start-Process`），不能用 `Start-Job`
- 动画使用 `DispatcherTimer` 以 ~60fps 刷新，不是 WPF Storyboard
- 仅支持 Windows 10/11
