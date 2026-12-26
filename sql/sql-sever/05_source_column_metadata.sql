-- Phase 5: Snowflake Setup and Data Loading
-- Step 5.5.1: Verify extracted source column metadata

USE WideWorldImporters;

SELECT
    TABLE_NAME,
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    NUMERIC_PRECISION,
    NUMERIC_SCALE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'Sales'
AND (
    (TABLE_NAME = 'Customers'
        AND COLUMN_NAME IN (
            'CustomerID', 'CustomerName',
            'BillToCustomerID', 'AccountOpenedDate'
        ))
    OR
    (TABLE_NAME = 'Orders'
        AND COLUMN_NAME IN (
            'OrderID', 'CustomerID', 'OrderDate',
            'ExpectedDeliveryDate', 'BackorderOrderID'
        ))
    OR
    (TABLE_NAME = 'OrderLines'
        AND COLUMN_NAME IN (
            'OrderLineID', 'OrderID', 'StockItemID',
            'Description', 'Quantity', 'UnitPrice',
            'TaxRate', 'PickedQuantity'
        ))
    OR
    (TABLE_NAME = 'Invoices'
        AND COLUMN_NAME IN (
            'InvoiceID', 'OrderID', 'CustomerID',
            'BillToCustomerID', 'InvoiceDate', 'IsCreditNote'
        ))
    OR
    (TABLE_NAME = 'InvoiceLines'
        AND COLUMN_NAME IN (
            'InvoiceLineID', 'InvoiceID', 'StockItemID',
            'Description', 'Quantity', 'UnitPrice',
            'TaxRate', 'TaxAmount', 'ExtendedPrice',
            'LineProfit'
        ))
)
ORDER BY TABLE_NAME, ORDINAL_POSITION;