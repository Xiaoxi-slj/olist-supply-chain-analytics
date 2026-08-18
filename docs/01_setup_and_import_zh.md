# 第 1—2 天：零基础安装、下载与导入

本项目按 Windows 10/11 编写。只需要安装 PostgreSQL（含 pgAdmin）和 Power BI Desktop；GitHub 可直接使用网页，不必先安装 GitHub Desktop 或 VS Code。

## 1. 安装 PostgreSQL 与 pgAdmin

1. 打开 PostgreSQL Windows 官方下载页：<https://www.postgresql.org/download/windows/>。
2. 点击 **Download the installer**，选择 PostgreSQL **18.x 64-bit Windows**。不要选 PostgreSQL 19 Beta。
3. 安装组件保留：PostgreSQL Server、pgAdmin 4、Command Line Tools。
4. 安装路径保持默认。
5. 为数据库超级用户 `postgres` 设置密码，并立即写到自己的密码管理器中。本项目包不保存密码。
6. 端口保持 `5432`，Locale 保持默认。
7. 安装完成后可关闭 Stack Builder；本项目不需要额外组件。

验收：在开始菜单打开 **pgAdmin 4**，左侧能看到 `Servers > PostgreSQL 18`。展开服务器时输入刚才设置的数据库密码。

## 2. 安装 Power BI Desktop

优先从 Microsoft Store 搜索 **Power BI Desktop** 并安装；它会自动更新。若公司电脑无法使用 Store，使用 Microsoft 官方 64 位安装包：<https://learn.microsoft.com/power-bi/fundamentals/desktop-get-the-desktop>。

不要同时安装 Store 版和普通 EXE 版。Power BI Desktop 仅支持 64 位版本，Windows 10/11 可用。

验收：打开 Power BI Desktop，看到空白报告页面即可；暂时不需要登录 Microsoft 账号。

## 3. 下载 Olist 数据

### 方式 A：一键下载六个项目文件（推荐）

1. 解压本项目包。
2. 在项目文件夹空白处按住 `Shift` 并右键，选择 **在终端中打开**。
3. 执行：

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\download_data.ps1
```

完成后，`data/raw/` 中应出现六个 CSV 文件。

### 方式 B：从 Kaggle 手动下载

打开 <https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce>，登录后下载并解压。把下列六个文件复制到 `data/raw/`：

| CSV 文件 | PostgreSQL 表 | 用途 |
|---|---|---|
| `olist_orders_dataset.csv` | `olist.orders` | 一行一笔订单；状态和时间戳 |
| `olist_order_items_dataset.csv` | `olist.order_items` | 一行一笔订单明细；商品、卖家、售价、运费 |
| `olist_customers_dataset.csv` | `olist.customers` | 客户与收货地区 |
| `olist_sellers_dataset.csv` | `olist.sellers` | 卖家与发货地区 |
| `olist_products_dataset.csv` | `olist.products` | 商品品类和属性 |
| `product_category_name_translation.csv` | `olist.category_translation` | 葡萄牙语品类转英文 |

## 4. 创建数据库和空表

1. 打开 pgAdmin。
2. 左侧右键 **Databases > Create > Database**。
3. Database 填 `olist_supply_chain`，Owner 选 `postgres`，点击 Save。
4. 点击新数据库 `olist_supply_chain`，选择 **Tools > Query Tool**。
5. 打开 `sql/01_create_tables.sql`，复制全部内容到 Query Tool。
6. 点击工具栏的执行按钮（闪电/播放图标）。下方 Messages 应显示成功。

## 5. 用 pgAdmin 导入六个 CSV

每个文件重复一次以下操作：

1. 展开 `olist_supply_chain > Schemas > olist > Tables`。
2. 右键目标表，选择 **Import/Export Data**。
3. General：选择 **Import**；Filename 选择对应 CSV；Format 选 `csv`；Encoding 选 `UTF8`。
4. Options：Header 打开；Delimiter 填逗号 `,`；Quote 与 Escape 均为双引号 `"`。
5. 点击 OK，等待完成。

建议按此顺序导入：`customers` → `sellers` → `products` → `category_translation` → `orders` → `order_items`。

## 6. 导入后验收

在 Query Tool 中依次运行：

```sql
SELECT COUNT(*) FROM olist.orders;       -- 预期 99,441
SELECT COUNT(*) FROM olist.order_items;  -- 预期 112,650
SELECT * FROM olist.orders LIMIT 5;
```

如果行数为 0，通常是导入到了错误的数据库或表。如果报列数不一致，检查 Header、Delimiter 和目标表是否选对。如果时间戳报错，确认 CSV 未被 Excel 打开后另存；应直接使用原始 CSV。

## 7. 必须理解的四张核心表

- `orders` 的粒度是“一行一笔订单”，`order_id` 应唯一。准时率、交付周期、取消率都从这里计算。
- `order_items` 的粒度是“一行一笔订单明细”，主键候选为 `(order_id, order_item_id)`。一张订单可有多个商品和多个卖家。
- `customers` 通过 `customer_id` 连接 `orders`。Olist 中同一真实客户每次下单可能得到新的 `customer_id`；跨订单识别复购应使用 `customer_unique_id`。
- `sellers` 通过 `seller_id` 连接 `order_items`，不能直接连接 `orders`。

最关键的连接路径是：

`customers → orders → order_items → sellers/products → category_translation`

完成第 1—2 天的标准：六张表有数据、三条验收 SQL 可运行、能够用自己的话解释“订单”和“订单明细”的粒度差异。

