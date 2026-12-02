-- Task 13


IF OBJECT_ID(N'academic.WebsiteCourseCatalog', N'U') IS NULL
BEGIN
    CREATE TABLE academic.WebsiteCourseCatalog
    (
        CourseId INT NOT NULL PRIMARY KEY,
        Code VARCHAR(30) NOT NULL,
        Title NVARCHAR(200) NOT NULL,
        CreditHours DECIMAL(4,2) NOT NULL,
        IsVisible BIT NOT NULL
    );
END;
GO

CREATE OR ALTER PROCEDURE academic.SyncWebsiteCourseCatalog
AS
BEGIN
    MERGE academic.WebsiteCourseCatalog WITH (HOLDLOCK) AS target
    USING
    (
        SELECT Id, Code, Title, CreditHours
        FROM academic.Courses
        WHERE IsActive = 1
    ) AS source
    ON target.CourseId = source.Id
    WHEN MATCHED AND
    (
        target.IsVisible = 0
        OR CONVERT(VARBINARY(30), target.Code) <> CONVERT(VARBINARY(30), source.Code)
        OR CONVERT(VARBINARY(400), target.Title) <> CONVERT(VARBINARY(400), source.Title)
        OR target.CreditHours <> source.CreditHours
    )
        THEN UPDATE SET
            Code = source.Code,
            Title = source.Title,
            CreditHours = source.CreditHours,
            IsVisible = 1
    WHEN NOT MATCHED BY TARGET
        THEN INSERT (CourseId, Code, Title, CreditHours, IsVisible)
             VALUES (source.Id, source.Code, source.Title, source.CreditHours, 1)
    WHEN NOT MATCHED BY SOURCE AND target.IsVisible = 1
        THEN UPDATE SET IsVisible = 0
    OUTPUT
        $action AS ChangeAction,
        inserted.CourseId,
        inserted.Code,
        inserted.Title,
        inserted.CreditHours,
        inserted.IsVisible;
END;
GO

PRINT 'Run 1 - Initial sync';
EXEC academic.SyncWebsiteCourseCatalog;

DECLARE @RenamedCourseId INT = (
    SELECT MIN(Id) FROM academic.Courses WHERE IsActive = 1
);
DECLARE @DeactivatedCourseId INT = (
    SELECT MIN(Id)
    FROM academic.Courses
    WHERE IsActive = 1 AND Id > @RenamedCourseId
);

IF @DeactivatedCourseId IS NULL
    THROW 50000, 'The demo needs two active courses.', 1;

SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;
    SAVE TRANSACTION WebsiteSyncDemo;

    UPDATE academic.Courses
    SET Title = CASE
        WHEN Title = N'Website sync demo title' THEN N'Website sync demo title updated'
        ELSE N'Website sync demo title'
    END
    WHERE Id = @RenamedCourseId;

    UPDATE academic.Courses
    SET IsActive = 0
    WHERE Id = @DeactivatedCourseId;

    PRINT 'Run 2 - Rename and deactivate';
    EXEC academic.SyncWebsiteCourseCatalog;

    PRINT 'Run 3 - No further changes';
    EXEC academic.SyncWebsiteCourseCatalog;

    ROLLBACK TRANSACTION WebsiteSyncDemo;
    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
