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
-- Successful batch log.
SELECT *
FROM etl.BatchManifest
ORDER BY StartDate;
GO
-- Detailed controlled change manifest.
SELECT *
FROM etl.BatchChangeManifest
ORDER BY BatchID,ChangeSequence;
GO
-- Expected successful fact batch counts recorded in manifest:
-- B1 49556; B2 46219; B3 14105; total 109880.
SELECT SUM(RowsProcessed) AS TotalRowsProcessed
FROM etl.BatchManifest
WHERE Status='Success' AND BatchID IN ('B1','B2','B3');
GO
-- X1 change documentation.
SELECT *
FROM etl.BatchChangeManifest
WHERE BatchID='X1'
ORDER BY ChangeSequence;
GO
