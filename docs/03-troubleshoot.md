# 常见问题排查

## install.ps1 运行报错

**"无法加载文件，因为在此系统上禁止运行脚本"**
```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
```

**"Access to the path is denied"**
不需要管理员权限，但确保 Scoop 目标盘（如 E:）存在且有写权限。

---

## Scoop 问题

**下载太慢 / 超时**
```powershell
scoop config proxy 127.0.0.1:7897   # 设代理
scoop install <工具名>
```

**"Couldn't find manifest for xxx"**
```powershell
scoop bucket add extras
scoop install <工具名>
```

**工具装好了但找不到命令**
```powershell
# 检查 Scoop shims 是否在 PATH
$env:PATH -split ";" | Select-String "Scoop\\shims"
# 没有则手动刷新
$env:PATH = [Environment]::GetEnvironmentVariable("PATH","User") + ";" + [Environment]::GetEnvironmentVariable("PATH","Machine")
```

---

## MSYS2 / Zsh 问题

**`ubash` 命令不存在**
```powershell
# 确认文件在 shims 目录
Test-Path "$env:SCOOP\shims\ubash.ps1"
# 没有则手动复制
Copy-Item "win-dev-setup\dotfiles\ubash.ps1" "$env:SCOOP\shims\ubash.ps1"
```

**进入 MSYS2 后是 bash 不是 zsh**

检查 `.bashrc` 里的 `exec zsh` 逻辑是否存在：
```bash
grep "exec zsh" ~/.bashrc
```
没有则手动加：
```bash
echo 'command -v zsh >/dev/null && exec zsh' >> ~/.bashrc
```

**Oh My Zsh 安装超时**
```bash
# 用 gitee 镜像
git clone --depth=1 https://gitee.com/mirrors/oh-my-zsh.git ~/.oh-my-zsh
cp ~/.oh-my-zsh/templates/zshrc.zsh-template ~/.zshrc
```

**插件报错 "zsh-autosuggestions not found"**
```bash
git clone --depth=1 https://github.com/zsh-users/zsh-autosuggestions \
    ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions
```

---

## Python 问题

**`python` 命令找不到**

1. 检查 Miniconda 路径是否正确：
```bash
ls /e/sdk_tool/miniconda/python.exe
```
2. 检查 `.ai-cli-env` 里 `CONDA_ROOT` 是否指向正确路径
3. 重新 source：`source ~/.ai-cli-env`

**`conda activate` 报错**
```bash
conda init zsh
# 重开终端
```

---

## PATH 重复问题

如果 `echo $PATH` 看到很多重复条目：

```bash
# 手动去重（临时生效）
PATH=$(printf '%s' "$PATH" | awk -v RS=: -v ORS=: '!seen[$0]++' | sed 's/:$//')
```

永久修复：确认 `~/.ai-cli-env` 末尾有 PATH 去重代码（`install.ps1` 会自动部署）。

---

## Git 问题

**中文文件名显示乱码（\346\...）**
```bash
git config --global core.quotepath false
```

**`git diff` 没有颜色 / 没有左右对比**
```bash
# 检查 delta 是否安装
which delta
# 检查 gitconfig
git config --global core.pager
# 应该输出 delta
```

---

## Claude Code 问题

**`cc` 命令不存在**
```bash
# 先安装 Claude Code
npm install -g @anthropic-ai/claude-code
# 然后重开终端
```

**代理不生效**
在 `~/.claude/settings.json` 的 `env` 块里添加：
```json
"HTTP_PROXY": "http://127.0.0.1:7897",
"HTTPS_PROXY": "http://127.0.0.1:7897"
```
