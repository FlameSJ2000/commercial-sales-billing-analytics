-- Set execution context
USE ROLE SYSADMIN;
USE WAREHOUSE COMMERCIAL_WH;
USE DATABASE COMMERCIAL_ANALYTICS_DB;
USE SCHEMA RAW;

-- Create Salesforce Account to WWI Customer mapping
CREATE TABLE IF NOT EXISTS CRM_ACCOUNT_CUSTOMER_MAP (
    ACCOUNT_ID VARCHAR(18) NOT NULL,
    CUSTOMER_ID NUMBER(10, 0) NOT NULL
)
COMMENT = 'Manually curated portfolio mapping between Salesforce accounts and WWI customers';

-- Create Salesforce Opportunity to WWI Order mapping
CREATE TABLE IF NOT EXISTS CRM_OPPORTUNITY_ORDER_MAP (
    OPPORTUNITY_ID VARCHAR(18) NOT NULL,
    ORDER_ID NUMBER(10, 0) NOT NULL
)
COMMENT = 'Simulated portfolio mapping between Salesforce opportunities and WWI orders';

-- Verify mapping tables
SHOW TABLES LIKE 'CRM_%_MAP' IN SCHEMA RAW;