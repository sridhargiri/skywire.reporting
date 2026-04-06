CREATE PROCEDURE [dbo].[MasterSalesReportComps]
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

    -- Partitioned query.
    IF(@IsBusinessDay = 1)
    BEGIN
        -- When terminals and users are selected.
        IF([dbo].[HasValues](@TerminalIds) = 1 AND [dbo].[HasValues](@UserIds) = 1)
        BEGIN
            SELECT d.[Name] AS CompType,
                   SUM(s.[Quantity] * IIF(c.[IsRefund] = 0, d.[Quantity], -d.[Quantity])) AS CompCount,
                   SUM(s.[Amount] * s.[Quantity]) AS TotalComps
            FROM [Report].[Sales] s
            INNER JOIN [Report].[Checks] c ON c.[Id] = s.[CheckId]
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            INNER JOIN [Report].[Orders] o ON o.[Id] = c.[OrderId]
            INNER JOIN [Report].[Discounts] d ON d.[SaleId] = s.[Id]
            WHERE s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND d.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
            AND s.[SaleStatus] = 'Comped'
            AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            AND s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
			GROUP BY d.[Name]
			ORDER BY CompType
        END
        -- When terminals are selected.
        ELSE IF([dbo].[HasValues](@TerminalIds) = 1)
        BEGIN
            SELECT d.[Name] AS CompType,
                   SUM(s.[Quantity] * IIF(c.[IsRefund] = 0, d.[Quantity], -d.[Quantity])) AS CompCount,
                   SUM(s.[Amount] * s.[Quantity]) AS TotalComps
            FROM [Report].[Sales] s
            INNER JOIN [Report].[Checks] c ON c.[Id] = s.[CheckId]
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            INNER JOIN [Report].[Orders] o ON o.[Id] = c.[OrderId]
            INNER JOIN [Report].[Discounts] d ON d.[SaleId] = s.[Id]
            WHERE s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND d.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
            AND s.[SaleStatus] = 'Comped'
            AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
			GROUP BY d.[Name]
			ORDER BY CompType
        END
        -- When users are selected.
        ELSE IF([dbo].[HasValues](@UserIds) = 1)
        BEGIN
            SELECT d.[Name] AS CompType,
                   SUM(s.[Quantity] * IIF(c.[IsRefund] = 0, d.[Quantity], -d.[Quantity])) AS CompCount,
                   SUM(s.[Amount] * s.[Quantity]) AS TotalComps
            FROM [Report].[Sales] s
            INNER JOIN [Report].[Checks] c ON c.[Id] = s.[CheckId]
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            INNER JOIN [Report].[Orders] o ON o.[Id] = c.[OrderId]
            INNER JOIN [Report].[Discounts] d ON d.[SaleId] = s.[Id]
            WHERE s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND d.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
            AND s.[SaleStatus] = 'Comped'
            AND s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
			GROUP BY d.[Name]
			ORDER BY CompType
        END
        -- When neither are selected.
        ELSE
        BEGIN
            SELECT d.[Name] AS CompType,
                   SUM(s.[Quantity] * IIF(c.[IsRefund] = 0, d.[Quantity], -d.[Quantity])) AS CompCount,
                   SUM(s.[Amount] * s.[Quantity]) AS TotalComps
            FROM [Report].[Sales] s
            INNER JOIN [Report].[Checks] c ON c.[Id] = s.[CheckId]
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            INNER JOIN [Report].[Orders] o ON o.[Id] = c.[OrderId]
            INNER JOIN [Report].[Discounts] d ON d.[SaleId] = s.[Id]
            WHERE s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND d.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
            AND s.[SaleStatus] = 'Comped'
			GROUP BY d.[Name]
			ORDER BY CompType
        END
    END

    -- Non partitioned query.
    ELSE
    BEGIN
		SELECT d.[Name] AS CompType, 
               SUM(s.[Quantity] * IIF(c.[IsRefund] = 0, d.[Quantity], -d.[Quantity])) AS CompCount,
               SUM(s.[Amount] * s.[Quantity]) AS TotalComps
		FROM [Report].[Sales] s 
			INNER JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
			INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
			INNER JOIN [Report].[Discounts] d ON d.[SaleId] = s.[Id]
		WHERE (c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate)
			AND (([dbo].[HasValues](@UserIds) = 0) OR s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)))
			AND (([dbo].[HasValues](@TerminalIds) = 0) OR s.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)))
			AND s.[SaleStatus] = 'Comped'
			AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
		GROUP BY d.[Name]
		ORDER BY CompType
    END
END
GO

