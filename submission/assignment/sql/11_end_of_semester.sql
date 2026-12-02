-- Task 11


SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    -- 11.1
    UPDATE academic.Courses
    SET PassingScore = 65
    WHERE DepartmentId = (
        SELECT Id
        FROM academic.Departments
        WHERE Code = 'DSAI'
    )
      AND PassingScore <> 65;

    -- 11.2
    ;WITH CompletedGrades AS
    (
        SELECT
            FinalGrade,
            CASE
                WHEN FinalScore >= 90 THEN 'A'
                WHEN FinalScore >= 80 THEN 'B'
                WHEN FinalScore >= 70 THEN 'C'
                WHEN FinalScore >= 60 THEN 'D'
                ELSE 'F'
            END AS CalculatedGrade
        FROM delivery.Enrollments
        WHERE EnrollmentStatusId = (
            SELECT Id
            FROM ref.EnrollmentStatuses
            WHERE Code = 'COMPLETED'
        )
          AND FinalScore IS NOT NULL
    )
    UPDATE CompletedGrades
    SET FinalGrade = CalculatedGrade
    WHERE FinalGrade IS NULL
       OR CONVERT(VARBINARY(5), FinalGrade) <> CONVERT(VARBINARY(5), CalculatedGrade);

    -- 11.3
    DECLARE @TeachingAssistantRoleId SMALLINT = (
        SELECT Id
        FROM [identity].Roles
        WHERE Code = 'TEACHING_ASSISTANT'
    );

    DELETE FROM [identity].UserRoles
    WHERE RoleId = @TeachingAssistantRoleId;

    DELETE FROM [identity].Roles
    WHERE Id = @TeachingAssistantRoleId;

    -- 11.4
    CREATE TABLE finance.Task11PaymentStaging
    (
        InvoiceId BIGINT NOT NULL,
        Amount DECIMAL(12,2) NOT NULL,
        PaidAtUtc DATETIME2(0) NULL
    );

    INSERT INTO finance.Task11PaymentStaging (InvoiceId, Amount, PaidAtUtc)
    SELECT TOP (3) InvoiceId, Amount, PaidAtUtc
    FROM finance.Payments
    ORDER BY Id;

    SELECT COUNT(*) AS LoadedPayments
    FROM finance.Task11PaymentStaging;

    TRUNCATE TABLE finance.Task11PaymentStaging;

    SELECT COUNT(*) AS RemainingPayments
    FROM finance.Task11PaymentStaging;

    -- 11.5
    DROP TABLE IF EXISTS finance.Task11PaymentStaging;
    DROP TABLE IF EXISTS dbo.Task08ChargeSamples;
    DROP TABLE IF EXISTS #FINANCEREPORT;

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
