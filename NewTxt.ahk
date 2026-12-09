#Requires AutoHotkey v2.0

$^!n:: {
    dir := GetTargetFolder()
    filePath := GetUniqueTxtPath(dir)
    FileAppend("", filePath, "UTF-8")

    DllCall("shell32\SHChangeNotify", "Int", 0x00002000, "UInt", 0x0005, "Ptr", StrPtr(filePath), "Ptr", 0)

    if SelectAndVerifyNewFile(filePath) {
        KeyWait "Ctrl", "T1"
        KeyWait "Alt", "T1"
        Sleep 80
        Send "{F2}"
    }
}

GetTargetFolder() {
    if WinActive("ahk_class CabinetWClass") || WinActive("ahk_class ExploreWClass") {
        win := GetActiveExplorerWindow()
        if win {
            try return win.Document.Folder.Self.Path
        }
    }
    return A_Desktop
}

GetActiveExplorerWindow() {
    activeHwnd := WinGetID("A")
    shell := ComObject("Shell.Application")
    activeTab := 0
    try activeTab := ControlGetHwnd("ShellTabWindowClass1", "ahk_id " activeHwnd)

    for win in shell.Windows {
        if (win.HWND = activeHwnd) {
            if !activeTab
                return win
            try {
                browser := ComObjQuery(win, "{000214E2-0000-0000-C000-000000000046}", "{000214E2-0000-0000-C000-000000000046}")
                ComCall(3, browser, "Ptr*", &tabHwnd := 0)
                if (tabHwnd = activeTab)
                    return win
            }
        }
    }
    for win in shell.Windows {
        if (win.HWND = activeHwnd)
            return win
    }
    return ""
}

GetUniqueTxtPath(dir) {
    base := dir "\新建文本文档.txt"
    if !FileExist(base)
        return base
    i := 1
    while FileExist(dir "\新建文本文档 (" i ").txt") {
        i++
    }
    return dir "\新建文本文档 (" i ").txt"
}

SelectAndVerifyNewFile(filePath) {
    if !WinActive("ahk_class CabinetWClass") && !WinActive("ahk_class ExploreWClass")
        return false

    win := GetActiveExplorerWindow()
    if !win
        return false

    SplitPath filePath, &targetName

    Loop 25 {
        try {
            item := win.Document.Folder.ParseName(targetName)
            if item {
                win.Document.SelectItem(item, 1 | 4 | 8 | 16)
                Sleep 30

                sel := win.Document.SelectedItems()
                if (sel.Count = 1 && sel.Item(0).Name = targetName) {
                    return true
                }
            }
        }
        Sleep 30
    }
    return false
}