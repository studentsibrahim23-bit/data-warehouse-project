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

/*
Execution order and status:
01_Create_Schemas.sql       - safe schema creation if missing
02_Source_Staging_Checks.sql- checks source/staging tables; import was done earlier
03_Data_Cleaning.sql        - transformations already applied; review before rerun
04_Dimension_Validation.sql - validates current dimension tables
05_Fact_Validation.sql      - validates fact tables and reconciliations
06_Track_G_Regional_Markets.sql - creates Track G views (CREATE OR ALTER)
07_OLAP_Queries.sql         - read-only OLAP examples
08_ETL_Manifest_Validation.sql - read-only batch/change manifest checks
09_SCD_Validation.sql       - read-only SCD checks
10_Project_Final_Checks.sql - consolidated final checks

Not included as an executable full rebuild:
- Full original CREATE TABLE scripts for every dimension/fact, because the exact
  original DDL was not preserved in the available project record.
- A corrected production ETL loader. Existing etl.usp_LoadFactSales was reviewed
  and found unsuitable for B1/B2/B3 as-is. Do not execute it.
- Snowflake schema: skipped by user request.
*/
