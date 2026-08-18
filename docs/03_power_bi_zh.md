# 第 5—6 天：制作两页 Power BI

## 1. 连接 PostgreSQL

1. Power BI Desktop 点击 **Home > Get data > More > Database > PostgreSQL database**。
2. Server 填 `localhost:5432`，Database 填 `olist_supply_chain`。
3. Data Connectivity mode 选 **Import**；本项目是静态数据，不需要 DirectQuery。
4. Authentication 选 **Database**，用户名通常是 `postgres`，输入安装时设置的密码。
5. 如果本地连接提示未加密，确认目标是自己的 `localhost` 后继续。
6. Navigator 只选择以下五个视图并 Load：
   - `olist.vw_dim_date`
   - `olist.vw_dim_customer_state`
   - `olist.vw_order_fulfillment`
   - `olist.vw_category_delivery`
   - `olist.vw_seller_fulfillment`

新版 Power BI Desktop 已内置 PostgreSQL 连接组件，通常不需要单独安装 Npgsql。

## 2. 建立数据模型

进入左侧 **Model view**，建立以下六条关系，Cardinality 均为 **One to many (1:*)**，Cross-filter direction 均为 **Single**：

| 一端 | 多端 |
|---|---|
| `vw_dim_date[date]` | `vw_order_fulfillment[purchase_date]` |
| `vw_dim_date[date]` | `vw_category_delivery[purchase_date]` |
| `vw_dim_date[date]` | `vw_seller_fulfillment[purchase_date]` |
| `vw_dim_customer_state[customer_state]` | `vw_order_fulfillment[customer_state]` |
| `vw_dim_customer_state[customer_state]` | `vw_category_delivery[customer_state]` |
| `vw_dim_customer_state[customer_state]` | `vw_seller_fulfillment[customer_state]` |

不要把三张事实视图互相连接。选择 `vw_dim_date`，执行 **Table tools > Mark as date table > date**。

## 3. 创建 DAX Measures

打开 `sql/05_power_bi_measures.dax`，按注释逐个创建 Measure。百分比指标在 **Measure tools > Format** 设为 Percentage、2 位小数；Lead Time 设为 Decimal number、2 位小数。

不要创建 Calculated Column 来替代 KPI Measure。Measure 会响应筛选器，Calculated Column 不会按筛选上下文重新计算。

## 4. Page 1 — Executive Overview

页面尺寸使用 16:9。建议布局从上到下：筛选器 → KPI → 趋势 → 地区比较。

### 筛选器

- Date slicer：`vw_dim_date[date]`，类型 Between。
- Customer State slicer：`vw_dim_customer_state[customer_state]`，Dropdown。

不建议把 Order Status 做成全局筛选器，因为它会改变 Cancellation Rate 的分母，让使用者误把“筛选后的状态占比”当作总体取消率。

### KPI 卡片

- On-Time Delivery Rate
- Average Delivery Lead Time
- Cancellation Rate
- Freight-to-Sales Ratio

### 趋势图

使用 **Line and clustered column chart**：

- X-axis：`vw_dim_date[year_month]`，按 `year_month_sort` 排序。
- Column y-axis：`Delivered Orders`。
- Line y-axis：`On-Time Delivery Rate`。

### 地区比较

使用水平条形图：Y-axis 为 `customer_state`，X-axis 为 `Delay Rate`，Tooltips 放 `Eligible Delivered Orders` 和 `Average Delivery Lead Time`。按 Delay Rate 降序。

## 5. Page 2 — Delivery Performance Analysis

### 筛选器

- Date
- Customer State
- Product Category（来自 `vw_category_delivery`，仅影响品类事实）
- Seller ID（来自 `vw_seller_fulfillment`，仅影响卖家事实）

### 视觉 1：月度交付时长趋势

Line chart：X-axis 为 `year_month`，Y-axis 为 `Average Delivery Lead Time`。

### 视觉 2：地区延误率

Bar chart：State vs Delay Rate。Visual filter 设置 `Eligible Delivered Orders >= 500`。

### 视觉 3：品类配送时长

Bar chart：Product Category vs `Category Average Lead Time`。Visual filter 设置 `Category Delivered Orders >= 500`，显示平均时长最长的 Top 10。

### 视觉 4：卖家履约排名

Table 依次放入：`Seller Rank`、`seller_id`、`Seller Eligible Dispatch Orders`、`Dispatch On-Time Rate`、`Seller Customer On-Time Rate`、`Seller Average Lead Time`。过滤 `Seller Rank is not blank`，按 Seller Rank 升序。

## 6. 视觉规范

- 颜色：深蓝用于主指标，橙红用于延误/取消，灰色用于背景信息。
- 所有百分比保留 1—2 位小数，天数保留 1 位或 2 位。
- 图表标题直接写业务问题，例如 `Which states have the highest delay rate?`。
- 每页不超过 8 个主要视觉对象；避免 3D 饼图、仪表盘和过多颜色。
- 页脚注明：`Source: Olist Brazilian E-Commerce Public Dataset (2016–2018)`。

## 7. 截图

完成后按 `Win + Shift + S`，分别截取两页完整画布，保存为：

- `images/executive_overview.png`
- `images/delivery_performance_analysis.png`

完成第 5—6 天的标准：两个页面、四张 KPI 卡、至少一个趋势图、一个地区比较、有效筛选器、品类与卖家诊断视觉，且数字与 SQL 总体结果一致。
