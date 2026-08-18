# 环境配置与数据导入

项目在 Windows 10/11 环境下使用 PostgreSQL、pgAdmin 和 Power BI Desktop 完成。数据库密码和本地连接凭据不保存在仓库中。

## 1. 软件环境

- PostgreSQL 18（包含 PostgreSQL Server、pgAdmin 4 和 Command Line Tools）
- Power BI Desktop 64 位
- PowerShell 5.1 或更高版本

PostgreSQL 使用本地端口 `5432`；数据库名称为 `olist_supply_chain`，模式名称为 `olist`。

## 2. 数据文件

原始数据来自 [Olist Brazilian E-Commerce Public Dataset](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)。本项目使用以下六个文件：

| CSV 文件 | PostgreSQL 表 | 粒度与用途 |
|---|---|---|
| `olist_orders_dataset.csv` | `olist.orders` | 一行一笔订单；状态和关键时间戳 |
| `olist_order_items_dataset.csv` | `olist.order_items` | 一行一笔订单明细；商品、卖家、售价和运费 |
| `olist_customers_dataset.csv` | `olist.customers` | 客户标识与收货地区 |
| `olist_sellers_dataset.csv` | `olist.sellers` | 卖家标识与所在地 |
| `olist_products_dataset.csv` | `olist.products` | 商品品类和属性 |
| `product_category_name_translation.csv` | `olist.category_translation` | 葡萄牙语品类英文映射 |

数据可通过项目脚本下载：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\download_data.ps1
```

脚本运行后，CSV 文件保存在 `data/raw/`。原始数据未提交到 GitHub。

## 3. 数据库与表结构

在 pgAdmin 中创建数据库 `olist_supply_chain`，随后运行：

```text
sql/01_create_tables.sql
```

该脚本创建 `olist` 模式及六张源表。CSV 导入参数如下：

- Format：`csv`
- Encoding：`UTF8`
- Header：启用
- Delimiter：`,`
- Quote / Escape：`"`

推荐导入顺序：

```text
customers → sellers → products → category_translation → orders → order_items
```

## 4. 导入验证

```sql
SELECT COUNT(*) FROM olist.orders;       -- 99,441
SELECT COUNT(*) FROM olist.order_items;  -- 112,650
SELECT * FROM olist.orders LIMIT 5;
```

订单数和订单明细数不同属于正常现象，一笔订单可能包含多条商品明细。若结果为 0，应检查当前数据库、目标模式和 CSV 导入设置；若出现列数或时间戳错误，应重新使用未经 Excel 转存的原始 CSV。

## 5. 表关系

主要连接路径为：

```text
customers → orders → order_items → sellers / products → category_translation
```

- `orders[order_id]` 在订单表中唯一。
- `order_items` 的候选主键为 `(order_id, order_item_id)`。
- `customers` 通过 `customer_id` 连接 `orders`。
- `sellers` 和 `products` 通过订单明细进入履约分析。

