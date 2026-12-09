@echo off
chcp 65001 >nul
setlocal EnableDelayedExpansion

set "SRC_DIR=%~dp0"
if "%SRC_DIR:~-1%"=="\" set "SRC_DIR=%SRC_DIR:~0,-1%"
set "DST_DIR=C:\script"
set "AHK_SRC=%SRC_DIR%\NewTxt.ahk"
set "PS1_SRC=%SRC_DIR%\Reload-NewTxt.ps1"
set "AHK_DST=%DST_DIR%\NewTxt.ahk"
set "PS1_DST=%DST_DIR%\Reload-NewTxt.ps1"

if not exist "%AHK_SRC%" (
    echo [错误] 缺少 NewTxt.ahk: "%AHK_SRC%"
    pause
    exit /b 1
)
if not exist "%PS1_SRC%" (
    echo [错误] 缺少 Reload-NewTxt.ps1: "%PS1_SRC%"
    pause
    exit /b 1
)

echo [1/4] 检查 winget 与 AutoHotkey 依赖...
where winget >nul 2>&1
if errorlevel 1 (
    echo [错误] 当前系统未检测到 winget，请先安装“应用安装程序 (App Installer)”。
    pause
    exit /b 1
)

winget list --id AutoHotkey.AutoHotkey --exact --accept-source-agreements >nul 2>&1
if errorlevel 1 (
    echo [提示] 正在通过 winget 安装 AutoHotkey...
    winget install --id AutoHotkey.AutoHotkey --exact --source winget --accept-package-agreements --accept-source-agreements
    if errorlevel 1 (
        echo [错误] AutoHotkey 安装失败。
        pause
        exit /b 1
    )
) else (
    echo [跳过] AutoHotkey 已安装。
)

echo [2/4] 创建 %DST_DIR% 并复制脚本文件...
if not exist "%DST_DIR%" mkdir "%DST_DIR%"
copy /y "%AHK_SRC%" "%AHK_DST%" >nul
copy /y "%PS1_SRC%" "%PS1_DST%" >nul

echo [3/4] 配置 Windows 开机自启...
powershell -NoProfile -ExecutionPolicy Bypass -Command ^
  "$s = New-Object -ComObject WScript.Shell; $k = $s.CreateShortcut([Environment]::GetFolderPath('Startup') + '\NewTxt.lnk'); $k.TargetPath = '%AHK_DST%'; $k.WorkingDirectory = '%DST_DIR%'; $k.Save()"

echo [4/4] 执行 Reload-NewTxt.ps1 启动/重载脚本...
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1_DST%"
if errorlevel 1 (
    echo [错误] 重载脚本执行失败。
    pause
    exit /b 1
)

echo [完成] 已就绪，可在文件夹中按 Ctrl + Alt + N 新建文本文档并重命名。
pause