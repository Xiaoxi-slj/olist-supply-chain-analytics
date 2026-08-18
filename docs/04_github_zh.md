# 第 7 天：README、截图与 GitHub 发布

## 1. 完成英文 README

根目录的 `README.md` 已包含完整结构和三条真实发现。你只需要：

1. 确认自己的 SQL 结果与文中数字一致。
2. 把两张 Power BI 截图放到 `images/`，文件名不要修改。
3. 如果你调整了 KPI 口径，必须同步修改 README 的定义和发现。

不要上传数据库密码、PostgreSQL 配置文件或原始大 CSV。`.gitignore` 已排除 `data/raw/*.csv` 和 Power BI 临时文件。

## 2. 检查项目结构

GitHub 最终应看到：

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
│   ├── data_model.md
│   └── ...
├── images/
│   ├── executive_overview.png
│   └── delivery_performance_analysis.png
└── scripts/
    └── download_data.ps1
```

## 3. 用网页创建 GitHub 项目（不需要 Git）

1. 注册/登录 <https://github.com>。
2. 右上角 `+` → **New repository**。
3. Repository name：`olist-supply-chain-analytics`。
4. Description：`Supply chain delivery performance analysis using PostgreSQL, SQL and Power BI.`
5. Visibility 选 **Public**。
6. 不要勾选自动添加 README（本项目已有 README），点击 Create repository。
7. 在空仓库页面点击 **uploading an existing file** 或 **Add file > Upload files**。
8. 上传项目文件。网页上传文件夹有时会忽略空目录，因此确保 `images/` 中已有两张截图。
9. Commit message 填：`Add Olist supply chain analytics project`，点击 Commit changes。

## 4. 最终验收

- GitHub 首页自动显示英文 README。
- README 中两张仪表板图片正常显示。
- `sql/` 中能看到完整分析代码。
- 数据模型 Mermaid 图能正常渲染。
- README 有三条真实、可由 SQL 复现的发现。
- 仓库没有密码、个人信息和原始 CSV。
- 复制浏览器地址栏链接，即为最终 GitHub 项目链接。

面试表达模板：

> I built an end-to-end supply chain analytics project using the Olist e-commerce dataset. I loaded relational CSV data into PostgreSQL, validated data quality and timestamp consistency, defined four fulfillment KPIs, and created a two-page Power BI dashboard for executive monitoring and root-cause analysis.

