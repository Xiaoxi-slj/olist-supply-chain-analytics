# 数据质量与 SQL 分析方法

SQL 分析分为三个步骤：验证源数据、建立分析视图、计算 KPI 与诊断结果。所有处理均保留原始记录，不直接覆盖源表。

## 1. 数据质量检查

运行 `sql/02_data_quality_checks.sql`。主要检查结果如下：

| 检查项目 | 结果 | 处理方式 |
|---|---:|---|
| `orders` 行数 | 99,441 | 与源数据一致 |
| `order_items` 行数 | 112,650 | 一笔订单可对应多条明细 |
| `order_id` 重复 | 0 | 订单主键有效 |
| `(order_id, order_item_id)` 重复 | 0 | 明细候选主键有效 |
| `order_approved_at` 缺失 | 160 | 保留，并结合订单状态解释 |
| `order_delivered_customer_date` 缺失 | 2,965 | 多数对应未交付或取消状态 |
| 已交付但客户交付日期缺失 | 8 | 从交付类 KPI 中排除 |
| 客户签收早于交承运商 | 23 | 记录为日期顺序异常 |
| 交承运商早于审批 | 1,359 | 记录为时间戳一致性疑点 |

缺失时间戳并不等同于数据错误。部分缺失由订单生命周期状态产生，因此清洗规则以业务状态和 KPI 用途为依据。

## 2. 分析视图

`sql/03_create_power_bi_views.sql` 创建五个视图：

| 视图 | 粒度 | 用途 |
|---|---|---|
| `vw_order_fulfillment` | 一行一笔订单 | 总体 KPI、月度趋势、地区延误率 |
| `vw_category_delivery` | 一行一笔订单—品类组合 | 品类交付周期比较 |
| `vw_seller_fulfillment` | 一行一笔卖家—订单组合 | 卖家发货与最终交付表现 |
| `vw_dim_date` | 一行一个日期 | 年、月和时间筛选 |
| `vw_dim_customer_state` | 一行一个客户州 | 地区筛选 |

三个事实视图分别服务于不同分析粒度，不进行事实表之间的直接连接。

## 3. KPI 定义

| KPI | 计算口径 | 业务含义 |
|---|---|---|
| On-time Delivery Rate | 准时交付的合格订单数 ÷ 已交付且实际/承诺日期完整的订单数 | 客户承诺兑现水平 |
| Average Delivery Lead Time | 已交付订单从购买到签收的平均天数 | 端到端交付速度 |
| Cancellation Rate | `order_status='canceled'` 的订单数 ÷ 全部订单数 | 订单取消水平 |
| Freight-to-Sales Ratio | 已交付订单总运费 ÷ 已交付订单商品销售额 | 物流成本负担 |

Olist 数据中的取消状态拼写为 `canceled`。

## 4. 分析结果

运行 `sql/04_kpis_and_analysis.sql` 后得到以下总体指标：

| 指标 | 结果 |
|---|---:|
| Total Orders | 99,441 |
| On-time Delivery Rate | 91.89% |
| Average Delivery Lead Time | 12.56 days |
| Cancellation Rate | 0.63% |
| Freight-to-Sales Ratio | 16.66% |

诊断分析覆盖四个方向：

- 2017 年 1 月至 2018 年 8 月的订单量与准时交付率变化
- 至少 500 个合格订单的客户州延误率
- 至少 500 个合格订单的品类平均交付周期
- 至少 100 个合格发货订单的卖家履约表现

卖家排名以准时交承运商率为主要指标。最终客户签收还受到承运商、目的地和承诺日期设置的影响，因此不将最终准时率完全归因于卖家。

