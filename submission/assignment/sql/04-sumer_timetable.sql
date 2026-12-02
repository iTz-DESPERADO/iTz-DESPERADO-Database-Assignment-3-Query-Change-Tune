-- Task 4

DECLARE @NewTermId INT;
DECLARE @NewStartDate DATE;
DECLARE @OldTermId INT;

SELECT
    @NewTermId = Id,
    @NewStartDate = StartDate
FROM delivery.AcademicTerms
WHERE AcademicYear = 2027
    AND TermCode = 'SUMMER';

SELECT TOP 1
    @OldTermId = Id
FROM delivery.AcademicTerms
WHERE StartDate < @NewStartDate
ORDER BY StartDate DESC, Id DESC;



INSERT INTO delivery.Sections
(
    CourseId,
    TermId,
    SectionCode,
    Capacity,
    [Location],
    CreatedAtUtc,
    DeliveryMode,
    [Status]
)
SELECT
    CourseId,
    @NewTermId,
    SectionCode,
    Capacity,
    [Location],
    SYSUTCDATETIME(),
    DeliveryMode,
    1
FROM delivery.Sections
WHERE TermId = @OldTermId;


SELECT *
FROM delivery.Sections
WHERE TermId = @NewTermId;