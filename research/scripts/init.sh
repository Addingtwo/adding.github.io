#!/bin/bash

# 研究记录管理系统 - 初始化脚本

echo "🚀 研究记录管理系统初始化"
echo "=========================="
echo ""

# 检查目录结构
echo "检查目录结构..."

dirs=(
    "research/experiments"
    "research/daily-logs"
    "research/code-snapshots"
    "research/results/figures"
    "research/results/data"
    "research/results/analysis"
    "research/docs"
    "research/templates"
    "research/scripts"
)

for dir in "${dirs[@]}"; do
    if [ ! -d "$dir" ]; then
        echo "创建目录: $dir"
        mkdir -p "$dir"
    else
        echo "✓ $dir"
    fi
done

# 检查模板文件
echo ""
echo "检查模板文件..."

templates=(
    "research/templates/experiment-template.md"
    "research/templates/daily-log-template.md"
    "research/templates/quick-note.md"
    "research/templates/code-change-log.md"
)

for template in "${templates[@]}"; do
    if [ -f "$template" ]; then
        echo "✓ $(basename "$template")"
    else
        echo "✗ 缺少模板: $template"
    fi
done

# 检查脚本文件
echo ""
echo "检查脚本文件..."

scripts=(
    "research/scripts/new-experiment.sh"
    "research/scripts/daily-log.sh"
    "research/scripts/save-code-snapshot.sh"
    "research/scripts/search.sh"
    "research/scripts/timeline.sh"
    "research/scripts/progress.sh"
    "research/scripts/monthly-report.sh"
    "research/scripts/menu.sh"
)

for script in "${scripts[@]}"; do
    if [ -f "$script" ]; then
        echo "✓ $(basename "$script")"
        # 确保脚本可执行
        chmod +x "$script"
    else
        echo "✗ 缺少脚本: $script"
    fi
done

# 创建示例配置文件
CONFIG_FILE="research/.config"
if [ ! -f "$CONFIG_FILE" ]; then
    echo ""
    echo "创建配置文件..."
    cat > "$CONFIG_FILE" << EOF
# 研究记录管理系统配置文件
# 创建时间: $(date +%Y-%m-%d)

# 默认编辑器 (nano, vim, code, etc.)
EDITOR=nano

# 自动保存代码快照的文件类型
CODE_EXTENSIONS="*.py *.js *.java *.cpp *.h"

# 是否在创建实验记录时自动保存代码快照
AUTO_SNAPSHOT=true

# 时区设置
TIMEZONE=$(date +%Z)

# 研究者信息
RESEARCHER_NAME=""
RESEARCHER_EMAIL=""

# 项目信息
PROJECT_NAME=""
PROJECT_START_DATE=$(date +%Y-%m-%d)
EOF
    echo "✅ 配置文件创建成功"
fi

# 创建快捷命令
echo ""
echo "创建快捷命令..."

ALIAS_FILE="research/scripts/aliases.sh"
cat > "$ALIAS_FILE" << 'EOF'
#!/bin/bash

# 研究记录管理系统 - 命令别名

# 快捷命令
alias rlog='./research/scripts/daily-log.sh'
alias rexp='./research/scripts/new-experiment.sh'
alias rsnap='./research/scripts/save-code-snapshot.sh'
alias rsearch='./research/scripts/search.sh'
alias rprogress='./research/scripts/progress.sh'
alias rmenu='./research/scripts/menu.sh'

# 快速导航
alias rcd='cd research'
alias rlogs='cd research/daily-logs'
alias rexps='cd research/experiments'

echo "研究记录管理系统快捷命令已加载 ✅"
echo "可用命令:"
echo "  rlog      - 创建/编辑今日日志"
echo "  rexp      - 创建新实验"
echo "  rsnap     - 保存代码快照"
echo "  rsearch   - 搜索记录"
echo "  rprogress - 查看进度"
echo "  rmenu     - 打开菜单"
EOF

chmod +x "$ALIAS_FILE"

# 创建 Git ignore 文件
echo ""
echo "配置 Git 忽略规则..."

GITIGNORE_FILE="research/.gitignore"
if [ ! -f "$GITIGNORE_FILE" ]; then
    cat > "$GITIGNORE_FILE" << EOF
# 临时文件
*.tmp
*.swp
*.bak
*~

# 个人配置
.config.local

# 大文件
*.zip
*.tar.gz
*.rar

# 数据文件（根据需要调整）
# results/data/*.csv
# results/data/*.json

# 二进制文件
*.pyc
*.class
*.o
*.exe

# IDE 配置
.vscode/
.idea/
EOF
    echo "✅ .gitignore 文件创建成功"
fi

# 创建第一个日志（如果今天还没有）
TODAY=$(date +%Y-%m-%d)
if [ ! -f "research/daily-logs/$TODAY.md" ]; then
    echo ""
    echo "创建今日研究日志..."
    cp research/templates/daily-log-template.md "research/daily-logs/$TODAY.md"
    sed -i "s/YYYY-MM-DD/$TODAY/g" "research/daily-logs/$TODAY.md"
    echo "✅ 今日日志已创建"
fi

# 总结
echo ""
echo "=========================="
echo "✅ 初始化完成！"
echo ""
echo "快速开始："
echo "1. 运行菜单: ./research/scripts/menu.sh"
echo "2. 创建日志: ./research/scripts/daily-log.sh"
echo "3. 查看帮助: cat research/README.md"
echo ""
echo "提示：可以将以下行添加到 ~/.bashrc 来加载快捷命令："
echo "  source $(pwd)/research/scripts/aliases.sh"
echo ""
echo "祝研究顺利！📚✨"