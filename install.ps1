#Requires -Version 7
<#
.SYNOPSIS
  Windows 开发环境一键安装脚本
  适用于：全新 Windows 10/11 Pro，无任何开发工具
.DESCRIPTION
  安装顺序：Scoop → Git → MSYS2 → 现代 CLI 工具 → Miniconda → dotfiles → 字体 → Windows Terminal
  全程无需管理员权限（Scoop 用户级安装）
#>

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

# ── 颜色输出 ─────────────────────────────────────────
function Info  { param($m) Write-Host "  $m" -ForegroundColor Cyan }
function Ok    { param($m) Write-Host "  ✓ $m" -ForegroundColor Green }
function Warn  { param($m) Write-Host "  ! $m" -ForegroundColor Yellow }
function Step  { param($m) Write-Host "`n▶ $m" -ForegroundColor Magenta }
function Fatal { param($m) Write-Host "`n✗ $m" -ForegroundColor Red; exit 1 }

# ── 配置（按需修改） ──────────────────────────────────
$SCOOP_DIR    = "E:\Scoop"           # Scoop 安装路径（改成你喜欢的盘）
$SDK_DIR      = "E:\sdk_tool"        # 运行时根目录
$CONDA_DIR    = "$SDK_DIR\miniconda" # Miniconda 安装路径
$PROJECTS_DIR = "E:\projects"        # 项目根目录
$PROXY        = ""                   # 代理地址，如 "http://127.0.0.1:7897"，不用留空

$SCRIPT_DIR = $PSScriptRoot

# ── 代理设置 ─────────────────────────────────────────
if ($PROXY) {
    $env:HTTP_PROXY  = $PROXY
    $env:HTTPS_PROXY = $PROXY
    Info "已设置代理: $PROXY"
}

# ── 第一步：安装 Scoop ────────────────────────────────
Step "安装 Scoop 包管理器"

if (Get-Command scoop -ErrorAction SilentlyContinue) {
    Ok "Scoop 已安装，跳过"
} else {
    $env:SCOOP = $SCOOP_DIR
    [Environment]::SetEnvironmentVariable("SCOOP", $SCOOP_DIR, "User")
    Info "安装到 $SCOOP_DIR ..."
    Invoke-RestMethod -Uri "https://get.scoop.sh" | Invoke-Expression
    # 刷新 PATH
    $env:PATH = [Environment]::GetEnvironmentVariable("PATH","User") + ";" + [Environment]::GetEnvironmentVariable("PATH","Machine")
    Ok "Scoop 安装完成"
}

# ── 第二步：添加 Scoop Bucket ─────────────────────────
Step "添加 Scoop Bucket"

foreach ($bucket in @("extras", "versions", "nerd-fonts")) {
    $exists = scoop bucket list 2>$null | Select-String $bucket
    if ($exists) {
        Ok "bucket '$bucket' 已存在"
    } else {
        Info "添加 $bucket ..."
        scoop bucket add $bucket
    }
}

# ── 第三步：安装基础工具 ──────────────────────────────
Step "安装基础工具（git / msys2 / 7zip）"

$baseTools = @("git", "msys2", "7zip", "pwsh")
foreach ($tool in $baseTools) {
    if (Get-Command $tool -ErrorAction SilentlyContinue) {
        Ok "$tool 已安装"
    } else {
        Info "安装 $tool ..."
        scoop install $tool
    }
}

# ── 第四步：安装现代 CLI 工具 ─────────────────────────
Step "安装现代 CLI 工具"

$cliTools = @(
    "eza", "bat", "fd", "ripgrep", "zoxide", "fzf",
    "dust", "bottom", "procs", "sd", "difftastic",
    "ouch", "jq", "yq", "xh", "hyperfine", "tokei",
    "just", "gh", "delta", "lazygit", "yazi", "tldr",
    "watchexec", "uv", "ast-grep", "universal-ctags"
)

$failed = @()
foreach ($tool in $cliTools) {
    if (scoop info $tool 2>$null | Select-String "Installed") {
        Ok "$tool 已安装"
    } else {
        Info "安装 $tool ..."
        try {
            scoop install $tool 2>&1 | Out-Null
            Ok "$tool"
        } catch {
            Warn "$tool 安装失败，跳过"
            $failed += $tool
        }
    }
}

