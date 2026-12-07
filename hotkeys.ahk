#Requires AutoHotkey v2.0
#SingleInstance Force

; 路径中的 LOCALAPPDATA 用 EnvGet 获取（AHK v2 不会自动展开 %VAR%）

; ===== 直接热键 =====

; Win + 反引号键（Esc 下方）→ Windows 终端
#SC029::OpenTerminal()

; ===== CapsLock 当修饰键：按住 CapsLock + 另一个键 =====
; - 快速点按（< TAP_MS 毫秒）且没按其他键：切换大小写（和原来一样，松开时才切换）
; - 按住超过 TAP_MS 毫秒仍没按其他键：松开时什么都不做
; - 按住期间按了组合键：执行动作，松开时不切换大小写

TAP_MS := 400
usedCombo := false

CapsLock::{
    global usedCombo
    usedCombo := false
    start := A_TickCount
    KeyWait("CapsLock")   ; 等待松开（按住期间重复触发会被忽略）
    if (!usedCombo && A_TickCount - start < TAP_MS)
        SetCapsLockState(!GetKeyState("CapsLock", "T"))
}

#HotIf GetKeyState("CapsLock", "P")   ; 仅在物理按住 CapsLock 时生效
t::RunCombo(OpenTerminal)
c::RunCombo(OpenClaude)
v::RunCombo(OpenAntigravity)
o::RunCombo(OpenObsidian)
#HotIf

RunCombo(action) {
    global usedCombo
    usedCombo := true
    action()
}

; ===== 各应用动作 =====

OpenTerminal() {
    ToggleApp("WindowsTerminal.exe", EnvGet("LOCALAPPDATA") . "\Microsoft\WindowsApps\wt.exe")
}

; 先确保 Magpie 打开，再打开/聚焦 Claude Desktop
OpenClaude() {
    EnsureRunning("magpie.exe", EnvGet("LOCALAPPDATA") . "\Programs\magpie\magpie.exe")
    ToggleApp("Claude.exe", "explorer.exe shell:AppsFolder\Claude_pzs8sxrjxfjjc!Claude")
}

OpenAntigravity() {
    ToggleApp("Antigravity.exe", EnvGet("LOCALAPPDATA") . "\Programs\Antigravity\Antigravity.exe")
}

OpenObsidian() {
    ToggleApp("Obsidian.exe", "C:\Program Files\Obsidian\Obsidian.exe")
}

; ===== 通用函数 =====

; 确保进程在运行（用进程检测，适用于仅驻留托盘、无窗口的程序）
EnsureRunning(exe, launch) {
    if !ProcessExist(exe) {
        Run(launch)
    }
}

; 若目标进程已有窗口则聚焦，否则启动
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
