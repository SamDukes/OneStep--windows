#Requires AutoHotkey v2.0

$^!n:: {
    dir := GetTargetFolder()
    filePath := GetUniqueTxtPath(dir)
    FileAppend("", filePath, "UTF-8")

    DllCall("shell32\SHChangeNotify", "Int", 0x00002000, "UInt", 0x0005, "Ptr", StrPtr(filePath), "Ptr", 0)

    if (dir = A_Desktop) {
        if SelectDesktopFileByListView(filePath) {
            KeyWait "Ctrl", "T1"
            KeyWait "Alt", "T1"
            Sleep 120
            Send "{F2}"
        }
    } else {
        if SelectAndVerifyNewFile(filePath) {
            KeyWait "Ctrl", "T1"
            KeyWait "Alt", "T1"
            Sleep 80
            Send "{F2}"
        }
    }
}

GetTargetFolder() {
    if IsExplorerActive() {
        win := GetActiveExplorerWindow()
        if win {
            try return win.Document.Folder.Self.Path
        }
    }
    return A_Desktop
}

IsExplorerActive() {
    return WinActive("ahk_class CabinetWClass") || WinActive("ahk_class ExploreWClass")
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

GetDesktopListViewHwnd() {
    for parentClass in ["Progman", "WorkerW"] {
        try {
            defView := ControlGetHwnd("SHELLDLL_DefView1", "ahk_class " parentClass)
            if defView {
                try {
                    lv := ControlGetHwnd("SysListView321", "ahk_id " defView)
                    if lv
                        return lv
                }
                return defView
            }
        }
    }
    return 0
}

SelectDesktopFileByListView(filePath) {
    SplitPath filePath, &targetName, , , &nameNoExt
    lv := GetDesktopListViewHwnd()

    ; 先尝试通过 Shell.Application 桌面视图选中
    shell := ComObject("Shell.Application")
    try {
        deskWin := shell.Windows.FindWindowSW(0, 0, 8, &hwnd := 0, 1)
        if deskWin {
            Loop 15 {
                try {
                    item := deskWin.Document.Folder.ParseName(targetName)
                    if item {
                        deskWin.Document.SelectItem(item, 1 | 4 | 8 | 16)
                        Sleep 40
                        sel := deskWin.Document.SelectedItems()
                        if (sel.Count = 1 && sel.Item(0).Name = targetName) {
                            if lv
                                ControlFocus lv
                            return true
                        }
                    }
                }
                Sleep 30
            }
        }
    }

    ; 退回方案：聚焦桌面列表视图并通过首字母定位选中新图标
    if lv {
        WinActivate "ahk_class Progman"
        ControlFocus lv
        KeyWait "Ctrl", "T1"
        KeyWait "Alt", "T1"
        Sleep 100
        ; 桌面默认首字为“新”，发送“新”可快速跳到新建文本文档
        firstChar := SubStr(targetName, 1, 1)
        if (firstChar != "") {
            SendText firstChar
            Sleep 120
            return true
        }
    }
    return false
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
    if !IsExplorerActive()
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