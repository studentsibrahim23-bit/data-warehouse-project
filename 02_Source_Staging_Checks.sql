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
-- Source and staging row-count inventory.
-- Expected source/staging counts from the completed project:
-- customers 99441; orders 99441; order_items 112650; products 32951;
-- sellers 3095; order_payments 103886; order_reviews 99224;
-- geolocation 1000163; category_translation 72.
SELECT 'src.customers' AS TableName, COUNT_BIG(*) AS RowsCount FROM src.customers
UNION ALL SELECT 'src.orders', COUNT_BIG(*) FROM src.orders
UNION ALL SELECT 'src.order_items', COUNT_BIG(*) FROM src.order_items
UNION ALL SELECT 'src.products', COUNT_BIG(*) FROM src.products
UNION ALL SELECT 'src.olist_sellers_dataset', COUNT_BIG(*) FROM src.olist_sellers_dataset
UNION ALL SELECT 'src.order_payments', COUNT_BIG(*) FROM src.order_payments
UNION ALL SELECT 'src.order_reviews', COUNT_BIG(*) FROM src.order_reviews
UNION ALL SELECT 'src.geolocation', COUNT_BIG(*) FROM src.geolocation
UNION ALL SELECT 'src.category_translation', COUNT_BIG(*) FROM src.category_translation;
GO
SELECT 'stg.customers' AS TableName, COUNT_BIG(*) AS RowsCount FROM stg.customers
UNION ALL SELECT 'stg.orders', COUNT_BIG(*) FROM stg.orders
UNION ALL SELECT 'stg.order_items', COUNT_BIG(*) FROM stg.order_items
UNION ALL SELECT 'stg.products', COUNT_BIG(*) FROM stg.products
UNION ALL SELECT 'stg.olist_sellers_dataset', COUNT_BIG(*) FROM stg.olist_sellers_dataset
UNION ALL SELECT 'stg.order_payments', COUNT_BIG(*) FROM stg.order_payments
UNION ALL SELECT 'stg.order_reviews', COUNT_BIG(*) FROM stg.order_reviews
UNION ALL SELECT 'stg.geolocation', COUNT_BIG(*) FROM stg.geolocation
UNION ALL SELECT 'stg.category_translation', COUNT_BIG(*) FROM stg.category_translation;
GO
