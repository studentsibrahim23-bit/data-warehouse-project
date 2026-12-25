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
-- Type 2 history: LAB seller should have SP old version and RJ current version.
SELECT SellerID,SellerKey,City,State,OriginalSellerState,StartDate,EndDate,IsCurrent
FROM dw.DimSeller
WHERE SellerID='LAB_SELLER_01'
ORDER BY StartDate;
GO
-- Type 0: OriginalSellerState should remain SP in both versions.
SELECT SellerID,OriginalSellerState,COUNT(*) AS Versions
FROM dw.DimSeller
WHERE SellerID='LAB_SELLER_01'
GROUP BY SellerID,OriginalSellerState;
GO
-- Type 1: product category translation corrected to Training.
SELECT ProductID,CategoryName,CategoryEnglishName
FROM dw.DimProduct
WHERE ProductID IN ('LAB_PRODUCT_01','LAB_PRODUCT_02');
GO
