<#
.SYNOPSIS
    ICO 项目一键推送脚本
.DESCRIPTION
    自动 commit + push 到 GitHub。
    首次运行会要求输入仓库地址并保存。
.NOTES
    使用方法：右键 push.ps1 → "使用 PowerShell 运行"
    或在终端中：.\push.ps1
#>

param(
    [string]$Message = "更新: $(Get-Date -Format 'yyyy-MM-dd HH:mm')"
)

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ScriptDir

Write-Host "╔════════════════════════════════╗" -ForegroundColor Cyan
Write-Host "║   ICO 一键推送脚本             ║" -ForegroundColor Cyan
Write-Host "╚════════════════════════════════╝" -ForegroundColor Cyan
Write-Host ""

# 读取或设置远程仓库地址
$ConfigFile = Join-Path $ScriptDir ".push-config.txt"

$RemoteUrl = ""
if (Test-Path $ConfigFile) {
    $RemoteUrl = Get-Content $ConfigFile -Raw
    $RemoteUrl = $RemoteUrl.Trim()
}

$ExistingRemote = git remote get-url origin 2>$null

if ($ExistingRemote) {
    Write-Host "[✓] 远程仓库已配置: $ExistingRemote" -ForegroundColor Green
} elseif ($RemoteUrl) {
    Write-Host "[→] 从配置文件添加远程仓库..." -ForegroundColor Yellow
    git remote add origin $RemoteUrl
    Write-Host "[✓] 远程仓库已添加" -ForegroundColor Green
} else {
    Write-Host ""
    Write-Host "🔗 首次运行：请输入 GitHub 仓库地址" -ForegroundColor Yellow
    Write-Host "   例如: https://github.com/你的用户名/ICO.git" -ForegroundColor Gray
    Write-Host ""
    $RepoUrl = Read-Host "仓库地址"
    if ($RepoUrl) {
        $RepoUrl | Out-File -FilePath $ConfigFile -Encoding utf8 -NoNewline
        git remote add origin $RepoUrl
        Write-Host "[✓] 远程仓库已配置并保存" -ForegroundColor Green
    } else {
        Write-Host "[✗] 未输入仓库地址，仅执行本地 commit" -ForegroundColor Red
    }
}

Write-Host ""
Write-Host "━━━ Git Status ━━━" -ForegroundColor Cyan
git status --short

Write-Host ""
Write-Host "━━━ Git Add ━━━" -ForegroundColor Cyan
git add -A
Write-Host "[✓] 已暂存所有更改" -ForegroundColor Green

Write-Host ""
Write-Host "━━━ Git Commit ━━━" -ForegroundColor Cyan
git commit -m $Message 2>&1 | ForEach-Object {
    if ($_ -match "nothing to commit") {
        Write-Host "[i] 没有新的更改需要提交" -ForegroundColor Yellow
    } else {
        Write-Host $_
    }
}

# 检查是否有远程仓库
$Remote = git remote get-url origin 2>$null
if ($Remote) {
    Write-Host ""
    Write-Host "━━━ Git Push ━━━" -ForegroundColor Cyan
    $Branch = git branch --show-current
    git push -u origin $Branch 2>&1
    Write-Host ""
    Write-Host "[✓] 推送完成！" -ForegroundColor Green
    Write-Host "    仓库: $Remote" -ForegroundColor Gray
    Write-Host "    分支: $Branch" -ForegroundColor Gray
} else {
    Write-Host ""
    Write-Host "[!] 未配置远程仓库，跳过 push" -ForegroundColor Yellow
    Write-Host "    请在 GitHub 创建仓库后重新运行此脚本" -ForegroundColor Gray
}

Write-Host ""
Write-Host "━━━ Done ━━━" -ForegroundColor Cyan
