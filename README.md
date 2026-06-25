# Windows 开发环境搭建指南

> 适用于：全新 Windows 10/11 Pro，啥也没装过的白纸状态。

## 你会得到什么

| 功能 | 工具 |
|------|------|
| 包管理器 | Scoop |
| 终端模拟器 | Windows Terminal（Dracula 主题 + JetBrainsMono 字体）|
| 终端 Shell | MSYS2 UCRT64 + Zsh + Oh My Zsh |
| Python | Miniconda |
| Node / Java | vmr（多版本管理）|
| 28 个现代 CLI 工具 | eza / bat / rg / fd / jq / yq / delta … |
| AI 编程助手 | Claude Code / Codex（可选）|

装完后你的终端长这样：

```
🚀 UCRT64 Zsh | Oh My Zsh | 2026-06-25 10:00
   node v24.11.0 | python 3.13.13 | git 2.49.0

➜  projects
```

---

## 一键安装（推荐）

1. 按 `Win + X`，选 **"Windows PowerShell"** 或 **"终端"**
2. 粘贴以下命令回车：

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
cd $env:USERPROFILE
git clone https://github.com/YOUR_USERNAME/win-dev-setup.git
cd win-dev-setup
.\install.ps1
```

> **没有 git？** 先运行：
> ```powershell
> irm get.scoop.sh | iex
> scoop install git
> ```
> 然后再执行上面的克隆命令。

安装约需 10~20 分钟（取决于网速）。

---

## 分步手动安装

如果一键安装失败，按以下顺序手动来：

### 第 1 步：安装 Scoop

```powershell
# 以下两行只需执行一次
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
$env:SCOOP = "E:\Scoop"   # 改成你想要的路径
[Environment]::SetEnvironmentVariable("SCOOP", $env:SCOOP, "User")

irm get.scoop.sh | iex
```

验证：`scoop --version`

### 第 2 步：添加软件源

```powershell
scoop bucket add extras
scoop bucket add versions
scoop bucket add nerd-fonts
```

### 第 3 步：安装核心软件

```powershell
scoop install git msys2 7zip pwsh
```

### 第 4 步：安装现代 CLI 工具

```powershell
scoop install eza bat fd ripgrep zoxide fzf dust bottom procs sd difftastic ouch jq yq xh hyperfine tokei just gh delta lazygit yazi tldr watchexec uv ast-grep universal-ctags
```

### 第 5 步：安装 Miniconda（Python）

从 [Miniconda 官网](https://docs.anaconda.com/miniconda/) 下载安装器，
安装路径选 `E:\sdk_tool\miniconda`，**不要** 勾选"添加到 PATH"。

### 第 6 步：部署配置文件

```powershell
# 把 dotfiles 复制到用户主目录
Copy-Item dotfiles\.zshrc      $env:USERPROFILE\.zshrc      -Force
Copy-Item dotfiles\.ai-cli-env $env:USERPROFILE\.ai-cli-env -Force
Copy-Item dotfiles\.ripgreprc  $env:USERPROFILE\.ripgreprc  -Force
Copy-Item dotfiles\.gitconfig  $env:USERPROFILE\.gitconfig  # 首次安装才复制

# 修改 .ai-cli-env 里的路径占位符
(Get-Content "$env:USERPROFILE\.ai-cli-env") `
    -replace '__CONDA_ROOT__', 'E:/sdk_tool/miniconda' `
    -replace '__SCOOP_DIR__', 'E:/Scoop' |
    Set-Content "$env:USERPROFILE\.ai-cli-env"

# 部署 ubash.ps1
Copy-Item dotfiles\ubash.ps1 "$env:SCOOP\shims\ubash.ps1" -Force
```

### 第 7 步：安装 Zsh + Oh My Zsh

```powershell
ubash   # 进入 MSYS2 bash 环境
```

然后在 bash 里执行：

```bash
# 安装 zsh
pacman -S --noconfirm zsh

# 安装 Oh My Zsh
RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"

# 安装插件
git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions \
    ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions

git clone --depth=1 https://github.com/zsh-users/zsh-syntax-highlighting \
    ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting
