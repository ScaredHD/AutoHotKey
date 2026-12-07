#Requires AutoHotkey v2.0
#SingleInstance Force

; LOCALAPPDATA 需用 EnvGet 获取（AHK v2 不会自动展开 %VAR%）
localAppData := EnvGet("LOCALAPPDATA")

; ===== 打开或聚焦应用 =====
; 若目标进程已有窗口则聚焦，否则启动

; Win + 反引号键（Esc 下方）→ Windows 终端
#SC029::ToggleApp("WindowsTerminal.exe", localAppData . "\Microsoft\WindowsApps\wt.exe")

; Win + Alt + C → 先确保 Magpie 打开，再打开/聚焦 Claude Desktop
#!c::{
    EnsureRunning("magpie.exe", localAppData . "\Programs\magpie\magpie.exe")
    ToggleApp("Claude.exe", "explorer.exe shell:AppsFolder\Claude_pzs8sxrjxfjjc!Claude")
}

; Win + Alt + V → Antigravity
#!v::ToggleApp("Antigravity.exe", localAppData . "\Programs\Antigravity\Antigravity.exe")

; Win + Alt + O → Obsidian
#!o::ToggleApp("Obsidian.exe", "C:\Program Files\Obsidian\Obsidian.exe")

; 确保进程在运行（用进程检测，适用于仅驻留托盘、无窗口的程序）
EnsureRunning(exe, launch) {
    if !ProcessExist(exe) {
        Run(launch)
    }
}

ToggleApp(exe, launch) {
    if WinExist("ahk_exe " exe) {
        WinActivate("ahk_exe " exe)
    } else {
        Run(launch)
        ; 启动后等待窗口出现（最多 10 秒），出现后立即聚焦
        if WinWait("ahk_exe " exe, , 10) {
            WinActivate("ahk_exe " exe)
        }
    }
}
