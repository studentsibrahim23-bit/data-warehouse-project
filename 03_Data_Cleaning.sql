/*
Project: Olist Data Warehouse
Database: OlistDW_Project
Purpose: Reproducible project scripts / validation
Important:
- Scripts marked VALIDATION are safe read-only checks.
- Scripts marked REFERENCE contain templates or known design details and may need
  adaptation before execution.
- Do not rerun destructive loads against an already populated warehouse.
- Snowflake schema was intentionally skipped and is not included as completed work.
*/

USE OlistDW_Project;
GO
/*
The following transformations were applied during the project.
They are shown for documentation. Review the current values before rerunning.
*/
-- Normalize customer city/state and order status.
UPDATE stg.customers
SET customer_city = LOWER(LTRIM(RTRIM(customer_city))),
    customer_state = UPPER(LTRIM(RTRIM(customer_state)));

UPDATE stg.orders
SET order_status = LOWER(LTRIM(RTRIM(order_status)));

UPDATE stg.olist_sellers_dataset
SET seller_city = LOWER(LTRIM(RTRIM(seller_city))),
    seller_state = UPPER(LTRIM(RTRIM(seller_state)));
GO
-- Quality checks (read-only).
SELECT COUNT(*) AS TotalOrders,
       SUM(CASE WHEN order_purchase_timestamp IS NULL THEN 1 ELSE 0 END) AS MissingPurchaseDate
FROM stg.orders;

SELECT COUNT(*) AS TotalOrderItems,
       SUM(CASE WHEN order_id IS NULL OR order_item_id IS NULL OR product_id IS NULL
                     OR seller_id IS NULL OR price IS NULL OR freight_value IS NULL
                THEN 1 ELSE 0 END) AS RowsWithMissingRequiredValues,
       SUM(CASE WHEN price < 0 OR freight_value < 0 THEN 1 ELSE 0 END) AS NegativeAmountRows
FROM stg.order_items;

SELECT COUNT(*) AS TotalProducts,
       SUM(CASE WHEN product_category_name IS NULL THEN 1 ELSE 0 END) AS MissingCategory,
       SUM(CASE WHEN product_weight_g IS NULL THEN 1 ELSE 0 END) AS MissingWeight
FROM stg.products;
GO
