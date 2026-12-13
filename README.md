# AutoHotkey 快捷键

AutoHotkey v2 脚本，给常用应用绑定「打开或聚焦」的全局快捷键：应用没启动就启动，已经在运行就聚焦到它的窗口。

## 热键

CapsLock 被当作修饰键：**按住 CapsLock，再按下面的键**。

| 快捷键 | 应用 |
| --- | --- |
| 按住 CapsLock + T | Windows 终端 |
| 按住 CapsLock + C | Claude Desktop（先确保 Magpie 在运行） |
| 按住 CapsLock + V | Antigravity |
| 按住 CapsLock + X | ChatGPT |
| 按住 CapsLock + O | Obsidian |
| Win + 反引号键（Esc 下方） | Windows 终端 |

### CapsLock 单独使用时

- 快速点按（400 毫秒内）：在「微软拼音」和「英语(美国)」两个键盘之间切换，即任务栏上的「中 / ENG」（松开时才切换）。只切换键盘，不改微软拼音内部的中/英模式；那个仍用 Shift 切换。
- 按住超过 400 毫秒且没按其他键：松开后什么都不做。
- 按住期间按过任何其他键：松开后不切换键盘。点按 CapsLock 后打字太快，CapsLock 还没松开就按下了第一个字母，也属于这种情况：键盘没切换，那个字母已经按当前键盘输入了。这时需要再点按一次 CapsLock 来切换键盘，并自行处理已经输入的字母。

### 按住 CapsLock 时按其他键

- T / C / V / X / O：只触发上表的动作，不会输入字符。按住 CapsLock 不松开，可以连续按多个，没有时间限制。
- Shift：切换大写（见下一节）。
- 其他没定义的键：照常输入，脚本不拦截。例如按 CapsLock + C 切到 Claude 后，只松开 C、继续按住 CapsLock 打字，字符会正常输入（大小写按当前状态，不受按住 CapsLock 影响）。这样打字时 CapsLock 和下一个字母重叠，也不会丢字。

### 切换大写

**Shift + CapsLock**，两个键谁先按、谁先松开都可以：
  - 先按 Shift 再按 CapsLock（Ctrl / Alt + CapsLock 同样可以）：脚本不接管，走系统原生的大写切换。
  - 先按 CapsLock 再按 Shift：由脚本切换大写，并吞掉这次 Shift，避免微软拼音把它当成单独点按 Shift 而切换中/英模式。

都是按下即生效。

## 原理

每个应用的动作都调用 `ToggleApp(exe, launch)`：先按进程名 `ahk_exe <exe>` 找窗口，找到就 `WinActivate` 聚焦；没找到就 `Run` 启动。

Claude 的动作多一步：先用 `EnsureRunning` 按进程名检查 `magpie.exe`，没运行就启动它（Magpie 常驻托盘、没有窗口，所以用进程检测而不是窗口检测），然后再打开 Claude。

CapsLock 的处理：脚本接管了单独按下的 CapsLock，松开时判断——如果按住期间没按过别的键（`A_PriorKey` 仍是 CapsLock）且时长小于 `TAP_MS`，就发送一次 `Win + 空格`（系统自带的切换键盘快捷键）；否则什么都不做。组合键只在物理按住 CapsLock 时生效（`#HotIf GetKeyState("CapsLock", "P")`）。

Win + 空格是切到「下一个」键盘，只装了「微软拼音」和「英语(美国)」两个时就是来回切；多装键盘后会变成轮流切换。以前的做法是发送一次 Shift，但单独的 Shift 只会切换微软拼音内部的中/英模式，不会换键盘，所以改用 Win + 空格。

CapsLock 热键写成 `CapsLock::` 而不是 `*CapsLock::`，所以按住 Shift / Ctrl / Alt 时脚本不接管，CapsLock 保持系统原生的切大写。为了保留这些入口，不要给它加 `*`，也不要用 `SetCapsLockState "AlwaysOff"`。

反过来先按 CapsLock 再按 Shift 时，CapsLock 已被脚本吞掉，如果放行 Shift，系统只会看到一次单独的 Shift 点按，微软拼音就会切换中/英模式。所以在 `#HotIf GetKeyState("CapsLock", "P")` 里加了 `LShift::` / `RShift::`：吞掉 Shift，用 `SetCapsLockState` 翻转大写，再 `KeyWait` 等 Shift 松开，避免按住 Shift 时的自动重复导致反复切换。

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

- 改 CapsLock 组合键：改 `#HotIf GetKeyState("CapsLock", "P")` 下面那几行 `t::`、`c::`、`v::`、`o::` 的字母；加应用就仿照加一行 `x::OpenXxx()`，再写对应的 `OpenXxx()` 函数。
- 改 Win 组合键：改 `::` 前面的按键部分。修饰键缩写：`#`=Win，`!`=Alt，`^`=Ctrl，`+`=Shift。
- 改点按的判定时间：改 `TAP_MS`（毫秒）。

改完保存，重新运行一次脚本即可（开头 `#SingleInstance Force` 会自动替换旧实例）。
