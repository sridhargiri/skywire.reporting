CREATE PROCEDURE [dbo].[MasterSalesReportTaxes]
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

    CREATE TABLE #FilteredSales 
    (
        [SaleId] UNIQUEIDENTIFIER NOT NULL,
        [CheckId] UNIQUEIDENTIFIER NOT NULL,
        [GrossSales] DECIMAL(18,2) NOT NULL,
        [NetSales] DECIMAL (18, 2) NOT NULL
    )

    -- Partitioned query.
    IF(@IsBusinessDay = 1)
    BEGIN
        -- When terminals and users are selected.
        IF([dbo].[HasValues](@TerminalIds) = 1 AND [dbo].[HasValues](@UserIds) = 1)
        BEGIN
			INSERT INTO #FilteredSales
			SELECT DISTINCT s.[Id], s.[CheckId], s.[GrossSales], s.NetSales
			FROM [Report].[Sales] s 
            INNER JOIN [Report].[Checks] c ON c.[Id] = s.[CheckId]
			INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
			WHERE s.[SaleStatus] = 'None'
            AND s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            AND c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
        END
        -- When terminals are selected.
        ELSE IF([dbo].[HasValues](@TerminalIds) = 1)
        BEGIN
			INSERT INTO #FilteredSales
			SELECT DISTINCT s.[Id], s.[CheckId], s.[GrossSales], s.NetSales
			FROM [Report].[Sales] s 
            INNER JOIN [Report].[Checks] c ON c.[Id] = s.[CheckId]
			INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
			WHERE s.[SaleStatus] = 'None'
            AND s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
        END

        -- When users are selected.
        ELSE IF([dbo].[HasValues](@UserIds) = 1)
        BEGIN
			INSERT INTO #FilteredSales
			SELECT DISTINCT s.[Id], s.[CheckId], s.[GrossSales], s.NetSales
			FROM [Report].[Sales] s 
            INNER JOIN [Report].[Checks] c ON c.[Id] = s.[CheckId]
			INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
			WHERE s.[SaleStatus] = 'None'
            AND s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
        END
        ELSE
        BEGIN
			INSERT INTO #FilteredSales
			SELECT DISTINCT s.[Id], s.[CheckId], s.[GrossSales], s.NetSales
			FROM [Report].[Sales] s 
            INNER JOIN [Report].[Checks] c ON c.[Id] = s.[CheckId]
			INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
			WHERE s.[SaleStatus] = 'None'
            AND s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
        END
    END
    ELSE
    BEGIN
		INSERT INTO #FilteredSales
		SELECT DISTINCT s.[Id], s.[CheckId], s.[GrossSales], s.NetSales
		FROM [Report].[Sales] s 
		INNER JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
		INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
		WHERE s.[SaleStatus] = 'None'
		AND (c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate)
		AND (([dbo].[HasValues](@UserIds) = 0) OR s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)))
		AND (([dbo].[HasValues](@TerminalIds) = 0) OR s.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)))
		AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
	END

    -- Combine all taxes together
    SELECT
        TaxType,
        TaxRate,
        DollarAmount,
        SUM(TaxCollected) AS TaxCollected
    FROM (
        -- Get taxes on sales as well as service charge taxes that are at the sale level
        SELECT 
            IIF(t.[SourceType] = 'ServiceCharge', t.[Name] + ' Tax', t.[Name]) AS TaxType, 
            IIF(t.[IsPercentage] = 1, t.[Rate], 0) AS TaxRate, 
            IIF(t.[IsPercentage] = 1, 0, ABS(t.[Amount])) AS DollarAmount,
            SUM(t.[Amount] * t.[Quantity]) AS TaxCollected
        FROM [Report].[Taxes] t
        INNER JOIN #FilteredSales s ON t.[SaleId] = s.[SaleId]
        WHERE t.[Amount] != 0.00
        GROUP BY 
            IIF(t.[SourceType] = 'ServiceCharge', t.[Name] + ' Tax', t.[Name]), 
            IIF(t.[IsPercentage] = 1, t.[Rate], 0), 
            IIF(t.[IsPercentage] = 1, 0, ABS(t.[Amount]))
        
        -- Include check level service charge taxes (which don't exist in taxes table since they have no sale relationship)
        UNION ALL
        SELECT
            sc.[Name] + ' Tax' AS TaxType,
            sc.[TaxRate] AS TaxRate,
            0 AS DollarAmount,
            (sc.[TaxAmount] * sc.[Quantity]) AS TaxCollected
        FROM (SELECT DISTINCT [CheckId] FROM #FilteredSales) c
        INNER JOIN [Report].[ServiceCharges] sc ON sc.[CheckId] = c.[CheckId]
        WHERE sc.[SaleId] IS NULL
    ) AS combined_taxes
    GROUP BY TaxType, TaxRate, DollarAmount
	ORDER BY TaxType
END
GO

