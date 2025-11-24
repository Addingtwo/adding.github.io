#!/bin/bash

# 生成研究时间线视图

echo "📅 研究时间线"
echo "============================================"
echo ""

# 获取日期范围
START_DATE=$(find research -name "*.md" -type f 2>/dev/null | xargs ls -la 2>/dev/null | awk '{print $6" "$7}' | sort | head -1 | xargs -I {} date -d "{}" +%Y-%m-%d)
END_DATE=$(date +%Y-%m-%d)

echo "时间范围: $START_DATE 至 $END_DATE"
echo ""

# 按月份分组显示
current_month=""

# 获取所有记录并按日期排序
{
    # 每日日志
    ls research/daily-logs/*.md 2>/dev/null | while read file; do
        date=$(basename "$file" .md)
        echo "$date|日志|$file"
    done
    
    # 实验记录
    find research/experiments -name "*.md" -type f 2>/dev/null | while read file; do
        dir=$(dirname "$file")
        date=$(basename "$dir")
        name=$(basename "$file" .md)
        echo "$date|实验|$file|$name"
    done
    
    # 代码快照
    ls -d research/code-snapshots/* 2>/dev/null | while read dir; do
        # 从目录名提取日期
        dirname=$(basename "$dir")
        date=$(echo "$dirname" | cut -d'_' -f1)
        desc=$(echo "$dirname" | cut -d'_' -f3-)
        echo "$date|快照|$dir|$desc"
    done
} | sort -r | while IFS='|' read date type file extra; do
    # 检查月份变化
    month=$(echo "$date" | cut -d'-' -f1-2)
    if [ "$month" != "$current_month" ]; then
        current_month=$month
        echo ""
        echo "### 📆 $current_month"
        echo "----------------------------------------"
    fi
    
    # 显示记录
    case $type in
        "日志")
            echo "  $date [日志] 📝 每日研究记录"
            ;;
        "实验")
            echo "  $date [实验] 🧪 $extra"
            ;;
        "快照")
            echo "  $date [快照] 💾 $extra"
            ;;
    esac
done

echo ""
echo "============================================"
echo ""

# 统计信息
echo "📊 统计摘要"
echo "----------------------------------------"

# 计算活跃天数
active_days=$(ls research/daily-logs/*.md 2>/dev/null | wc -l)
total_experiments=$(find research/experiments -name "*.md" -type f 2>/dev/null | wc -l)
total_snapshots=$(ls -d research/code-snapshots/* 2>/dev/null | wc -l)

echo "活跃天数: $active_days 天"
echo "实验总数: $total_experiments 个"
echo "代码快照: $total_snapshots 个"

# 计算平均每天的活动
if [ "$active_days" -gt 0 ]; then
    avg_exp=$(echo "scale=1; $total_experiments / $active_days" | bc)
    echo "平均每天实验: $avg_exp 个"
fi

# 最活跃的一天
most_active_date=$(find research/experiments -name "*.md" -type f 2>/dev/null | xargs -I {} dirname {} | xargs -I {} basename {} | sort | uniq -c | sort -rn | head -1 | awk '{print $2}')
if [ ! -z "$most_active_date" ]; then
    count=$(find research/experiments/$most_active_date -name "*.md" -type f 2>/dev/null | wc -l)
    echo "最活跃日期: $most_active_date ($count 个实验)"
fi

# 标签统计
echo ""
echo "🏷️  常用标签"
echo "----------------------------------------"
grep -r -h "^**标签**:" research/ --include="*.md" 2>/dev/null | sed 's/.*: //' | tr ',' '\n' | sed 's/^ *//;s/ *$//' | grep '^#' | sort | uniq -c | sort -rn | head -10 | while read count tag; do
    echo "  $tag ($count 次)"
done

echo ""
echo "💡 提示: 使用 ./research/scripts/search.sh --recent 7 查看最近一周的活动"