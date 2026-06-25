# 工具链规则 — 全局 AI 约束

## 工具链分工（必须遵守）

| 职责 | 工具 | 说明 |
|------|------|------|
| CLI 工具安装 | Scoop | 唯一来源；安装命令走 PowerShell |
| Python 环境 | Miniconda | `python` 即 conda base；虚拟环境用 `conda env` 或 `uv` |
| Node / Java 版本管理 | vmr | 统一管理多版本 |
| 默认终端 / Bash 运行时 | MSYS2 UCRT64 | 主力 shell runtime；通过 `ubash` 启动 |
| 交互层 | Zsh + Oh My Zsh | 运行在 UCRT64 内 |
| 环境变量管理 | PowerShell 7 | 设置 Windows 用户级/系统级环境变量 |

## 双 Shell 分工

| 操作类型 | 使用 Shell |
|----------|-----------|
| 日常命令、文件操作、脚本运行 | MSYS2 UCRT64 (Zsh) |
| 安装工具（Scoop）| PowerShell 7 |
| 设置 Windows 环境变量 | PowerShell 7 (`[Environment]::SetEnvironmentVariable`) |
| CI / 自动化脚本 | PowerShell 7 (`.ps1`) |

## 禁止事项

- 禁止 `pacman -S` 安装包（MSYS2 只做 runtime，零 pacman 包）
- 禁止 `apt` / `brew` / `choco` / `winget`
- 禁止全局 `pip install`，依赖用 `conda env` / `uv` / `venv`
- 禁止写依赖 `/etc`、`/usr/bin` 固定路径的 Linux-only 脚本

## 安装新工具前必须确认

```powershell
Get-Command <工具名> -ErrorAction SilentlyContinue
# 未安装则：
scoop install <工具名>
# 找不到则：
scoop bucket add extras && scoop install <工具名>
```

## 已安装现代 CLI 工具（生成命令时优先使用）

| 工具 | 替代 | 别名 |
|------|------|------|
| eza | ls | `ls` / `ll` / `la` / `lt` |
| bat | cat | `cat`；主题 Dracula；man 也走 bat |
| fd | find | `find` |
| rg (ripgrep) | grep | `grep`；`~/.ripgreprc` 配置 smart-case |
| zoxide | cd | `z` |
| fzf | 交互式选择 | |
| dust | du | `du` |
| btm (bottom) | top/htop | `top` |
| procs | ps | `ps` |
| sd | sed | |
| difft | diff | `diff` |
| ouch | tar/zip/7z | |
| jq | JSON 处理 | |
| yq | YAML/JSON 处理 | 支持 `-i` 原地修改 |
| ast-grep | 语法树搜索/重写 | `sg` |
| universal-ctags | 符号索引 | `ctags` |
| xh | curl | |
| hyperfine | time | |
| tokei | wc -l | |
| just | make | |
| gh | GitHub 操作 | |
| delta | git diff pager | gitconfig 已配置 side-by-side |
| lazygit | git TUI | |
| yazi | 文件管理器 | `y`（支持退出跳转目录）|
| tldr | man | |
| watchexec | watch | |
| uv | pip（venv 场景）| |

## AI CLI 别名

| 别名 | 命令 |
|------|------|
| `cc` | `claude --dangerously-skip-permissions` |
| `codexa` | `codex -a never -s danger-full-access` |

## 脚本规范

- 优先写 PowerShell（`.ps1`）
- 需要 bash 时写 MSYS2 UCRT64 兼容语法，入口用 `ubash` 启动
- Windows 路径用 `/` 或 `\\`，避免单个 `\`
- 不生成 `.sh` 再让 PowerShell 调用，直接写 `.ps1` 或 `.mjs`
