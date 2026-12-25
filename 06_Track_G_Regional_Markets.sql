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
FactLocationMonth grain:
DeliveryLocationKey + MonthStartDateKey + IsTestData.
Table was created and loaded during project execution.
*/
-- Regional monthly sales view.
CREATE OR ALTER VIEW mart.vwRegionalSales
AS
SELECT
    d.Year, d.Month, d.MonthName,
    l.State, l.City,
    SUM(f.SalesAmount) AS SalesAmount,
    SUM(f.FreightAmount) AS FreightAmount,
    SUM(f.ItemCount) AS ItemCount,
    SUM(f.DistinctOrderCount) AS TotalOrders,
    SUM(f.DistinctCustomerCount) AS TotalCustomers
FROM dw.FactLocationMonth AS f
JOIN dw.DimDeliveryLocation AS l
  ON f.DeliveryLocationKey=l.LocationKey
JOIN dw.DimDate AS d
  ON f.MonthStartDateKey=d.DateKey
WHERE f.IsTestData=0
GROUP BY d.Year,d.Month,d.MonthName,l.State,l.City;
GO
CREATE OR ALTER VIEW mart.vwCityRanking
AS
SELECT Year,Month,MonthName,State,City,SalesAmount,
       DENSE_RANK() OVER
       (PARTITION BY Year,Month,State ORDER BY SalesAmount DESC) AS CityRank
FROM mart.vwRegionalSales;
GO
-- Business Query 1: sales by customer/delivery state.
SELECT State, SUM(SalesAmount) AS TotalSales, SUM(ItemCount) AS TotalItems
FROM mart.vwRegionalSales
GROUP BY State
ORDER BY TotalSales DESC;
GO
-- Business Query 2: leading city in each state and month.
SELECT State,City,SalesAmount,Year,Month,CityRank
FROM mart.vwCityRanking
WHERE CityRank=1
ORDER BY SalesAmount DESC;
GO
-- Business Query 3: change in state sales share versus same month in prior year.
WITH StateMonth AS
(
    SELECT Year,Month,State,SUM(SalesAmount) AS Sales
    FROM mart.vwRegionalSales
    GROUP BY Year,Month,State
),
Shares AS
(
    SELECT Year,Month,State,Sales,
           100.0*Sales/NULLIF(SUM(Sales) OVER(PARTITION BY Year,Month),0) AS SharePct
    FROM StateMonth
)
SELECT cur.Year,cur.Month,cur.State,
       cur.SharePct AS CurrentSharePct,
       prev.SharePct AS PreviousYearSharePct,
       cur.SharePct-prev.SharePct AS ShareChangePctPoints
FROM Shares cur
LEFT JOIN Shares prev
  ON prev.Year=cur.Year-1 AND prev.Month=cur.Month AND prev.State=cur.State
WHERE cur.Year=2018
ORDER BY cur.Month,cur.State;
GO
