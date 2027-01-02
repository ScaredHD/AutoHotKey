# AutoHotkey 快捷键

AutoHotkey v2 脚本，给常用应用绑定「打开或聚焦」的全局快捷键：应用没启动就启动，已经在运行就聚焦到它的窗口。

## 热键

有两套快捷键：直接按小键盘，或先按引导键。

### 小键盘

直接按，不需要组合键。

| 按键 | 作用 |
| --- | --- |
| 小键盘 0 | 右 Alt（触发 Typeless 语音输入） |
| 小键盘 1 | Claude Desktop（先确保 Magpie 在运行；已在该窗口里时关闭它） |
| 小键盘 2 | Codex（ChatGPT）（同上） |
| 小键盘 3 | Antigravity（同上） |
| 小键盘 7 | Rider（只切到已打开的窗口，没打开时不启动） |
| 小键盘 8 | VS Code（同上） |
| 小键盘 + | Obsidian（只打开或聚焦，不关闭） |
| 小键盘 . | Windows 终端（同上） |
| 小键盘 4、5、6、9 | 暂未分配，按了什么都不做 |

上表的小键盘键被脚本占用，不再输入原来的字符，NumLock 开或关都会触发。主键盘区的同名键和小键盘的其他键不受影响。

### 引导键

先同时按下 **Ctrl + Win + Alt**（左侧的三个键，顺序不限），出现提示后再按下面的键。

| 再按 | 应用 |
| --- | --- |
| 反引号键（Esc 下方） | Windows 终端 |
| 1 | Obsidian |
| C | Claude Desktop（先确保 Magpie 在运行） |
| V | Antigravity |
| X | ChatGPT |

另外，Win + 反引号键可以直接打开 Windows 终端。

- 第二个键要在 5 秒内按下，松开 Ctrl / Win / Alt 之前或之后按都可以。
- 第二个键不会输入到当前窗口。按任何未定义的键（包括 Esc、Shift），或再按一次 Ctrl + Win + Alt，就取消。
- 按任意鼠标键（左、右、中、侧键）也取消，这次点击照常生效。
- 脚本不改动 Caps Lock。

### 本机私有引导键

只在某台电脑上用的应用，写在 `hotkeys.ahk` 同目录的 `local.ahk` 里（不提交到仓库，没有这个文件时跳过）。在其中往 `localLeaderItems` 添加条目，格式是 `localLeaderItems["小写的键"] := ["提示文字", 函数名]`。

## 原理

每个应用的动作都调用 `ToggleApp(exe, launch)`：先按进程名 `ahk_exe <exe>` 找窗口，找到就 `WinActivate` 聚焦；没找到就 `Run` 启动。

Claude 的动作多一步：先用 `EnsureRunning` 按进程名检查 `magpie.exe`，没运行就启动它（Magpie 常驻托盘、没有窗口，所以用进程检测而不是窗口检测），然后再打开 Claude。

引导键的处理：按下 Ctrl + Win + Alt 后，`Leader()` 用 `InputHook` 等待下一个按键，最多 5 秒。`InputHook` 会拦下这个键，所以它不会输入到当前窗口，输入法也收不到。单独的 Ctrl、Win、Alt 不会结束等待，因为引导键本身由这三个键组成。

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

- 改引导键后面的按键：改 `Leader()` 里 `case` 的值，同时改提示文字；加应用就仿照加一行 `case`，再写对应的 `OpenXxx()` 函数。
- 改小键盘按键：改 `::` 前面的键名。
- 改 Win 组合键：改 `::` 前面的按键部分。修饰键缩写：`#`=Win，`!`=Alt，`^`=Ctrl，`+`=Shift。
- 改等待时间：改 `InputHook("T5")` 里的 5（秒）。

改完保存，重新运行一次脚本即可（开头 `#SingleInstance Force` 会自动替换旧实例）。
