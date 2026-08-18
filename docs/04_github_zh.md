# 仓库发布与维护说明

仓库用于集中保存可复现的 SQL、DAX、数据模型、仪表板截图和业务分析结果。原始 CSV、数据库凭据和 Power BI 临时文件不纳入版本控制。

## 1. 仓库结构

```text
olist-supply-chain-analytics/
├── README.md
├── sql/
│   ├── 01_create_tables.sql
│   ├── 02_data_quality_checks.sql
│   ├── 03_create_power_bi_views.sql
│   ├── 04_kpis_and_analysis.sql
│   └── 05_power_bi_measures.dax
├── docs/
│   ├── 00_seven_day_plan_zh.md
│   ├── 01_setup_and_import_zh.md
│   ├── 02_sql_analysis_zh.md
│   ├── 03_power_bi_zh.md
│   ├── 04_github_zh.md
│   ├── business_insights.md
│   └── data_model.md
├── images/
│   ├── executive_overview.png
│   ├── delivery_performance_analysis.png
│   └── data_model.png
└── scripts/
    └── download_data.ps1
```

## 2. 版本控制范围

提交到仓库：

- SQL 和 DAX 文件
- Markdown 文档
- 仪表板和数据模型截图
- 小型下载或初始化脚本

不提交到仓库：

- `data/raw/` 中的原始 CSV
- PostgreSQL 密码、连接凭据或本地配置文件
- Power BI 缓存与临时文件
- 与项目无关的个人文件

PBIX 可作为 GitHub Release 附件发布，避免大型二进制文件进入普通 Git 历史。发布前应检查数据源设置和本地文件路径。

## 3. 发布检查

- README 中的项目背景、指标口径和结果与当前版本一致。
- 两张仪表板截图和数据模型图可以正常显示。
- `sql/` 中的脚本可按编号顺序运行。
- README 中的关键发现能够由 `sql/04_kpis_and_analysis.sql` 复现。
- 仓库不包含密码、个人信息或原始 CSV。
- 默认分支保留可运行且通过检查的版本。

## 4. 更新原则

指标口径、分析视图或 DAX 发生变化时，应同步更新以下内容：

1. 对应 SQL 或 DAX 文件
2. README 中的指标定义和结果
3. `docs/business_insights.md` 中引用的数字
4. Power BI 截图和数据模型图

提交信息应描述实际变更，例如 `Refine business insights`、`Update Power BI screenshots` 或 `Correct KPI definition`。

