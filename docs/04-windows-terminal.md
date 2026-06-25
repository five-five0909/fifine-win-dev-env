# Windows Terminal 配置说明

## 安装 Windows Terminal

从 Microsoft Store 搜索 "Windows Terminal" 安装，或：

```powershell
scoop bucket add extras
scoop install windows-terminal
```

## 字体安装

配置使用 **JetBrainsMono Nerd Font**，支持 eza 图标、git 符号等。

```powershell
scoop bucket add nerd-fonts   # 如果还没加
scoop install JetBrainsMono-NF
```

安装后重启 Windows Terminal 生效。

## 部署配置

`install.ps1` 会自动处理。手动部署：

```powershell
$dest = "$env:LOCALAPPDATA\Microsoft\Windows Terminal\settings.json"

# 备份原配置
Copy-Item $dest "$dest.bak" -Force

# 替换路径占位符并复制
(Get-Content "windows-terminal\settings.json" -Raw) `
    -replace "__SCOOP_DIR__", "E:/Scoop" |
    Set-Content $dest
```

## 配置说明

### Profile 结构

| Profile | 说明 | 快捷键 |
|---------|------|--------|
| **UCRT64 Zsh** | 默认，主力开发环境 | Ctrl+T 新建 |
| PowerShell 7 | 安装工具、管理环境变量 | 从下拉菜单选 |
| CMD | 隐藏，极少用到 | — |

### 主题：Dracula

内置 Dracula 配色方案，与 bat / lazygit / vim 主题统一。

主色：
- 背景 `#282A36`（深紫灰）
- 前景 `#F8F8F2`（白）
- 关键字 `#FF79C6`（粉）
- 字符串 `#F1FA8C`（黄）
- 注释 `#6272A4`（蓝灰）

### 快捷键

| 快捷键 | 功能 |
|--------|------|
| `Ctrl+T` | 新建标签页 |
| `Ctrl+W` | 关闭当前标签 |
| `Ctrl+Tab` | 下一个标签 |
| `Ctrl+Shift+Tab` | 上一个标签 |
| `Alt+Shift+D` | 自动分割窗格 |
| `Alt+Shift+-` | 水平分割窗格 |
| `Ctrl+C` | 复制（无选中时中断命令）|
| `Ctrl+V` | 粘贴 |

### 视觉设置

```json
"opacity": 95,        // 95% 不透明（轻微透明）
"useAcrylic": true,   // 亚克力磨砂效果
"scrollbarState": "hidden",  // 隐藏滚动条（更干净）
"antialiasingMode": "cleartype"  // ClearType 字体渲染
```

## 更换字体

修改 `settings.json` 的 `profiles.defaults.font.face`：

```json
"font": {
  "face": "FiraCode Nerd Font",  // 改这里
  "size": 14
}
```

其他 Nerd Font 安装：

```powershell
scoop install FiraCode-NF
scoop install CascadiaCode-NF
scoop install Meslo-NF
```

## 更换颜色主题

在 `schemes` 数组里加入新主题，然后在 `defaults.colorScheme` 里引用名字。

常用主题可以从 [windowsterminalthemes.dev](https://windowsterminalthemes.dev) 复制 JSON。

## WSL 集成（如需）

如果安装了 WSL2（Ubuntu），会自动出现在 Profile 列表。
不用额外配置，字体和主题会自动继承 `defaults`。
