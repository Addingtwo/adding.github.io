#!/bin/bash

# 创建或打开今日研究日志

# 获取当前日期
DATE=$(date +%Y-%m-%d)
TIME=$(date +%H:%M)

# 日志文件路径
LOG_DIR="research/daily-logs"
LOG_FILE="$LOG_DIR/$DATE.md"

# 创建目录（如果不存在）
mkdir -p "$LOG_DIR"

# 如果文件不存在，从模板创建
if [ ! -f "$LOG_FILE" ]; then
    echo "创建今日研究日志..."
    cp research/templates/daily-log-template.md "$LOG_FILE"
    
    # 替换日期占位符
    sed -i "s/YYYY-MM-DD/$DATE/g" "$LOG_FILE"
    sed -i "s/HH:MM/$TIME/g" "$LOG_FILE"
    
    echo "✅ 日志文件创建成功: $LOG_FILE"
else
    echo "📝 打开已存在的日志文件: $LOG_FILE"
fi

# 提供编辑选项
echo ""
echo "选择编辑器打开日志："
echo "1) nano"
echo "2) vim"
echo "3) code (VS Code)"
echo "4) 仅显示路径"

read -p "请选择 (1-4): " choice

case $choice in
    1) nano "$LOG_FILE" ;;
    2) vim "$LOG_FILE" ;;
    3) code "$LOG_FILE" ;;
    4) echo "日志路径: $LOG_FILE" ;;
    *) echo "日志路径: $LOG_FILE" ;;
esac