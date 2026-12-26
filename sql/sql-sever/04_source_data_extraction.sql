USE WideWorldImporters;
GO

SET NOCOUNT ON;

-- =============================================
-- Phase 4: Source Data Extraction
-- =============================================

-- Step 4.2.1: Extract Customers
SELECT
    CustomerID,
    CustomerName,
    BillToCustomerID,
    AccountOpenedDate
FROM Sales.Customers
ORDER BY CustomerID;


-- Step 4.2.2: Extract Orders
SELECT
    OrderID,
    CustomerID,
    OrderDate,
    ExpectedDeliveryDate,
    BackorderOrderID
FROM Sales.Orders
ORDER BY OrderID;


-- Step 4.2.3: Extract OrderLines
SELECT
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


-- Step 4.2.4: Extract Invoices
SELECT
    InvoiceID,
    OrderID,
    CustomerID,
    BillToCustomerID,
    InvoiceDate,
    IsCreditNote
FROM Sales.Invoices
ORDER BY InvoiceID;


-- Step 4.2.5: Extract InvoiceLines
SELECT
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

