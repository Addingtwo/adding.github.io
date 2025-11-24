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
