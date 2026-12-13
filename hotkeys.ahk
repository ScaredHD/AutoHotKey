#Requires AutoHotkey v2.0
#SingleInstance Force

; 路径中的 LOCALAPPDATA 用 EnvGet 获取（AHK v2 不会自动展开 %VAR%）

; ===== 直接热键 =====

; Win + 反引号键（Esc 下方）→ Windows 终端
#SC029::OpenTerminal()

; ===== CapsLock：点按切中/英，按住当修饰键 =====
; - 快速点按（< TAP_MS 毫秒）且期间没按其他键：松开时发送 Win+空格，在「微软拼音」和「英语(美国)」两个键盘之间切换（任务栏的 中 / ENG）
;   不用单独的 Shift：它只会切换微软拼音内部的中/英模式，不换键盘
; - 按住超过 TAP_MS 毫秒且期间没按其他键：松开时什么都不做
; - 按住期间按了任何其他键：当修饰键用，松开时什么都不做
; - 切大写：Shift + CapsLock，两个键谁先按都可以
;   - 先按 Shift 再按 CapsLock：CapsLock 热键不带 *，带修饰键时走系统原生行为
;     因此不要给 CapsLock 加 *，也不要用 SetCapsLockState "AlwaysOff"
;   - 先按 CapsLock 再按 Shift：由下面 #HotIf 里的 LShift / RShift 热键切换
;     （若放行 Shift，系统只看到一次单独的 Shift，会切中/英而不是切大写）

TAP_MS := 400
InstallKeybdHook   ; A_PriorKey 依赖键盘钩子

CapsLock::{
    start := A_TickCount
    KeyWait("CapsLock")   ; 等待松开（按住期间的自动重复会被忽略）
    ; A_PriorKey 是松开 CapsLock 之前最后按下的键；不是 CapsLock 说明按住期间按过别的键
    if (A_PriorKey = "CapsLock" && A_TickCount - start < TAP_MS)
        Send("#{Space}")   ; Win + 空格：系统自带的切换键盘快捷键
}

#HotIf GetKeyState("CapsLock", "P")   ; 仅在物理按住 CapsLock 时生效
t::OpenTerminal()
c::OpenClaude()
v::OpenAntigravity()
x::OpenChatGPT()
1::OpenObsidian()
; 按住 CapsLock 时按 Shift：吞掉 Shift 并切换大写
LShift::
RShift::{
    SetCapsLockState(!GetKeyState("CapsLock", "T"))
    KeyWait(ThisHotkey)   ; 等 Shift 松开，忽略按住 Shift 时的自动重复，避免反复切换
}
#HotIf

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

OpenChatGPT() {
    ToggleApp("ChatGPT.exe", "explorer.exe shell:AppsFolder\OpenAI.Codex_2p2nqsd0c76g0!App")
}

OpenObsidian() {
    launch := FirstExistingPath([
        EnvGet("LOCALAPPDATA") . "\Programs\Obsidian\Obsidian.exe",
        A_ProgramFiles . "\Obsidian\Obsidian.exe",
    ], "Obsidian.exe")
    ToggleApp("Obsidian.exe", launch)
}

; ===== 通用函数 =====

; 按顺序返回第一个存在的文件路径；都不存在则返回 fallback
FirstExistingPath(candidates, fallback := "") {
    for path in candidates {
        if FileExist(path) {
            return path
        }
    }
    return fallback
}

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
