
#Requires -Version 5.1

$ErrorActionPreference = 'Stop'

# ==========================================
# 路径配置
# ==========================================

# 当前脚本所在目录，也就是 Git 仓库根目录
$SourceDir = $PSScriptRoot

# Sublime Text 默认用户配置目录
$TargetDir = Join-Path $env:APPDATA 'Sublime Text\Packages\User'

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

$SourceUserDir = Join-Path $SourceDir 'User'

if (-not (Test-Path -LiteralPath $SourceUserDir -PathType Container)) {
    throw "配置目录不存在：$SourceUserDir"
}

Write-Host "源目录：$SourceUserDir"
Write-Host "目标目录：$TargetDir"

# ==========================================
# 第二步：创建目标目录 '%APPDATA%\Sublime Text\Packages'
# ==========================================

Write-Section '创建 Sublime Text 配置目录'

$PackagesDir = Split-Path -Parent $TargetDir

if (-not (Test-Path -LiteralPath $PackagesDir)) {
    New-Item -Path $PackagesDir -ItemType Directory -Force | Out-Null
}

# ==========================================
# 第三步：创建目录符号链接
# ==========================================

Write-Section '创建配置目录符号链接'

$existing = Get-Item -LiteralPath $TargetDir -Force -ErrorAction SilentlyContinue

if ($null -ne $existing) {

    # 如果已经是正确的符号链接，直接跳过
    if ($existing.LinkType -eq 'SymbolicLink') {

        $linkTarget = $existing.Target

        # 统一路径格式后比较，避免路径格式差异
        $linkTarget = [System.IO.Path]::GetFullPath($linkTarget)
        $sourcePath = [System.IO.Path]::GetFullPath($SourceUserDir)

        if ($linkTarget -eq $sourcePath) {
            Write-Host '符号链接已经存在，无需重复安装。' -ForegroundColor Green
            return
        }

        # 删除旧符号链接，不影响源目录
        Remove-Item -LiteralPath $TargetDir -Force
    }
    else {
        # 删除原有配置目录及其内容
        Remove-Item -LiteralPath $TargetDir -Recurse -Force
    }

    Write-Host '已删除原有配置。' -ForegroundColor DarkGray
}

# 创建目录符号链接
New-Item -ItemType SymbolicLink -Path $TargetDir -Target $SourceUserDir | Out-Null

Write-Host '配置目录符号链接创建成功。' -ForegroundColor Green

# ==========================================
# 安装结果
# ==========================================

Write-Section 'Sublime Text 配置安装完成'

Write-Host "源目录：$SourceUserDir"
Write-Host "目标目录：$TargetDir"
