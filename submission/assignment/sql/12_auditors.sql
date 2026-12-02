-- Task 12


SET XACT_ABORT ON;

BEGIN TRY
    BEGIN TRANSACTION;

    -- 12.1
    IF OBJECT_ID(N'academic.CoursePassingScoreHistory', N'U') IS NULL
    BEGIN
        CREATE TABLE academic.CoursePassingScoreHistory
        (
            CourseId INT NOT NULL,
            OldPassingScore DECIMAL(5,2) NOT NULL,
            NewPassingScore DECIMAL(5,2) NOT NULL,
            ChangedAtUtc DATETIME2(7) NOT NULL,
            ChangedBy SYSNAME NOT NULL
        );
    END;

    UPDATE academic.Courses
    SET PassingScore = 70
    OUTPUT
        inserted.Id,
        deleted.PassingScore,
        inserted.PassingScore,
        SYSUTCDATETIME(),
        ORIGINAL_LOGIN()
    INTO academic.CoursePassingScoreHistory
        (CourseId, OldPassingScore, NewPassingScore, ChangedAtUtc, ChangedBy)
    WHERE DepartmentId = (
        SELECT Id
        FROM academic.Departments
        WHERE Code = 'DSAI'
    )
      AND PassingScore <> 70;

    -- 12.2
    IF OBJECT_ID(N'communication.AnnouncementsArchive', N'U') IS NULL
    BEGIN
        CREATE TABLE communication.AnnouncementsArchive
        (
            Id BIGINT NOT NULL PRIMARY KEY,
            SectionId BIGINT NULL,
            Title NVARCHAR(200) NOT NULL,
            Body NVARCHAR(MAX) NOT NULL,
            PublishedAtUtc DATETIME2(0) NULL,
            ExpiresAtUtc DATETIME2(0) NULL,
            CreatedByUserId BIGINT NOT NULL,
            CreatedAtUtc DATETIME2(0) NOT NULL,
            UpdatedAtUtc DATETIME2(0) NULL,
            Status TINYINT NOT NULL
        );
    END;

    DELETE FROM communication.Announcements
    OUTPUT
        deleted.Id,
        deleted.SectionId,
        deleted.Title,
        deleted.Body,
        deleted.PublishedAtUtc,
        deleted.ExpiresAtUtc,
        deleted.CreatedByUserId,
        deleted.CreatedAtUtc,
        deleted.UpdatedAtUtc,
        deleted.Status
    INTO communication.AnnouncementsArchive
        (Id, SectionId, Title, Body, PublishedAtUtc, ExpiresAtUtc,
         CreatedByUserId, CreatedAtUtc, UpdatedAtUtc, Status)
    WHERE ExpiresAtUtc < DATEADD(MONTH, -6, SYSUTCDATETIME());

    COMMIT TRANSACTION;
END TRY
BEGIN CATCH
    IF XACT_STATE() <> 0
        ROLLBACK TRANSACTION;

    THROW;
END CATCH;
