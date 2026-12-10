# 📦 Retail Inventory & Supply Chain Analysis

**Tools:** Power BI · Advanced Excel · SQL Server · Power Query

An interactive inventory dashboard to monitor stock levels, inventory movement, reorder levels, product performance and supplier delivery performance across 4 warehouses for FY 2025.

![Inventory Dashboard](images/inventory_dashboard.png)

## 🎯 Business Problem
The retail business needed one view to answer:
- Which products/warehouses are below reorder level and need replenishment?
- Which products are slow-moving and blocking working capital?
- Which suppliers deliver late or short?
- How fast is inventory turning over?

## 🗂️ Dataset
| File | Description | Rows |
|---|---|---|
| `products.csv` | Product master: category, cost, selling price, reorder & max stock level | 40 |
| `suppliers.csv` | Supplier master with promised lead time | 12 |
| `warehouses.csv` | Warehouse master with capacity | 4 |
| `inventory_transactions_raw.csv` | Daily sales, receipts, returns, write-offs (**raw, uncleaned**) | ~39K |
| `purchase_orders.csv` | Purchase orders with order/received dates and quantities | ~600 |
| `monthly_stock_snapshot.csv` | Month-end closing stock per product per warehouse | 1,920 |

> Note: Data is synthetic and created for portfolio/learning purposes.

## 🧹 Data Cleaning (Power Query / SQL)
- Removed duplicate transactions
- Standardised mixed date formats (`yyyy-mm-dd` and `dd-mm-yyyy`)
- Trimmed and fixed inconsistent `Transaction_Type` text
- Handled missing `Warehouse_ID` values

## 📊 KPIs
Inventory Value · Units Sold · Inventory Turnover · SKUs Below Reorder Level · Supplier On-Time % · Avg Lead Time · Fill Rate

## 🔍 Key Insights
- Electronics holds the largest share of stock value, so overstock there ties up the most capital.
- A handful of SKUs (e.g. Face Wash, Geometry Box, A4 Paper) are slow movers and are candidates for lower reorder quantities.
- Supplier on-time delivery varies widely; the lowest performers should be reviewed or given buffer stock.
- Sales peak in Aug–Oct (festive season), so reorder levels should rise before that period.

## 📁 Repository Structure
```
├── data/      raw CSV files
├── sql/       cleaning & analysis queries
├── images/    dashboard screenshots
└── README.md
```
