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
SELECT 'DimDate' AS DimensionName, COUNT_BIG(*) AS RowsCount FROM dw.DimDate
UNION ALL SELECT 'DimCustomer', COUNT_BIG(*) FROM dw.DimCustomer
UNION ALL SELECT 'DimProduct', COUNT_BIG(*) FROM dw.DimProduct
UNION ALL SELECT 'DimSeller', COUNT_BIG(*) FROM dw.DimSeller
UNION ALL SELECT 'DimDeliveryLocation', COUNT_BIG(*) FROM dw.DimDeliveryLocation;
GO
-- Customer uniqueness by business key.
SELECT COUNT(*) AS RowsCount, COUNT(DISTINCT CustomerUniqueID) AS DistinctCustomerIDs
FROM dw.DimCustomer;
-- Product uniqueness.
SELECT COUNT(*) AS RowsCount, COUNT(DISTINCT ProductID) AS DistinctProductIDs
FROM dw.DimProduct;
-- Current seller versions and LAB history.
SELECT SellerID, SellerKey, City, State, OriginalSellerState, StartDate, EndDate, IsCurrent
FROM dw.DimSeller
WHERE SellerID='LAB_SELLER_01'
   OR SellerID='0015a82c2db000af6aaaf3ae2ecb0532'
ORDER BY SellerID, StartDate;
-- City/state location grain.
SELECT COUNT(*) AS LocationRows,
       COUNT(DISTINCT CONCAT(LOWER(LTRIM(RTRIM(City))),'|',UPPER(LTRIM(RTRIM(State))))) AS DistinctCityState
FROM dw.DimDeliveryLocation;
GO
