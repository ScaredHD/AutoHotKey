#Requires AutoHotkey v2.0
#SingleInstance Force

; LOCALAPPDATA 需用 EnvGet 获取（AHK v2 不会自动展开 %VAR%）
localAppData := EnvGet("LOCALAPPDATA")

; ===== 打开或聚焦应用 =====
; 若目标进程已有窗口则聚焦，否则启动

; Win + 反引号键（Esc 下方）→ Windows 终端
#SC029::ToggleApp("WindowsTerminal.exe", localAppData . "\Microsoft\WindowsApps\wt.exe")

; Win + Alt + C → Claude Desktop
#!c::ToggleApp("Claude.exe", "explorer.exe shell:AppsFolder\Claude_pzs8sxrjxfjjc!Claude")

; Win + Alt + V → Antigravity
#!v::ToggleApp("Antigravity.exe", localAppData . "\Programs\Antigravity\Antigravity.exe")

; Win + Alt + O → Obsidian
#!o::ToggleApp("Obsidian.exe", "C:\Program Files\Obsidian\Obsidian.exe")

ToggleApp(exe, launch) {
    if WinExist("ahk_exe " exe) {
        WinActivate("ahk_exe " exe)
    } else {
        Run(launch)
    }
}
