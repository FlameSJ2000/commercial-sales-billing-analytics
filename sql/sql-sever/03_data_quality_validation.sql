USE WideWorldImporters;
GO

-- Phase 3: Data Quality Validation
-- Step 3.1: Source Table Row Count Validation

SELECT
    'Sales.Customers' AS table_name,
    COUNT(*) AS row_count
FROM Sales.Customers

UNION ALL

SELECT
    'Sales.Orders',
    COUNT(*)
FROM Sales.Orders

UNION ALL

SELECT
    'Sales.OrderLines',
    COUNT(*)
FROM Sales.OrderLines

UNION ALL

SELECT
    'Sales.Invoices',
    COUNT(*)
FROM Sales.Invoices

UNION ALL

SELECT
    'Sales.InvoiceLines',
    COUNT(*)
FROM Sales.InvoiceLines;

-- Step 3.2: Primary Key & Duplicate Validation

SELECT
    'Sales.Customers' AS table_name,
    COUNT(*) AS total_rows,
    COUNT(CustomerID) AS non_null_keys,
    COUNT(DISTINCT CustomerID) AS unique_keys,
    COUNT(*) - COUNT(CustomerID) AS null_keys,
    COUNT(CustomerID) - COUNT(DISTINCT CustomerID) AS duplicate_keys
FROM Sales.Customers

UNION ALL

SELECT
    'Sales.Orders',
    COUNT(*),
    COUNT(OrderID),
    COUNT(DISTINCT OrderID),
    COUNT(*) - COUNT(OrderID),
    COUNT(OrderID) - COUNT(DISTINCT OrderID)
FROM Sales.Orders

UNION ALL

SELECT
    'Sales.OrderLines',
    COUNT(*),
    COUNT(OrderLineID),
    COUNT(DISTINCT OrderLineID),
    COUNT(*) - COUNT(OrderLineID),
    COUNT(OrderLineID) - COUNT(DISTINCT OrderLineID)
FROM Sales.OrderLines

UNION ALL

SELECT
    'Sales.Invoices',
    COUNT(*),
    COUNT(InvoiceID),
    COUNT(DISTINCT InvoiceID),
    COUNT(*) - COUNT(InvoiceID),
    COUNT(InvoiceID) - COUNT(DISTINCT InvoiceID)
FROM Sales.Invoices

UNION ALL

SELECT
    'Sales.InvoiceLines',
    COUNT(*),
    COUNT(InvoiceLineID),
    COUNT(DISTINCT InvoiceLineID),
    COUNT(*) - COUNT(InvoiceLineID),
    COUNT(InvoiceLineID) - COUNT(DISTINCT InvoiceLineID)
FROM Sales.InvoiceLines;

-- Step 3.3.1: Missing Values - Customers

SELECT
    COUNT(*) AS total_rows,
    COUNT(*) - COUNT(CustomerName) AS missing_customer_name,
    COUNT(*) - COUNT(BillToCustomerID) AS missing_bill_to_customer_id,
    COUNT(*) - COUNT(AccountOpenedDate) AS missing_account_opened_date
FROM Sales.Customers;

-- Step 3.3.2: Missing Values - Orders

SELECT
    COUNT(*) AS total_rows,
    COUNT(*) - COUNT(CustomerID) AS missing_customer_id,
    COUNT(*) - COUNT(OrderDate) AS missing_order_date,
    COUNT(*) - COUNT(ExpectedDeliveryDate) AS missing_expected_delivery_date,
    COUNT(*) - COUNT(BackorderOrderID) AS missing_backorder_order_id
FROM Sales.Orders;

-- Step 3.3.3: Missing Values - OrderLines

SELECT
    COUNT(*) AS total_rows,
    COUNT(*) - COUNT(OrderID) AS missing_order_id,
    COUNT(*) - COUNT(StockItemID) AS missing_stock_item_id,
    COUNT(*) - COUNT(Description) AS missing_description,
    COUNT(*) - COUNT(Quantity) AS missing_quantity,
    COUNT(*) - COUNT(UnitPrice) AS missing_unit_price,
    COUNT(*) - COUNT(TaxRate) AS missing_tax_rate,
    COUNT(*) - COUNT(PickedQuantity) AS missing_picked_quantity
FROM Sales.OrderLines;

-- Step 3.3.4: Missing Values - Invoices

SELECT
    COUNT(*) AS total_rows,
    COUNT(*) - COUNT(OrderID) AS missing_order_id,
    COUNT(*) - COUNT(CustomerID) AS missing_customer_id,
    COUNT(*) - COUNT(BillToCustomerID) AS missing_bill_to_customer_id,
    COUNT(*) - COUNT(InvoiceDate) AS missing_invoice_date,
    COUNT(*) - COUNT(IsCreditNote) AS missing_is_credit_note
