# 研究记录管理系统

## 📁 目录结构

```
research/
├── experiments/          # 实验记录（按日期组织）
│   └── YYYY-MM-DD/      # 每日实验文件夹
├── daily-logs/          # 每日研究日志
├── code-snapshots/      # 代码快照和版本
├── results/             # 实验结果数据
│   ├── figures/         # 图表
│   ├── data/           # 原始数据
│   └── analysis/       # 分析报告
├── docs/               # 项目文档
└── templates/          # 模板文件
```

## 🚀 快速开始

### 1. 创建新的研究记录
```bash
./research/scripts/new-experiment.sh "实验名称"
```

### 2. 记录每日进展
```bash
./research/scripts/daily-log.sh
```

### 3. 保存代码快照
```bash
./research/scripts/save-code-snapshot.sh "描述"
```

## 📝 使用流程

### 第一步：规划实验
1. 在 `experiments/YYYY-MM-DD/` 创建实验计划
2. 明确目标、假设、方法

### 第二步：执行和记录
1. 运行代码
2. 即时记录观察和问题
3. 保存中间结果

### 第三步：整理归档
1. 整理实验结果到 `results/`
2. 更新索引文件
3. 编写总结报告

## 🔍 查找历史记录

### 按日期查找
```bash
./research/scripts/search.sh --date 2024-03-20
```

### 按关键词搜索
```bash
./research/scripts/search.sh --keyword "模型优化"
```

### 查看实验时间线
```bash
./research/scripts/timeline.sh
```

## 📊 最佳实践

1. **即时记录**：不要等到实验结束才记录，过程中的想法很重要
2. **版本控制**：每次重要修改都保存代码快照
3. **结构化数据**：使用统一格式保存实验参数和结果
4. **定期回顾**：每周整理和总结本周进展
5. **可复现性**：记录完整的环境配置和运行命令

## 🏷️ 标签系统

使用标签便于检索：
- `#bug-fix`: 问题修复
- `#performance`: 性能优化
- `#new-feature`: 新功能
- `#experiment`: 实验测试
- `#analysis`: 数据分析
- `#idea`: 想法记录

## 📈 进度跟踪

查看当前研究进度：
```bash
./research/scripts/progress.sh
```

生成月度报告：
```bash
./research/scripts/monthly-report.sh
```