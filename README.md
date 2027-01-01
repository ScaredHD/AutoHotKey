# AutoHotkey 快捷键

AutoHotkey v2 脚本，给常用应用绑定「打开或聚焦」的全局快捷键：应用没启动就启动，已经在运行就聚焦到它的窗口。

## 热键

直接按数字小键盘上的键，不需要组合键。

| 按键 | 作用 |
| --- | --- |
| 小键盘 0 | 右 Alt（触发 Typeless 语音输入） |
| 小键盘 1 | Claude Desktop（先确保 Magpie 在运行） |
| 小键盘 2 | Codex（ChatGPT） |
| 小键盘 3 | Antigravity |
| 小键盘 . | Obsidian |
| 小键盘 + | Windows 终端 |

另外，Win + 反引号键可以直接打开 Windows 终端。

- 上表的小键盘键被脚本占用，不再输入原来的字符。NumLock 开或关都会触发。
- 主键盘区的同名键不受影响，小键盘的其他键也照常使用。
- 脚本不改动 Caps Lock。

## 原理

每个应用的动作都调用 `ToggleApp(exe, launch)`：先按进程名 `ahk_exe <exe>` 找窗口，找到就 `WinActivate` 聚焦；没找到就 `Run` 启动。

Claude 的动作多一步：先用 `EnsureRunning` 按进程名检查 `magpie.exe`，没运行就启动它（Magpie 常驻托盘、没有窗口，所以用进程检测而不是窗口检测），然后再打开 Claude。

可执行文件路径优先使用 `%LOCALAPPDATA%` 环境变量（不含用户名），部分应用（如 Obsidian）会自动依次探测当前用户（`%LOCALAPPDATA%\Programs\`）与所有用户（`Program Files`）的默认安装路径，可直接迁移到别的电脑。若某台电脑上应用装在非默认位置，在脚本对应位置补充候选路径即可。

## 在新电脑上使用

1. 安装 [AutoHotkey v2](https://www.autohotkey.com/)。
2. 克隆本仓库，把 `hotkeys.ahk` 放到任意目录，例如 `C:\Users\<你>\AutoHotkey\`。
3. 设置开机自启，两种方式任选：

   **图形方式**：按 `Win + R` 输入 `shell:startup` 回车，把 `hotkeys.ahk` 的快捷方式放进打开的启动文件夹。

   **命令行**（PowerShell，把 `<你>` 换成实际用户名）：

   ```powershell
   $startup = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup"
   $ws = New-Object -ComObject WScript.Shell
   $lnk = $ws.CreateShortcut("$startup\AutoHotkey hotkeys.lnk")
   $lnk.TargetPath       = "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe"
   $lnk.Arguments        = "C:\Users\<你>\AutoHotkey\hotkeys.ahk"
   $lnk.WorkingDirectory = "C:\Users\<你>\AutoHotkey"
   $lnk.Save()
   ```

4. 双击 `hotkeys.ahk`（或注销重登）让热键立即生效。

## 修改热键

编辑 `hotkeys.ahk`：

- 改小键盘按键：改 `::` 前面的键名；加应用就仿照加一行 `Numpad5::OpenXxx()`，再写对应的 `OpenXxx()` 函数。
- 改 Win 组合键：改 `::` 前面的按键部分。修饰键缩写：`#`=Win，`!`=Alt，`^`=Ctrl，`+`=Shift。

改完保存，重新运行一次脚本即可（开头 `#SingleInstance Force` 会自动替换旧实例）。
