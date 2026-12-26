-- Phase 5: Snowflake Setup and Data Loading
-- Step 5.7: Create internal stage

USE ROLE SYSADMIN;
USE WAREHOUSE COMMERCIAL_WH;
USE DATABASE COMMERCIAL_ANALYTICS_DB;
USE SCHEMA RAW;

CREATE STAGE IF NOT EXISTS CSV_STAGE
    FILE_FORMAT = (
        FORMAT_NAME = 'COMMERCIAL_ANALYTICS_DB.RAW.CSV_FILE_FORMAT'
    )
    COMMENT = 'Internal stage for WideWorldImporters extracted CSV files';


    -- Verify stage creation
SHOW STAGES LIKE 'CSV_STAGE'
IN SCHEMA COMMERCIAL_ANALYTICS_DB.RAW;

-- Verify stage configuration
DESC STAGE COMMERCIAL_ANALYTICS_DB.RAW.CSV_STAGE;

-- List files currently stored in the stage
LIST @COMMERCIAL_ANALYTICS_DB.RAW.CSV_STAGE;