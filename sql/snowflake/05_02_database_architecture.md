
# Phase 5.2 — Database Architecture & Naming Conventions

## 1. Objective

Design a scalable and maintainable Snowflake architecture
for the Commercial Sales & Billing Analytics project.

The architecture follows an ELT approach, separating
source extraction, data storage, transformation,
and business intelligence.

## 2. Data Architecture

SQL Server (WideWorldImporters OLTP)
    → CSV Extraction
    → Snowflake Internal Stage
    → Snowflake Raw Layer
    → dbt Staging Layer
    → dbt Intermediate Layer
    → dbt Data Marts
    → Power BI

## 3. Snowflake Infrastructure

| Object | Proposed Name | Purpose |
|---|---|---|
| Warehouse | COMMERCIAL_WH | Compute resources |
| Database | COMMERCIAL_ANALYTICS_DB | Centralized data storage |
| Schema | RAW | Original source data |
| Schema | STAGING | Data standardization |
| Schema | INTERMEDIATE | Business logic and integration |
| Schema | MARTS | Analytical data models |
| File Format | CSV_FILE_FORMAT | CSV parsing configuration |
| Internal Stage | CSV_STAGE | Extracted CSV file storage |

## 4. Virtual Warehouse Configuration

| Parameter | Proposed Value |
|---|---|
| Warehouse Name | COMMERCIAL_WH |
| Warehouse Type | STANDARD |
| Warehouse Size | XSMALL |
| Auto Suspend | 60 seconds |
| Auto Resume | TRUE |
| Initially Suspended | TRUE |
| Query Acceleration | FALSE |
| Owner Role | SYSADMIN |

An X-Small warehouse is selected as the initial compute
configuration because the dataset is relatively small.

Automatic suspension and resumption are configured to
minimize unnecessary compute consumption.

## 5. Source-to-Target Mapping

| SQL Server Source | Snowflake Target | Expected Rows |
|---|---|---:|
| Sales.Customers | RAW.CUSTOMERS | 663 |
| Sales.Orders | RAW.ORDERS | 73,595 |
| Sales.OrderLines | RAW.ORDER_LINES | 231,412 |
| Sales.Invoices | RAW.INVOICES | 70,510 |
| Sales.InvoiceLines | RAW.INVOICE_LINES | 228,265 |
| Total | 5 Tables | 604,445 |

## 6. Naming Conventions

- Warehouses: UPPER_SNAKE_CASE
- Databases: UPPER_SNAKE_CASE
- Schemas: UPPER_SNAKE_CASE
- Tables: UPPER_SNAKE_CASE
- File formats: UPPER_SNAKE_CASE
- Internal stages: UPPER_SNAKE_CASE
- SQL scripts: lower_snake_case

Fully qualified table names follow:

DATABASE.SCHEMA.TABLE

Example:

COMMERCIAL_ANALYTICS_DB.RAW.ORDERS

## 7. Design Decisions

1. Separate compute resources from data storage.
2. Preserve original source data in the raw layer.
3. Maintain original primary keys and table grain.
4. Preserve valid NULL values and negative profit values.
5. Perform business transformations using dbt.
6. Reconcile source and destination records after loading.
7. Use a dedicated project warehouse to isolate workloads.
8. Use SYSADMIN instead of ACCOUNTADMIN for infrastructure
   creation in the project.
9. Create only the RAW schema during Phase 5.
10. Implement analytical layers in subsequent dbt phases.

## 8. Phase Scope

Phase 5 focuses exclusively on Snowflake infrastructure,
CSV file loading, data reconciliation, and post-load
data quality validation.

Data transformation, dimensional modeling, and business
intelligence reporting will be implemented in later phases.

## 9. Completion Criteria

- Snowflake infrastructure successfully created.
- Five raw tables successfully loaded.
- Total record count reconciled to 604,445.
- Source primary keys and business values preserved.
- Post-load data quality checks completed.
