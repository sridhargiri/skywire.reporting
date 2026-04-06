CREATE PROCEDURE [dbo].[DiscountReport]
    @OrganizationId NVARCHAR(128),
    @OrganizationTier INT,
    @DateRangeKey NVARCHAR(100),
    @StartDate DATETIME2,
    @EndDate DATETIME2,
    @SiteIds NVARCHAR(MAX),
    @RevenueCenterIds NVARCHAR(MAX),
    @UserIds NVARCHAR(MAX),
    @TerminalIds NVARCHAR(MAX),
    @GroupBy NVARCHAR(128),
	@LocalTimeZone NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Unknown CHAR(7) = 'Unknown'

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
        [ProductName] NVARCHAR(MAX) NOT NULL,
        [TotalDiscount] DECIMAL(18,2) NOT NULL,
        [Quantity] INT NOT NULL,
        [IsRefund] BIT NOT NULL
    )

    -- Partitioned query on business date.
    IF(@IsBusinessDay = 1)
    BEGIN
	-- When terminals and users are selected.
        IF([dbo].[HasValues](@TerminalIds) = 1 AND [dbo].[HasValues](@UserIds) = 1)
		BEGIN
			INSERT INTO #FilteredSales
			SELECT s.[Id], s.[ProductName], SUM(d.[Amount] * d.[Quantity]), s.[Quantity], c.[IsRefund] 
			FROM [Report].[Sales] s
			INNER JOIN [Report].[Discounts] d ON d.[SaleId] = s.[Id]
			INNER JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
			INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
			WHERE s.[SaleStatus] = 'None' 
            AND s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND d.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND s.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            AND s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
			GROUP BY s.[Id], s.[ProductName], c.[IsRefund], s.[Quantity]
		END
        ELSE IF([dbo].[HasValues](@TerminalIds) = 1)
        BEGIN
			INSERT INTO #FilteredSales
			SELECT s.[Id], s.[ProductName], SUM(d.[Amount] * d.[Quantity]), s.[Quantity], c.[IsRefund] 
			FROM [Report].[Sales] s
			INNER JOIN [Report].[Discounts] d ON d.[SaleId] = s.[Id]
			INNER JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
			INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
			WHERE s.[SaleStatus] = 'None' 
            AND s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND d.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND s.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
			GROUP BY s.[Id], s.[ProductName], c.[IsRefund], s.[Quantity]
        END
        ELSE IF([dbo].[HasValues](@UserIds) = 1)
        BEGIN
			INSERT INTO #FilteredSales
			SELECT s.[Id], s.[ProductName], SUM(d.[Amount] * d.[Quantity]), s.[Quantity], c.[IsRefund] 
			FROM [Report].[Sales] s
			INNER JOIN [Report].[Discounts] d ON d.[SaleId] = s.[Id]
			INNER JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
			INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
			WHERE s.[SaleStatus] = 'None' 
            AND s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND d.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
			GROUP BY s.[Id], s.[ProductName], c.[IsRefund], s.[Quantity]
        END
        ELSE
        BEGIN
			INSERT INTO #FilteredSales
			SELECT s.[Id], s.[ProductName], SUM(d.[Amount] * d.[Quantity]), s.[Quantity], c.[IsRefund] 
			FROM [Report].[Sales] s
			INNER JOIN [Report].[Discounts] d ON d.[SaleId] = s.[Id]
			INNER JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
			INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
			WHERE s.[SaleStatus] = 'None' 
            AND s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND d.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
			GROUP BY s.[Id], s.[ProductName], c.[IsRefund], s.[Quantity]
        END
    END
    -- Non partitioned query.
    ELSE
    BEGIN
		INSERT INTO #FilteredSales
        SELECT s.[Id], s.[ProductName], SUM(d.[Amount] * d.[Quantity]), s.[Quantity], c.[IsRefund] 
        FROM [Report].[Sales] s
            INNER JOIN [Report].[Discounts] d ON d.[SaleId] = s.[Id]
            INNER JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
        WHERE (s.[LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate)
            AND (([dbo].[HasValues](@UserIds) = 0) OR s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)))
            AND (([dbo].[HasValues](@TerminalIds) = 0) OR s.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)))
            AND s.[SaleStatus] = 'None' 
        GROUP BY s.[Id], s.[ProductName], c.[IsRefund], s.[Quantity]
    END

    DECLARE @TotalDiscounts DECIMAL(18,2)
    SELECT @TotalDiscounts = SUM([TotalDiscount]) FROM #FilteredSales

    IF(@IsBusinessDay = 1)
    BEGIN
		SELECT 
			ds.[DiscountType],
			ds.[DiscountCount],
			ds.[DiscountAmount],
			ds.[ProductName],
			IIF(g.[GroupTotalDiscount] = 0, 0, ds.[DiscountAmount] / g.[GroupTotalDiscount]) AS PercentOfGroup,
			IIF(@TotalDiscounts = 0, 0, ds.[DiscountAmount] / @TotalDiscounts) AS PercentOfTotal,
			ds.[GroupBy]
		FROM (
				SELECT 
					s.[ProductName],
					TRIM(d.[Name]) AS DiscountType, 
					SUM(s.[Quantity] * IIF(s.[IsRefund] = 0, d.[Quantity], -d.[Quantity])) AS DiscountCount,
					SUM(d.[Amount] * d.[Quantity]) AS DiscountAmount,
					CASE	
						WHEN @GroupBy = 'User' THEN TRIM(CONCAT(d.[LastName], ', ', d.[FirstName]))
						WHEN @GroupBy = 'Discount Type' THEN TRIM(d.[Name])
						WHEN @GroupBy = 'Authorized By' THEN TRIM(COALESCE(d.[AuthorizedByUserName], @Unknown))
					END AS GroupBy
				FROM [Report].[Discounts] d
				INNER JOIN #FilteredSales s ON d.[SaleId] = s.[SaleId] 
				WHERE d.[BusinessDate] BETWEEN @StartDate AND @EndDate
				GROUP BY 
					TRIM(d.[Name]),
					CASE	
						WHEN @GroupBy = 'User' THEN TRIM(CONCAT(d.[LastName], ', ', d.[FirstName]))
						WHEN @GroupBy = 'Discount Type' THEN TRIM(d.[Name])
						WHEN @GroupBy = 'Authorized By' THEN TRIM(COALESCE(d.[AuthorizedByUserName], @Unknown))
					END,
					s.[ProductName]
			) ds INNER JOIN (
				SELECT 
					CASE	
						WHEN @GroupBy = 'User' THEN TRIM(CONCAT(d.[LastName], ', ', d.[FirstName]))
						WHEN @GroupBy = 'Discount Type' THEN TRIM(d.[Name])
						WHEN @GroupBy = 'Authorized By' THEN TRIM(COALESCE(d.[AuthorizedByUserName], @Unknown))
					END AS GroupBy,
					SUM(s.[TotalDiscount]) AS GroupTotalDiscount
				FROM [Report].[Discounts] d
				INNER JOIN #FilteredSales s ON d.[SaleId] = s.[SaleId]
				WHERE d.[BusinessDate] BETWEEN @StartDate AND @EndDate
				GROUP BY 
					CASE	
						WHEN @GroupBy = 'User' THEN TRIM(CONCAT(d.[LastName], ', ', d.[FirstName]))
						WHEN @GroupBy = 'Discount Type' THEN TRIM(d.[Name])
						WHEN @GroupBy = 'Authorized By' THEN TRIM(COALESCE(d.[AuthorizedByUserName], @Unknown))
					END
			) g ON g.[GroupBy] = ds.[GroupBy]
		ORDER BY ds.[GroupBy], ds.[DiscountType], ds.[ProductName]
    END
    ELSE
    BEGIN
		SELECT 
			ds.[DiscountType],
			ds.[DiscountCount],
			ds.[DiscountAmount],
			ds.[ProductName],
			IIF(g.[GroupTotalDiscount] = 0, 0, ds.[DiscountAmount] / g.[GroupTotalDiscount]) AS PercentOfGroup,
			IIF(@TotalDiscounts = 0, 0, ds.[DiscountAmount] / @TotalDiscounts) AS PercentOfTotal,
			ds.[GroupBy]
		FROM (
				SELECT 
					s.[ProductName],
					TRIM(d.[Name]) AS DiscountType, 
					SUM(s.[Quantity] * IIF(s.[IsRefund] = 0, d.[Quantity], -d.[Quantity])) AS DiscountCount,
					SUM(d.[Amount] * d.[Quantity]) AS DiscountAmount,
					CASE	
						WHEN @GroupBy = 'User' THEN TRIM(CONCAT(d.[LastName], ', ', d.[FirstName]))
						WHEN @GroupBy = 'Discount Type' THEN TRIM(d.[Name])
						WHEN @GroupBy = 'Authorized By' THEN TRIM(COALESCE(d.[AuthorizedByUserName], @Unknown))
					END AS GroupBy
				FROM [Report].[Discounts] d
					INNER JOIN #FilteredSales s ON d.[SaleId] = s.[SaleId] 
				GROUP BY 
					TRIM(d.[Name]),
					CASE	
						WHEN @GroupBy = 'User' THEN TRIM(CONCAT(d.[LastName], ', ', d.[FirstName]))
						WHEN @GroupBy = 'Discount Type' THEN TRIM(d.[Name])
						WHEN @GroupBy = 'Authorized By' THEN TRIM(COALESCE(d.[AuthorizedByUserName], @Unknown))
					END,
					s.[ProductName]
			) ds INNER JOIN (
				SELECT 
					CASE	
						WHEN @GroupBy = 'User' THEN TRIM(CONCAT(d.[LastName], ', ', d.[FirstName]))
						WHEN @GroupBy = 'Discount Type' THEN TRIM(d.[Name])
						WHEN @GroupBy = 'Authorized By' THEN TRIM(COALESCE(d.[AuthorizedByUserName], @Unknown))
					END AS GroupBy,
					SUM(s.[TotalDiscount]) AS GroupTotalDiscount
				FROM [Report].[Discounts] d
					INNER JOIN #FilteredSales s ON d.[SaleId] = s.[SaleId]
				GROUP BY 
					CASE	
						WHEN @GroupBy = 'User' THEN TRIM(CONCAT(d.[LastName], ', ', d.[FirstName]))
						WHEN @GroupBy = 'Discount Type' THEN TRIM(d.[Name])
						WHEN @GroupBy = 'Authorized By' THEN TRIM(COALESCE(d.[AuthorizedByUserName], @Unknown))
					END
			) g ON g.[GroupBy] = ds.[GroupBy]
		ORDER BY ds.[GroupBy], ds.[DiscountType], ds.[ProductName]
    END
END