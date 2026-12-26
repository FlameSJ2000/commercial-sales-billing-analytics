-- Phase 5: Snowflake Setup and Data Loading
-- Step 5.1.2: Verify current session context

SELECT
    CURRENT_ACCOUNT()   AS account_name,
    CURRENT_USER()      AS current_user_name,
    CURRENT_ROLE()      AS current_role_name,
    CURRENT_WAREHOUSE() AS current_warehouse_name,
    CURRENT_DATABASE()  AS current_database_name,
    CURRENT_SCHEMA()    AS current_schema_name;


    SHOW ROLES;

    SHOW WAREHOUSES;

    SHOW DATABASES;

    -- Verify privileges assigned to SYSADMIN
SHOW GRANTS TO ROLE SYSADMIN;

-- Switch to system administrator role
USE ROLE SYSADMIN;

-- Verify active role
SELECT CURRENT_ROLE() AS current_role_name;


-- Switch to SYSADMIN role
USE ROLE SYSADMIN;

-- Verify current role
SELECT CURRENT_ROLE() AS current_role_name;