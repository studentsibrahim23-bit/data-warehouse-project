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
-- Objects inventory.
SELECT s.name AS SchemaName,o.type_desc,o.name AS ObjectName
FROM sys.objects o
JOIN sys.schemas s ON s.schema_id=o.schema_id
WHERE s.name IN ('src','stg','dw','mart','etl')
ORDER BY s.name,o.type_desc,o.name;
GO
-- Four core mart views should expose only real sales and reconcile to 109880 items.
SELECT 'vw_SalesDetails' AS ViewName,COUNT_BIG(*) AS RowsOrItems
FROM mart.vw_SalesDetails
UNION ALL
SELECT 'vw_MonthlySales',SUM(TotalItems) FROM mart.vw_MonthlySales
UNION ALL
SELECT 'vw_CountryProductSales',SUM(TotalItems) FROM mart.vw_CountryProductSales
UNION ALL
SELECT 'vw_SellerPerformance',SUM(TotalItems) FROM mart.vw_SellerPerformance;
GO
-- Core fact summary.
SELECT COUNT_BIG(*) AS RealFactRows,
       SUM(SalesAmount) AS RealSales,
       SUM(FreightValue) AS RealFreight
FROM dw.FactSales WHERE IsTestData=0;
GO
