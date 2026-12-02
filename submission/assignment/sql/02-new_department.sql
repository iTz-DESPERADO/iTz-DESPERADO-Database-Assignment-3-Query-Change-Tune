-- Task 2

-- 2.1
INSERT INTO academic.Departments
(
    Code,
    [Name],
    IsActive,
    CreatedAtUtc,
    IsDeleted
)
VALUES
(
    'DSAI',
    'Data Science & Artificial Intelligence',
    1,
    SYSUTCDATETIME(),
    0
);



-- 2.2

DECLARE @depid INT = SCOPE_IDENTITY();


DECLARE @price DECIMAL(12,2) = (
    SELECT AVG(Price)
    FROM academic.Courses
);

INSERT INTO academic.Courses
(
    DepartmentId,
    Code,
    Title,
    CreditHours,
    PassingScore,
    IsActive,
    CreatedAtUtc,
    Price
)
VALUES
(
    @depid,
    'DSAI-101',
    'Introduction to Data Analysis',
    3,
    60,
    1,
    SYSUTCDATETIME(),
    @price
);


-- 2.3
INSERT INTO delivery.AcademicTerms
(
    AcademicYear,
    TermCode,
    [Name],
    StartDate,
    EndDate,
    RegistrationStartDate,
    RegistrationEndDate,
    [Status]
)
VALUES
(
    2027,
    'SUMMER',
    'Summer 2027',
    '2027-06-15',
    '2027-08-31',
    '2027-05-01',
    '2027-06-10',
    1
);



-- 2.4
INSERT INTO communication.Announcements
(
    SectionId,
    Title,
    Body,
    PublishedAtUtc,
    CreatedByUserId,
    [Status]
)
VALUES
(
    NULL,
    'Summer 2027 Registration',
    'Summer 2027 registration opens on May 1, 2027.',
    SYSUTCDATETIME(),
    2,
    2
);


-- 2.5 
INSERT INTO [identity].[Roles]
(
    Code,
    [Name],
    [Description]
)
VALUES
(
    'TEACHING_ASSISTANT',
    'Teaching Assistant',
    'Assists instructors with teaching and academic activities.'
);