CREATE PROCEDURE [dbo].[SalesMixReport]
    @OrganizationId NVARCHAR(128),
    @OrganizationTier INT,
    @DateRangeKey NVARCHAR(100),
    @StartDate DATETIME2,
    @EndDate DATETIME2,
    @SiteIds NVARCHAR(MAX),
    @RevenueCenterIds NVARCHAR(MAX),
    @UserIds NVARCHAR(MAX),
    @TerminalIds NVARCHAR(MAX),
    @GroupBy NVARCHAR(MAX),
    @LocalTimeZone NVARCHAR(50),
    @OrderTypes NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Unknown CHAR(7) = 'Unknown'
    DECLARE @IsBusinessDay BIT = 0;
    DECLARE @FilteredSalesSql NVARCHAR(MAX),
            @OrganizationTierSql NVARCHAR(MAX)

    -- Get the @OrderType string 
    DECLARE @OrderTypeString NVARCHAR(MAX) = ''
    SELECT @OrderTypeString = [dbo].[GetOrderTypeString](@OrderTypes)

    -- Determine if a custom date range is being used.
    SELECT @IsBusinessDay = [dbo].[CheckBusinessDateKey](@DateRangeKey)

    -- Populate all revenue centers based off organization tier and selected values.
    DECLARE @ParsedRevenueCenters TABLE ([ObjectId] NVARCHAR(128))
    INSERT INTO @ParsedRevenueCenters
    SELECT [ObjectId]
    FROM [dbo].[GetRevenueCenters](@OrganizationTier, @OrganizationId, @RevenueCenterIds, @SiteIds)

    -- Get start and end dates from selection.
    SELECT @StartDate = [StartDate], @EndDate = [EndDate] 
    FROM [dbo].[CalculateDatesFromDateRangeKey](@DateRangeKey, @StartDate, @EndDate, @LocalTimeZone)

    IF(@IsBusinessDay = 1)
    BEGIN
        DECLARE @DateRange NVARCHAR(100) = CONCAT('''', CAST(@StartDate AS NVARCHAR(50)), ''' AND ''', CAST(@EndDate AS NVARCHAR(50)), '''')

        -- Construct SQL for filtered sales with the OrderType IN clause using the string of values
        SELECT @FilteredSalesSql = CONCAT(
            'SELECT s.[Id], 
                    s.[CheckId], 
                    c.[RevenueCenterName], 
                    s.[ProductName],
                    s.[Amount], 
                    s.[Quantity], 
                    s.[RevenueTypeName], 
                    s.[SaleStatus], 
                    s.[GrossSales], 
                    s.[NetSales], 
                    s.[LastName] + '', '' + s.[FirstName] AS Employee, 
                    COALESCE(d.[Discounts], 0) AS Discounts,
                    c.[DayPart], 
                    s.[ProductGroupName],
                    s.[SplitGroupId]
            FROM [Report].[Sales] s 
            INNER JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id] 
            LEFT OUTER JOIN 
            ( 
                SELECT [SaleId], SUM([Amount] * [Quantity]) AS Discounts 
                FROM [Report].[Discounts] 
                WHERE [BusinessDate] BETWEEN ', @DateRange, '
                GROUP BY [SaleId] 
            ) d ON s.[Id] = d.[SaleId] 
            WHERE s.[IsNonSalesRevenue] = 0 
            AND c.[OrderType] IN (' + @OrderTypeString + ')  -- Check against parsed order types as comma-separated string
            AND (s.[BusinessDate] BETWEEN ', @DateRange, ')
            AND (c.[BusinessDate] BETWEEN ', @DateRange, ')')
    END
    ELSE
    BEGIN
       SELECT @FilteredSalesSql =
            'SELECT s.[Id], s.[CheckId], o.[RevenueCenterName], s.[ProductName], s.[Amount], s.[Quantity], s.[RevenueTypeName], s.[SaleStatus], 
                s.[GrossSales], s.[NetSales], s.[LastName] + '', '' + s.[FirstName] AS Employee, COALESCE(d.[Discounts], 0) AS Discounts,
                c.[DayPart], s.[ProductGroupName], s.[SplitGroupId] 
            FROM [Report].[Sales] s 
            INNER JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id] 
            INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id] 
            LEFT OUTER JOIN ( 
                SELECT [SaleId], SUM([Amount] * [Quantity]) AS Discounts 
                FROM [Report].[Discounts] 
                GROUP BY [SaleId] 
            ) d ON s.[Id] = d.[SaleId] 
            WHERE s.[IsNonSalesRevenue] = 0 
                AND c.[OrderType] IN (' + @OrderTypeString + ')  -- Check against parsed order types as comma-separated string
                AND (' +
                IIF(@DateRangeKey = 'Date Range', 
                    'c.[LocalClosedDateTime]', 
                    'c.[BusinessDate]'
                ) + 
            ' BETWEEN ''' + CAST(@StartDate AS NVARCHAR(50)) + ''' AND ''' + CAST(@EndDate AS NVARCHAR(50)) + ''') ' 
    END

    -- Handle organization tier and user-specific filtering
    SELECT @OrganizationTierSql = 
    CASE
        WHEN @OrganizationTier = 1 THEN 
            'c.[EnterpriseObjectId] = ''' + @OrganizationId + ''' ' +
            IIF([dbo].[HasValues](@SiteIds) = 0, 
                '', 
                'AND c.[SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](''' + @SiteIds + ''')) ' 
            ) + 
            IIF([dbo].[HasValues](@RevenueCenterIds) = 0, 
                '', 
                'AND c.[RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](''' + @RevenueCenterIds + ''')) ' 
            )
        WHEN @OrganizationTier = 2 THEN 
            'c.[SiteObjectId] = ''' + @OrganizationId + ''' ' +
            IIF([dbo].[HasValues](@RevenueCenterIds) = 0, 
                '', 
                'AND c.[RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](''' + @RevenueCenterIds + ''')) ' 
            )
        WHEN @OrganizationTier = 3 THEN 
            'c.[RevenueCenterObjectId] = ''' + @OrganizationId + ''' ' 
    END

    -- Finalize the SQL for filtering by other criteria
    SELECT @FilteredSalesSql = @FilteredSalesSql + 
        '    AND (' + @OrganizationTierSql + ') ' + 
        IIF([dbo].[HasValues](@UserIds) = 0, 
            '', 
            '    AND s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](''' + @UserIds + '''))' 
        ) + 
        IIF([dbo].[HasValues](@TerminalIds) = 0, 
            '', 
            '    AND s.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](''' + @TerminalIds + '''))'
        )

    DECLARE @TotalSales DECIMAL(18,2),
            @TotalSalesSql NVARCHAR(MAX) 
    SELECT @TotalSalesSql = 'SELECT @TotalSalesOut = SUM([NetSales]) FROM (' + @FilteredSalesSql + ') f'

    EXECUTE [dbo].[sp_ExecuteSql] @TotalSalesSql, 
            N'@TotalSalesOut DECIMAL(18,2) OUTPUT',
            @TotalSalesOut = @TotalSales OUTPUT

    DECLARE @ReportOutput TABLE 
    (
        [GroupCategory] NVARCHAR(128) NOT NULL,
        [Product] NVARCHAR(128) NOT NULL,
        [SaleCount] DECIMAL(18,2) NOT NULL,
        [VoidCount] INT NOT NULL,
        [TotalDiscounts] DECIMAL(18,2) NOT NULL,
        [GrossSales] DECIMAL(18,2) NOT NULL,
        [NetSales] DECIMAL(18,2) NOT NULL,
        [PercentOfGroup] DECIMAL(18,4) NOT NULL,
        [PercentOfTotal] DECIMAL(18,4) NOT NULL
    )

    -- NOTE: Split sales will always have a combined quantity of 1 so Quantity is ignored in these cases
    DECLARE @DynamicSql NVARCHAR(MAX)
    SELECT @DynamicSql = 
        'SELECT s.[' + @GroupBy + '], 
            s.[ProductName], 
            COALESCE(SUM(s.[SaleCount]), 0),
            COALESCE(SUM(s.[VoidCount]), 0),
            SUM(s.[Discounts]),
            SUM(s.[GrossSales]),
            SUM(s.[NetSales]),
            IIF(SUM(s.[NetSales]) = 0 OR COALESCE(SUM(g.[GroupNetSum]), 0) = 0, 
                IIF(COALESCE(g.[GroupNetSum], 0) = 0, 1, 0),
                SUM(s.[NetSales]) / COALESCE(g.[GroupNetSum], 0)
            ),
            IIF(SUM(s.[NetSales]) = 0 OR COALESCE(@TotalSalesDynamic, 0) = 0, 
                0, 
                SUM(s.[NetSales]) / COALESCE(@TotalSalesDynamic, 0)
            )
        FROM (
                SELECT COALESCE(fs.[' + @GroupBy + '], ''' + @Unknown + ''') AS ' + @GroupBy + ', 
                    fs.[ProductName],
                    IIF(fs.[SaleStatus] = ''Voided'', 0, IIF(c.[Count] > 0, IIF(fs.[SplitGroupId] IS NULL, SUM(fs.[Quantity]), 1), IIF(fs.[SplitGroupId] IS NULL, -SUM(fs.[Quantity]), -1))) AS SaleCount, 
                    IIF(fs.[SaleStatus] = ''Voided'', IIF(c.[Count] > 0, IIF(fs.[SplitGroupId] IS NULL, SUM(fs.[Quantity]), 1), IIF(fs.[SplitGroupId] IS NULL, -SUM(fs.[Quantity]), -1)), 0) AS VoidCount, 
                    SUM(fs.[NetSales]) AS NetSales, SUM(fs.[GrossSales]) AS GrossSales,
                    SUM(IIF([SaleStatus] = ''Voided'', 0.00, [Discounts])) AS Discounts
                FROM (' + @FilteredSalesSql + ') fs
                INNER JOIN [Report].[Checks] c ON c.[Id] = fs.[CheckId]
                GROUP BY fs.[' + @GroupBy + '], fs.[ProductName], c.[Count], fs.[SaleStatus], fs.[SplitGroupId]
            ) s
            LEFT OUTER JOIN (
                SELECT COALESCE([' + @GroupBy + '], ''' + @Unknown + ''') AS ' + @GroupBy + ', SUM([NetSales]) AS GroupNetSum
                FROM (' + @FilteredSalesSql + ') fg
                GROUP BY [' + @GroupBy + ']
            ) g ON s.[' + @GroupBy + '] = g.[' + @GroupBy + ']
        GROUP BY s.[' + @GroupBy + '], s.[ProductName], g.[GroupNetSum]
            HAVING SUM(s.[SaleCount]) != 0 OR SUM(s.[VoidCount]) != 0'

    -- Execute dynamic SQL and pass @TotalSalesDynamic as a parameter
    INSERT INTO @ReportOutput
        EXECUTE [dbo].[sp_ExecuteSql] @DynamicSql, 
            N'@TotalSalesDynamic DECIMAL(18,2)',
            @TotalSalesDynamic = @TotalSales

    --Return result
    SELECT [GroupCategory], [Product], [SaleCount], [VoidCount], [TotalDiscounts], 
        [GrossSales], [NetSales], [PercentOfGroup], [PercentOfTotal] 
    FROM @ReportOutput
    ORDER BY [GroupCategory], [Product]

END