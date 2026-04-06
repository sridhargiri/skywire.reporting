CREATE PROCEDURE [dbo].[GetReportDateRangeSummary]
    @DateRangeKey NVARCHAR(100),
    @StartDate DATETIME2,
    @EndDate DATETIME2,
    @LocalTimeZone NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Summary NVARCHAR(MAX) = 'Date Range: '
    DECLARE @LocalStartDate DATETIME2,
            @LocalEndDate DATETIME2

    SELECT @LocalStartDate = [Timezone].[UtcToLocal](@StartDate, COALESCE(@LocalTimeZone, 'UTC')),
           @LocalEndDate = [Timezone].[UtcToLocal](@EndDate, COALESCE(@LocalTimeZone, 'UTC'))

    DECLARE @IsBusinessDay BIT
    SELECT @IsBusinessDay = [dbo].[CheckBusinessDateKey](@DateRangeKey)

    IF (@DateRangeKey = 'Date Range') 
    BEGIN
        SELECT @Summary = CONCAT(@Summary, FORMAT(@LocalStartDate, 'M/d/yyyy hh:mm tt'), ' - ', FORMAT(@LocalEndDate, 'M/d/yyyy hh:mm tt'))
    END 
    ELSE IF(@IsBusinessDay = 0)
    BEGIN
        SELECT @Summary = CONCAT(@Summary, FORMAT([StartDate], 'M/d/yyyy hh:mm tt'), ' - ', FORMAT([EndDate], 'M/d/yyyy hh:mm tt'))
        FROM [dbo].[CalculateDatesFromDateRangeKey](@DateRangeKey, [Timezone].[UtcToLocal](@StartDate, COALESCE(@LocalTimeZone, 'UTC')), [Timezone].[UtcToLocal](@EndDate, COALESCE(@LocalTimeZone, 'UTC')), @LocalTimeZone)
    END
    ELSE 
    BEGIN
        SELECT @Summary = CONCAT(@Summary, FORMAT([StartDate], 'M/d/yyyy'), ' - ', FORMAT([EndDate], 'M/d/yyyy'))
        FROM [dbo].[CalculateDatesFromDateRangeKey](@DateRangeKey, @StartDate, @EndDate, @LocalTimeZone)
    END

    SELECT @Summary AS Summary
END