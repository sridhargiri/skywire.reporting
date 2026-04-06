CREATE PROCEDURE [dbo].[MasterSalesReportSalesByRevenueType]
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
        [Amount] DECIMAL(18, 2) NOT NULL,
        [Quantity] DECIMAL(18, 2) NOT NULL,
        [Count] INT NOT NULL,
        [RevenueTypeName] NVARCHAR(128) NOT NULL,
        [SaleStatus] NVARCHAR(50) NOT NULL,
        [GrossSales] DECIMAL(18, 2) NOT NULL,
        [NetSales] DECIMAL(18, 2) NOT NULL,
        [Discounts] DECIMAL(18,2) NULL,
        [SplitGroupId] UNIQUEIDENTIFIER NULL
    )
    
    -- Partitioned query.
    IF(@IsBusinessDay = 1)
    BEGIN
          -- When terminals and users are selected.
        IF([dbo].[HasValues](@TerminalIds) = 1 AND [dbo].[HasValues](@UserIds) = 1)
        BEGIN
            INSERT INTO #FilteredSales
            SELECT s.[Id], 
                   s.[CheckId], 
                   s.[Amount], 
                   s.[Quantity],
                   IIF(s.[SaleStatus] != 'Voided', IIF(o.[ChildOrderObjectId] IS NOT NULL AND o.[ParentOrderObjectId] IS NOT NULL, -s.[Quantity], s.[Quantity]), 0),
                   s.[RevenueTypeName], 
                   s.[SaleStatus], 
                   s.[GrossSales], 
                   s.[NetSales], 
                   COALESCE(d.[Discounts], 0),
                   s.[SplitGroupId]
            FROM [Report].[Sales] s
            INNER JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
            INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            LEFT OUTER JOIN 
            (
                SELECT [SaleId], SUM([Amount] * [Quantity]) AS Discounts
                FROM [Report].[Discounts]
                WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate
                GROUP BY [SaleId]
            ) d ON s.[Id] = d.[SaleId]
            WHERE s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
            AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            AND s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
        END
        -- When terminals are selected.
        ELSE IF([dbo].[HasValues](@TerminalIds) = 1)
        BEGIN
            INSERT INTO #FilteredSales
            SELECT s.[Id], 
                   s.[CheckId], 
                   s.[Amount], 
                   s.[Quantity],
                   IIF(s.[SaleStatus] != 'Voided', IIF(o.[ChildOrderObjectId] IS NOT NULL AND o.[ParentOrderObjectId] IS NOT NULL, -s.[Quantity], s.[Quantity]), 0),
                   s.[RevenueTypeName], 
                   s.[SaleStatus], 
                   s.[GrossSales], 
                   s.[NetSales], 
                   COALESCE(d.[Discounts], 0),
                   s.[SplitGroupId]
            FROM [Report].[Sales] s
            INNER JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
            INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            LEFT OUTER JOIN 
            (
                SELECT [SaleId], SUM([Amount] * [Quantity]) AS Discounts
                FROM [Report].[Discounts]
                WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate
                GROUP BY [SaleId]
            ) d ON s.[Id] = d.[SaleId]
            WHERE s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
            AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
        END
        -- When users are selected
        ELSE IF([dbo].[HasValues](@UserIds) = 1)
        BEGIN
            INSERT INTO #FilteredSales
            SELECT s.[Id], 
                   s.[CheckId], 
                   s.[Amount], 
                   s.[Quantity],
                   IIF(s.[SaleStatus] != 'Voided', IIF(o.[ChildOrderObjectId] IS NOT NULL AND o.[ParentOrderObjectId] IS NOT NULL, -s.[Quantity], s.[Quantity]), 0),
                   s.[RevenueTypeName], 
                   s.[SaleStatus], 
                   s.[GrossSales], 
                   s.[NetSales], 
                   COALESCE(d.[Discounts], 0),
                   s.[SplitGroupId]
            FROM [Report].[Sales] s
            INNER JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
            INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            LEFT OUTER JOIN 
            (
                SELECT [SaleId], SUM([Amount] * [Quantity]) AS Discounts
                FROM [Report].[Discounts]
                WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate
                GROUP BY [SaleId]
            ) d ON s.[Id] = d.[SaleId]
            WHERE s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
            AND s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
        END
        ELSE
        BEGIN
            INSERT INTO #FilteredSales
            SELECT s.[Id], 
                   s.[CheckId], 
                   s.[Amount], 
                   s.[Quantity],
                   IIF(s.[SaleStatus] != 'Voided', IIF(o.[ChildOrderObjectId] IS NOT NULL AND o.[ParentOrderObjectId] IS NOT NULL, -s.[Quantity], s.[Quantity]), 0),
                   s.[RevenueTypeName], 
                   s.[SaleStatus], 
                   s.[GrossSales], 
                   s.[NetSales], 
                   COALESCE(d.[Discounts], 0),
                    s.[SplitGroupId]
            FROM [Report].[Sales] s
            INNER JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
            INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            LEFT OUTER JOIN 
            (
                SELECT [SaleId], SUM([Amount] * [Quantity]) AS Discounts
                FROM [Report].[Discounts]
                WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate
                GROUP BY [SaleId]
            ) d ON s.[Id] = d.[SaleId]
            WHERE s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
        END
    END
    -- Non partitioned query.
    ELSE
    BEGIN
        INSERT INTO #FilteredSales
            SELECT 
                s.[Id], 
                s.[CheckId], 
                s.[Amount], 
                s.[Quantity],
                IIF(s.[SaleStatus] != 'Voided', IIF(o.[ChildOrderObjectId] IS NOT NULL AND o.[ParentOrderObjectId] IS NOT NULL, -s.[Quantity], s.[Quantity]), 0),
                s.[RevenueTypeName], 
                s.[SaleStatus], 
                s.[GrossSales], 
                s.[NetSales], 
                COALESCE(d.[Discounts], 0),
                s.[SplitGroupId]
            FROM [Report].[Sales] s
                    INNER JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
                    INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
                    INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
                    LEFT OUTER JOIN (
                        SELECT [SaleId], SUM([Amount] * [Quantity]) AS Discounts
                        FROM [Report].[Discounts]
                        GROUP BY [SaleId]
                    ) d ON s.[Id] = d.[SaleId]
            WHERE (c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate)
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
            AND (([dbo].[HasValues](@UserIds) = 0) OR s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)))
            AND (([dbo].[HasValues](@TerminalIds) = 0) OR o.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)))
    END

    DECLARE @CheckCount INT
    IF(@IsBusinessDay = 1)
    BEGIN
        SELECT @CheckCount = SUM([Count])
        FROM [Report].[Checks]
        WHERE [Id] IN (SELECT DISTINCT([CheckId]) FROM #FilteredSales)
        AND [BusinessDate] BETWEEN @StartDate AND @EndDate
    END
    ELSE
    BEGIN
        SELECT @CheckCount = SUM([Count])
        FROM [Report].[Checks]
        WHERE [Id] IN (SELECT DISTINCT([CheckId]) FROM #FilteredSales)
    END

    SELECT COALESCE(a.[RevenueTypeName], 'None') AS RevenueTypeName, 
        COALESCE(f.[GrossSales], 0) AS GrossSales, 
        COALESCE(b.[Voids], 0) AS Voids, 
        COALESCE(c.[Comps], 0) AS Comps, 
        COALESCE(d.[Discounts], 0) AS Discounts, 
        COALESCE(a.[SaleCount], 0) AS SaleCount, 
        COALESCE(a.[NetSalesNoTax], 0) AS NetSalesNoTax, 
        COALESCE(e.[AvgTicket], 0) AS AvgTicket
    FROM (
        SELECT SUM([Count]) AS SaleCount,
            SUM([NetSales]) AS NetSalesNoTax,
            [RevenueTypeName]
        FROM (
            -- NOTE: Split sales will always have a combined quantity of 1 so Count is ignored in these cases
            SELECT IIF([SplitGroupId] IS NULL, SUM([Count]), 1) AS Count, SUM([NetSales]) AS NetSales, [RevenueTypeName]
            FROM #FilteredSales
            GROUP BY [RevenueTypeName], [SplitGroupId]
        ) as fs
        GROUP BY [RevenueTypeName]
    ) a
    LEFT OUTER JOIN (
        SELECT SUM([Amount] * [Quantity]) AS Voids, [RevenueTypeName]
        FROM #FilteredSales
        WHERE [SaleStatus] = 'Voided'
        GROUP BY [RevenueTypeName]
    ) b ON a.[RevenueTypeName] = b.[RevenueTypeName]
    LEFT OUTER JOIN (
        SELECT SUM([GrossSales]) AS Comps, [RevenueTypeName]
        FROM #FilteredSales
        WHERE [SaleStatus] = 'Comped'
        GROUP BY [RevenueTypeName]
    ) c ON a.[RevenueTypeName] = c.[RevenueTypeName]
    LEFT OUTER JOIN (
        SELECT SUM([Discounts]) AS Discounts, [RevenueTypeName]
        FROM #FilteredSales
        WHERE [SaleStatus] = 'None' 
        GROUP BY [RevenueTypeName]
    ) d ON a.[RevenueTypeName] = d.[RevenueTypeName]
    LEFT OUTER JOIN (
        SELECT SUM([AvgTicket]) AS AvgTicket, [RevenueTypeName]
        FROM (
            SELECT IIF([NetSales] <> 0 AND @CheckCount <> 0, 
                [NetSales]/@CheckCount, 
                0) AS AvgTicket, 
                [RevenueTypeName]
            FROM #FilteredSales
            ) ZeroHandled
        GROUP BY [RevenueTypeName]
    ) e ON a.[RevenueTypeName] = e.[RevenueTypeName]
    LEFT OUTER JOIN (
        SELECT SUM([GrossSales]) AS GrossSales, [RevenueTypeName]
        FROM (
            SELECT IIF([SaleStatus] <> 'Voided', 
                [GrossSales], 
                0) AS GrossSales, [RevenueTypeName]
            FROM #FilteredSales
            ) ZeroHandled
        GROUP BY [RevenueTypeName]
    ) f ON a.[RevenueTypeName] = f.[RevenueTypeName]
    ORDER BY RevenueTypeName

END
GO