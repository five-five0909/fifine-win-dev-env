# ============================================================
# MSYS2 UCRT64 + Oh My Zsh
# Scoop 管工具安装，MSYS2 只做 shell runtime
# ============================================================

export ZSH="$HOME/.oh-my-zsh"

ZSH_THEME="robbyrussell"

plugins=(
  git
  npm
  node
  python
  pip
  colored-man-pages
  zsh-autosuggestions
  zsh-syntax-highlighting
)

source "$ZSH/oh-my-zsh.sh"

# 加载共享环境（bash / AI CLI 同一份）
[ -f "$HOME/.ai-cli-env" ] && source "$HOME/.ai-cli-env"

# 历史记录
HISTSIZE=10000
SAVEHIST=20000
HISTFILE="$HOME/.zsh_history"
setopt APPEND_HISTORY SHARE_HISTORY HIST_IGNORE_DUPS HIST_IGNORE_SPACE EXTENDED_HISTORY

# ── 导航别名 ──────────────────────────────────────────
alias ..='cd ..'
alias ...='cd ../..'

# ── Git 别名 ──────────────────────────────────────────
alias gs='git status'
alias ga='git add'
alias gc='git commit'
alias gp='git push'
alias gl='git log --oneline -20'
alias gd='git diff'

# ── AI CLI 别名 ───────────────────────────────────────
alias cc='claude --dangerously-skip-permissions'
alias codexa='codex -a never -s danger-full-access'

# ── 语言/包管理 ───────────────────────────────────────
alias py='python'
alias pip='python -m pip'
alias ni='npm install'
alias nr='npm run'
alias nrd='npm run dev'

# ── 项目目录 ──────────────────────────────────────────
alias dev='cd /e/projects'

# ── 现代 CLI 工具初始化 ───────────────────────────────
eval "$(zoxide init zsh)"
source <(fzf --zsh)

# 环境变量
export BAT_THEME="Dracula"
export FZF_DEFAULT_COMMAND='fd --type f --hidden --follow --exclude .git'
export FZF_CTRL_T_COMMAND="$FZF_DEFAULT_COMMAND"
export RIPGREP_CONFIG_PATH="$HOME/.ripgreprc"
export MANPAGER="sh -c 'col -bx | bat -l man -p'"

# 命令替换
alias ls='eza --icons'
alias ll='eza -alh --icons --git'
alias la='eza -a --icons'
alias lt='eza --tree --icons -L 2'
alias cat='bat'
alias find='fd'
alias grep='rg'
alias du='dust'
alias ps='procs'
alias diff='difft'
alias top='btm'
alias sg='ast-grep'

# ── yazi 文件管理器（退出时跳转目录）────────────────
function y() {
    local tmp="$(mktemp -t "yazi-cwd.XXXXXX")"
    yazi "$@" --cwd-file="$tmp"
    if cwd="$(cat -- "$tmp")" && [ -n "$cwd" ] && [ "$cwd" != "$PWD" ]; then
        builtin cd -- "$cwd"
    fi
    rm -f -- "$tmp"
}

# ── 启动信息 ──────────────────────────────────────────
echo ""
echo "🚀 UCRT64 Zsh | Oh My Zsh | $(date '+%Y-%m-%d %H:%M')"
echo "   node $(node -v 2>/dev/null || echo 'N/A') | python $(python --version 2>&1 | cut -d' ' -f2) | git $(git --version 2>/dev/null | cut -d' ' -f3)"
echo ""
