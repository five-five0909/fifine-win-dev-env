# 工具详细说明

## 文件搜索：fd

```bash
fd service                   # 模糊匹配文件名
fd -e java                   # 按扩展名
fd -t d config               # 只搜目录
fd -e java -x wc -l {}       # 对每个文件执行命令
```

## 文本搜索：rg (ripgrep)

```bash
rg "TODO"                    # 搜当前目录
rg "TODO" -l                 # 只列文件名
rg -i "exception"            # 不分大小写（已配置 smart-case）
rg "BizService" -C 3         # 带上下文 3 行
rg -t java "interface"       # 只搜 Java 文件
rg --multiline "try \{[\s\S]*?catch"  # 跨行匹配
```

## 文件查看：bat

```bash
bat App.java                 # 语法高亮 + 行号 + Git 标记
bat -r 10:20 App.java        # 只看 10~20 行
bat --language=sql schema.sql # 指定语言高亮
man curl                     # man 页面也走 bat（彩色）
```

## JSON 处理：jq

```bash
curl -s api/health | jq '.status'
jq '.data.items[].name' response.json
jq '.[] | select(.status == "ERROR")' logs.json
jq -r '.[] | [.id, .name] | @csv' data.json    # 输出 CSV
jq -s '.' a.json b.json                         # 合并文件
```

## YAML 处理：yq

```bash
yq '.spring.datasource.url' application.yaml
yq -i '.server.port = 8081' application.yaml    # 原地修改
yq -o=json application.yaml                     # YAML → JSON
cat config.json | yq -P                         # JSON → 美化 YAML
```

## 语法树搜索：ast-grep (sg)

不是文本搜索，是按代码结构搜索：

```bash
# 找所有字段注入
sg --pattern '@Autowired private $TYPE $NAME;' --lang java

# 找所有 == null 判断
sg --pattern '$X == null' --lang java

# 批量重写：字符串拼接 log → 占位符 log
sg --pattern 'log.info($MSG + $VAR)' \
   --rewrite 'log.info("{}", $VAR)' --lang java

# Python：找所有 print 调用
sg --pattern 'print($ARG)' --lang python
```

## 符号索引：ctags

```bash
ctags -R .                          # 索引整个项目
ctags -R --languages=Python .       # 只索引 Python
ctags --output-format=json -f - App.java | jq '.name'  # 提取符号名
```

配合 vim/neovim：`Ctrl+]` 跳转到定义，`Ctrl+t` 跳回。

## diff 查看：delta

git 配置后自动生效，无需手动调用：

```bash
git diff           # 自动左右对比 + 行号 + 语法高亮
git log -p         # 同上
git show HEAD      # 同上
```

## 进程查看：btm (bottom)

```bash
top                # 即 btm
```

快捷键：
- `f` 过滤进程名
- `t` 树形视图
- `dd` 终止进程
- `q` 退出

## 目录跳转：zoxide

```bash
z projects         # 跳到最近访问过的包含 "projects" 的目录
z pro              # 模糊匹配
zi                 # 交互式选择（结合 fzf）
```

## 文件管理：yazi

```bash
y                  # 打开 yazi（退出时自动 cd 到当前目录）
```

快捷键：
- `hjkl` 导航
- `Enter` 打开 / 进入目录
- `y` 复制，`p` 粘贴，`d` 删除
- `s` 搜索，`f` 过滤
- `q` 退出（并跳转到当前目录）

## 组合使用

```bash
# 所有 Service.java 按行数排序
fd "Service\.java$" | xargs wc -l | sort -rn | head -20

# 项目里 TODO 分布（文件 + 数量）
rg "TODO|FIXME" -c | sort -t: -k2 -rn

# 找 catch 了但没打日志的代码
sg --pattern 'catch($T $E) {}' --lang java

# 查看 API 响应
curl -s localhost:8080/api/users | jq '.data[] | {id, name}'

# 改 YAML 配置后立即生效（热重载场景）
yq -i '.debug = true' application.yaml && ./gradlew bootRun
```
