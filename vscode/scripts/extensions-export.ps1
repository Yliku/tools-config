#!/usr/bin/env pwsh

# 一键导出扩展
# Shebang（解释器声明）告诉类 Unix 系统（Linux、macOS）应该使用哪个解释器来执行这个脚本。
# 跨平台兼容
# 在 Ubuntu / WSL 中运行该文件时，系统会： 读取文件第一行的 #! ->  调用 /usr/bin/env  -> 通过env在当前 PATH环境变量中查找 pwsh 
# 这里的 pwsh 是 PowerShell 7+ 的跨平台可执行程序

$ExtensionsFile = Join-Path $PSScriptRoot "./extensions-windows.txt"

code --list-extensions |
    Sort-Object |
    Set-Content -Encoding utf8 $ExtensionsFile