```

### 第 8 步：填写 Git 个人信息

```bash
git config --global user.name "你的名字"
git config --global user.email "你的邮箱"
```

---

## 使用方式

### 进入开发环境

```powershell
# PowerShell 里输入：
ubash
```

就会进入 Zsh，所有工具都可用。

### 常用命令速查

| 你以前用 | 现在用 | 说明 |
|---------|--------|------|
| `ls` | `ls` 或 `ll` | eza，带图标 |
| `cat file` | `cat file` | bat，带语法高亮 |
| `grep -r "xx" .` | `grep "xx"` | rg，自动忽略 .git |
| `find . -name "*.js"` | `find -e js` | fd，更简洁 |
| `cd ~/projects` | `z projects` | zoxide，模糊跳转 |
| `git diff` | `git diff` | delta 自动接管，左右对比 |
| `top` | `top` | btm (bottom)，现代进程查看器 |
| `curl url` | `xh url` | xh，更友好 |
| 文件管理器 | `y` | yazi，退出时跳转目录 |
| `man curl` | `man curl` | bat 彩色渲染 |

### AI 助手快捷命令

```bash
cc       # claude --dangerously-skip-permissions（全自动模式）
codexa   # codex -a never -s danger-full-access
```

### 代理（如需）

```bash
proxy_on   # 开启代理（端口 7897）
proxy_off  # 关闭代理
```

---

## 目录结构

```
win-dev-setup/
├── README.md                  ← 你正在看的这个
├── install.ps1                ← 一键安装脚本
├── dotfiles/
│   ├── .zshrc                 ← Zsh 主配置
│   ├── .ai-cli-env            ← 共享环境变量（bash/zsh/AI 通用）
│   ├── .gitconfig             ← Git 配置模板
│   ├── .ripgreprc             ← ripgrep 默认参数
│   └── ubash.ps1              ← MSYS2 启动脚本
├── windows-terminal/
│   └── settings.json          ← Windows Terminal 配置（Dracula + JetBrainsMono）
├── claude/
│   ├── settings.json          ← Claude Code 配置
│   └── myrule.md              ← AI 工具链规则
└── docs/
    ├── 01-tools.md            ← 工具详细说明
    ├── 02-proxy.md            ← 代理配置指南
    ├── 03-troubleshoot.md     ← 常见问题排查
    └── 04-windows-terminal.md ← Windows Terminal 配置说明
```

---

## 自定义

### 修改安装路径

编辑 `install.ps1` 顶部的配置块：

```powershell
$SCOOP_DIR    = "E:\Scoop"            # Scoop 路径
$SDK_DIR      = "E:\sdk_tool"         # 运行时根目录
$CONDA_DIR    = "$SDK_DIR\miniconda"  # Miniconda 路径
$PROJECTS_DIR = "E:\projects"         # 你的项目目录
$PROXY        = ""                    # 代理，如 "http://127.0.0.1:7897"
```

### 修改项目目录别名

编辑 `dotfiles/.zshrc`：

```zsh
alias dev='cd /e/projects'  # 改成你的项目目录
```

---

## 常见问题

**Q: 运行 install.ps1 报"无法加载文件，因为在此系统上禁止运行脚本"**

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
```

**Q: Scoop 下载太慢**

在 `install.ps1` 顶部设置 `$PROXY = "http://127.0.0.1:你的端口"`

**Q: Oh My Zsh 安装失败（网络问题）**

国内可用镜像：
```bash
git clone --depth=1 https://gitee.com/mirrors/oh-my-zsh.git ~/.oh-my-zsh
cp ~/.oh-my-zsh/templates/zshrc.zsh-template ~/.zshrc
```

**Q: `ubash` 命令找不到**

```powershell
# 确认 Scoop shims 在 PATH 里
$env:PATH -split ";" | Select-String "shims"
# 没有则手动添加：
$env:PATH += ";E:\Scoop\shims"
```

**Q: `python` 找不到**

确认 `.ai-cli-env` 里的 `CONDA_ROOT` 路径正确，然后重开终端。

---

## 许可

MIT — 随意使用、修改、分发。
