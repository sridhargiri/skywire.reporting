CREATE PROCEDURE [dbo].[MasterSalesReportServiceCharges]
    @OrganizationId NVARCHAR(128),
    @OrganizationTier INT,
    @DateRangeKey NVARCHAR(100),
    @StartDate DATETIME2,
    @EndDate DATETIME2,
    @SiteIds NVARCHAR(MAX),
    @RevenueCenterIds NVARCHAR(MAX),
    @UserIds NVARCHAR(MAX),
    @TerminalIds NVARCHAR(MAX),
    @LocalTimeZone NVARCHAR(50),
    @OrderTypes NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    -- Get the @OrderType string 
    DECLARE @OrderTypeString NVARCHAR(MAX) = ''
    SELECT @OrderTypeString = [dbo].[GetOrderTypeString](@OrderTypes)


   -- Determine if the a custom date range is being used.
    DECLARE @IsBusinessDay BIT = 0;
    SELECT @IsBusinessDay = [dbo].[CheckBusinessDateKey](@DateRangeKey)

    -- Populate all revenue centers based off organziation tier and selected values.
    DECLARE @ParsedRevenueCenters TABLE ([ObjectId] NVARCHAR(128))
    INSERT INTO @ParsedRevenueCenters
    SELECT [ObjectId]
    FROM [dbo].[GetRevenueCenters](@OrganizationTier, @OrganizationId, @RevenueCenterIds, @SiteIds)

    -- Get start and end dates from selection.
    SELECT @StartDate = [StartDate], @EndDate = [EndDate] 
    FROM [dbo].[CalculateDatesFromDateRangeKey](@DateRangeKey, @StartDate, @EndDate, @LocalTimeZone)

    IF(@IsBusinessDay = 1)
    BEGIN
      -- When terminals and users are selected.
        IF([dbo].[HasValues](@TerminalIds) = 1 AND [dbo].[HasValues](@UserIds) = 1)
        BEGIN
            SELECT sc.[Name] AS ServiceChargeType, 
                IIF(sc.[IsPercentage] = 1, sc.[Rate], 0) AS ServiceChargeRate, 
                IIF(sc.[IsPercentage] = 1, 0, ABS(sc.[Amount])) AS Fee, 
                SUM(sc.[Amount] * sc.[Quantity]) AS ServiceChargesCollected
            FROM [Report].[ServiceCharges] sc
                LEFT OUTER JOIN [Report].[Sales] s ON sc.[SaleId] = s.[Id]
                INNER JOIN [Report].[Checks] c ON sc.[CheckId] = c.[Id]
                INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
                INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
            WHERE (s.[SaleStatus] IS NULL OR s.[SaleStatus] = 'None')
                AND (s.[BusinessDate] IS NULL OR s.[BusinessDate] BETWEEN @StartDate AND @EndDate)
                AND sc.[BusinessDate] BETWEEN @StartDate AND @EndDate
                AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
                AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
                AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
                AND c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
                AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
            GROUP BY sc.[Name], IIF(sc.[IsPercentage] = 1, sc.[Rate], 0), IIF(sc.[IsPercentage] = 1, 0, ABS(sc.[Amount]))
            ORDER BY sc.[Name]
        END
        -- When terminals are selected.
        ELSE IF([dbo].[HasValues](@TerminalIds) = 1)
        BEGIN
            SELECT sc.[Name] AS ServiceChargeType, 
                IIF(sc.[IsPercentage] = 1, sc.[Rate], 0) AS ServiceChargeRate, 
                IIF(sc.[IsPercentage] = 1, 0, ABS(sc.[Amount])) AS Fee, 
                SUM(sc.[Amount] * sc.[Quantity]) AS ServiceChargesCollected
            FROM [Report].[ServiceCharges] sc
                LEFT OUTER JOIN [Report].[Sales] s ON sc.[SaleId] = s.[Id]
                INNER JOIN [Report].[Checks] c ON sc.[CheckId] = c.[Id]
                INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
                INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
            WHERE (s.[SaleStatus] IS NULL OR s.[SaleStatus] = 'None')
                AND (s.[BusinessDate] IS NULL OR s.[BusinessDate] BETWEEN @StartDate AND @EndDate)
                AND sc.[BusinessDate] BETWEEN @StartDate AND @EndDate
                AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
                AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
                AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
                AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
            GROUP BY sc.[Name], IIF(sc.[IsPercentage] = 1, sc.[Rate], 0), IIF(sc.[IsPercentage] = 1, 0, ABS(sc.[Amount]))
            ORDER BY sc.[Name]
        END
        ELSE IF([dbo].[HasValues](@UserIds) = 1)
        BEGIN
            SELECT sc.[Name] AS ServiceChargeType, 
                IIF(sc.[IsPercentage] = 1, sc.[Rate], 0) AS ServiceChargeRate, 
                IIF(sc.[IsPercentage] = 1, 0, ABS(sc.[Amount])) AS Fee, 
                SUM(sc.[Amount] * sc.[Quantity]) AS ServiceChargesCollected
            FROM [Report].[ServiceCharges] sc
                LEFT OUTER JOIN [Report].[Sales] s ON sc.[SaleId] = s.[Id]
                INNER JOIN [Report].[Checks] c ON sc.[CheckId] = c.[Id]
                INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
                INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
            WHERE (s.[SaleStatus] IS NULL OR s.[SaleStatus] = 'None')
                AND (s.[BusinessDate] IS NULL OR s.[BusinessDate] BETWEEN @StartDate AND @EndDate)
                AND sc.[BusinessDate] BETWEEN @StartDate AND @EndDate
                AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
                AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
                AND c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
                AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
            GROUP BY sc.[Name], IIF(sc.[IsPercentage] = 1, sc.[Rate], 0), IIF(sc.[IsPercentage] = 1, 0, ABS(sc.[Amount]))
            ORDER BY sc.[Name]
        END
        ELSE
        BEGIN
            SELECT sc.[Name] AS ServiceChargeType, 
                IIF(sc.[IsPercentage] = 1, sc.[Rate], 0) AS ServiceChargeRate, 
                IIF(sc.[IsPercentage] = 1, 0, ABS(sc.[Amount])) AS Fee, 
                SUM(sc.[Amount] * sc.[Quantity]) AS ServiceChargesCollected
            FROM [Report].[ServiceCharges] sc
                LEFT OUTER JOIN [Report].[Sales] s ON sc.[SaleId] = s.[Id]
                INNER JOIN [Report].[Checks] c ON sc.[CheckId] = c.[Id]
                INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
                INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
            WHERE (s.[SaleStatus] IS NULL OR s.[SaleStatus] = 'None')
                AND (s.[BusinessDate] IS NULL OR s.[BusinessDate] BETWEEN @StartDate AND @EndDate)
                AND sc.[BusinessDate] BETWEEN @StartDate AND @EndDate
                AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
                AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
                AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
            GROUP BY sc.[Name], IIF(sc.[IsPercentage] = 1, sc.[Rate], 0), IIF(sc.[IsPercentage] = 1, 0, ABS(sc.[Amount]))
            ORDER BY sc.[Name]
        END
    END
    ELSE
    BEGIN
        SELECT sc.[Name] AS ServiceChargeType, 
            IIF(sc.[IsPercentage] = 1, sc.[Rate], 0) AS ServiceChargeRate, 
            IIF(sc.[IsPercentage] = 1, 0, ABS(sc.[Amount])) AS Fee, 
            SUM(sc.[Amount] * sc.[Quantity]) AS ServiceChargesCollected
        FROM [Report].[ServiceCharges] sc
            LEFT OUTER JOIN [Report].[Sales] s ON sc.[SaleId] = s.[Id]
            INNER JOIN [Report].[Checks] c ON sc.[CheckId] = c.[Id]
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
        WHERE (s.[SaleStatus] IS NULL OR s.[SaleStatus] = 'None')
            AND (c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate)
            AND (([dbo].[HasValues](@UserIds) = 0) OR sc.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)))
            AND (([dbo].[HasValues](@TerminalIds) = 0) OR sc.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)))
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
        GROUP BY sc.[Name], IIF(sc.[IsPercentage] = 1, sc.[Rate], 0), IIF(sc.[IsPercentage] = 1, 0, ABS(sc.[Amount]))
        ORDER BY sc.[Name]
    END
END
GO

