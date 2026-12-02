-- Task 7


IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'[identity].Users')
      AND name = N'IX_Users_Email'
)
    CREATE INDEX IX_Users_Email ON [identity].Users (Email)
        INCLUDE (FirstName, LastName);

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'[identity].Users')
      AND name = N'IX_Users_LastName'
)
    CREATE INDEX IX_Users_LastName ON [identity].Users (LastName)
        INCLUDE (FirstName, Email);

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'[identity].Users')
      AND name = N'IX_Users_CreatedAtUtc'
)
    CREATE INDEX IX_Users_CreatedAtUtc ON [identity].Users (CreatedAtUtc)
        INCLUDE (Email);

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'finance.Payments')
      AND name = N'IX_Payments_PaidAtUtc'
)
    CREATE INDEX IX_Payments_PaidAtUtc ON finance.Payments (PaidAtUtc)
        INCLUDE (InvoiceId, Amount);

IF NOT EXISTS (
    SELECT 1
    FROM sys.indexes
    WHERE object_id = OBJECT_ID(N'finance.Invoices')
      AND name = N'IX_Invoices_Number'
)
    CREATE INDEX IX_Invoices_Number ON finance.Invoices (InvoiceNumber);
GO

SET STATISTICS IO ON;

-- 7.1

PRINT '7.1 before';
SELECT Id, Email
FROM [identity].Users
WHERE YEAR(CreatedAtUtc) = 2026
  AND MONTH(CreatedAtUtc) = 3;

PRINT '7.1 after';
SELECT Id, Email
FROM [identity].Users
WHERE CreatedAtUtc >= '20260301'
  AND CreatedAtUtc < '20260401';

-- 7.2

PRINT '7.2 before';
SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE DATEDIFF(DAY, PaidAtUtc, SYSUTCDATETIME()) <= 30;

PRINT '7.2 after';
SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE PaidAtUtc >= DATEADD(DAY, -30, CAST(SYSUTCDATETIME() AS date));

-- 7.3

PRINT '7.3 before';
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE LEFT(LastName, 3) = N'Abd';

PRINT '7.3 after';
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE LastName LIKE N'Abd%';

-- 7.4

PRINT '7.4 before';
SELECT *
FROM operations.AuditLogs
WHERE Id + 1 = 50001;

PRINT '7.4 after';
SELECT *
FROM operations.AuditLogs
WHERE Id = 50000;

-- 7.5

PRINT '7.5 before';
SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber = N'LAB-INV-2026-000001';

PRINT '7.5 after';
SELECT Id, TotalAmount, PaidAmount
FROM finance.Invoices
WHERE InvoiceNumber = 'LAB-INV-2026-000001';

-- 7.6

SET STATISTICS IO OFF;

DECLARE @Email NVARCHAR(320);

SELECT TOP (1) @Email = Email
FROM [identity].Users
ORDER BY Id;

SET STATISTICS IO ON;

PRINT '7.6 before';
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE UPPER(Email) = UPPER(@Email);

PRINT '7.6 after';
SELECT Id, FirstName, LastName
FROM [identity].Users
WHERE Email = @Email;

-- 7.7

DECLARE @LastName NVARCHAR(100) = N'Hassan';

PRINT '7.7 before';
SELECT Id, FirstName, Email
FROM [identity].Users
WHERE @LastName IS NULL OR LastName = @LastName;

PRINT '7.7 after';
SELECT Id, FirstName, Email
FROM [identity].Users
WHERE @LastName IS NULL OR LastName = @LastName
OPTION (RECOMPILE);

-- 7.8 Additional example

PRINT '7.8 before';
SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE ISNULL(PaidAtUtc, '19000101') >= '20261101';

PRINT '7.8 after';
SELECT Id, InvoiceId, Amount
FROM finance.Payments
WHERE PaidAtUtc >= '20261101';

SET STATISTICS IO OFF;
