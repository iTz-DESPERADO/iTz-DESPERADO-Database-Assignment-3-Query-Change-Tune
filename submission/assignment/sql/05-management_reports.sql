-- 5.1
SELECT
    Code AS [Course Code],
    Title AS [Course Title],
    CreditHours AS [Credit Hours]
FROM academic.Courses
ORDER BY
    CreditHours DESC,
    Title ASC;

-- 5.2
SELECT Top(5) *
FROM [identity].StudentProfiles
ORDER BY NEWID();

-- 5.3
SELECT
    Id,
    FirstName,
    Email
FROM [identity].Users
WHERE DATALENGTH(Email) <> DATALENGTH(TRIM(Email));

-- 5.4
SELECT
    Id,
    FirstName,
    Email
FROM [identity].Users
WHERE Email COLLATE Latin1_General_CS_AS <> LOWER(Email);

-- 5.5
SELECT *
FROM [identity].Users
WHERE Email NOT LIKE '%@%'
OR Email LIKE '@%' 
OR Email  NOT LIKE '%@%.%'

-- 5.6
SELECT DISTINCT
    SUBSTRING(Email, CHARINDEX('@', Email) + 1, LEN(Email))
        AS [Email Provider]
FROM [identity].Users
WHERE Email LIKE '%@%'
ORDER BY [Email Provider] ASC;

-- 5.7
SELECT
    FirstName,
    LastLoginAtUtc
FROM [identity].Users
ORDER BY LastLoginAtUtc DESC;

-- 5.8
SELECT *
FROM finance.Payments
WHERE PaidAtUtc >= '2026-10-01'
  AND PaidAtUtc <  '2026-11-01';

-- 5.9
SELECT
    Id,
    InvoiceId,
    Amount,
    PaidAtUtc,
    PaidAtUtc AT TIME ZONE 'UTC'
              AT TIME ZONE 'Egypt Standard Time' AS CairoTime
FROM finance.Payments
WHERE DATEPART(
    HOUR,
    PaidAtUtc AT TIME ZONE 'UTC'
              AT TIME ZONE 'Egypt Standard Time') < 5;


 -- 5.10
SELECT *
FROM attendance.AttendanceSessions
WHERE DATENAME(WEEKDAY, SessionDate) = 'Friday' 


-- 5.11
SELECT
    Id,
    FirstName,
    PhoneNumber
FROM [identity].Users
WHERE
    (
        LEFT(PhoneNumber, 3) IN ('010', '011', '012', '015')
        AND LEN(PhoneNumber) = 11
        AND PhoneNumber NOT LIKE '%[^0-9]%'
    )
    OR
    (
        LEFT(PhoneNumber, 5) IN ('+2010', '+2011', '+2012', '+2015')
        AND LEN(PhoneNumber) = 13
        AND SUBSTRING(PhoneNumber, 2, 12) NOT LIKE '%[^0-9]%'
    );

-- 5.12
SELECT
    Id,
    FirstName,
    CASE
        WHEN PhoneNumber IS NULL THEN NULL

        WHEN LEN(PhoneNumber) <= 5
             OR (LEFT(PhoneNumber, 1) = '+'
                 AND LEN(PhoneNumber) <= 6)
        THEN REPLICATE('*', LEN(PhoneNumber))

        WHEN LEFT(PhoneNumber, 1) = '+'
        THEN CONCAT(
            LEFT(PhoneNumber, 4),
            REPLICATE('*', LEN(PhoneNumber) - 6),
            RIGHT(PhoneNumber, 2)
        )

        ELSE CONCAT(
            LEFT(PhoneNumber, 3),
            REPLICATE('*', LEN(PhoneNumber) - 5),
            RIGHT(PhoneNumber, 2)
        )
    END AS MaskedPhoneNumber
FROM [identity].Users;


-- 5.13
GO
CREATE OR ALTER FUNCTION finance.GetInvoiceRunningNumber
(
    @InvoiceNumber VARCHAR(30)
)
RETURNS BIGINT
AS
BEGIN
    DECLARE @LastDashFromEnd INT = CHARINDEX('-', REVERSE(@InvoiceNumber));

    IF @LastDashFromEnd IS NULL OR @LastDashFromEnd <= 1
        RETURN NULL;

    DECLARE @Suffix VARCHAR(30) = RIGHT(@InvoiceNumber, @LastDashFromEnd - 1);

    RETURN TRY_CAST(NULLIF(TRIM(@Suffix), '') AS BIGINT);
