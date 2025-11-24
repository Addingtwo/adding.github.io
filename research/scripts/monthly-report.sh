#!/bin/bash

# 生成月度研究报告

# 获取月份参数，默认为当前月
if [ -z "$1" ]; then
    YEAR=$(date +%Y)
    MONTH=$(date +%m)
else
    YEAR=$(echo "$1" | cut -d'-' -f1)
    MONTH=$(echo "$1" | cut -d'-' -f2)
fi

MONTH_NAME=$(date -d "$YEAR-$MONTH-01" +"%B %Y")
REPORT_FILE="research/docs/monthly-report-$YEAR-$MONTH.md"

# 创建报告目录
mkdir -p research/docs

echo "生成 $MONTH_NAME 月度报告..."

# 开始生成报告
cat > "$REPORT_FILE" << EOF
# 月度研究报告 - $MONTH_NAME

生成时间: $(date '+%Y-%m-%d %H:%M:%S')

## 📊 总体统计

EOF

# 统计本月数据
month_logs=0
month_experiments=0
month_snapshots=0
active_dates=""

# 获取本月所有日期
for day in {01..31}; do
    date="$YEAR-$MONTH-$(printf "%02d" $day)"
    
    # 验证日期是否有效
    if ! date -d "$date" &>/dev/null; then
        continue
    fi
    
    # 统计每日日志
    if [ -f "research/daily-logs/$date.md" ]; then
        ((month_logs++))
        active_dates="$active_dates$date\n"
    fi
    
    # 统计实验
    if [ -d "research/experiments/$date" ]; then
        count=$(find research/experiments/$date -name "*.md" -type f 2>/dev/null | wc -l)
        ((month_experiments += count))
    fi
    
    # 统计代码快照
    count=$(ls -d research/code-snapshots/${date}* 2>/dev/null | wc -l)
    ((month_snapshots += count))
done

# 写入统计数据
cat >> "$REPORT_FILE" << EOF
- **活跃天数**: $month_logs 天
- **实验总数**: $month_experiments 个
- **代码快照**: $month_snapshots 个
- **平均每天实验**: $(echo "scale=1; $month_experiments / $month_logs" | bc 2>/dev/null || echo "0") 个

## 📅 活动时间线

