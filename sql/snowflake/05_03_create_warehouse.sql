-- Phase 5: Snowflake Setup and Data Loading
-- Step 5.3: Create Virtual Warehouse

USE ROLE SYSADMIN;

CREATE WAREHOUSE IF NOT EXISTS COMMERCIAL_WH
    WAREHOUSE_TYPE = STANDARD
    WAREHOUSE_SIZE = XSMALL
    AUTO_SUSPEND = 60
    AUTO_RESUME = TRUE
    INITIALLY_SUSPENDED = TRUE
    ENABLE_QUERY_ACCELERATION = FALSE
    COMMENT = 'Dedicated compute warehouse for Commercial Sales and Billing Analytics';

    -- Verify warehouse configuration
SHOW WAREHOUSES LIKE 'COMMERCIAL_WH';

-- Set project warehouse as current warehouse
USE WAREHOUSE COMMERCIAL_WH;

-- Verify session context
SELECT
    CURRENT_ROLE() AS current_role_name,
    CURRENT_WAREHOUSE() AS current_warehouse_name;