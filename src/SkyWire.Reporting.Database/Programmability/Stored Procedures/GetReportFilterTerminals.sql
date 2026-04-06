CREATE PROCEDURE [dbo].[GetReportFilterTerminals]
    @OrganizationTier INT,
    @OrganizationId NVARCHAR(128),
    @DateRangeKey NVARCHAR(100),
    @StartDate DATETIME2,
    @EndDate DATETIME2,
    @SiteIds NVARCHAR(MAX),
    @RevenueCenterIds NVARCHAR(MAX),
    @LocalTimeZone NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    IF([dbo].[HasValues](@RevenueCenterIds) = 0 AND
	   @OrganizationTier != 3)
	BEGIN
		RETURN
	END

    DECLARE @UseBusinessDay BIT = 0
	SELECT @UseBusinessDay = [dbo].[CheckBusinessDateKey](@DateRangeKey)

    SELECT @StartDate = [StartDate], @EndDate = [EndDate] 
    FROM [dbo].[CalculateDatesFromDateRangeKey](@DateRangeKey, @StartDate, @EndDate, @LocalTimeZone)

    CREATE TABLE #Terminals
    (
        [ObjectId] NVARCHAR(128),
        [Name] NVARCHAR(128)
    )
    CREATE INDEX IX_ObjectId ON #Terminals([ObjectId])
    CREATE INDEX IX_Name ON #Terminals([Name])

    --- Enterprise Tier
    IF (@OrganizationTier = 1) 
    BEGIN
        IF(@UseBusinessDay = 1)
        BEGIN
            INSERT INTO #Terminals ([ObjectId], [Name])
                SELECT DISTINCT [TerminalObjectId], [TerminalName]
                FROM [Report].[Checks]
                WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))

            INSERT INTO #Terminals ([ObjectId], [Name])
                SELECT DISTINCT [TerminalObjectId], [TerminalName]
                FROM [Report].[Payments]
                WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
        END
        ELSE 
        BEGIN
            INSERT INTO #Terminals ([ObjectId], [Name])
                SELECT DISTINCT [TerminalObjectId], [TerminalName]
                FROM [Report].[Checks]
                WHERE [ClosedDateTime] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))

            INSERT INTO #Terminals ([ObjectId], [Name])
                SELECT DISTINCT [TerminalObjectId], [TerminalName]
                FROM [Report].[Payments]
                WHERE [CreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
        END
    END

    --- Site Tier
    ELSE IF (@OrganizationTier = 2)
    BEGIN
        IF(@UseBusinessDay = 1)
        BEGIN
            INSERT INTO #Terminals ([ObjectId], [Name])
                SELECT DISTINCT [TerminalObjectId], [TerminalName]
                FROM [Report].[Checks]
                WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))

            INSERT INTO #Terminals ([ObjectId], [Name])
                SELECT DISTINCT [TerminalObjectId], [TerminalName]
                FROM [Report].[Payments]
                WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
        END
        ELSE 
        BEGIN
            INSERT INTO #Terminals ([ObjectId], [Name])
                SELECT DISTINCT [TerminalObjectId], [TerminalName]
                FROM [Report].[Checks]
                WHERE [ClosedDateTime] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))

            INSERT INTO #Terminals ([ObjectId], [Name])
                SELECT DISTINCT [TerminalObjectId], [TerminalName]
                FROM [Report].[Payments]
                WHERE [CreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
        END
    END

    --- Revenue Center Tier
    ELSE IF (@OrganizationTier = 3)
    BEGIN
        IF(@UseBusinessDay = 1)
        BEGIN
            INSERT INTO #Terminals ([ObjectId], [Name])
                SELECT DISTINCT [TerminalObjectId], [TerminalName]
                FROM [Report].[Checks]
                WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] = @OrganizationId

            INSERT INTO #Terminals ([ObjectId], [Name])
                SELECT DISTINCT [TerminalObjectId], [TerminalName]
                FROM [Report].[Payments]
                WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] = @OrganizationId
        END
        ELSE
        BEGIN
            INSERT INTO #Terminals ([ObjectId], [Name])
                SELECT DISTINCT [TerminalObjectId], [TerminalName]
                FROM [Report].[Checks]
                WHERE [ClosedDateTime] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] = @OrganizationId

            INSERT INTO #Terminals ([ObjectId], [Name])
                SELECT DISTINCT [TerminalObjectId], [TerminalName]
                FROM [Report].[Payments]
                WHERE [CreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] = @OrganizationId
        END
    END

    SELECT DISTINCT [ObjectId] AS ValueMember, [Name] AS DisplayMember
    FROM #Terminals
    ORDER BY [Name]
END
