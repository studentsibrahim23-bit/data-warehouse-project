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
-- FactSales reconciliation: real Olist rows only.
SELECT
    COUNT_BIG(*) AS FactRows,
    COUNT(DISTINCT OrderID) AS DistinctOrders,
    SUM(Price) AS ProductRevenue,
    SUM(FreightValue) AS FreightTotal,
    SUM(SalesAmount) AS SalesTotal,
    SUM(CASE WHEN IsTestData=1 THEN 1 ELSE 0 END) AS TestRows
FROM dw.FactSales
WHERE IsTestData=0;
GO
-- LAB test facts.
SELECT COUNT_BIG(*) AS LabRows,
       COUNT(DISTINCT OrderID) AS LabOrders,
       SUM(SalesAmount) AS LabSales,
       SUM(FreightValue) AS LabFreight
FROM dw.FactSales
WHERE IsTestData=1;
GO
-- Grain duplicate check.
SELECT OrderID, OrderItemID, COUNT(*) AS DuplicateCount
FROM dw.FactSales
GROUP BY OrderID, OrderItemID
HAVING COUNT(*) > 1;
GO
-- FactLocationMonth reconciliation.
SELECT IsTestData, SUM(ItemCount) AS Items,
       SUM(SalesAmount) AS Sales,
       SUM(FreightAmount) AS Freight
FROM dw.FactLocationMonth
GROUP BY IsTestData;
GO
