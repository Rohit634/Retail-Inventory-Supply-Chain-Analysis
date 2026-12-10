-- Retail Inventory & Supply Chain Analysis (SQL Server)

-- 1. Clean transactions: remove duplicates, standardise type, fix mixed date formats
WITH cleaned AS (
    SELECT DISTINCT
        Transaction_ID,
        COALESCE(TRY_CONVERT(date, [Date], 23), TRY_CONVERT(date, [Date], 105)) AS Txn_Date,
        Product_ID,
        Warehouse_ID,
        UPPER(LEFT(LTRIM(RTRIM(Transaction_Type)),1)) + LOWER(SUBSTRING(LTRIM(RTRIM(Transaction_Type)),2,50)) AS Transaction_Type,
        Quantity
    FROM inventory_transactions_raw
    WHERE Warehouse_ID IS NOT NULL
)
SELECT * INTO inventory_transactions FROM cleaned;

-- 2. Current stock vs reorder level (latest snapshot)
SELECT s.Warehouse_ID, p.Product_ID, p.Product_Name, s.Closing_Stock, p.Reorder_Level,
       CASE WHEN s.Closing_Stock <= p.Reorder_Level THEN 'Reorder'
            WHEN s.Closing_Stock >= 0.9 * p.Max_Stock_Level THEN 'Overstock'
            ELSE 'Healthy' END AS Stock_Status
FROM monthly_stock_snapshot s
JOIN products p ON p.Product_ID = s.Product_ID
WHERE s.Snapshot_Date = (SELECT MAX(Snapshot_Date) FROM monthly_stock_snapshot);

-- 3. Slow-moving products (bottom 10 by units sold)
WITH units AS (
    SELECT Product_ID, SUM(-Quantity) AS Units_Sold
    FROM inventory_transactions
    WHERE Transaction_Type = 'Sale'
    GROUP BY Product_ID
)
SELECT TOP 10 p.Product_Name, p.Category, u.Units_Sold,
       RANK() OVER (ORDER BY u.Units_Sold ASC) AS Slow_Rank
FROM units u JOIN products p ON p.Product_ID = u.Product_ID
ORDER BY u.Units_Sold ASC;

-- 4. Supplier performance: on-time %, avg lead time, fill rate
SELECT su.Supplier_Name,
       COUNT(*) AS Total_POs,
       AVG(DATEDIFF(day, po.Order_Date, po.Received_Date) * 1.0) AS Avg_Lead_Time_Days,
       100.0 * SUM(CASE WHEN DATEDIFF(day, po.Order_Date, po.Received_Date) <= su.Promised_Lead_Time_Days THEN 1 ELSE 0 END) / COUNT(*) AS On_Time_Pct,
       100.0 * SUM(po.Received_Qty) / SUM(po.Ordered_Qty) AS Fill_Rate_Pct
FROM purchase_orders po
JOIN suppliers su ON su.Supplier_ID = po.Supplier_ID
WHERE po.Status = 'Delivered'
GROUP BY su.Supplier_Name
ORDER BY On_Time_Pct DESC;

-- 5. Monthly inventory movement
SELECT FORMAT(Txn_Date,'yyyy-MM') AS Month, Transaction_Type, SUM(ABS(Quantity)) AS Units
FROM inventory_transactions
GROUP BY FORMAT(Txn_Date,'yyyy-MM'), Transaction_Type
ORDER BY Month;
