CREATE PROCEDURE [dbo].[MasterSalesReportPaymentSummary]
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
            SELECT p.[TenderArbDisplayName] AS TenderType, 
                   SUM(p.[Amount]) AS GrossAmount, 
                   SUM(IIF(p.[PaymentStatus] = 'Voided', -p.[Amount], 0)) AS VoidAmount,
                   SUM(IIF(p.[PaymentStatus] = 'Voided', IIF(c.[IsRefund] = 0, 1, -1), 0)) AS VoidCount,
                   SUM(IIF(p.[PaymentStatus] != 'Voided', p.[Tip], 0)) AS Tips, 
                   SUM(IIF(p.[PaymentStatus] != 'Voided', IIF(c.[IsRefund] = 0, 1, -1), 0)) AS PaymentCount,
                   SUM(IIF(p.[PaymentStatus] != 'Voided', p.[Amount] + p.[Tip], 0)) AS NetAmount
            FROM [Report].[Payments] p
            INNER JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
            WHERE p.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            AND p.[AmountOwnerUserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
            GROUP BY p.[TenderArbDisplayName]
            ORDER BY p.[TenderArbDisplayName]
        END
        -- When terminals are selected.
        ELSE IF([dbo].[HasValues](@TerminalIds) = 1)
        BEGIN
            SELECT p.[TenderArbDisplayName] AS TenderType, 
                   SUM(p.[Amount]) AS GrossAmount, 
                   SUM(IIF(p.[PaymentStatus] = 'Voided', -p.[Amount], 0)) AS VoidAmount,
                   SUM(IIF(p.[PaymentStatus] = 'Voided', IIF(c.[IsRefund] = 0, 1, -1), 0)) AS VoidCount,
                   SUM(IIF(p.[PaymentStatus] != 'Voided', p.[Tip], 0)) AS Tips, 
                   SUM(IIF(p.[PaymentStatus] != 'Voided', IIF(c.[IsRefund] = 0, 1, -1), 0)) AS PaymentCount,
                   SUM(IIF(p.[PaymentStatus] != 'Voided', p.[Amount] + p.[Tip], 0)) AS NetAmount
            FROM [Report].[Payments] p
            INNER JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
            WHERE p.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
            GROUP BY p.[TenderArbDisplayName]
            ORDER BY p.[TenderArbDisplayName]
        END
        -- When users are selected.
        ELSE IF([dbo].[HasValues](@UserIds) = 1)
        BEGIN
            SELECT p.[TenderArbDisplayName] AS TenderType, 
                   SUM(p.[Amount]) AS GrossAmount, 
                   SUM(IIF(p.[PaymentStatus] = 'Voided', -p.[Amount], 0)) AS VoidAmount,
                   SUM(IIF(p.[PaymentStatus] = 'Voided', IIF(c.[IsRefund] = 0, 1, -1), 0)) AS VoidCount,
                   SUM(IIF(p.[PaymentStatus] != 'Voided', p.[Tip], 0)) AS Tips, 
                   SUM(IIF(p.[PaymentStatus] != 'Voided', IIF(c.[IsRefund] = 0, 1, -1), 0)) AS PaymentCount,
                   SUM(IIF(p.[PaymentStatus] != 'Voided', p.[Amount] + p.[Tip], 0)) AS NetAmount
            FROM [Report].[Payments] p
            INNER JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
            WHERE p.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND p.[AmountOwnerUserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
			AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
            GROUP BY p.[TenderArbDisplayName]
            ORDER BY p.[TenderArbDisplayName]
        END
        -- When neither are selected.
        ELSE
        BEGIN
            SELECT p.[TenderArbDisplayName] AS TenderType, 
                   SUM(p.[Amount]) AS GrossAmount, 
                   SUM(IIF(p.[PaymentStatus] = 'Voided', -p.[Amount], 0)) AS VoidAmount,
                   SUM(IIF(p.[PaymentStatus] = 'Voided', IIF(c.[IsRefund] = 0, 1, -1), 0)) AS VoidCount,
                   SUM(IIF(p.[PaymentStatus] != 'Voided', p.[Tip], 0)) AS Tips, 
                   SUM(IIF(p.[PaymentStatus] != 'Voided', IIF(c.[IsRefund] = 0, 1, -1), 0)) AS PaymentCount,
                   SUM(IIF(p.[PaymentStatus] != 'Voided', p.[Amount] + p.[Tip], 0)) AS NetAmount
            FROM [Report].[Payments] p
            INNER JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
            WHERE p.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
            GROUP BY p.[TenderArbDisplayName]
            ORDER BY p.[TenderArbDisplayName]
        END
    END
    -- Non partitioned query.
    ELSE
    BEGIN
        SELECT p.[TenderArbDisplayName] AS TenderType, 
               SUM(p.[Amount]) AS GrossAmount, 
               SUM(IIF(p.[PaymentStatus] = 'Voided', -p.[Amount], 0)) AS VoidAmount,
               SUM(IIF(p.[PaymentStatus] = 'Voided', IIF(c.[IsRefund] = 0, 1, -1), 0)) AS VoidCount,
               SUM(IIF(p.[PaymentStatus] != 'Voided', p.[Tip], 0)) AS Tips, 
               SUM(IIF(p.[PaymentStatus] != 'Voided', IIF(c.[IsRefund] = 0, 1, -1), 0)) AS PaymentCount,
               SUM(IIF(p.[PaymentStatus] != 'Voided', p.[Amount] + p.[Tip], 0)) AS NetAmount
        FROM [Report].[Payments] p
        INNER JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
        INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
        INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
        WHERE (c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate)
            AND (([dbo].[HasValues](@UserIds) = 0) OR p.[AmountOwnerUserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)))
            AND (([dbo].[HasValues](@TerminalIds) = 0) OR p.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)))
			AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
        GROUP BY p.[TenderArbDisplayName]
        ORDER BY p.[TenderArbDisplayName]
    END
END
GO

