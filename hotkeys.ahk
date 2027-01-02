#Requires AutoHotkey v2.0
#SingleInstance Force

; 路径中的 LOCALAPPDATA 用 EnvGet 获取（AHK v2 不会自动展开 %VAR%）

localLeaderItems := Map()   ; 本机私有引导键：键（小写）-> [提示文字, 动作函数]
; 本机私有快捷键（local.ahk 不入库，没有此文件时跳过；须放在第一个热键之前才会随启动执行）
#Include *i local.ahk

; ===== 直接热键 =====

; Win + 反引号键（Esc 下方）→ Windows 终端
#SC029::OpenTerminal()

; ===== 引导键：Ctrl + Win + Alt，再按一个键 =====
; - 三个键按下顺序不限；之后 5 秒内按下面的键，松开三个键之前或之后按都可以
; - 这个键不会传给当前窗口；按任何未定义的键，或再按一次 Ctrl + Win + Alt，就取消
; - 按任意鼠标键也取消，这次点击照常生效

leaderHook := ""   ; 当前这次等待用的 InputHook

#MaxThreadsPerHotkey 2   ; 等待期间允许同一个热键再次触发，用来取消
#^LAlt::
^!LWin::
#!LCtrl::Leader()
#MaxThreadsPerHotkey 1

Leader() {
    global leaderHook, localLeaderItems
    static released := false
    if (leaderHook && leaderHook.InProgress) {
        if released   ; 松开过再按一次引导键：取消。没松开过的是长按产生的自动重复，忽略
            leaderHook.Stop()
        return
    }
    leaderHook := ih := InputHook("T5")   ; 最多等 5 秒
    ih.KeyOpt("{All}", "ES")   ; E：按下就结束等待；S：不传给当前窗口
    ih.KeyOpt("{LCtrl}{RCtrl}{LAlt}{RAlt}{LWin}{RWin}", "-ES")
    released := false
    ih.KeyOpt("{LCtrl}{LAlt}{LWin}", "+N")
    ih.OnKeyUp := (*) => released := true
    tip := "``  终端`n1  Obsidian`nC  Claude`nV  Antigravity`nX  ChatGPT"
    for _, item in localLeaderItems
        tip .= "`n" . item[1]
    ToolTip(tip)
    ih.Start()
    ih.Wait()
    ToolTip()
    if localLeaderItems.Has(StrLower(ih.EndKey)) {
        localLeaderItems[StrLower(ih.EndKey)][2]()
        return
    }
    switch ih.EndKey, false {   ; false：不区分大小写
        case "``": OpenTerminal()
        case "1": OpenObsidian()
        case "c": OpenClaude()
        case "v": OpenAntigravity()
        case "x": OpenChatGPT()
    }
}

; 仅在等待时生效；~ 表示点击照常传给窗口，* 表示按着修饰键时也生效
#HotIf leaderHook && leaderHook.InProgress
~*LButton::
~*RButton::
~*MButton::
~*XButton1::
~*XButton2::leaderHook.Stop()
#HotIf

; ===== 小键盘：直接按就打开或聚焦应用 =====
; - 这几个键不再输入原来的字符；主键盘区的同名键不受影响
; - 数字键的第二个名字是 NumLock 关闭时同一个键的名字

NumpadAdd::OpenObsidian()

; 0 键当右 Alt 用，触发 Typeless 语音输入；按住、松开都原样传过去
Numpad0::RAlt
NumpadIns::RAlt

; 1、2、3：三个 AI 工具（已在该应用的窗口里则关闭它，否则打开或聚焦）
Numpad1::
NumpadEnd::OpenClaude()

Numpad2::
NumpadDown::OpenChatGPT()   ; ChatGPT 这一项启动的是 Codex

Numpad3::
NumpadPgDn::OpenAntigravity()

; 4、5、6、9 还没分配，禁用，按了什么都不做
Numpad4::
NumpadLeft::
Numpad5::
NumpadClear::
Numpad6::
NumpadRight::
Numpad9::
NumpadPgUp::return

NumpadDot::
NumpadDel::OpenTerminal()

; 7、8：只切到已经打开的 Rider / VS Code，没打开时不启动（要打开哪个工作区由用户决定）
; 按进程名查找，和安装路径无关
Numpad7::
NumpadHome::ActivateIfRunning("rider64.exe")

Numpad8::
NumpadUp::ActivateIfRunning("Code.exe")

; ===== 各应用动作 =====

OpenTerminal() {
    ToggleApp("WindowsTerminal.exe", EnvGet("LOCALAPPDATA") . "\Microsoft\WindowsApps\wt.exe")
}

; 先确保 Magpie 打开，再打开/聚焦/关闭 Claude Desktop
OpenClaude() {
    EnsureRunning("magpie.exe", EnvGet("LOCALAPPDATA") . "\Programs\magpie\magpie.exe")
    ToggleAppOrClose("Claude.exe", "explorer.exe shell:AppsFolder\Claude_pzs8sxrjxfjjc!Claude")
}

OpenAntigravity() {
    ToggleAppOrClose("Antigravity.exe", EnvGet("LOCALAPPDATA") . "\Programs\Antigravity\Antigravity.exe")
}

OpenChatGPT() {
    ToggleAppOrClose("ChatGPT.exe", "explorer.exe shell:AppsFolder\OpenAI.Codex_2p2nqsd0c76g0!App")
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

; 若目标进程已有窗口则聚焦（有多个时聚焦最近用过的那个），否则什么都不做
ActivateIfRunning(exe) {
    if WinExist("ahk_exe " exe) {
        WinActivate("ahk_exe " exe)
    }
}

; 当前窗口属于目标进程则关闭它；否则有窗口就聚焦，没有就启动
ToggleAppOrClose(exe, launch) {
    if WinActive("ahk_exe " exe) {
        WinClose("A")
    } else {
        ToggleApp(exe, launch)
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
