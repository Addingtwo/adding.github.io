#!/bin/bash

# 研究记录管理系统 - 交互式菜单

clear
echo "╔════════════════════════════════════════╗"
echo "║     📚 研究记录管理系统 v1.0          ║"
echo "╚════════════════════════════════════════╝"
echo ""

while true; do
    echo "请选择操作："
    echo ""
    echo "  📝 记录管理"
    echo "  1) 创建今日研究日志"
    echo "  2) 创建新实验记录"
    echo "  3) 保存代码快照"
    echo "  4) 快速笔记"
    echo ""
    echo "  🔍 搜索查询"
    echo "  5) 按日期搜索"
    echo "  6) 按关键词搜索"
    echo "  7) 查看最近活动"
    echo "  8) 查看研究时间线"
    echo ""
    echo "  📊 报告统计"
    echo "  9) 查看进度报告"
    echo "  10) 生成月度报告"
    echo ""
    echo "  🔧 系统管理"
    echo "  11) 打开研究目录"
    echo "  12) 查看使用说明"
    echo ""
    echo "  0) 退出"
    echo ""
    
    read -p "请输入选项 (0-12): " choice
    echo ""
    
    case $choice in
        1)
            echo "创建今日研究日志..."
            ./research/scripts/daily-log.sh
            ;;
        2)
            read -p "请输入实验名称: " exp_name
            ./research/scripts/new-experiment.sh "$exp_name"
            ;;
        3)
            read -p "请输入快照描述: " snapshot_desc
            ./research/scripts/save-code-snapshot.sh "$snapshot_desc"
            ;;
        4)
            echo "创建快速笔记..."
            DATE=$(date +%Y-%m-%d)
            TIME=$(date +%H-%M)
            NOTE_FILE="research/daily-logs/quick-note-$DATE-$TIME.md"
            cp research/templates/quick-note.md "$NOTE_FILE"
            sed -i "s/YYYY-MM-DD HH:MM/$DATE $TIME/g" "$NOTE_FILE"
            echo "✅ 快速笔记创建成功: $NOTE_FILE"
            echo "使用编辑器打开..."
            ${EDITOR:-nano} "$NOTE_FILE"
            ;;
        5)
            read -p "请输入日期 (YYYY-MM-DD): " search_date
            ./research/scripts/search.sh --date "$search_date"
            ;;
        6)
            read -p "请输入搜索关键词: " keyword
            ./research/scripts/search.sh --keyword "$keyword"
            ;;
        7)
            read -p "查看最近几天的活动？(默认7): " days
            days=${days:-7}
            ./research/scripts/search.sh --recent "$days"
            ;;
        8)
            ./research/scripts/timeline.sh
            ;;
        9)
            ./research/scripts/progress.sh
            ;;
        10)
            read -p "请输入月份 (YYYY-MM，留空为当前月): " month
            if [ -z "$month" ]; then
                ./research/scripts/monthly-report.sh
            else
                ./research/scripts/monthly-report.sh "$month"
            fi
            ;;
        11)
            echo "打开研究目录..."
            if command -v xdg-open &> /dev/null; then
                xdg-open research/
            elif command -v open &> /dev/null; then
                open research/
            else
                echo "研究目录位置: $(pwd)/research/"
                ls -la research/
            fi
            ;;
        12)
            echo "显示使用说明..."
            cat research/README.md | less
            ;;
        0)
            echo "感谢使用研究记录管理系统！"
            echo "记住：好的记录是研究成功的一半 📚"
            exit 0
            ;;
        *)
            echo "无效选项，请重试"
            ;;
    esac
    
    echo ""
    echo "----------------------------------------"
    read -p "按回车继续..."
    clear
    echo "╔════════════════════════════════════════╗"
    echo "║     📚 研究记录管理系统 v1.0          ║"
    echo "╚════════════════════════════════════════╝"
    echo ""
done