END;
GO

SELECT
    InvoiceNumber,
    finance.GetInvoiceRunningNumber(InvoiceNumber) AS RunningNumber
FROM finance.Invoices
ORDER BY RunningNumber;

-- 5.14
SELECT
    Title,
    CASE
        WHEN EstimatedMinutes IS NULL THEN 'Not set'
        ELSE CONCAT(
            EstimatedMinutes / 60, ' h ',
            EstimatedMinutes % 60, ' min'
        )
    END AS Duration
FROM content.Lessons;

-- 5.15
SELECT
    Id,
    Title,
    Body
FROM communication.Announcements
WHERE Title LIKE '%[0-9][%]%'
   OR Body LIKE '%[0-9][%]%';


 -- 5.16
SELECT TOP (5) WITH TIES
    InvoiceNumber,
    TotalAmount
FROM finance.Invoices
ORDER BY TotalAmount DESC;


-- 5.17
SELECT TOP (10) PERCENT
    Id,
    InvoiceId,
    Amount
FROM finance.Payments
ORDER BY Amount DESC;

-- 5.18
SELECT *
FROM delivery.Sections
WHERE Location <> 'Hall A'
   OR Location IS NULL;

-- 5.19
SELECT
    InvoiceNumber,
    TotalAmount,
    PaidAmount,
    DueAtUtc,

    TotalAmount - PaidAmount AS RemainingAmount,

    CASE
        WHEN PaidAmount = 0 THEN 'Not Paid'
        ELSE 'Partially Paid'
    END AS PaymentStatus,

    CASE
        WHEN DueAtUtc < SYSUTCDATETIME()
            THEN 'Yes'
        ELSE 'No'
    END AS IsOverdue,

    CAST(
        (PaidAmount * 100.0) / NULLIF(TotalAmount, 0)
        AS DECIMAL(10, 1)
    ) AS PaidPercent

FROM finance.Invoices

WHERE TotalAmount > PaidAmount

ORDER BY RemainingAmount DESC;

-- 5.20
SELECT *
FROM [identity].Users
ORDER BY CreatedAtUtc DESC, Id DESC
OFFSET (3 - 1) * 20 ROWS
FETCH NEXT 20 ROWS ONLY;

-- 5.21
DECLARE @LastId BIGINT = 150;

SELECT TOP (50) *
FROM operations.AuditLogs
WHERE Id > @LastId
ORDER BY id;

-- 5.22
SELECT TOP (10) *
FROM finance.Payments
ORDER BY PaidAtUtc DESC;

-- 5.23
SELECT TOP (10)
    UPPER(TRIM(Title)) AS LessonTitle,

    LEN(UPPER(TRIM(Title))) AS TitleLength,

    CASE
        WHEN MAX(EstimatedMinutes) IS NULL THEN 'Not set'
        WHEN MAX(EstimatedMinutes) <= 15 THEN 'Quick'
        WHEN MAX(EstimatedMinutes) <= 45 THEN 'Standard'
        ELSE 'Long'
    END AS DurationCategory

FROM content.Lessons

WHERE IsPublished = 1
    AND LEN(UPPER(TRIM(Title))) > 40

GROUP BY UPPER(TRIM(Title))

ORDER BY TitleLength DESC, LessonTitle ASC;


-- 5.24
SELECT TOP (12)
    CONVERT(CHAR(7), DueAtUtc, 120) AS DueMonth,
    CurrencyCode,

    CASE
        WHEN PaidAmount = 0 THEN 'Not Paid'
        ELSE 'Partially Paid'
    END AS PaymentStatus,

    COUNT(*) AS InvoiceCount,
    SUM(TotalAmount - PaidAmount) AS RemainingAmount

FROM finance.Invoices

WHERE DueAtUtc < SYSUTCDATETIME()
    AND TotalAmount > PaidAmount

GROUP BY
    CONVERT(CHAR(7), DueAtUtc, 120),
    CurrencyCode,
    CASE
        WHEN PaidAmount = 0 THEN 'Not Paid'
        ELSE 'Partially Paid'
    END

ORDER BY DueMonth DESC, CurrencyCode ASC, PaymentStatus ASC;
