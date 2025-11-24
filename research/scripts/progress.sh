#!/bin/bash

# 研究进度跟踪脚本

echo "📈 研究进度报告"
echo "============================================"
echo "生成时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo ""

# 今日进度
echo "## 📅 今日进度"
echo "----------------------------------------"
TODAY=$(date +%Y-%m-%d)

# 检查今日日志
if [ -f "research/daily-logs/$TODAY.md" ]; then
    echo "✅ 已创建今日日志"
    
    # 提取今日目标和完成情况
    echo ""
    echo "今日目标:"
    grep -A 10 "^## 🎯 今日目标" "research/daily-logs/$TODAY.md" 2>/dev/null | grep "^\- \[" | while read line; do
        if echo "$line" | grep -q "\[x\]"; then
            echo "  ✅ $(echo "$line" | sed 's/- \[x\]//')"
        else
            echo "  ⏳ $(echo "$line" | sed 's/- \[ \]//')"
        fi
    done
else
    echo "❌ 未创建今日日志"
    echo "   运行 ./research/scripts/daily-log.sh 创建"
fi

# 今日实验
today_exp_count=$(find research/experiments/$TODAY -name "*.md" -type f 2>/dev/null | wc -l)
if [ $today_exp_count -gt 0 ]; then
    echo ""
    echo "今日实验: $today_exp_count 个"
    find research/experiments/$TODAY -name "*.md" -type f 2>/dev/null | while read file; do
        name=$(basename "$file" .md)
        echo "  - $name"
    done
fi

# 本周进度
echo ""
echo "## 📊 本周进度"
echo "----------------------------------------"

# 计算本周的日期范围
WEEK_START=$(date -d "last monday" +%Y-%m-%d)
WEEK_END=$(date -d "next sunday" +%Y-%m-%d)
echo "时间范围: $WEEK_START 至 $WEEK_END"
echo ""

# 本周活动统计
week_logs=0
week_experiments=0
week_snapshots=0

for i in {0..6}; do
    date=$(date -d "$WEEK_START + $i days" +%Y-%m-%d)
    
    # 统计每日日志
    if [ -f "research/daily-logs/$date.md" ]; then
        ((week_logs++))
    fi
    
    # 统计实验
    if [ -d "research/experiments/$date" ]; then
        count=$(find research/experiments/$date -name "*.md" -type f 2>/dev/null | wc -l)
        ((week_experiments += count))
    fi
    
    # 统计代码快照
    count=$(ls -d research/code-snapshots/${date}* 2>/dev/null | wc -l)
    ((week_snapshots += count))
done

echo "活跃天数: $week_logs / 7 天"
echo "实验总数: $week_experiments 个"
echo "代码快照: $week_snapshots 个"

# 进度条
progress=$((week_logs * 100 / 7))
echo ""
echo -n "周活跃度: ["
for i in {1..10}; do
    if [ $((i * 10)) -le $progress ]; then
        echo -n "█"
    else
        echo -n "░"
    fi
done
echo "] $progress%"

# 待解决问题
echo ""
echo "## ⚠️ 待解决问题"
echo "----------------------------------------"

# 搜索所有未解决的问题
problem_count=0
grep -r "解决状态.*待解决\|解决状态.*进行中" research/ --include="*.md" 2>/dev/null | while read line; do
    ((problem_count++))
    file=$(echo "$line" | cut -d':' -f1)
    echo "  $problem_count. $(basename "$file")"
    # 尝试提取问题描述
    grep -B 2 "解决状态" "$file" | grep "^### 问题" | head -1 | sed 's/### /     /'
done

if [ $problem_count -eq 0 ]; then
    echo "  ✅ 没有待解决的问题"
fi

# 最近的想法和TODO
echo ""
echo "## 💡 最近的想法"
echo "----------------------------------------"

# 从最近的日志中提取想法
recent_ideas=$(find research/daily-logs -name "*.md" -type f 2>/dev/null | xargs ls -t | head -3)
for file in $recent_ideas; do
    date=$(basename "$file" .md)
    grep -A 5 "^## 💡 想法与灵感" "$file" 2>/dev/null | grep "^- " | head -2 | while read idea; do
        echo "  [$date] $idea"
    done
done

# 明日计划
echo ""
echo "## 📋 明日计划"
echo "----------------------------------------"

# 从今天的日志中提取明日计划
if [ -f "research/daily-logs/$TODAY.md" ]; then
    grep -A 5 "^### 明日计划" "research/daily-logs/$TODAY.md" 2>/dev/null | grep "^[0-9]\." | while read plan; do
        echo "  $plan"
    done
else
    echo "  请在今日日志中设定明日计划"
fi

# 建议
echo ""
echo "## 💭 建议"
echo "----------------------------------------"

# 根据活动情况给出建议
if [ $week_logs -lt 3 ]; then
    echo "  📝 建议增加日志记录频率，保持每天记录"
fi

if [ $week_experiments -eq 0 ]; then
    echo "  🧪 本周还没有实验记录，记得记录实验过程"
fi

if [ $week_snapshots -eq 0 ]; then
    echo "  💾 建议定期保存代码快照，便于版本回溯"
fi

if [ $problem_count -gt 3 ]; then
    echo "  ⚠️ 有较多待解决问题，建议优先处理"
fi

echo ""
echo "============================================"
echo "使用 ./research/scripts/monthly-report.sh 生成月度报告"