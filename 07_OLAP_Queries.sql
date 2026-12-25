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
-- 1) ROLL-UP: month, quarter, year and grand totals.
SELECT
 CASE WHEN GROUPING(d.Year)=1 THEN 'Grand Total' ELSE CAST(d.Year AS varchar(10)) END AS SalesYear,
 CASE WHEN GROUPING(d.Quarter)=1 THEN 'All Quarters' ELSE CAST(d.Quarter AS varchar(10)) END AS SalesQuarter,
 CASE WHEN GROUPING(d.Month)=1 THEN 'All Months' ELSE CAST(d.Month AS varchar(10)) END AS SalesMonth,
 SUM(f.SalesAmount) AS TotalSales
FROM dw.FactSales f
JOIN dw.DimDate d ON f.DateKey=d.DateKey
WHERE f.IsTestData=0
GROUP BY ROLLUP(d.Year,d.Quarter,d.Month)
ORDER BY GROUPING(d.Year),d.Year,GROUPING(d.Quarter),d.Quarter,GROUPING(d.Month),d.Month;
GO
-- 2) DRILL-DOWN: 2018 yearly total into quarters and months.
SELECT d.Year,d.Quarter,d.Month,SUM(f.SalesAmount) AS TotalSales
FROM dw.FactSales f
JOIN dw.DimDate d ON f.DateKey=d.DateKey
WHERE f.IsTestData=0 AND d.Year=2018
GROUP BY ROLLUP(d.Year,d.Quarter,d.Month)
ORDER BY GROUPING(d.Quarter),d.Quarter,GROUPING(d.Month),d.Month;
GO
-- 3) SLICE: only 2017.
SELECT d.Year,d.Month,SUM(f.SalesAmount) AS TotalSales,
       SUM(f.FreightValue) AS TotalFreight,
       COUNT(DISTINCT f.OrderID) AS TotalOrders
FROM dw.FactSales f
JOIN dw.DimDate d ON f.DateKey=d.DateKey
WHERE f.IsTestData=0 AND d.Year=2017
GROUP BY d.Year,d.Month
ORDER BY d.Month;
GO
-- 4) DICE: selected years/months/categories/states.
SELECT d.Year,d.Month,p.CategoryEnglishName,l.State,
       SUM(f.SalesAmount) AS TotalSales,
       COUNT(DISTINCT f.OrderID) AS TotalOrders
FROM dw.FactSales f
JOIN dw.DimDate d ON f.DateKey=d.DateKey
JOIN dw.DimProduct p ON f.ProductKey=p.ProductKey
JOIN dw.DimDeliveryLocation l ON f.LocationKey=l.LocationKey
WHERE f.IsTestData=0
  AND d.Year IN (2017,2018)
  AND d.Month IN (1,2)
  AND p.CategoryEnglishName IN ('bed_bath_table','computers_accessories')
  AND l.State IN ('SP','RJ')
GROUP BY d.Year,d.Month,p.CategoryEnglishName,l.State
ORDER BY d.Year,d.Month,p.CategoryEnglishName,l.State;
GO
-- 5) PIVOT: categories by month for 2018 (January-August).
SELECT CategoryEnglishName,
       ISNULL([1],0) AS January, ISNULL([2],0) AS February,
       ISNULL([3],0) AS March, ISNULL([4],0) AS April,
       ISNULL([5],0) AS May, ISNULL([6],0) AS June,
       ISNULL([7],0) AS July, ISNULL([8],0) AS August
FROM
(
    SELECT p.CategoryEnglishName,d.Month,f.SalesAmount
    FROM dw.FactSales f
    JOIN dw.DimDate d ON f.DateKey=d.DateKey
    JOIN dw.DimProduct p ON f.ProductKey=p.ProductKey
    WHERE f.IsTestData=0 AND d.Year=2018
) AS SourceData
PIVOT
(
    SUM(SalesAmount) FOR Month IN ([1],[2],[3],[4],[5],[6],[7],[8])
) AS PivotTable
ORDER BY CategoryEnglishName;
GO
