#!/bin/bash

# 创建新实验记录的脚本

# 获取实验名称
EXPERIMENT_NAME="$1"
if [ -z "$EXPERIMENT_NAME" ]; then
    echo "请提供实验名称"
    echo "用法: $0 <实验名称>"
    exit 1
fi

# 获取当前日期和时间
DATE=$(date +%Y-%m-%d)
TIME=$(date +%H-%M)
DATETIME="${DATE}_${TIME}"

# 创建实验目录
EXPERIMENT_DIR="research/experiments/$DATE"
mkdir -p "$EXPERIMENT_DIR"

# 生成实验文件名（将空格替换为下划线）
SAFE_NAME=$(echo "$EXPERIMENT_NAME" | tr ' ' '_' | tr '[:upper:]' '[:lower:]')
EXPERIMENT_FILE="$EXPERIMENT_DIR/${TIME}_${SAFE_NAME}.md"

# 复制模板并替换占位符
cp research/templates/experiment-template.md "$EXPERIMENT_FILE"

# 使用当前日期时间替换模板中的占位符
sed -i "s/\[实验名称\]/$EXPERIMENT_NAME/g" "$EXPERIMENT_FILE"
sed -i "s/YYYY-MM-DD/$DATE/g" "$EXPERIMENT_FILE"
sed -i "s/HH:MM/$TIME/g" "$EXPERIMENT_FILE"
sed -i "s/HH-MM/$TIME/g" "$EXPERIMENT_FILE"

# 创建对应的代码快照目录
CODE_SNAPSHOT_DIR="research/code-snapshots/${DATETIME}_${SAFE_NAME}"
mkdir -p "$CODE_SNAPSHOT_DIR"

# 保存当前代码状态
echo "保存当前代码快照到 $CODE_SNAPSHOT_DIR ..."
if [ -d ".git" ]; then
    # 如果是git仓库，记录commit信息
    git log -1 --pretty=format:"Commit: %H%nAuthor: %an%nDate: %ad%nMessage: %s" > "$CODE_SNAPSHOT_DIR/git-info.txt"
    git diff > "$CODE_SNAPSHOT_DIR/uncommitted-changes.diff"
fi

# 复制主要代码文件（根据需要调整）
# find . -name "*.py" -o -name "*.js" -o -name "*.java" | grep -v node_modules | grep -v .git | xargs -I {} cp --parents {} "$CODE_SNAPSHOT_DIR/" 2>/dev/null

echo "✅ 实验记录创建成功！"
echo "📁 实验文件: $EXPERIMENT_FILE"
echo "💾 代码快照: $CODE_SNAPSHOT_DIR"
echo ""
echo "现在你可以编辑实验文件开始记录了："
echo "  nano $EXPERIMENT_FILE"
echo "  # 或"
echo "  code $EXPERIMENT_FILE"