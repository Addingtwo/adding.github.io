#!/bin/bash

# 保存代码快照脚本

# 获取描述
DESCRIPTION="$1"
if [ -z "$DESCRIPTION" ]; then
    echo "请提供快照描述"
    echo "用法: $0 <描述>"
    exit 1
fi

# 生成时间戳
DATE=$(date +%Y-%m-%d)
TIME=$(date +%H-%M-%S)
DATETIME="${DATE}_${TIME}"

# 生成安全的目录名
SAFE_DESC=$(echo "$DESCRIPTION" | tr ' ' '_' | tr '[:upper:]' '[:lower:]' | sed 's/[^a-z0-9_-]//g')
SNAPSHOT_DIR="research/code-snapshots/${DATETIME}_${SAFE_DESC}"

# 创建快照目录
mkdir -p "$SNAPSHOT_DIR"

# 创建快照信息文件
INFO_FILE="$SNAPSHOT_DIR/snapshot-info.md"
cat > "$INFO_FILE" << EOF
# 代码快照信息

**日期时间**: $DATE $TIME
**描述**: $DESCRIPTION
**创建者**: $(whoami)
**主机**: $(hostname)

## Git信息
EOF

# 如果是Git仓库，保存Git信息
if [ -d ".git" ]; then
    echo "保存Git信息..."
    {
        echo '```'
        git status --short
        echo '```'
        echo ""
        echo "## 最后提交"
        echo '```'
        git log -1 --pretty=format:"Hash: %H%nAuthor: %an <%ae>%nDate: %ad%nMessage: %s%n%b"
        echo '```'
        echo ""
        echo "## 未提交的更改"
        echo "保存在文件: uncommitted-changes.diff"
    } >> "$INFO_FILE"
    
    # 保存未提交的更改
    git diff > "$SNAPSHOT_DIR/uncommitted-changes.diff"
    git diff --staged > "$SNAPSHOT_DIR/staged-changes.diff"
fi

# 选择要保存的文件
echo ""
echo "选择要保存的文件类型："
echo "1) Python文件 (*.py)"
echo "2) JavaScript/TypeScript (*.js, *.ts, *.jsx, *.tsx)"
echo "3) Java文件 (*.java)"
echo "4) 所有代码文件"
echo "5) 自定义（输入文件扩展名）"
echo "6) 当前Git修改的文件"

read -p "请选择 (1-6): " choice

case $choice in
    1) PATTERN="*.py" ;;
    2) PATTERN="*.js *.ts *.jsx *.tsx" ;;
    3) PATTERN="*.java" ;;
    4) PATTERN="*.py *.js *.ts *.jsx *.tsx *.java *.c *.cpp *.h *.hpp *.go *.rs *.rb *.php" ;;
    5) 
        read -p "输入文件扩展名（如 *.txt *.md）: " PATTERN
        ;;
    6) 
        if [ -d ".git" ]; then
            echo "保存Git中修改的文件..."
            git diff --name-only > "$SNAPSHOT_DIR/modified-files.txt"
            git diff --name-only --staged >> "$SNAPSHOT_DIR/modified-files.txt"
            
            # 复制修改的文件
            while IFS= read -r file; do
                if [ -f "$file" ]; then
                    mkdir -p "$SNAPSHOT_DIR/$(dirname "$file")"
                    cp "$file" "$SNAPSHOT_DIR/$file"
                fi
            done < "$SNAPSHOT_DIR/modified-files.txt"
            
            echo "✅ 已保存所有修改的文件"
        else
            echo "❌ 不是Git仓库"
            exit 1
        fi
        ;;
    *) 
        echo "无效选择"
        exit 1
        ;;
esac

# 如果不是选项6，执行文件复制
if [ "$choice" != "6" ]; then
    echo "正在保存文件..."
    
    # 创建文件列表
    FILE_LIST="$SNAPSHOT_DIR/files.txt"
    > "$FILE_LIST"
    
    # 查找并复制文件
    for ext in $PATTERN; do
        find . -name "$ext" -type f 2>/dev/null | grep -v "research/" | grep -v ".git/" | grep -v "node_modules/" | grep -v "__pycache__/" | while read -r file; do
            echo "$file" >> "$FILE_LIST"
            target_dir="$SNAPSHOT_DIR/$(dirname "$file")"
            mkdir -p "$target_dir"
            cp "$file" "$SNAPSHOT_DIR/$file"
        done
    done
    
    FILE_COUNT=$(wc -l < "$FILE_LIST")
    echo "✅ 已保存 $FILE_COUNT 个文件"
fi

# 创建压缩包（可选）
echo ""
read -p "是否创建压缩包？(y/n): " compress
if [ "$compress" = "y" ] || [ "$compress" = "Y" ]; then
    ARCHIVE_NAME="${SNAPSHOT_DIR}.tar.gz"
    tar -czf "$ARCHIVE_NAME" -C "$(dirname "$SNAPSHOT_DIR")" "$(basename "$SNAPSHOT_DIR")"
    echo "✅ 压缩包创建成功: $ARCHIVE_NAME"
fi

# 更新索引
INDEX_FILE="research/code-snapshots/index.md"
if [ ! -f "$INDEX_FILE" ]; then
    echo "# 代码快照索引" > "$INDEX_FILE"
    echo "" >> "$INDEX_FILE"
    echo "| 日期时间 | 描述 | 目录 |" >> "$INDEX_FILE"
    echo "|---------|------|------|" >> "$INDEX_FILE"
fi
echo "| $DATE $TIME | $DESCRIPTION | $SNAPSHOT_DIR |" >> "$INDEX_FILE"

echo ""
echo "✅ 代码快照保存成功！"
echo "📁 快照目录: $SNAPSHOT_DIR"
echo "📄 信息文件: $INFO_FILE"