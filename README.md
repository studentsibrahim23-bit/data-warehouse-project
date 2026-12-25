# Olist Data Warehouse Project

Database: `OlistDW_Project`  
Platform: Microsoft SQL Server / SSMS  
Source dataset: Brazilian E-Commerce Public Dataset by Olist

## Project contents
- `SQL_Scripts/`: SQL scripts for schema checks, cleaning review, dimensions/facts validation, Track G, OLAP, ETL manifests and SCD tests.
- `Documentation/`: Arabic project report, data dictionary, source-to-target mapping, architecture diagram.
- `Evidence/`: folders to place SSMS screenshots and exported query results.

## Important execution notes
1. Run scripts against the existing `OlistDW_Project` database.
2. Start with `SQL_Scripts/00_READ_FIRST.sql`.
3. The validation scripts are read-only.
4. `03_Data_Cleaning.sql` contains transformations that were already applied. Review before rerunning.
5. `06_Track_G_Regional_Markets.sql` uses `CREATE OR ALTER VIEW`; it recreates the Track G views.
6. `07_OLAP_Queries.sql` contains read-only OLAP queries.
7. Do not execute the existing `etl.usp_LoadFactSales` procedure as-is. It was reviewed and does not correctly implement the required B1/B2/B3 date windows, delivered filter, historical seller lookup and safe incremental replay.
8. Snowflake schema was skipped by user request; it is not represented as completed.
9. The B3 replay evidence currently confirms duplicate prevention for the LAB fact insert and summary refresh, not a complete end-to-end ETL procedure replay.

## Verified project results
- FactSales real rows: 109,880
- Real product revenue (Price): 13,181,027.13
- Real freight: 2,192,092.88
- Real sales (Price + Freight): 15,373,120.01
- B1 rows: 49,556
- B2 rows: 46,219
- B3 rows: 14,105
- LAB test facts after X1: 4 rows, sales 665, freight 65
- Track G real monthly location rows: 21,180
- Track G real items/sales/freight reconcile to FactSales.
- OLAP: Roll-up, Drill-down, Slice, Dice and Pivot were executed.

## Limitations / honest status
- Snowflake alternative schema was skipped.
- Full executable rebuild DDL for all existing tables is not included because the exact original DDL was not available in the saved project record. The scripts validate the existing database and recreate Track G views.
- `etl.usp_LoadFactSales` requires redesign before being used as a production batch loader.
- Team member names and GitHub URL should be added by the team.
