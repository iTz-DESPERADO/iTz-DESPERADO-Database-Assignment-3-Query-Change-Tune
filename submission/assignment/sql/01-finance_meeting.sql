DROP TABLE IF EXISTS #FINANCEREPORT;

SELECT 
       i.InvoiceNumber,
	   i.StudentId, 
	   i.TotalAmount, 
	   i.PaidAmount,
	   (i.TotalAmount - i.PaidAmount) As RemainingAmount ,
	   DATEDIFF(DAY,i.DueAtUtc , SYSDATETIMEOFFSET()) AS LateDays,
	   CASE
            WHEN DATEADD(MONTH, 2, i.DueAtUtc) < SYSDATETIMEOFFSET()
                 OR (i.TotalAmount - i.PaidAmount) > 10000
            THEN 'Urgent'

            WHEN DATEADD(MONTH, 1, i.DueAtUtc) < SYSDATETIMEOFFSET()
            THEN 'Medium'

            ELSE 'Low'
        END AS Priority

INTO #FINANCEREPORT

FROM finance.Invoices i

Where i.DueAtUtc < SYSDATETIMEOFFSET() AND TotalAmount > PaidAmount


SELECT *
FROM #FINANCEREPORT
ORDER BY
    CASE
        WHEN Priority = 'Urgent' THEN 1
        WHEN Priority = 'Medium' THEN 2
        ELSE 3
    END ASC,
    RemainingAmount DESC;