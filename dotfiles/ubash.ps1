# MSYS2 UCRT64 启动脚本
# 用法：ubash（在 PowerShell 中输入，进入 Zsh 环境）
# 由 Scoop 安装到 shims 目录，全局可用

$env:MSYSTEM         = "UCRT64"
$env:CHERE_INVOKING  = "1"      # 保持当前目录
$env:MSYS2_PATH_TYPE = "inherit" # 继承 Windows PATH

& "$(scoop prefix msys2)\usr\bin\bash.exe" --login