if ($failed.Count -gt 0) {
    Warn "以下工具未能安装，请手动处理: $($failed -join ', ')"
}

# ── 第五步：安装 Miniconda ────────────────────────────
Step "安装 Miniconda（Python 环境）"

if (Test-Path "$CONDA_DIR\python.exe") {
    Ok "Miniconda 已安装于 $CONDA_DIR"
} else {
    Info "下载 Miniconda 安装器 ..."
    $installer = "$env:TEMP\miniconda_installer.exe"
    Invoke-WebRequest -Uri "https://repo.anaconda.com/miniconda/Miniconda3-latest-Windows-x86_64.exe" -OutFile $installer
    Info "静默安装到 $CONDA_DIR ..."
    Start-Process -FilePath $installer -ArgumentList @(
        "/InstallationType=JustMe", "/RegisterPython=0",
        "/S", "/D=$CONDA_DIR"
    ) -Wait -NoNewWindow
    Remove-Item $installer -Force
    Ok "Miniconda 安装完成"
}

# ── 第六步：部署 dotfiles ─────────────────────────────
Step "部署 dotfiles 配置文件"

$HOME_DIR = $env:USERPROFILE

# .ai-cli-env：共享环境变量（替换 conda 路径占位符）
$aiCliEnv = Get-Content "$SCRIPT_DIR\dotfiles\.ai-cli-env" -Raw
$aiCliEnv = $aiCliEnv -replace "__CONDA_ROOT__", ($CONDA_DIR -replace "\\", "/")
$aiCliEnv = $aiCliEnv -replace "__SCOOP_DIR__", ($SCOOP_DIR -replace "\\", "/")
[IO.File]::WriteAllText("$HOME_DIR\.ai-cli-env", $aiCliEnv)
Ok ".ai-cli-env"

# .zshrc
Copy-Item "$SCRIPT_DIR\dotfiles\.zshrc"    "$HOME_DIR\.zshrc"    -Force
Ok ".zshrc"

# .ripgreprc
Copy-Item "$SCRIPT_DIR\dotfiles\.ripgreprc" "$HOME_DIR\.ripgreprc" -Force
Ok ".ripgreprc"

# .gitconfig（只写不覆盖 user 段）
$gitconfigDest = "$HOME_DIR\.gitconfig"
if (-not (Test-Path $gitconfigDest)) {
    Copy-Item "$SCRIPT_DIR\dotfiles\.gitconfig" $gitconfigDest -Force
    Ok ".gitconfig（新建）"
} else {
    # 追加 delta / merge / i18n 配置，跳过已有 [user]
    $existing = Get-Content $gitconfigDest -Raw
    $template = Get-Content "$SCRIPT_DIR\dotfiles\.gitconfig" -Raw
    # 只追加 template 中有而 existing 中没有的 section
    foreach ($section in @("[core]", "[interactive]", "[delta]", "[merge]", "[i18n]")) {
        if ($existing -notmatch [regex]::Escape($section)) {
            $block = [regex]::Match($template, "(?s)\[" + $section.Trim("[]") + "\][^\[]*").Value
            Add-Content $gitconfigDest "`n$block"
        }
    }
    Ok ".gitconfig（已合并配置）"
}

# ubash.ps1（MSYS2 启动脚本放到 Scoop shims）
Copy-Item "$SCRIPT_DIR\dotfiles\ubash.ps1" "$SCOOP_DIR\shims\ubash.ps1" -Force
Ok "ubash.ps1 → $SCOOP_DIR\shims\"

# ── 第七步：创建项目目录 ──────────────────────────────
Step "创建项目目录"
New-Item -Path $PROJECTS_DIR -ItemType Directory -Force | Out-Null
Ok $PROJECTS_DIR

# ── 第八步：安装字体 ──────────────────────────────────
Step "安装 JetBrainsMono Nerd Font"

$fontInstalled = (Get-ItemProperty "HKCU:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Fonts" -ErrorAction SilentlyContinue).PSObject.Properties.Name |
    Where-Object { $_ -match "JetBrainsMono" }

if ($fontInstalled) {
    Ok "JetBrainsMono Nerd Font 已安装"
} else {
    Info "安装 JetBrainsMono-NF ..."
    scoop install JetBrainsMono-NF
    Ok "字体安装完成（需重启终端生效）"
}

# ── 第九步：部署 Windows Terminal 配置 ───────────────
Step "部署 Windows Terminal 配置"

