-- Phase 5: Snowflake Setup and Data Loading
-- Step 5.4.3: Create project database

USE ROLE SYSADMIN;

CREATE DATABASE IF NOT EXISTS COMMERCIAL_ANALYTICS_DB
    COMMENT = 'Central data warehouse for Commercial Sales and Billing Analytics';

    -- Step 5.4.4: Create raw data schema

USE DATABASE COMMERCIAL_ANALYTICS_DB;

CREATE SCHEMA IF NOT EXISTS RAW
    COMMENT = 'Raw source data extracted from SQL Server WideWorldImporters OLTP';


-- Verify database creation
SHOW DATABASES LIKE 'COMMERCIAL_ANALYTICS_DB';

-- Verify schemas
SHOW SCHEMAS IN DATABASE COMMERCIAL_ANALYTICS_DB;


-- Verify active session context
SELECT
    CURRENT_ROLE()      AS current_role_name,
    CURRENT_WAREHOUSE() AS current_warehouse_name,
    CURRENT_DATABASE()  AS current_database_name,
    CURRENT_SCHEMA()    AS current_schema_name;

    USE WAREHOUSE COMMERCIAL_WH;
    