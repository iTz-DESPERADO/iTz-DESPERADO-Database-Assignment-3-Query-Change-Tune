-- Task 3


-- 3.1

CREATE SEQUENCE finance.InvoiceNumberSequence
    AS BIGINT
    START WITH 1
    INCREMENT BY 1
    NO CYCLE;




-- 3.2

DECLARE @NextNumber BIGINT = 
    NEXT VALUE FOR finance.InvoiceNumberSequence;

DECLARE @InvoiceNumber VARCHAR(30) = CONCAT(
    'LAB-INV-',
    YEAR(SYSUTCDATETIME()),
    '-',
    FORMAT(@NextNumber, '000000')
);

INSERT INTO finance.Invoices
    (InvoiceNumber, StudentId, TermId, CurrencyCode,
     IssuedAtUtc, DueAtUtc, TotalAmount, PaidAmount,
     CreatedAtUtc, Status)
VALUES
    (
       @InvoiceNumber,
       84939,
        5,
        'EGP',
        GETUTCDATE(),
        DATEADD(DAY, 30, GETUTCDATE()),
        4500,
        0,
        GETUTCDATE(),
        2
    );


-- 3.3
BEGIN TRANSACTION;

SELECT NEXT VALUE FOR finance.InvoiceNumberSequence
    AS NumberBeforeRollback;

ROLLBACK TRANSACTION;

SELECT NEXT VALUE FOR finance.InvoiceNumberSequence
    AS NumberAfterRollback;
