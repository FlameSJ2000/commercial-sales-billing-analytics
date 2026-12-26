SELECT name, state_desc
FROM sys.databases
WHERE name = 'WideWorldImporters';

USE WideWorldImporters;
GO

SELECT 'Sales.Customers' AS table_name, COUNT(*) AS row_count
FROM Sales.Customers

UNION ALL

SELECT 'Sales.Orders', COUNT(*)
FROM Sales.Orders

UNION ALL

SELECT 'Sales.OrderLines', COUNT(*)
FROM Sales.OrderLines

UNION ALL

SELECT 'Sales.Invoices', COUNT(*)
FROM Sales.Invoices

UNION ALL

SELECT 'Sales.InvoiceLines', COUNT(*)
FROM Sales.InvoiceLines;