
#Requires -Version 5.1

# 将 PowerShell 的默认错误处理策略从“继续执行”改为“遇到非终止错误就立即停止”
$ErrorActionPreference = 'Stop'
# 和 laravel 的 dd() 一样，输出变量并中断执行
# $SourceDir | Out-Host; exit

# ==========================================
# 路径配置
# ==========================================

# 当前脚本所在目录，也就是 Git 仓库根目录，$PSScriptRoot 是 PowerShell 的自动变量，表示当前正在执行的脚本文件所在的目录路径（不含文件名）
$SourceDir = $PSScriptRoot

# VS Code 默认用户配置目录
$TargetDir = Join-Path $env:APPDATA 'Code\User'
$ExtensionsFile = Join-Path $SourceDir 'scripts\extensions-windows.txt'

# 需要创建符号链接的配置项目
$ConfigItems = @(
    'snippets'
    'keybindings.json'
    'settings.json'
)

# ==========================================
# 辅助函数
# ==========================================

function Write-Section {
    param([string]$Title)

    Write-Host "`n========== $Title ==========" -ForegroundColor Cyan
}

# ==========================================
# 第一步：检查配置文件
# ==========================================

Write-Section '检查配置文件'

foreach ($item in $ConfigItems) {
    $source = Join-Path $SourceDir $item
    if (-not (Test-Path -LiteralPath $source)) {
        throw "配置文件不存在：$item"
    }
}

if (-not (Test-Path -LiteralPath $ExtensionsFile -PathType Leaf)) {
    throw "扩展列表文件不存在：$ExtensionsFile"
}

$CodeCommand = Get-Command code -ErrorAction SilentlyContinue

if (-not $CodeCommand) {
    throw '找不到 VS Code CLI 命令 code，请确认 VS Code 已添加到 PATH。'
}

Write-Host "源目录：$SourceDir"
Write-Host "目标目录：$TargetDir"

# ==========================================
# 第二步：创建目标目录 %APPDATA%\Code\User
# ==========================================

Write-Section '创建配置目录 %APPDATA%\Code\User'

if (-not (Test-Path -LiteralPath $TargetDir)) {
    New-Item -Path $TargetDir -ItemType Directory -Force | Out-Null
}

# ==========================================
# 第三步：创建符号链接
# ==========================================

Write-Section '创建配置文件符号链接'

foreach ($item in $ConfigItems) {
    $source = Join-Path $SourceDir $item
    $target = Join-Path $TargetDir $item

    Write-Host "`n正在处理：$item" -ForegroundColor Yellow

    $existing = Get-Item -LiteralPath $target -Force -ErrorAction SilentlyContinue

    if ($null -ne $existing) {
        # 如果已经是正确的符号链接，直接跳过
        if ($existing.LinkType -eq 'SymbolicLink') {
            $linkTarget = $existing.Target

            if ($linkTarget -eq $source) {
                Write-Host '  符号链接已经存在，跳过。' -ForegroundColor Green
                continue
            }

            # 删除错误的旧符号链接，不影响源文件
            Remove-Item -LiteralPath $target -Force
            Write-Host '  已删除错误的旧符号链接。' -ForegroundColor DarkGray
        }
        else {
            # 备份原有文件或目录
            $backup = "$target.backup.$(Get-Date -Format 'yyyyMMddHHmmss')"
            Move-Item -LiteralPath $target -Destination $backup
            Write-Host "  原有配置已备份至：$backup" -ForegroundColor DarkGray
        }
    }

    # 创建符号链接
    New-Item -ItemType SymbolicLink -Path $target -Target $source | Out-Null

    Write-Host '  符号链接创建成功。' -ForegroundColor Green
}

# ==========================================
# 第四步：创建 WSL Ubuntu 的配置符号链接
# ==========================================

# 这部分废弃，虽然直观但缺乏判断文件是否存在，只创建了 setting.json 的软连接，缺少 php-cs-fixer 文件夹的链接
# WslSource = "/mnt/d/www/tools-config/vscode/settings-wsl.json"
# wsl -d Ubuntu -- bash -c "
#     mkdir -p ~/.vscode-server/data/Machine &&
#     ln -sfn '$WslSource' ~/.vscode-server/data/Machine/settings.json
# "

Write-Section '创建 WSL Ubuntu 配置符号链接'

# 1. 目标不存在：直接创建软链接。
# 2. 已经是正确的软链接：跳过。
# 3. 已经是错误的软链接：删除旧链接，重新创建。
# 4. 已经是普通文件或目录：先备份，再创建软链接

# 将 Windows 仓库路径转换成 WSL 路径
# 修复 WSL 路径转换：原来使用 wsl.exe -- wslpath 会吞掉反斜杠，已改为 --exec wslpath
$WslRepoPath = (& wsl.exe -d Ubuntu --exec wslpath -a "$SourceDir").Trim()

if ($LASTEXITCODE -ne 0 -or -not $WslRepoPath) {
    throw '无法获取 WSL 中的仓库路径。'
}

