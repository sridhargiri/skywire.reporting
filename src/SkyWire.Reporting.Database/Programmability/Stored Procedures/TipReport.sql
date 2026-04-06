CREATE PROCEDURE [dbo].[TipReport] 
    @OrganizationId NVARCHAR(128),
    @OrganizationTier INT,
    @DateRangeKey NVARCHAR(100),
    @StartDate DATETIME2,
    @EndDate DATETIME2,
    @SiteIds NVARCHAR(MAX),
    @RevenueCenterIds NVARCHAR(MAX),
    @UserIds NVARCHAR(MAX),
    @LocalTimeZone NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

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

    DECLARE @FilteredTips TABLE ( 
        [Amount] DECIMAL(18,2) NOT NULL,
        [Name] NVARCHAR(128) NOT NULL,
        [TipType] NVARCHAR(128) NOT NULL,
        [TipStatus] NVARCHAR(128) NOT NULL,
        [AffectedUserName] NVARCHAR(128) NOT NULL,
        [OwnerUserName] NVARCHAR(128) NOT NULL
    )

    DECLARE @FinalTips TABLE (
        [Amount] DECIMAL (18,2) NOT NULL,
        [UserName] NVARCHAR(128) NOT NULL,
        [Name] NVARCHAR(128) NOT NULL,
        [RowOrder] INT NOT NULL
    )

    -- Partitioned query for business date.
    IF(@IsBusinessDay = 1)
    BEGIN
        -- When users are selected.
        IF([dbo].[HasValues](@UserIds) = 1)
        BEGIN
			-- Reports.Tips Table
			INSERT INTO @FilteredTips
			SELECT t.[Amount], 
				   t.[Name],
				   t.[TipType],
				   t.[TipStatus],
				   t.[AffectedLastName] + ', ' + t.[AffectedFirstName],
				   t.[OwnerLastName] + ', ' + t.[OwnerFirstName]
			FROM [Report].[Tips] t
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = t.[RevenueCenterObjectId]
			WHERE t.[Amount] != 0
            AND t.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND t.[AffectedObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))

			-- Payment level Gratuities
			INSERT INTO @FinalTips
			SELECT SUM(p.[Tip]) AS Amount, 
				   p.[TipOwnerLastName] + ', ' + p.[TipOwnerFirstName] AS UserName, 
				   p.[TenderArbDisplayName] AS Name,
				   1 AS RowOrder
			FROM [Report].[Payments] p 
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = p.[RevenueCenterObjectId]
			WHERE p.[Tip] != 0
            AND p.[BusinessDate] BETWEEN @StartDate AND @EndDate
			AND p.[PaymentStatus] != 'Voided'
            AND p.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
			GROUP BY (p.[TipOwnerLastName] + ', ' + p.[TipOwnerFirstName]), p.[TenderArbDisplayName]

			-- Check level Gratuities
			INSERT INTO @FinalTips
			SELECT SUM(g.[Amount]) AS Amount, 
				   g.[LastName] + ', ' + g.[FirstName] AS UserName, 
				   'Gratuities' AS Name,
				   2 AS rowOrder
			FROM [Report].[Gratuities] g
			JOIN [Report].[Sales] s ON g.[SaleId] = s.[Id]
			JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
			WHERE g.[Amount] != 0
			AND g.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
            AND g.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
			GROUP BY (g.[LastName] + ', ' + g.[FirstName])		
        END
        -- When neither are selected.
        ELSE
        BEGIN
			-- Reports.Tips Table
			INSERT INTO @FilteredTips
			SELECT t.[Amount], 
				   t.[Name],
				   t.[TipType],
				   t.[TipStatus],
				   t.[AffectedLastName] + ', ' + t.[AffectedFirstName],
				   t.[OwnerLastName] + ', ' + t.[OwnerFirstName]
			FROM [Report].[Tips] t
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = t.[RevenueCenterObjectId]
			WHERE t.[Amount] != 0
            AND t.[BusinessDate] BETWEEN @StartDate AND @EndDate

			-- Payment level Gratuities
			INSERT INTO @FinalTips
			SELECT SUM(p.[Tip]) AS Amount, 
				   p.[TipOwnerLastName] + ', ' + p.[TipOwnerFirstName] AS UserName, 
				   p.[TenderArbDisplayName] AS Name,
				   1 AS RowOrder
			FROM [Report].[Payments] p 
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = p.[RevenueCenterObjectId]
			WHERE p.[Tip] != 0
            AND p.[BusinessDate] BETWEEN @StartDate AND @EndDate
			AND p.[PaymentStatus] != 'Voided'
			GROUP BY (p.[TipOwnerLastName] + ', ' + p.[TipOwnerFirstName]), p.[TenderArbDisplayName]

			-- Check level Gratuities
			INSERT INTO @FinalTips
			SELECT SUM(g.[Amount]) AS Amount, 
				   g.[LastName] + ', ' + g.[FirstName] AS UserName, 
				   'Gratuities' AS Name,
				   2 AS rowOrder
			FROM [Report].[Gratuities] g
			JOIN [Report].[Sales] s ON g.[SaleId] = s.[Id]
			JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
			WHERE g.[Amount] != 0
            AND g.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND s.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
			GROUP BY (g.[LastName] + ', ' + g.[FirstName])		
        END
    END
    -- Non partitioned query.
    ELSE
    BEGIN
		-- Reports.Tips Table
		INSERT INTO @FilteredTips
		SELECT 
			t.[Amount], 
			t.[Name],
			t.[TipType],
			t.[TipStatus],
			t.[AffectedLastName] + ', ' + t.[AffectedFirstName],
			t.[OwnerLastName] + ', ' + t.[OwnerFirstName]
		FROM [Report].[Tips] t
        INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = t.[RevenueCenterObjectId]
		WHERE t.[Amount] != 0
		AND (t.[LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate)
		AND (([dbo].[HasValues](@UserIds) = 0) OR t.[AffectedObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)))

		-- Payment level Gratuities
		INSERT INTO @FinalTips
		SELECT 
			SUM(p.[Tip]) AS Amount, 
			p.[TipOwnerLastName] + ', ' + p.[TipOwnerFirstName] AS UserName, 
			p.[TenderArbDisplayName] AS Name,
			1 AS RowOrder
		FROM [Report].[Payments] p 
		INNER JOIN [Report].[Checks] c ON c.[Id] = p.[CheckId]
        INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = p.[RevenueCenterObjectId]
		WHERE p.[Tip] != 0
			AND (c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate)
			AND (([dbo].[HasValues](@UserIds) = 0) OR p.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)))
			AND p.[PaymentStatus] != 'Voided'
			GROUP BY (p.[TipOwnerLastName] + ', ' + p.[TipOwnerFirstName]), p.[TenderArbDisplayName]

		-- Check level Gratuities
		INSERT INTO @FinalTips
		SELECT 
			SUM(g.[Amount]) AS Amount, 
			g.[LastName] + ', ' + g.[FirstName] AS UserName, 
			'Gratuities' AS Name,
			2 AS rowOrder
		FROM [Report].[Gratuities] g
		JOIN [Report].[Sales] s ON g.[SaleId] = s.[Id]
		JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
		JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
        INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
		WHERE g.[Amount] != 0
			AND (g.[LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate)
			AND (([dbo].[HasValues](@UserIds) = 0) OR g.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)))
			GROUP BY (g.[LastName] + ', ' + g.[FirstName])		

	END

    INSERT INTO @FinalTips
    SELECT
        SUM(po.[Amount]) AS Amount,
        po.[AffectedUserName] AS UserName,
        po.[Name] AS Name,
        3 AS rowOrder
    FROM @FilteredTips po
    WHERE po.[TipType] = 'CashTip'
    GROUP BY po.[AffectedUserName], po.Name

    -- Tip Payout broken out
    INSERT INTO @FinalTips
    SELECT
        -SUM(po.[Amount]) AS Amount,
        po.[AffectedUserName] AS UserName,
        po.[Name] AS Name,
        4 AS rowOrder
    FROM @FilteredTips po
    WHERE po.[TipType] = 'Payout'
    GROUP BY po.[AffectedUserName], po.Name

    -- Tip Transfer In broken out
    INSERT INTO @FinalTips
    SELECT 
        SUM(tti.[Amount]) AS Amount,
        tti.[AffectedUserName] AS UserName,
        tti.[Name] + ' In' AS Name,
        5 AS rowOrder
    FROM @FilteredTips tti
    WHERE tti.[TipType] = 'Transfer'
        AND tti.[TipStatus] = 'Accepted'
    GROUP BY tti.[AffectedUserName], tti.[Name]

    -- Tip Transfer Out broken out
    INSERT INTO @FinalTips
    SELECT
        -SUM([to].[Amount]) AS Amount,
        [to].[OwnerUserName] AS UserName,
        [to].[Name] + ' Out' AS Name,
        6 AS rowOrder
    FROM @FilteredTips [to]
    WHERE [to].[TipType] = 'Transfer'
    GROUP BY [to].[OwnerUserName], [to].[Name]
    ORDER BY rowOrder, Name

    -- Select All
    SELECT
        Amount,
        Name,
        UserName
    FROM @FinalTips
END