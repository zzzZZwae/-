#Requires AutoHotkey v2.0
; ============================================================
; QuickText — Windows 快捷文字输入插件
; 保存一段文字，在任何地方按 Ctrl+Alt+V 自动打出
; ============================================================

storageFile := A_ScriptDir "\quicktext_data.txt"
savedText  := ""

; 读取持久化保存的文字
if FileExist(storageFile)
    savedText := FileRead(storageFile, "UTF-8")

; ── 系统托盘 ────────────────────────────────────────────────
A_TrayMenu.Delete()
A_TrayMenu.Add("打开窗口", ShowGui)
A_TrayMenu.Add()
A_TrayMenu.Add("开机自启", ToggleStartup)
A_TrayMenu.Add("退出", (*) => ExitApp())
A_TrayMenu.Default := "打开窗口"
A_IconTip := "QuickText — 按住K再按L 打出文字"

; 启动时同步开机自启勾选状态
SetTimer(() => RefreshStartupCheck(), -100)

RefreshStartupCheck() {
    linkFile := A_Startup "\QuickText.lnk"
    if FileExist(linkFile)
        A_TrayMenu.Check("开机自启")
    else
        A_TrayMenu.Uncheck("开机自启")
}

ToggleStartup(*) {
    linkFile := A_Startup "\QuickText.lnk"
    if FileExist(linkFile) {
        FileDelete(linkFile)
        A_TrayMenu.Uncheck("开机自启")
        ToolTip("已取消开机自启")
    } else {
        FileCreateShortcut(A_ScriptFullPath, linkFile)
        A_TrayMenu.Check("开机自启")
        ToolTip("已开启开机自启")
    }
    SetTimer () => ToolTip(), -1500
}

; ── GUI 界面 ────────────────────────────────────────────────
MyGui := Gui(, "QuickText — 快捷输入")
MyGui.SetFont("s10", "Microsoft YaHei")

MyGui.Add("Text", "w500", "在下方粘贴 / 编辑要快速输入的文字：")
MyEdit := MyGui.Add("Edit", "w500 h220 vContent", savedText)

MyGui.Add("Text", "cGray w500", "快捷键：按住 K 再按 L  |  右键托盘图标可重新打开窗口")

btnRow := MyGui.Add("Button", "w100 h32 Default", "保存并隐藏")
btnRow.OnEvent("Click", SaveAndHide)

MyGui.OnEvent("Close",  (*) => MyGui.Hide())
MyGui.OnEvent("Escape", (*) => MyGui.Hide())

SaveAndHide(*) {
    global savedText
    savedText := Trim(MyEdit.Value, "`r`n")
    if savedText = "" {
        ToolTip("⚠ 内容为空，请先粘贴文字！")
        SetTimer () => ToolTip(), -2000
        return
    }
    try {
        DirCreate(A_ScriptDir)
        FileDelete(storageFile)
        FileAppend(savedText, storageFile, "UTF-8")
    }
    ToolTip("✓ 已保存！")
    SetTimer () => ToolTip(), -1500
    MyGui.Hide()
}

ShowGui(*) {
    MyGui.Show("w530 h350")
}

; ── 热键：按住 K 再按 L（模拟键盘逐字敲出，非粘贴） ─────────
~k & l:: {
    global savedText
    if savedText = "" {
        ToolTip("⚠ 还没有保存文字，请右键托盘图标打开窗口！")
        SetTimer () => ToolTip(), -2500
        return
    }
    ; SendText：逐字符模拟键盘输入，不经过剪贴板
    ; 中文、英文、数字、符号均可正常打出
    SendText(savedText)
}

; ── 启动时弹出窗口 ──────────────────────────────────────────
ShowGui()
