USE WideWorldImporters;
GO

-- Step 2.1: Explore source table metadata

SELECT
    TABLE_NAME,
    ORDINAL_POSITION,
    COLUMN_NAME,
    DATA_TYPE,
    CHARACTER_MAXIMUM_LENGTH,
    NUMERIC_PRECISION,
    NUMERIC_SCALE,
    IS_NULLABLE
FROM INFORMATION_SCHEMA.COLUMNS
WHERE TABLE_SCHEMA = 'Sales'
    AND TABLE_NAME IN (
        'Customers',
        'Orders',
        'OrderLines',
        'Invoices',
        'InvoiceLines'
    )
ORDER BY
    TABLE_NAME,
    ORDINAL_POSITION;


-- Step 2.2.1: Identify primary keys

SELECT
    tc.TABLE_NAME,
    kcu.COLUMN_NAME,
    tc.CONSTRAINT_NAME
FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS AS tc
INNER JOIN INFORMATION_SCHEMA.KEY_COLUMN_USAGE AS kcu
    ON tc.CONSTRAINT_SCHEMA = kcu.CONSTRAINT_SCHEMA
    AND tc.CONSTRAINT_NAME = kcu.CONSTRAINT_NAME
    AND tc.TABLE_NAME = kcu.TABLE_NAME
WHERE tc.CONSTRAINT_TYPE = 'PRIMARY KEY'
    AND tc.TABLE_SCHEMA = 'Sales'
    AND tc.TABLE_NAME IN (
        'Customers',
        'Orders',
        'OrderLines',
        'Invoices',
        'InvoiceLines'
    )
ORDER BY
    tc.TABLE_NAME,
    kcu.ORDINAL_POSITION;

    -- Step 2.2.2: Identify foreign key relationships

SELECT
    fk.name AS foreign_key_name,
    OBJECT_NAME(fkc.parent_object_id) AS source_table,
    COL_NAME(
        fkc.parent_object_id,
        fkc.parent_column_id
    ) AS source_column,
    OBJECT_NAME(fkc.referenced_object_id) AS referenced_table,
    COL_NAME(
        fkc.referenced_object_id,
        fkc.referenced_column_id
    ) AS referenced_column,
    fk.is_disabled,
    fk.is_not_trusted
FROM sys.foreign_keys AS fk
INNER JOIN sys.foreign_key_columns AS fkc
    ON fk.object_id = fkc.constraint_object_id
WHERE OBJECT_SCHEMA_NAME(fkc.parent_object_id) = 'Sales'
    AND OBJECT_SCHEMA_NAME(fkc.referenced_object_id) = 'Sales'
    AND OBJECT_NAME(fkc.parent_object_id) IN (
        'Customers', 'Orders', 'OrderLines',
        'Invoices', 'InvoiceLines'
    )
    AND OBJECT_NAME(fkc.referenced_object_id) IN (
        'Customers', 'Orders', 'OrderLines',
        'Invoices', 'InvoiceLines'
    )
ORDER BY source_table, foreign_key_name;

-- Step 2.3: Explore sample records

-- Customers
SELECT TOP (5)
    CustomerID,
    CustomerName,
    BillToCustomerID,
    AccountOpenedDate
FROM Sales.Customers
ORDER BY CustomerID;


-- Orders
SELECT TOP (5)
    OrderID,
    CustomerID,
    OrderDate,
    ExpectedDeliveryDate,
    BackorderOrderID
FROM Sales.Orders
ORDER BY OrderID;


-- OrderLines
SELECT TOP (5)
    OrderLineID,
    OrderID,
    StockItemID,
    Description,
    Quantity,
    UnitPrice,
    TaxRate,
    PickedQuantity
FROM Sales.OrderLines
ORDER BY OrderLineID;


-- Invoices
SELECT TOP (5)
    InvoiceID,
    OrderID,
    CustomerID,
    BillToCustomerID,
    InvoiceDate,
    IsCreditNote
FROM Sales.Invoices
ORDER BY InvoiceID;


-- InvoiceLines
SELECT TOP (5)
    InvoiceLineID,
    InvoiceID,
    StockItemID,
    Description,
    Quantity,
    UnitPrice,
    TaxRate,
    TaxAmount,
    ExtendedPrice,
    LineProfit
FROM Sales.InvoiceLines
ORDER BY InvoiceLineID;

-- Step 2.4: Check source date coverage

SELECT
    'Customer Account Date' AS date_type,
    MIN(AccountOpenedDate) AS start_date,
    MAX(AccountOpenedDate) AS end_date
FROM Sales.Customers

UNION ALL

SELECT
    'Order Date',
    MIN(OrderDate),
    MAX(OrderDate)
FROM Sales.Orders

UNION ALL

SELECT
    'Expected Delivery Date',
    MIN(ExpectedDeliveryDate),
    MAX(ExpectedDeliveryDate)
FROM Sales.Orders

UNION ALL

SELECT
    'Invoice Date',
    MIN(InvoiceDate),
    MAX(InvoiceDate)
FROM Sales.Invoices;