$wtSettingsPath = "$env:LOCALAPPDATA\Microsoft\Windows Terminal\settings.json"
$wtSettingsDir  = Split-Path $wtSettingsPath

if (Test-Path "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe") {
    $wtSettingsPath = "$env:LOCALAPPDATA\Packages\Microsoft.WindowsTerminal_8wekyb3d8bbwe\LocalState\settings.json"
    $wtSettingsDir  = Split-Path $wtSettingsPath
}

if (-not (Test-Path $wtSettingsDir)) {
    Warn "Windows Terminal 未安装，跳过（可从 Microsoft Store 安装后手动复制 windows-terminal/settings.json）"
} else {
    # 备份已有配置
    if (Test-Path $wtSettingsPath) {
        Copy-Item $wtSettingsPath "$wtSettingsPath.bak" -Force
        Info "已备份原配置到 settings.json.bak"
    }
    # 替换路径占位符
    $wtContent = Get-Content "$SCRIPT_DIR\windows-terminal\settings.json" -Raw
    $wtContent = $wtContent -replace "__SCOOP_DIR__", ($SCOOP_DIR -replace "\\", "/")
    New-Item -Path $wtSettingsDir -ItemType Directory -Force | Out-Null
    [IO.File]::WriteAllText($wtSettingsPath, $wtContent)
    Ok "Windows Terminal settings.json"
}

# ── 第十步：配置 Claude Code（可选） ─────────────────
Step "配置 Claude Code（如已安装）"

$claudeDir = "$HOME_DIR\.claude"
if (Get-Command claude -ErrorAction SilentlyContinue) {
    New-Item -Path "$claudeDir\hooks" -ItemType Directory -Force | Out-Null
    if (-not (Test-Path "$claudeDir\settings.json")) {
        Copy-Item "$SCRIPT_DIR\claude\settings.json" "$claudeDir\settings.json" -Force
        Ok "Claude Code settings.json"
    } else {
        Ok "Claude Code settings.json 已存在，跳过"
    }
    Copy-Item "$SCRIPT_DIR\claude\myrule.md" "$claudeDir\myrule.md" -Force
    Ok "Claude Code myrule.md"
} else {
    Warn "Claude Code 未安装，跳过（安装后手动复制 claude/ 目录到 ~/.claude/）"
}

# ── 第十一步：在 MSYS2 内安装 Zsh + Oh My Zsh ────────
Step "在 MSYS2 内安装 Zsh + Oh My Zsh"

$msys2Root = scoop prefix msys2
$bashExe   = "$msys2Root\usr\bin\bash.exe"

$setupScript = @'
set -e
pacman -S --noconfirm zsh
if [ ! -d "$HOME/.oh-my-zsh" ]; then
    RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
fi
ZSH_CUSTOM="$HOME/.oh-my-zsh/custom"
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-autosuggestions" ]; then
    git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions "$ZSH_CUSTOM/plugins/zsh-autosuggestions"
fi
if [ ! -d "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting" ]; then
    git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting "$ZSH_CUSTOM/plugins/zsh-syntax-highlighting"
fi
echo "Zsh + Oh My Zsh 安装完成"
'@

$tmpScript = "$env:TEMP\setup-zsh.sh"
[IO.File]::WriteAllText($tmpScript, $setupScript)

$env:MSYSTEM          = "UCRT64"
$env:CHERE_INVOKING   = "1"
$env:MSYS2_PATH_TYPE  = "inherit"
& $bashExe --login -c "bash $(cygpath -u $tmpScript)"
Remove-Item $tmpScript -Force
Ok "Zsh + Oh My Zsh"

# ── 完成 ─────────────────────────────────────────────
Write-Host @"

╔══════════════════════════════════════════════════════╗
║              安装完成！重启终端即可使用              ║
╠══════════════════════════════════════════════════════╣
║  启动 MSYS2 Zsh：  ubash                            ║
║  项目目录：        $PROJECTS_DIR
║  工具文档：        win-dev-setup/docs/               ║
╚══════════════════════════════════════════════════════╝

下一步：
  1. 打开新的 PowerShell，输入 ubash 进入 Zsh
  2. 运行 git config --global user.name "你的名字"
  3. 运行 git config --global user.email "你的邮箱"

"@ -ForegroundColor Green