# WSL 中执行的 Shell 脚本
# $WslScript = @' ... '@ 里面的所有内容，都会被赋值给 PowerShell 变量 $WslScript
# 这是 PowerShell 的一种特殊字符串语法，叫做 Here-String（多行字符串）

$WslScript = @'
set -e

# 避免路径字符串注入：仓库路径现在通过 Bash 参数传入
REPO="$1"
MACHINE="$HOME/.vscode-server/data/Machine"

# 创建或更新符号链接
create_link() {
    local source="$1"
    local target="$2"

    echo ""
    echo "正在处理：$target"

    # 检查源文件是否存在
    if [ ! -e "$source" ]; then
        echo "源文件不存在：$source"
        return 1
    fi

    mkdir -p "$(dirname "$target")"

    # 目标已经是符号链接
    if [ -L "$target" ]; then

        local current
        current=$(readlink "$target")

        # 已经指向正确位置
        if [ "$current" = "$source" ]; then
            echo "符号链接已经存在，跳过。"
            return 0
        fi

        # 删除旧符号链接
        rm -- "$target"
        echo "已删除旧符号链接。"

    # 目标是普通文件或目录
    elif [ -e "$target" ]; then

        # 备份原有文件或目录
        local backup="${target}.backup.$(date +%Y%m%d%H%M%S)"

        mv -- "$target" "$backup"

        echo "原有文件已备份至：$backup"
    fi

    # 创建新符号链接
    ln -s "$source" "$target"

    echo "符号链接创建成功。"
}

# 创建远程 settings.json 链接
create_link \
    "$REPO/settings-wsl.json" \
    "$MACHINE/settings.json"

# 创建 PHP CS Fixer 配置目录链接
create_link \
    "$REPO/php-cs-fixer" \
    "$MACHINE/php-cs-fixer"

echo ""
echo "WSL 配置链接创建完成。"

# 显示最终链接
ls -la "$MACHINE"
'@

# 修复 Windows CRLF 导致的内嵌 Bash 语法错误：调用前统一转换为 LF。
$WslScript = $WslScript.Replace("`r`n", "`n")
# 执行 WSL 脚本， PowerShell 会把 `$WslScript` 中的整段 Shell 代码交给 Ubuntu 执行
& wsl.exe -d Ubuntu --exec bash -lc $WslScript _ $WslRepoPath

if ($LASTEXITCODE -ne 0) {
    throw 'WSL 配置符号链接创建失败。'
}

# ==========================================
# 第五步：读取扩展列表
# ==========================================

Write-Section '读取扩展列表'

$Extensions = @(
    Get-Content -LiteralPath $ExtensionsFile |
    ForEach-Object { $_.Trim() } |
    Where-Object {
        $_ -and -not $_.StartsWith('#')
    }
)

Write-Host "发现 $($Extensions.Count) 个扩展。"

# ==========================================
# 第六步：安装扩展
# ==========================================

Write-Section '安装 VS Code 扩展'

$SuccessCount = 0
$SkippedCount = 0
$FailedExtensions = @()

if ($Extensions.Count -gt 0) {
    $InstalledExtensions = @(
        & $CodeCommand.Source --list-extensions
    )

    if ($LASTEXITCODE -ne 0) {
        throw '无法获取已安装的扩展列表。'
    }

    $InstalledSet = [System.Collections.Generic.HashSet[string]]::new(
        [System.StringComparer]::OrdinalIgnoreCase
    )

    foreach ($extension in $InstalledExtensions) {
        [void]$InstalledSet.Add($extension.Trim())
    }

    foreach ($extension in $Extensions) {
        Write-Host "`n正在处理：$extension" -ForegroundColor Yellow

        if ($InstalledSet.Contains($extension)) {
            Write-Host '  已安装，跳过。' -ForegroundColor DarkGray
            $SkippedCount++
            continue
        }

        & $CodeCommand.Source --install-extension $extension

        if ($LASTEXITCODE -eq 0) {
            Write-Host '  安装成功。' -ForegroundColor Green
            $SuccessCount++
            [void]$InstalledSet.Add($extension)
        }
        else {
            Write-Host '  安装失败。' -ForegroundColor Red
            $FailedExtensions += $extension
        }
    }
}

# ==========================================
# 第七步：安装结果
# ==========================================

Write-Section '安装结果'

Write-Host "扩展总数：$($Extensions.Count)"
Write-Host "安装成功：$SuccessCount" -ForegroundColor Green
Write-Host "已经安装：$SkippedCount" -ForegroundColor DarkGray
Write-Host "安装失败：$($FailedExtensions.Count)" -ForegroundColor Red

if ($FailedExtensions.Count -gt 0) {
    Write-Host "`n安装失败的扩展：" -ForegroundColor Red

    foreach ($extension in $FailedExtensions) {
        Write-Host "  - $extension" -ForegroundColor Red
    }
}

Write-Section 'VS Code 配置安装完成'
