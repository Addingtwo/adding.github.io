#!/bin/bash

# 搜索研究记录的脚本

function usage() {
    echo "用法: $0 [选项]"
    echo "选项:"
    echo "  --date YYYY-MM-DD    按日期搜索"
    echo "  --keyword KEYWORD     按关键词搜索"
    echo "  --tag TAG            按标签搜索（如 #experiment）"
    echo "  --recent N           显示最近N天的记录"
    echo "  --all                显示所有记录"
    echo "  --help               显示帮助信息"
    exit 0
}

# 解析参数
SEARCH_TYPE=""
SEARCH_VALUE=""

while [[ $# -gt 0 ]]; do
    case $1 in
        --date)
            SEARCH_TYPE="date"
            SEARCH_VALUE="$2"
            shift 2
            ;;
        --keyword)
            SEARCH_TYPE="keyword"
            SEARCH_VALUE="$2"
            shift 2
            ;;
        --tag)
            SEARCH_TYPE="tag"
            SEARCH_VALUE="$2"
            shift 2
            ;;
        --recent)
            SEARCH_TYPE="recent"
            SEARCH_VALUE="$2"
            shift 2
            ;;
        --all)
            SEARCH_TYPE="all"
            shift
            ;;
        --help)
            usage
            ;;
        *)
            echo "未知选项: $1"
            usage
            ;;
    esac
done

if [ -z "$SEARCH_TYPE" ]; then
    echo "请指定搜索类型"
    usage
fi

# 搜索函数
search_by_date() {
    local date=$1
    echo "📅 搜索日期: $date"
    echo "------------------------"
    
    # 搜索每日日志
    if [ -f "research/daily-logs/$date.md" ]; then
        echo "✅ 每日日志: research/daily-logs/$date.md"
    fi
    
    # 搜索实验记录
    if [ -d "research/experiments/$date" ]; then
        echo "✅ 实验记录:"
        ls -la "research/experiments/$date/"*.md 2>/dev/null | awk '{print "   - " $NF}'
    fi
    
    # 搜索代码快照
    echo "✅ 代码快照:"
    ls -d research/code-snapshots/${date}* 2>/dev/null | while read dir; do
        echo "   - $dir"
    done
    
    # 搜索结果数据
    if [ -d "research/results/data" ]; then
        echo "✅ 实验数据:"
        find research/results/data -name "*${date}*" -type f 2>/dev/null | while read file; do
            echo "   - $file"
        done
    fi
}

search_by_keyword() {
    local keyword=$1
    echo "🔍 搜索关键词: $keyword"
    echo "------------------------"
    
    echo "在研究记录中搜索..."
    
    # 搜索所有markdown文件
    grep -r -l -i "$keyword" research/ --include="*.md" 2>/dev/null | while read file; do
        echo ""
        echo "📄 $file"
        echo "   匹配内容:"
        grep -n -i -C 1 "$keyword" "$file" | head -10 | sed 's/^/   /'
        echo "   ..."
    done
    
    # 计数
    total=$(grep -r -l -i "$keyword" research/ --include="*.md" 2>/dev/null | wc -l)
    echo ""
    echo "共找到 $total 个文件包含关键词 '$keyword'"
}

search_by_tag() {
    local tag=$1
    if [[ ! "$tag" == \#* ]]; then
        tag="#$tag"
    fi
    
    echo "🏷️  搜索标签: $tag"
    echo "------------------------"
    
    grep -r -l "$tag" research/ --include="*.md" 2>/dev/null | while read file; do
        echo "📄 $file"
        # 显示标签所在行的上下文
        grep -n -C 1 "$tag" "$file" | head -5 | sed 's/^/   /'
    done
}

search_recent() {
    local days=$1
    echo "📆 最近 $days 天的记录"
    echo "------------------------"
    
    for i in $(seq 0 $((days-1))); do
        date=$(date -d "$i days ago" +%Y-%m-%d)
        
        # 检查每日日志
        if [ -f "research/daily-logs/$date.md" ]; then
            echo "[$date] 每日日志: research/daily-logs/$date.md"
        fi
        
        # 检查实验记录
        if [ -d "research/experiments/$date" ]; then
            count=$(ls "research/experiments/$date/"*.md 2>/dev/null | wc -l)
            if [ $count -gt 0 ]; then
                echo "[$date] 实验记录: $count 个实验"
            fi
        fi
        
        # 检查代码快照
        snapshot_count=$(ls -d research/code-snapshots/${date}* 2>/dev/null | wc -l)
        if [ $snapshot_count -gt 0 ]; then
            echo "[$date] 代码快照: $snapshot_count 个快照"
        fi
    done
}

show_all() {
    echo "📚 所有研究记录"
    echo "------------------------"
    
    echo ""
    echo "## 每日日志"
    ls -la research/daily-logs/*.md 2>/dev/null | awk '{print $NF}' | while read file; do
        basename "$file" .md
    done | sort -r | head -20
    
    echo ""
    echo "## 实验记录"
    find research/experiments -name "*.md" -type f 2>/dev/null | sort -r | head -20
    
    echo ""
    echo "## 代码快照"
    ls -d research/code-snapshots/* 2>/dev/null | sort -r | head -20
    
    echo ""
    echo "## 统计"
    log_count=$(ls research/daily-logs/*.md 2>/dev/null | wc -l)
    exp_count=$(find research/experiments -name "*.md" -type f 2>/dev/null | wc -l)
    snap_count=$(ls -d research/code-snapshots/* 2>/dev/null | wc -l)
    
    echo "- 每日日志: $log_count 篇"
    echo "- 实验记录: $exp_count 个"
    echo "- 代码快照: $snap_count 个"
}

# 执行搜索
case $SEARCH_TYPE in
    date)
        search_by_date "$SEARCH_VALUE"
        ;;
    keyword)
        search_by_keyword "$SEARCH_VALUE"
        ;;
    tag)
        search_by_tag "$SEARCH_VALUE"
        ;;
    recent)
        search_recent "$SEARCH_VALUE"
        ;;
    all)
        show_all
        ;;
esac