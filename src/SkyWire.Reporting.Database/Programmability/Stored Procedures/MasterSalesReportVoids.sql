CREATE PROCEDURE [dbo].[MasterSalesReportVoids]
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
			SELECT d.[Name] AS VoidType, 
                   SUM(s.[Quantity] * IIF(c.[IsRefund] = 0, d.[Quantity], -d.[Quantity])) AS VoidCount,
				   SUM(s.[Amount] * s.[Quantity]) AS TotalVoids
			FROM [Report].[Sales] s 
			INNER JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
			INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
			INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
			INNER JOIN [Report].[Discounts] d ON d.[SaleId] = s.[Id]
            WHERE s.[SaleStatus] = 'Voided'
            AND s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND d.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            AND c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
			GROUP BY d.[Name]
			ORDER BY VoidType
        END
        -- When terminals are selected.
        ELSE IF([dbo].[HasValues](@TerminalIds) = 1)
        BEGIN
			SELECT d.[Name] AS VoidType, 
                   SUM(s.[Quantity] * IIF(c.[IsRefund] = 0, d.[Quantity], -d.[Quantity])) AS VoidCount,
				   SUM(s.[Amount] * s.[Quantity]) AS TotalVoids
			FROM [Report].[Sales] s 
			INNER JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
			INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
			INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
			INNER JOIN [Report].[Discounts] d ON d.[SaleId] = s.[Id]
            WHERE s.[SaleStatus] = 'Voided'
            AND s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND d.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
			GROUP BY d.[Name]
			ORDER BY VoidType
        END
        -- When users are selected.
        ELSE IF([dbo].[HasValues](@UserIds) = 1)
        BEGIN
			SELECT d.[Name] AS VoidType, 
                   SUM(s.[Quantity] * IIF(c.[IsRefund] = 0, d.[Quantity], -d.[Quantity])) AS VoidCount,
				   SUM(s.[Amount] * s.[Quantity]) AS TotalVoids
			FROM [Report].[Sales] s 
			INNER JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
			INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
			INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
			INNER JOIN [Report].[Discounts] d ON d.[SaleId] = s.[Id]
            WHERE s.[SaleStatus] = 'Voided'
            AND s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND d.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
			GROUP BY d.[Name]
			ORDER BY VoidType
        END
        -- When neither is selected.
        ELSE
        BEGIN
			SELECT d.[Name] AS VoidType, 
                   SUM(s.[Quantity] * IIF(c.[IsRefund] = 0, d.[Quantity], -d.[Quantity])) AS VoidCount,
				   SUM(s.[Amount] * s.[Quantity]) AS TotalVoids
			FROM [Report].[Sales] s 
			INNER JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
			INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
			INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
			INNER JOIN [Report].[Discounts] d ON d.[SaleId] = s.[Id]
            WHERE s.[SaleStatus] = 'Voided'
            AND s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND d.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
			GROUP BY d.[Name]
			ORDER BY VoidType
        END
    END
    ELSE
    BEGIN
		SELECT d.[Name] AS VoidType, 
               SUM(s.[Quantity] * IIF(c.[IsRefund] = 0, d.[Quantity], -d.[Quantity])) AS VoidCount,
			   SUM(s.[Amount] * s.[Quantity]) AS TotalVoids
		FROM [Report].[Sales] s 
		INNER JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
		INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
		INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
		INNER JOIN [Report].[Discounts] d ON d.[SaleId] = s.[Id]
		WHERE (c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate)
		AND (([dbo].[HasValues](@UserIds) = 0) OR s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)))
		AND (([dbo].[HasValues](@TerminalIds) = 0) OR s.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)))
		AND s.[SaleStatus] = 'Voided'
		AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
		GROUP BY d.[Name]
		ORDER BY VoidType
    END
END
GO

