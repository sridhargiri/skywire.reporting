CREATE FUNCTION [dbo].[CalculateDatesFromDateRangeKey] 
(    
    @DateRangeKey VARCHAR(50),
    @StartDate DATETIME2,
    @EndDate DATETIME2,
    @TimeZone NVARCHAR(50)
)
RETURNS TABLE
AS
RETURN 
(
    SELECT 
        StartDate = CAST(CASE UPPER(@DateRangeKey)
            WHEN 'TODAY' THEN DATEADD(DAY, DATEDIFF(DAY, 0,  GETDATE()), 0)
            WHEN 'YESTERDAY' THEN DATEADD(DAY, -1, DATEADD(DAY, DATEDIFF(DAY, 0,  GETDATE()), 0))
            WHEN 'THIS WEEK' THEN DATEADD(DAY, -1, DATEADD(WEEK, DATEDIFF(WEEK, 0, DATEADD(DAY, DATEDIFF(DAY, 0,  GETDATE()), 0)), 0))
            WHEN 'LAST WEEK' THEN DATEADD(DAY, -1, DATEADD(WEEK, DATEDIFF(WEEK, 0, DATEADD(DAY, DATEDIFF(DAY, 0,  GETDATE()), 0)) - 1, 0))
            WHEN 'THIS MONTH' THEN DATEADD(DAY, 1, EOMONTH(DATEADD(DAY, DATEDIFF(DAY, 0,  GETDATE()), 0), -1))
            WHEN 'LAST MONTH' THEN DATEADD(DAY, 1, EOMONTH(DATEADD(DAY, DATEDIFF(DAY, 0,  GETDATE()), 0), -2))
            WHEN 'THIS YEAR' THEN DATEADD(YEAR, DATEDIFF(YEAR, 0, DATEADD(DAY, DATEDIFF(DAY, 0,  GETDATE()), 0)), 0)
            WHEN 'LAST YEAR' THEN DATEADD(YEAR, DATEDIFF(YEAR, 0, DATEADD(DAY, DATEDIFF(DAY, 0,  GETDATE()), 0)) - 1, 0)
            WHEN 'BUSINESS DAYS' THEN DATEADD(DAY, DATEDIFF(DAY, 0, @StartDate), 0)
            WHEN 'DATE RANGE' THEN [Timezone].[UtcToLocal](@StartDate, @TimeZone)
            /**
             * Artificially increment EndDate by 1 day, then decrement back at very end.
             * PreviousActualStartDate = CurrentDate + NumberOfMinutesBetweenTodayAndStartDate % NumberOfMinutesBetweenStartDateAndEndDate - NumberOfMinutesBetweenStartDateAndEndDate
             * CurrentActualStartDate = CurrentDate + NumberOfMinutesBetweenTodayAndStartDate % NumberOfMinutesBetweenStartDateAndEndDate
             */
            WHEN 'PREVIOUS ROLLING BUSINESS PERIOD' 
            THEN DATEADD(MINUTE, DATEDIFF(MINUTE, DATEADD(DAY, DATEDIFF(DAY, 0, GETDATE()), 0), DATEADD(DAY, DATEDIFF(DAY, 0, [Timezone].[UtcToLocal](@StartDate, @TimeZone)), 0)) % 
                 IIF(DATEDIFF(MINUTE, DATEADD(DAY, DATEDIFF(DAY, 0, [Timezone].[UtcToLocal](@StartDate, @TimeZone)), 0), DATEADD(DAY, DATEDIFF(DAY, 0, DATEADD(DAY, 1, [Timezone].[UtcToLocal](@EndDate, @TimeZone))), 0)) = 0, 1, DATEDIFF(MINUTE, DATEADD(DAY, DATEDIFF(DAY, 0, [Timezone].[UtcToLocal](@StartDate, @TimeZone)), 0), DATEADD(DAY, DATEDIFF(DAY, 0,  DATEADD(DAY, 1, [Timezone].[UtcToLocal](@EndDate, @TimeZone))), 0))) - 
                 DATEDIFF(MINUTE, DATEADD(DAY, DATEDIFF(DAY, 0, [Timezone].[UtcToLocal](@StartDate, @TimeZone)), 0), DATEADD(DAY, DATEDIFF(DAY, 0,  DATEADD(DAY, 1, [Timezone].[UtcToLocal](@EndDate, @TimeZone))), 0)), 
                 DATEADD(DAY, DATEDIFF(DAY, 0, GETDATE()), 0))
            WHEN 'CURRENT ROLLING BUSINESS PERIOD' 
            THEN DATEADD(MINUTE, DATEDIFF(MINUTE, DATEADD(DAY, DATEDIFF(DAY, 0, GETDATE()), 0), DATEADD(DAY, DATEDIFF(DAY, 0, [Timezone].[UtcToLocal](@StartDate, @TimeZone)), 0)) % 
                 IIF(DATEDIFF(MINUTE, DATEADD(DAY, DATEDIFF(DAY, 0, [Timezone].[UtcToLocal](@StartDate, @TimeZone)), 0), DATEADD(DAY, DATEDIFF(DAY, 0, DATEADD(DAY, 1, [Timezone].[UtcToLocal](@EndDate, @TimeZone))), 0)) = 0, 1, DATEDIFF(MINUTE, DATEADD(DAY, DATEDIFF(DAY, 0, [Timezone].[UtcToLocal](@StartDate, @TimeZone)), 0), DATEADD(DAY, DATEDIFF(DAY, 0, DATEADD(DAY, 1, [Timezone].[UtcToLocal](@EndDate, @TimeZone))), 0))), 
                 DATEADD(DAY, DATEDIFF(DAY, 0, GETDATE()), 0))
            WHEN 'PREVIOUS ROLLING DATE RANGE' 
            THEN DATEADD(MINUTE, DATEDIFF(MINUTE, GETUTCDATE(), @StartDate) % 
                 IIF(DATEDIFF(MINUTE, @StartDate, @EndDate) = 0, 1, DATEDIFF(MINUTE, @StartDate, @EndDate)) - 
                 DATEDIFF(MINUTE, @StartDate, @EndDate), 
                 DATEADD(MINUTE, DATEDIFF(MINUTE, 0, GETUTCDATE()), 0))
            WHEN 'CURRENT ROLLING DATE RANGE' 
            THEN DATEADD(MINUTE, DATEDIFF(MINUTE, GETUTCDATE(), @StartDate) % 
                 IIF(DATEDIFF(MINUTE, @StartDate, @EndDate) = 0, 1, DATEDIFF(MINUTE, @StartDate, @EndDate)), 
                 DATEADD(MINUTE, DATEDIFF(MINUTE, 0, GETUTCDATE()), 0))
            END AS DATETIME2),
        EndDate = CAST(CASE UPPER(@DateRangeKey)
            WHEN 'TODAY' THEN DATEADD(DAY, DATEDIFF(DAY, 0,  GETDATE()), 0)
            WHEN 'YESTERDAY' THEN DATEADD(DAY, -1, DATEADD(DAY, DATEDIFF(DAY, 0,  GETDATE()), 0))
            WHEN 'THIS WEEK' THEN DATEADD(DAY,  5, DATEADD(WEEK, DATEDIFF(WEEK, 0, DATEADD(DAY, DATEDIFF(DAY, 0,  GETDATE()), 0)), 0))
            WHEN 'LAST WEEK' THEN DATEADD(DAY,  5, DATEADD(WEEK, DATEDIFF(WEEK, 0, DATEADD(DAY, DATEDIFF(DAY, 0,  GETDATE()), 0)) - 1, 0))
            WHEN 'THIS MONTH' THEN EOMONTH(DATEADD(DAY, DATEDIFF(DAY, 0,  GETDATE()), 0))
            WHEN 'LAST MONTH' THEN EOMONTH(DATEADD(DAY, DATEDIFF(DAY, 0,  GETDATE()), 0), -1)
            WHEN 'THIS YEAR' THEN DATEADD (DAY, -1, DATEADD(YEAR, DATEDIFF(YEAR, 0, DATEADD(DAY, DATEDIFF(DAY, 0,  GETDATE()), 0)) +1, 0))
            WHEN 'LAST YEAR' THEN DATEADD(DAY, -1, DATEADD(YEAR, DATEDIFF(YEAR, 0, DATEADD(DAY, DATEDIFF(DAY, 0,  GETDATE()), 0)), 0))
            WHEN 'BUSINESS DAYS' THEN DATEADD(DAY, DATEDIFF(DAY, 0, @EndDate), 0)
            WHEN 'DATE RANGE' THEN [Timezone].[UtcToLocal](DATEADD(NANOSECOND, -100, @EndDate), @TimeZone)
            /**
             * EndDate = NumberOfMinutesBetweenStartDateAndEndDate + ActualStartDate
             */
			WHEN 'PREVIOUS ROLLING BUSINESS PERIOD' 
            THEN DATEADD(DAY, -1,
                 DATEADD(MINUTE, DATEDIFF(MINUTE, DATEADD(DAY, DATEDIFF(DAY, 0, [Timezone].[UtcToLocal](@StartDate, @TimeZone)), 0), DATEADD(DAY, DATEDIFF(DAY, 0, DATEADD(DAY, 1, [Timezone].[UtcToLocal](@EndDate, @TimeZone))), 0)), DATEADD(MINUTE, DATEDIFF(MINUTE, DATEADD(DAY, DATEDIFF(DAY, 0, GETDATE()), 0), DATEADD(DAY, DATEDIFF(DAY, 0, [Timezone].[UtcToLocal](@StartDate, @TimeZone)), 0)) % 
                 IIF(DATEDIFF(MINUTE, DATEADD(DAY, DATEDIFF(DAY, 0, [Timezone].[UtcToLocal](@StartDate, @TimeZone)), 0), DATEADD(DAY, DATEDIFF(DAY, 0, DATEADD(DAY, 1, [Timezone].[UtcToLocal](@EndDate, @TimeZone))), 0)) = 0, 1, DATEDIFF(MINUTE, DATEADD(DAY, DATEDIFF(DAY, 0, [Timezone].[UtcToLocal](@StartDate, @TimeZone)), 0), DATEADD(DAY, DATEDIFF(DAY, 0, DATEADD(DAY, 1, [Timezone].[UtcToLocal](@EndDate, @TimeZone))), 0))) - 
                 DATEDIFF(MINUTE, DATEADD(DAY, DATEDIFF(DAY, 0, [Timezone].[UtcToLocal](@StartDate, @TimeZone)), 0), DATEADD(DAY, DATEDIFF(DAY, 0, DATEADD(DAY, 1, [Timezone].[UtcToLocal](@EndDate, @TimeZone))), 0)),
                 DATEADD(DAY, DATEDIFF(DAY, 0, GETDATE()), 0))))
            WHEN 'CURRENT ROLLING BUSINESS PERIOD' 
            THEN DATEADD(DAY, -1,
				 DATEADD(MINUTE, DATEDIFF(MINUTE, DATEADD(DAY, DATEDIFF(DAY, 0, [Timezone].[UtcToLocal](@StartDate, @TimeZone)), 0), DATEADD(DAY, DATEDIFF(DAY, 0, DATEADD(DAY, 1, [Timezone].[UtcToLocal](@EndDate, @TimeZone))), 0)), DATEADD(MINUTE, DATEDIFF(MINUTE, DATEADD(DAY, DATEDIFF(DAY, 0, GETDATE()), 0), DATEADD(DAY, DATEDIFF(DAY, 0, [Timezone].[UtcToLocal](@StartDate, @TimeZone)), 0)) % 
                 IIF(DATEDIFF(MINUTE, DATEADD(DAY, DATEDIFF(DAY, 0, [Timezone].[UtcToLocal](@StartDate, @TimeZone)), 0), DATEADD(DAY, DATEDIFF(DAY, 0, DATEADD(DAY, 1, [Timezone].[UtcToLocal](@EndDate, @TimeZone))), 0)) = 0, 1, DATEDIFF(MINUTE, DATEADD(DAY, DATEDIFF(DAY, 0, [Timezone].[UtcToLocal](@StartDate, @TimeZone)), 0), DATEADD(DAY, DATEDIFF(DAY, 0, DATEADD(DAY, 1, [Timezone].[UtcToLocal](@EndDate, @TimeZone))), 0))),
                 DATEADD(DAY, DATEDIFF(DAY, 0, GETDATE()), 0))))
            WHEN 'PREVIOUS ROLLING DATE RANGE' 
            THEN DATEADD(NANOSECOND, -100, CONVERT(DATETIME2, DATEADD(MINUTE, DATEDIFF(MINUTE, @StartDate, @EndDate), DATEADD(MINUTE, DATEDIFF(MINUTE, GETUTCDATE(), @StartDate) % 
                 IIF(DATEDIFF(MINUTE, @StartDate, @EndDate) = 0, 1, DATEDIFF(MINUTE, @StartDate, @EndDate)) - 
                 DATEDIFF(MINUTE, @StartDate, @EndDate), 
                 DATEADD(MINUTE, DATEDIFF(MINUTE, 0, GETUTCDATE()), 0)))))
            WHEN 'CURRENT ROLLING DATE RANGE' 
            THEN DATEADD(NANOSECOND, -100, CONVERT(DATETIME2, DATEADD(MINUTE, DATEDIFF(MINUTE, @StartDate, @EndDate), DATEADD(MINUTE, DATEDIFF(MINUTE, GETUTCDATE(), @StartDate) % 
                 IIF(DATEDIFF(MINUTE, @StartDate, @EndDate) = 0, 1, DATEDIFF(MINUTE, @StartDate, @EndDate)), 
                 DATEADD(MINUTE, DATEDIFF(MINUTE, 0, GETUTCDATE()), 0)))))
            END AS DATETIME2)
)
GO