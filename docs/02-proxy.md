# 代理配置指南

如果你在国内，某些工具（Oh My Zsh、npm、pip）需要配置代理。

## 临时开关（当前 shell 生效）

```bash
proxy_on    # 开启（端口 7897，v2rayN/Clash 默认端口）
proxy_off   # 关闭
```

## 修改端口

编辑 `~/.ai-cli-env`，找到 `proxy_on` 函数，改端口号。

## Scoop 代理

在 PowerShell 里：

```powershell
scoop config proxy 127.0.0.1:7897
# 取消：
scoop config rm proxy
```

## Git 代理

```bash
git config --global http.proxy http://127.0.0.1:7897
git config --global https.proxy http://127.0.0.1:7897
# 取消：
git config --global --unset http.proxy
git config --global --unset https.proxy
```

## npm 代理

```bash
npm config set proxy http://127.0.0.1:7897
npm config set https-proxy http://127.0.0.1:7897
# 取消：
npm config delete proxy
npm config delete https-proxy
```

## pip / conda 代理

在 `proxy_on` 后，pip/conda 会自动读取 `http_proxy` 环境变量。
