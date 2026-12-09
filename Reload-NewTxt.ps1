#Requires -Version 5.1
$ErrorActionPreference = "Stop"

$AhkFile = "C:\script\NewTxt.ahk"
if (-not (Test-Path -LiteralPath $AhkFile)) {
    throw "未找到脚本文件: $AhkFile"
}

# 刷新环境变量，确保刚装好的 AutoHotkey 可被直接找到
$machinePath = [Environment]::GetEnvironmentVariable("Path", "Machine")
$userPath    = [Environment]::GetEnvironmentVariable("Path", "User")
$env:Path    = "$machinePath;$userPath"

Get-CimInstance Win32_Process -Filter "Name LIKE 'AutoHotkey%.exe'" -ErrorAction SilentlyContinue |
    Where-Object { $_.CommandLine -like "*$AhkFile*" } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }

$ahkCmd = Get-Command autohotkey -ErrorAction SilentlyContinue
if ($ahkCmd) {
    Start-Process -FilePath $ahkCmd.Source -ArgumentList "`"$AhkFile`""
}
elseif (Test-Path -LiteralPath "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe") {
    Start-Process -FilePath "C:\Program Files\AutoHotkey\v2\AutoHotkey64.exe" -ArgumentList "`"$AhkFile`""
}
else {
    Start-Process -FilePath $AhkFile
}