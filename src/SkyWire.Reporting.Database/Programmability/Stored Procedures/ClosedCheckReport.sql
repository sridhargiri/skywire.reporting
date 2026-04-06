CREATE PROCEDURE [dbo].[ClosedCheckReport]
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
    @CheckTypeKeys NVARCHAR(MAX),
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

    DECLARE @ParsedCheckTypeKeys TABLE ([CheckType] NVARCHAR(128))
    INSERT INTO @ParsedCheckTypeKeys
    SELECT DISTINCT [Value]
    FROM [dbo].[SplitString](@CheckTypeKeys)

    DECLARE @ShowRegularChecks BIT = 0
    IF EXISTS (SELECT * FROM @ParsedCheckTypeKeys WHERE [CheckType] = 'Regular')
    BEGIN
        SET @ShowRegularChecks = 1
    END

    DECLARE @ShowForceClosedChecks BIT = 0
    IF EXISTS (SELECT * FROM @ParsedCheckTypeKeys WHERE [CheckType] = 'ForceClose')
    BEGIN
        SET @ShowForceClosedChecks = 1
    END

    DECLARE @ShowRefundChecks BIT = 0
    IF EXISTS (SELECT * FROM @ParsedCheckTypeKeys WHERE [CheckType] = 'Refund')
    BEGIN
        SET @ShowRefundChecks = 1
    END

    -- Get start and end dates from selection.
    SELECT @StartDate = [StartDate], @EndDate = [EndDate] 
    FROM [dbo].[CalculateDatesFromDateRangeKey](@DateRangeKey, @StartDate, @EndDate, @LocalTimeZone)

    -- Partition query for business days
    IF(@IsBusinessDay = 1)
    BEGIN
        -- When terminals and users are selected.
        IF([dbo].[HasValues](@TerminalIds) = 1 AND [dbo].[HasValues](@UserIds) = 1)
        BEGIN
            SELECT o.[Id] AS OrderId, 
                   c.[LastName] + ', ' + c.[FirstName] AS Employee, 
                   o.[Number] AS OrderNumber, 
                   oo.[Number] AS OriginalOrderNumber, 
                   c.[Name] AS TableName,
                   o.[GuestsCount] AS PartyCount, 
                   c.[IsRefund] AS IsRefund,
                   c.[RefundReason] AS RefundReason,
                   MIN(c.[LocalOpenDateTime]) AS OpenDateTime, 
                   MAX(c.[LocalClosedDateTime]) AS CloseDDateTime, 
                   CAST(DATEADD(SECOND, DATEDIFF(SECOND, MIN(c.[LocalOpenDateTime]), MAX(c.[LocalClosedDateTime])), '1/1/2000') AS TIME) AS TimeOpen,
                   SUM(c.[NetSalesTotal]) AS Subtotal, 
                   SUM(c.[InclusiveTaxesTotal]) AS InclusiveTax, 
                   SUM(c.[ExclusiveTaxesTotal]) AS ExclusiveTax, 
                   SUM(c.[AllGratuityTotals]) AS Gratuity, 
                   SUM(c.[ServiceChargesTotal]) AS ServiceCharges, SUM(c.[DiscountsTotal]) AS Discounts, 
                   SUM(c.PaymentsTotal) AS Payments,
                   SUM(c.[NetSalesTotal] + c.[InclusiveTaxesTotal] + c.[ExclusiveTaxesTotal] + c.[ServiceChargesTotal] + c.[DiscountsTotal]) AS Amount
            FROM [Report].[Checks] c
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
            LEFT OUTER JOIN [Report].[Orders] oo ON o.[ParentOrderObjectId] = oo.[ObjectId]
            WHERE c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            AND c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
            AND ((@ShowRegularChecks = 1 AND o.[CloseType] = 0 AND c.[IsRefund] = 0) OR (@ShowForceClosedChecks = 1 AND o.[CloseType] = 1) OR (@ShowRefundChecks = 1 AND c.[IsRefund] = 1))
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
            GROUP BY o.[Id], c.[LastName] + ', ' + c.[FirstName], o.[Number], oo.[Number], c.[Name], o.[GuestsCount], c.[IsRefund], c.[RefundReason]
            ORDER BY o.[Number]
        END
        -- When terminals are selected.
        ELSE IF([dbo].[HasValues](@TerminalIds) = 1)
        BEGIN
            SELECT o.[Id] AS OrderId, 
                   c.[LastName] + ', ' + c.[FirstName] AS Employee, 
                   o.[Number] AS OrderNumber, 
                   oo.[Number] AS OriginalOrderNumber, 
                   c.[Name] AS TableName,
                   o.[GuestsCount] AS PartyCount, 
                   c.[IsRefund] AS IsRefund,
                   c.[RefundReason] AS RefundReason,
                   MIN(c.[LocalOpenDateTime]) AS OpenDateTime, 
                   MAX(c.[LocalClosedDateTime]) AS CloseDDateTime, 
                   CAST(DATEADD(SECOND, DATEDIFF(SECOND, MIN(c.[LocalOpenDateTime]), MAX(c.[LocalClosedDateTime])), '1/1/2000') AS TIME) AS TimeOpen,
                   SUM(c.[NetSalesTotal]) AS Subtotal, 
                   SUM(c.[InclusiveTaxesTotal]) AS InclusiveTax, 
                   SUM(c.[ExclusiveTaxesTotal]) AS ExclusiveTax, 
                   SUM(c.[AllGratuityTotals]) AS Gratuity, 
                   SUM(c.[ServiceChargesTotal]) AS ServiceCharges, SUM(c.[DiscountsTotal]) AS Discounts, 
                   SUM(c.PaymentsTotal) AS Payments,
                   SUM(c.[NetSalesTotal] + c.[InclusiveTaxesTotal] + c.[ExclusiveTaxesTotal] + c.[ServiceChargesTotal] + c.[DiscountsTotal]) AS Amount
            FROM [Report].[Checks] c
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
            LEFT OUTER JOIN [Report].[Orders] oo ON o.[ParentOrderObjectId] = oo.[ObjectId]
            WHERE c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            AND ((@ShowRegularChecks = 1 AND o.[CloseType] = 0 AND c.[IsRefund] = 0) OR (@ShowForceClosedChecks = 1 AND o.[CloseType] = 1) OR (@ShowRefundChecks = 1 AND c.[IsRefund] = 1))
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
            GROUP BY o.[Id], c.[LastName] + ', ' + c.[FirstName], o.[Number], oo.[Number], c.[Name], o.[GuestsCount], c.[IsRefund], c.[RefundReason]
            ORDER BY o.[Number]
        END
        -- When users are selected.
        ELSE IF([dbo].[HasValues](@UserIds) = 1)
        BEGIN
            SELECT o.[Id] AS OrderId, 
                   c.[LastName] + ', ' + c.[FirstName] AS Employee, 
                   o.[Number] AS OrderNumber, 
                   oo.[Number] AS OriginalOrderNumber, 
                   c.[Name] AS TableName,
                   o.[GuestsCount] AS PartyCount, 
                   c.[IsRefund] AS IsRefund,
                   c.[RefundReason] AS RefundReason,
                   MIN(c.[LocalOpenDateTime]) AS OpenDateTime, 
                   MAX(c.[LocalClosedDateTime]) AS CloseDDateTime, 
                   CAST(DATEADD(SECOND, DATEDIFF(SECOND, MIN(c.[LocalOpenDateTime]), MAX(c.[LocalClosedDateTime])), '1/1/2000') AS TIME) AS TimeOpen,
                   SUM(c.[NetSalesTotal]) AS Subtotal, 
                   SUM(c.[InclusiveTaxesTotal]) AS InclusiveTax, 
                   SUM(c.[ExclusiveTaxesTotal]) AS ExclusiveTax, 
                   SUM(c.[AllGratuityTotals]) AS Gratuity, 
                   SUM(c.[ServiceChargesTotal]) AS ServiceCharges, SUM(c.[DiscountsTotal]) AS Discounts, 
                   SUM(c.PaymentsTotal) AS Payments,
                   SUM(c.[NetSalesTotal] + c.[InclusiveTaxesTotal] + c.[ExclusiveTaxesTotal] + c.[ServiceChargesTotal] + c.[DiscountsTotal]) AS Amount
            FROM [Report].[Checks] c
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
            LEFT OUTER JOIN [Report].[Orders] oo ON o.[ParentOrderObjectId] = oo.[ObjectId]
            WHERE c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
            AND ((@ShowRegularChecks = 1 AND o.[CloseType] = 0 AND c.[IsRefund] = 0) OR (@ShowForceClosedChecks = 1 AND o.[CloseType] = 1) OR (@ShowRefundChecks = 1 AND c.[IsRefund] = 1))
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
            GROUP BY o.[Id], c.[LastName] + ', ' + c.[FirstName], o.[Number], oo.[Number], c.[Name], o.[GuestsCount], c.[IsRefund], c.[RefundReason]
            ORDER BY o.[Number]
        END
        -- When neither are selected.
        ELSE
        BEGIN
            SELECT o.[Id] AS OrderId, 
                   c.[LastName] + ', ' + c.[FirstName] AS Employee, 
                   o.[Number] AS OrderNumber, 
                   oo.[Number] AS OriginalOrderNumber, 
                   c.[Name] AS TableName,
                   o.[GuestsCount] AS PartyCount, 
                   c.[IsRefund] AS IsRefund,
                   c.[RefundReason] AS RefundReason,
                   MIN(c.[LocalOpenDateTime]) AS OpenDateTime, 
                   MAX(c.[LocalClosedDateTime]) AS CloseDDateTime, 
                   CAST(DATEADD(SECOND, DATEDIFF(SECOND, MIN(c.[LocalOpenDateTime]), MAX(c.[LocalClosedDateTime])), '1/1/2000') AS TIME) AS TimeOpen,
                   SUM(c.[NetSalesTotal]) AS Subtotal, 
                   SUM(c.[InclusiveTaxesTotal]) AS InclusiveTax, 
                   SUM(c.[ExclusiveTaxesTotal]) AS ExclusiveTax, 
                   SUM(c.[AllGratuityTotals]) AS Gratuity, 
                   SUM(c.[ServiceChargesTotal]) AS ServiceCharges, SUM(c.[DiscountsTotal]) AS Discounts, 
                   SUM(c.PaymentsTotal) AS Payments,
                   SUM(c.[NetSalesTotal] + c.[InclusiveTaxesTotal] + c.[ExclusiveTaxesTotal] + c.[ServiceChargesTotal] + c.[DiscountsTotal]) AS Amount
            FROM [Report].[Checks] c
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
            LEFT OUTER JOIN [Report].[Orders] oo ON o.[ParentOrderObjectId] = oo.[ObjectId]
            WHERE c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND ((@ShowRegularChecks = 1 AND o.[CloseType] = 0 AND c.[IsRefund] = 0) OR (@ShowForceClosedChecks = 1 AND o.[CloseType] = 1) OR (@ShowRefundChecks = 1 AND c.[IsRefund] = 1))
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
            GROUP BY o.[Id], c.[LastName] + ', ' + c.[FirstName], o.[Number], oo.[Number], c.[Name], o.[GuestsCount], c.[IsRefund], c.[RefundReason]
            ORDER BY o.[Number]
        END
    END
    -- Non partitioned query
    ELSE
    BEGIN
        SELECT o.[Id] AS OrderId, c.[LastName] + ', ' + c.[FirstName] AS Employee, o.[Number] AS OrderNumber, c.[IsRefund] AS IsRefund,
            oo.[Number] AS OriginalOrderNumber, c.[Name] AS TableName, c.[RefundReason] AS RefundReason,
            o.[GuestsCount] AS PartyCount, MIN(c.[LocalOpenDateTime]) AS OpenDateTime, MAX(c.[LocalClosedDateTime]) AS CloseDDateTime, 
            CAST(DATEADD(SECOND, DATEDIFF(SECOND, MIN(c.[LocalOpenDateTime]), MAX(c.[LocalClosedDateTime])), '1/1/2000') AS TIME) AS TimeOpen,
            SUM(c.[NetSalesTotal]) AS Subtotal, SUM(c.[InclusiveTaxesTotal]) AS InclusiveTax, SUM(c.[ExclusiveTaxesTotal]) AS ExclusiveTax, 
            SUM(c.[AllGratuityTotals]) AS Gratuity, SUM(c.[ServiceChargesTotal]) AS ServiceCharges, SUM(c.[DiscountsTotal]) AS Discounts, 
            SUM(c.PaymentsTotal) AS Payments,
            SUM(c.[NetSalesTotal] + c.[InclusiveTaxesTotal] + c.[ExclusiveTaxesTotal] + c.[ServiceChargesTotal] + c.[DiscountsTotal]) AS Amount
        FROM [Report].[Checks] c
        INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
        INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
        LEFT OUTER JOIN [Report].[Orders] oo ON o.[ParentOrderObjectId] = oo.[ObjectId]
        WHERE (c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate)
            AND (([dbo].[HasValues](@UserIds) = 0) OR c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)))
            AND (([dbo].[HasValues](@TerminalIds) = 0) OR o.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)))
            AND ((@ShowRegularChecks = 1 AND o.[CloseType] = 0 AND c.[IsRefund] = 0) OR (@ShowForceClosedChecks = 1 AND o.[CloseType] = 1) OR (@ShowRefundChecks = 1 AND c.[IsRefund] = 1))
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
		GROUP BY o.[Id], c.[LastName] + ', ' + c.[FirstName], o.[Number], oo.[Number], c.[Name], o.[GuestsCount], c.[IsRefund], c.[RefundReason]
        ORDER BY o.[Number]
    END

END