FROM Sales.Invoices;

-- Step 3.3.5: Missing Values - InvoiceLines

SELECT
    COUNT(*) AS total_rows,
    COUNT(*) - COUNT(InvoiceID) AS missing_invoice_id,
    COUNT(*) - COUNT(StockItemID) AS missing_stock_item_id,
    COUNT(*) - COUNT(Description) AS missing_description,
    COUNT(*) - COUNT(Quantity) AS missing_quantity,
    COUNT(*) - COUNT(UnitPrice) AS missing_unit_price,
    COUNT(*) - COUNT(TaxRate) AS missing_tax_rate,
    COUNT(*) - COUNT(TaxAmount) AS missing_tax_amount,
    COUNT(*) - COUNT(ExtendedPrice) AS missing_extended_price,
    COUNT(*) - COUNT(LineProfit) AS missing_line_profit
FROM Sales.InvoiceLines;

-- Step 3.4.1: Referential Integrity - Sales Relationships

SELECT
    'Customers -> BillToCustomer' AS relationship_name,
    COUNT(*) AS orphan_count
FROM Sales.Customers AS c
LEFT JOIN Sales.Customers AS bc
    ON c.BillToCustomerID = bc.CustomerID
WHERE c.BillToCustomerID IS NOT NULL
    AND bc.CustomerID IS NULL

UNION ALL

SELECT
    'Orders -> Customers',
    COUNT(*)
FROM Sales.Orders AS o
LEFT JOIN Sales.Customers AS c
    ON o.CustomerID = c.CustomerID
WHERE c.CustomerID IS NULL

UNION ALL

SELECT
    'Orders -> Backorder',
    COUNT(*)
FROM Sales.Orders AS o
LEFT JOIN Sales.Orders AS bo
    ON o.BackorderOrderID = bo.OrderID
WHERE o.BackorderOrderID IS NOT NULL
    AND bo.OrderID IS NULL

UNION ALL

SELECT
    'OrderLines -> Orders',
    COUNT(*)
FROM Sales.OrderLines AS ol
LEFT JOIN Sales.Orders AS o
    ON ol.OrderID = o.OrderID
WHERE o.OrderID IS NULL

UNION ALL

SELECT
    'Invoices -> Orders',
    COUNT(*)
FROM Sales.Invoices AS i
LEFT JOIN Sales.Orders AS o
    ON i.OrderID = o.OrderID
WHERE i.OrderID IS NOT NULL
    AND o.OrderID IS NULL

UNION ALL

SELECT
    'Invoices -> Customers',
    COUNT(*)
FROM Sales.Invoices AS i
LEFT JOIN Sales.Customers AS c
    ON i.CustomerID = c.CustomerID
WHERE c.CustomerID IS NULL

UNION ALL

SELECT
    'Invoices -> BillToCustomer',
    COUNT(*)
FROM Sales.Invoices AS i
LEFT JOIN Sales.Customers AS c
    ON i.BillToCustomerID = c.CustomerID
WHERE c.CustomerID IS NULL

UNION ALL

SELECT
    'InvoiceLines -> Invoices',
    COUNT(*)
FROM Sales.InvoiceLines AS il
LEFT JOIN Sales.Invoices AS i
    ON il.InvoiceID = i.InvoiceID
WHERE i.InvoiceID IS NULL;

-- Step 3.4.2: Referential Integrity - Stock Items

SELECT
    'OrderLines -> StockItems' AS relationship_name,
    COUNT(*) AS orphan_count
FROM Sales.OrderLines AS ol
LEFT JOIN Warehouse.StockItems AS s
    ON ol.StockItemID = s.StockItemID
WHERE s.StockItemID IS NULL

UNION ALL

SELECT
    'InvoiceLines -> StockItems',
    COUNT(*)
FROM Sales.InvoiceLines AS il
LEFT JOIN Warehouse.StockItems AS s
    ON il.StockItemID = s.StockItemID
WHERE s.StockItemID IS NULL;


-- Step 3.5: Date Logic Validation

SELECT
    'Order Date Before Customer Account Date' AS validation_rule,
    COUNT(*) AS invalid_count
FROM Sales.Orders AS o
INNER JOIN Sales.Customers AS c
    ON o.CustomerID = c.CustomerID
WHERE o.OrderDate < c.AccountOpenedDate

UNION ALL

SELECT
    'Expected Delivery Date Before Order Date',
    COUNT(*)
FROM Sales.Orders
WHERE ExpectedDeliveryDate < OrderDate

UNION ALL

SELECT
    'Invoice Date Before Order Date',
    COUNT(*)
FROM Sales.Invoices AS i
INNER JOIN Sales.Orders AS o
    ON i.OrderID = o.OrderID
WHERE i.InvoiceDate < o.OrderDate;


