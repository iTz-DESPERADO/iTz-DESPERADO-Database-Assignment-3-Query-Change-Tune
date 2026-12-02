-- Task 8

-- 1. Create the table and insert one million rows
SET XACT_ABORT ON;

IF OBJECT_ID(N'dbo.Task08ChargeSamples', N'U') IS NULL
BEGIN
    BEGIN TRANSACTION;

    CREATE TABLE dbo.Task08ChargeSamples
    (
        ChargeId INT IDENTITY(1,1) PRIMARY KEY,
        BatchCode SMALLINT NOT NULL,
        ChargeValue DECIMAL(12,2) NOT NULL,
        ProcessedOn DATE NOT NULL,
        ReviewFlag TINYINT NULL
    );

    ;WITH Numbers AS
    (
        SELECT 1 AS N
        UNION ALL
        SELECT N + 1
        FROM Numbers
        WHERE N < 1000000
    )
    INSERT INTO dbo.Task08ChargeSamples (BatchCode, ChargeValue, ProcessedOn)
    SELECT N % 80 + 1,
           (N % 20000) / 10.0,
           DATEADD(DAY, N % 365, CONVERT(DATE, '20250101'))
    FROM Numbers
    OPTION (MAXRECURSION 0);

    CREATE STATISTICS ST_ChargeSamples_ReviewFlag
        ON dbo.Task08ChargeSamples (ReviewFlag) WITH FULLSCAN;

    COMMIT TRANSACTION;
END;
GO

-- 2. Record statistics for one matching row then change the data
UPDATE dbo.Task08ChargeSamples
SET ReviewFlag = NULL
WHERE ReviewFlag IS NOT NULL;

UPDATE dbo.Task08ChargeSamples
SET ReviewFlag = 1
WHERE ChargeId = 1;

UPDATE STATISTICS dbo.Task08ChargeSamples ST_ChargeSamples_ReviewFlag
WITH FULLSCAN, NORECOMPUTE;

UPDATE dbo.Task08ChargeSamples
SET ReviewFlag = 1
WHERE ChargeId BETWEEN 2 AND 300000;
GO

-- Before: Sort Spill

SELECT ChargeId, BatchCode, ChargeValue, ProcessedOn
FROM dbo.Task08ChargeSamples
WHERE ReviewFlag = 1
ORDER BY ChargeValue DESC
OPTION (RECOMPILE);
GO

-- 3. Refresh the statistics

UPDATE STATISTICS dbo.Task08ChargeSamples ST_ChargeSamples_ReviewFlag
WITH FULLSCAN;
GO

-- 4. Run the same query after the fix

SELECT ChargeId, BatchCode, ChargeValue, ProcessedOn
FROM dbo.Task08ChargeSamples
WHERE ReviewFlag = 1
ORDER BY ChargeValue DESC
OPTION (RECOMPILE);