\`\`\`
EOF

# 生成日历视图
cal $MONTH $YEAR | while IFS= read -r line; do
    echo "$line" >> "$REPORT_FILE"
done

echo "\`\`\`" >> "$REPORT_FILE"
echo "" >> "$REPORT_FILE"
echo "活跃日期标记: " >> "$REPORT_FILE"
echo -e "$active_dates" | while read date; do
    if [ ! -z "$date" ]; then
        day=$(echo "$date" | cut -d'-' -f3 | sed 's/^0//')
        echo "- $date (Day $day)" >> "$REPORT_FILE"
    fi
done

# 主要实验列表
cat >> "$REPORT_FILE" << EOF

## 🧪 主要实验

EOF

# 列出本月所有实验
experiment_count=0
find research/experiments -path "*/$YEAR-$MONTH-*/*.md" -type f 2>/dev/null | sort | while read file; do
    ((experiment_count++))
    date=$(basename $(dirname "$file"))
    name=$(basename "$file" .md)
    
    echo "### $experiment_count. $name" >> "$REPORT_FILE"
    echo "- **日期**: $date" >> "$REPORT_FILE"
    echo "- **文件**: \`$file\`" >> "$REPORT_FILE"
    
    # 提取实验目标
    goal=$(grep -A 2 "^## 📌 实验目标" "$file" 2>/dev/null | tail -n 1)
    if [ ! -z "$goal" ]; then
        echo "- **目标**: $goal" >> "$REPORT_FILE"
    fi
    
    # 提取结论
    conclusion=$(grep -A 2 "^## ✅ 结论" "$file" 2>/dev/null | tail -n 1)
    if [ ! -z "$conclusion" ]; then
        echo "- **结论**: $conclusion" >> "$REPORT_FILE"
    fi
    echo "" >> "$REPORT_FILE"
done

# 问题和解决方案
cat >> "$REPORT_FILE" << EOF

## 🐛 问题与解决

### 已解决的问题
EOF

# 搜索已解决的问题
solved_count=0
grep -r "解决状态.*已解决" research/ --include="*.md" 2>/dev/null | grep "$YEAR-$MONTH" | while read line; do
    ((solved_count++))
    file=$(echo "$line" | cut -d':' -f1)
    date=$(basename "$file" .md)
    
    # 提取问题描述
    problem=$(grep -B 1 "解决状态.*已解决" "$file" | grep "^### 问题" | head -1 | sed 's/### 问题[0-9]*：//')
    echo "$solved_count. **$problem** ($date) ✅" >> "$REPORT_FILE"
done

if [ $solved_count -eq 0 ]; then
    echo "- 无" >> "$REPORT_FILE"
fi

cat >> "$REPORT_FILE" << EOF

### 待解决的问题
EOF

# 搜索待解决的问题
pending_count=0
grep -r "解决状态.*待解决\|解决状态.*进行中" research/ --include="*.md" 2>/dev/null | grep "$YEAR-$MONTH" | while read line; do
    ((pending_count++))
    file=$(echo "$line" | cut -d':' -f1)
    date=$(basename "$file" .md)
    
    # 提取问题描述
    problem=$(grep -B 1 "解决状态" "$file" | grep "^### 问题" | head -1 | sed 's/### 问题[0-9]*：//')
    echo "$pending_count. **$problem** ($date) ⏳" >> "$REPORT_FILE"
done

if [ $pending_count -eq 0 ]; then
    echo "- 无" >> "$REPORT_FILE"
fi

# 关键发现和成果
cat >> "$REPORT_FILE" << EOF

## 🎯 关键发现与成果

EOF

# 提取关键发现
echo "### 主要发现" >> "$REPORT_FILE"
grep -r "关键发现\|主要发现\|重要发现" research/ --include="*.md" 2>/dev/null | grep "$YEAR-$MONTH" | head -5 | while read line; do
    file=$(echo "$line" | cut -d':' -f1)
    content=$(echo "$line" | cut -d':' -f2-)
    date=$(basename "$file" .md)
    echo "- [$date] $content" >> "$REPORT_FILE"
done

# 性能提升
echo "" >> "$REPORT_FILE"
echo "### 性能指标" >> "$REPORT_FILE"
grep -r "性能提升\|准确率\|精度\|召回率" research/ --include="*.md" 2>/dev/null | grep "$YEAR-$MONTH" | grep -E "[0-9]+%" | head -5 | while read line; do
    file=$(echo "$line" | cut -d':' -f1)
    content=$(echo "$line" | cut -d':' -f2-)
    date=$(basename "$file" .md)
    echo "- [$date] $content" >> "$REPORT_FILE"
done

# 学习和成长
cat >> "$REPORT_FILE" << EOF

## 📚 学习与成长

### 新学到的技术/方法
EOF

grep -r "学习了\|理解了\|掌握了" research/daily-logs --include="*$YEAR-$MONTH*.md" 2>/dev/null | head -10 | while read line; do
    content=$(echo "$line" | cut -d':' -f2- | sed 's/^[ -]*//')
    echo "- $content" >> "$REPORT_FILE"
done

# 下月计划
cat >> "$REPORT_FILE" << EOF

## 📋 下月计划

基于本月的进展和遇到的问题，下月建议重点关注：

1. 解决本月遗留的 $pending_count 个问题
2. 继续推进未完成的实验
3. 整理和优化实验流程
4. 提升记录的规范性和完整性

## 📈 趋势分析

EOF

# 简单的趋势分析
if [ -f "research/docs/monthly-report-$YEAR-$(printf "%02d" $((10#$MONTH - 1))).md" ]; then
    echo "与上月对比：" >> "$REPORT_FILE"
    # 这里可以添加更复杂的对比逻辑
    echo "- 请手动对比上月数据" >> "$REPORT_FILE"
else
    echo "这是第一份月度报告。" >> "$REPORT_FILE"
fi

# 结尾
cat >> "$REPORT_FILE" << EOF

---

*报告生成工具: research/scripts/monthly-report.sh*
*如需更详细的分析，请查看具体的实验记录和日志文件*
EOF

echo "✅ 月度报告生成成功！"
echo "📄 报告文件: $REPORT_FILE"
echo ""
echo "你可以使用以下命令查看报告："
echo "  cat $REPORT_FILE"
echo "  # 或"
echo "  code $REPORT_FILE"