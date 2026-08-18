# Power BI 实现说明

Power BI 报告采用导入模式连接本地 PostgreSQL 数据库，并以共享维度连接三个独立事实视图。

## 1. 数据连接

连接参数：

| 参数 | 设置 |
|---|---|
| Connector | PostgreSQL database |
| Server | `localhost:5432` |
| Database | `olist_supply_chain` |
| Connectivity mode | Import |
| Authentication | Database |

加载以下视图：

- `olist.vw_dim_date`
- `olist.vw_dim_customer_state`
- `olist.vw_order_fulfillment`
- `olist.vw_category_delivery`
- `olist.vw_seller_fulfillment`

## 2. 语义模型

模型包含六条一对多、单向筛选关系：

| 维度字段 | 事实字段 |
|---|---|
| `vw_dim_date[date]` | `vw_order_fulfillment[purchase_date]` |
| `vw_dim_date[date]` | `vw_category_delivery[purchase_date]` |
| `vw_dim_date[date]` | `vw_seller_fulfillment[purchase_date]` |
| `vw_dim_customer_state[customer_state]` | `vw_order_fulfillment[customer_state]` |
| `vw_dim_customer_state[customer_state]` | `vw_category_delivery[customer_state]` |
| `vw_dim_customer_state[customer_state]` | `vw_seller_fulfillment[customer_state]` |

`vw_dim_date[date]` 被标记为日期字段。事实视图之间保持断开，以避免多对多路径和指标重复计算。

## 3. DAX 度量值

度量值定义保存在 `sql/05_power_bi_measures.dax`。主要度量值包括：

- Total Orders / Total Orders Display
- On-Time Delivery Rate
- Average Delivery Lead Time
- Cancellation Rate
- Freight-to-Sales Ratio
- Delay Rate
- Category Average Lead Time / Category Lead Time Rank
- Dispatch On-Time Rate / Seller Risk Rank

百分比度量值使用百分比格式，交付周期保留两位小数。所有 KPI 均以 Measure 实现，从而响应年份和地区等筛选条件。

## 4. Executive Overview

首页用于展示总体履约水平和月度变化，包括：

- Year 筛选器
- Total Orders
- On-Time Delivery Rate
- Average Delivery Lead Time
- Cancellation Rate
- Freight-to-Sales Ratio
- Monthly Order Volume 柱形图
- Monthly On-Time Delivery Rate 折线图

月份字段使用 `vw_dim_date[year_month]`，并按 `year_month_sort` 排序。

## 5. Delivery Performance Analysis

第二页用于定位地区、品类和卖家层面的履约差异，包括：

### Delay Rate by Customer State

- Y 轴：`customer_state`
- X 轴：`Delay Rate`
- 条件：`Eligible Delivered Orders >= 500`
- 排序：Delay Rate 降序

### Average Delivery Lead Time by Product Category

- Y 轴：`product_category`
- X 轴：`Category Average Lead Time`
- 条件：`Category Delivered Orders >= 500`
- 展示：平均交付周期最长的 10 个品类

### Bottom 10 Sellers by Dispatch On-Time Rate

表格字段包括：

- Seller Risk Rank
- Seller ID
- Seller Eligible Dispatch Orders
- Dispatch On-Time Rate
- Seller Customer On-Time Rate
- Seller Average Lead Time

表格按 Seller Risk Rank 升序排列，并仅保留排名非空的卖家。

## 6. 报告验证

- 无筛选状态下，五个 KPI 与 SQL 总体结果一致。
- Year 筛选器同时作用于该页面的卡片和图表。
- 百分比和天数使用统一的小数位数。
- 地区、品类和卖家图表应用各自的样本量门槛。
- 最终截图保存在 `images/`，不包含编辑状态的选择边框。

