#Requires AutoHotkey v2.0
#SingleInstance Force

; 路径中的 LOCALAPPDATA 用 EnvGet 获取（AHK v2 不会自动展开 %VAR%）

; ===== 直接热键 =====

; Win + 反引号键（Esc 下方）→ Windows 终端
#SC029::OpenTerminal()

; ===== 小键盘：直接按就打开或聚焦应用 =====
; - 这几个键不再输入原来的字符；主键盘区的同名键不受影响
; - 数字键的第二个名字是 NumLock 关闭时同一个键的名字

NumpadAdd::OpenTerminal()

; 0 键当右 Alt 用，触发 Typeless 语音输入；按住、松开都原样传过去
Numpad0::RAlt
NumpadIns::RAlt

; 1、2、3：三个 AI 工具
Numpad1::
NumpadEnd::OpenClaude()

Numpad2::
NumpadDown::OpenChatGPT()   ; ChatGPT 这一项启动的是 Codex

Numpad3::
NumpadPgDn::OpenAntigravity()

NumpadDot::
NumpadDel::OpenObsidian()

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
