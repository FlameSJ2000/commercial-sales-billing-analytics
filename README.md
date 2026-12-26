# Commercial Sales & Billing Analytics
![SQL Server](https://img.shields.io/badge/SQL%20Server-T--SQL-CC2927)
![Snowflake](https://img.shields.io/badge/Snowflake-Data%20Warehouse-29B5E8)
![dbt Core](https://img.shields.io/badge/dbt%20Core-Transformation-FF694B)
![Salesforce](https://img.shields.io/badge/Salesforce-CRM-00A1E0)
![Power BI](https://img.shields.io/badge/Power%20BI-Dashboard-F2C811)
[![License: MIT](https://img.shields.io/badge/License-MIT-brightgreen)](LICENSE)
![Status](https://img.shields.io/badge/Status-Completed-brightgreen)

An end-to-end analytics project that tracks sales orders through invoicing and shows which records need follow-up from Sales or Billing. The project combines Microsoft Wide World Importers transactional data with a simulated Salesforce CRM dataset and delivers three Power BI report pages.

**Stack:** SQL Server · Snowflake · dbt Core · Salesforce CRM · Power BI

## Dashboard Preview

![Company Overview showing order volume, invoice value, and billing status](power_bi/exports/01_company_overview.jpg)

- [Company Overview](power_bi/exports/01_company_overview.jpg) — Order and invoice totals, monthly trends, customer activity, and orders without invoices.
- [CRM Performance](power_bi/exports/02_crm_performance.jpg) — Opportunity stages, Closed Won mapping coverage, and invoicing status by deal.
- [Exception Review](power_bi/exports/03_exception_review.jpg) — Deals flagged for Sales or Billing review, with order-level details for follow-up.

## Key Findings

| Scope | Result |
|---|---|
| WWI order-to-invoice coverage | **70,510 of 73,595 orders (95.81%)** had an invoice. |
| WWI uninvoiced orders | **3,085 orders** without an invoice represented **$5.37M** in order value before tax. |
| Salesforce demo mapping | **3 of 4 Closed Won opportunities (75%)** mapped to WWI orders. |
| Salesforce demo billing | **2 of 4 mapped orders (50%)** had an invoice. The two uninvoiced orders totaled **$2,376** before tax. |
| Salesforce demo exceptions | **1 opportunity** was flagged for Sales review and **2 opportunities** for Billing review. |

The WWI transactional data covers January 2013 through May 2016. Salesforce records and cross-system mappings were created for this demonstration. CRM percentages describe the curated sample.

### Example: Trace a Deal to Its Billing Exception

`WWI-DEAL-003` maps to two orders. Order `73361` was invoiced for **$213** before tax, while order `73392`, valued at **$1,296**, had no invoice. The opportunity is classified as **Partially invoiced**, and the latter order appears in the Billing review details.

## Data Pipeline

```mermaid
flowchart LR
    SQL["SQL Server · WWI"] -->|CSV export| RAW["Snowflake RAW"]
    CRM["Salesforce CRM"] -->|CSV export| RAW
    RAW --> DBT["dbt Core · Snowflake models"]
    DBT --> BI["Power BI reports"]
```

1. **Extract:** Profiled five WWI tables in SQL Server and exported **604,445 records** while preserving the grain of each table. Created four Accounts and five Opportunities in a Salesforce practice environment and exported them through Salesforce reports.
2. **Load:** Loaded CSV files into Snowflake through internal stages. Reconciled WWI row counts and **eight control totals** against the source.
3. **Transform:** Built dbt staging, intermediate, and mart models. Aggregated line items before joining order and invoice data, and used explicit Salesforce-to-WWI ID mappings to trace opportunities to orders.
4. **Validate:** The final `dbt build` passed **212 tasks**, comprising **21 models and 191 data tests**. After adding CRM, all eight WWI baseline KPIs still matched the original results.
5. **Report:** Built Power BI pages for the full WWI order population and the Salesforce demo subset, with separate review queues for Sales and Billing.

## Data Model

| dbt mart | Grain | Reporting use |
|---|---|---|
| `dim_customer` | One row per WWI customer | Customer attributes and filtering |
| `dim_date` | One row per calendar date | Date filtering and time-based analysis |
| `fct_order_billing` | One row per WWI order | Order value and billing status |
| `fct_invoices` | One row per invoice | Invoice totals and detail |
| `fct_opportunity_billing` | One row per Salesforce opportunity | Mapping coverage and deal-level exceptions |
| `fct_crm_order_billing` | One row per mapped WWI order | CRM-linked billing and order-level follow-up |

One opportunity can map to multiple orders. Each mapped order belongs to at most one opportunity in this case study. Opportunity amounts are stored at opportunity grain to avoid counting the same deal value more than once.

## Repository Guide

| Path | Contents |
|---|---|
| [`sql/`](sql/) | SQL Server source profiling and extraction, plus Snowflake setup, loading, mapping, and reconciliation scripts |
| [`dbt/`](dbt/) | Sources, staging models, intermediate models, marts, and data tests |
| [`documentation/`](documentation/) | Technical documentation by project phase |
| [`er-diagram/`](er-diagram/) | Entity relationships and dbt lineage |
| [`power_bi/exports/`](power_bi/exports/) | Exported dashboard previews |
| [`requirements.txt`](requirements.txt) | dbt Core and Snowflake adapter versions used for the project |

## Reproduce the Build

1. Restore the [Microsoft Wide World Importers OLTP sample database](https://github.com/microsoft/sql-server-samples/releases/tag/wide-world-importers-v1.0) in SQL Server and run the source extraction scripts.
2. Use the Snowflake scripts to create the warehouse objects, load the WWI and Salesforce CSVs, and populate the CRM mappings. When recreating CRM records in a different Salesforce practice org, use the record IDs generated by that org in the mapping.
3. Install the dependencies in `requirements.txt` and configure your own Snowflake connection in a local dbt profile.
4. From the repository root, verify the connection and build the project:

   ```bash
   dbt debug --project-dir dbt
   dbt build --project-dir dbt
   ```

## Scope

Billing status reflects whether an invoice is present in the dataset. Uninvoiced order value measures orders without an invoice at the reporting cutoff. Payment collection, accounts receivable, and revenue recognition are outside this project's scope.