-- Step 3.6.1: Numeric Validation - OrderLines

SELECT
    'Invalid Quantity' AS validation_rule,
    COUNT(*) AS invalid_count
FROM Sales.OrderLines
WHERE Quantity <= 0

UNION ALL

SELECT
    'Negative Unit Price',
    COUNT(*)
FROM Sales.OrderLines
WHERE UnitPrice < 0

UNION ALL

SELECT
    'Invalid Tax Rate',
    COUNT(*)
FROM Sales.OrderLines
WHERE TaxRate < 0 OR TaxRate > 100

UNION ALL

SELECT
    'Negative Picked Quantity',
    COUNT(*)
FROM Sales.OrderLines
WHERE PickedQuantity < 0

UNION ALL

SELECT
    'Picked Quantity Exceeds Order Quantity',
    COUNT(*)
FROM Sales.OrderLines
WHERE PickedQuantity > Quantity;


-- Step 3.6.2: Numeric Profiling - InvoiceLines

SELECT
    CASE
        WHEN i.IsCreditNote = 1 THEN 'Credit Note'
        ELSE 'Regular Invoice'
    END AS invoice_type,

    COUNT(*) AS total_lines,

    SUM(CASE WHEN il.Quantity = 0
        THEN 1 ELSE 0 END) AS zero_quantity,

    SUM(CASE WHEN il.Quantity < 0
        THEN 1 ELSE 0 END) AS negative_quantity,

    SUM(CASE WHEN il.UnitPrice < 0
        THEN 1 ELSE 0 END) AS negative_unit_price,

    SUM(CASE WHEN il.TaxRate < 0 OR il.TaxRate > 100
        THEN 1 ELSE 0 END) AS invalid_tax_rate,

    SUM(CASE WHEN il.TaxAmount < 0
        THEN 1 ELSE 0 END) AS negative_tax_amount,

    SUM(CASE WHEN il.ExtendedPrice < 0
        THEN 1 ELSE 0 END) AS negative_extended_price,

    SUM(CASE WHEN il.LineProfit < 0
        THEN 1 ELSE 0 END) AS negative_line_profit

FROM Sales.InvoiceLines AS il
INNER JOIN Sales.Invoices AS i
    ON il.InvoiceID = i.InvoiceID

GROUP BY i.IsCreditNote
ORDER BY i.IsCreditNote;

-- Step 3.7.1: Financial Calculation Validation

SELECT
    'Tax Amount Mismatch' AS validation_rule,
    COUNT(*) AS invalid_count
FROM Sales.InvoiceLines
WHERE ABS(
    TaxAmount - ROUND(
        Quantity * UnitPrice * TaxRate / 100.0, 2
    )
) > 0.01

UNION ALL

SELECT
    'Extended Price Mismatch',
    COUNT(*)
FROM Sales.InvoiceLines
WHERE ABS(
    ExtendedPrice - (Quantity * UnitPrice + TaxAmount)
) > 0.01;

-- Step 3.7.2: Transaction Consistency Validation

SELECT
    'Order-Invoice Customer Mismatch' AS validation_rule,
    COUNT(*) AS invalid_count
FROM Sales.Invoices AS i
INNER JOIN Sales.Orders AS o
    ON i.OrderID = o.OrderID
WHERE i.CustomerID <> o.CustomerID

UNION ALL

SELECT
    'Orders Without Order Lines',
    COUNT(*)
FROM Sales.Orders AS o
WHERE NOT EXISTS (
    SELECT 1
    FROM Sales.OrderLines AS ol
    WHERE ol.OrderID = o.OrderID
)

UNION ALL

SELECT
    'Invoices Without Invoice Lines',
    COUNT(*)
FROM Sales.Invoices AS i
WHERE NOT EXISTS (
    SELECT 1
    FROM Sales.InvoiceLines AS il
    WHERE il.InvoiceID = i.InvoiceID
);

-- Step 3.7.3: Order-to-Invoice Coverage

WITH invoice_counts AS (
    SELECT
        OrderID,
        COUNT(*) AS invoice_count
    FROM Sales.Invoices
    WHERE OrderID IS NOT NULL
    GROUP BY OrderID
)

SELECT
    COUNT(*) AS total_orders,

    SUM(CASE WHEN ic.invoice_count IS NULL
        THEN 1 ELSE 0 END) AS orders_without_invoice,

    SUM(CASE WHEN ic.invoice_count = 1
        THEN 1 ELSE 0 END) AS orders_with_one_invoice,

    SUM(CASE WHEN ic.invoice_count > 1
        THEN 1 ELSE 0 END) AS orders_with_multiple_invoices

FROM Sales.Orders AS o
LEFT JOIN invoice_counts AS ic
    ON o.OrderID = ic.OrderID;