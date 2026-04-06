CREATE PROCEDURE [dbo].[DrawerAuditReport]
    @OrganizationId NVARCHAR(128),
    @OrganizationTier INT,
    @DateRangeKey NVARCHAR(100),
    @StartDate DATETIME2,
    @EndDate DATETIME2,
    @SiteIds NVARCHAR(MAX),
    @RevenueCenterIds NVARCHAR(MAX),
    @UserIds NVARCHAR(MAX),
    @TerminalIds NVARCHAR(MAX),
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

    -- Partitioned query.
    IF(@IsBusinessDay = 1)
    BEGIN
        -- When terminals and users are selected.
        IF([dbo].[HasValues](@TerminalIds) = 1 AND [dbo].[HasValues](@UserIds) = 1)
        BEGIN
            SELECT [Name], 
                   IIF([ActionType] = 'PayOut', -[Amount], [Amount]) AS Amount, 
                   [LocalCreatedDateTime] AS CreatedDateTime, 
                   [TerminalName], 
                   [UserObjectId] AS UserId,
                   CONCAT([FirstName], ' ', [LastName]) AS EmployeeName,
                   [RevenueCenterName],
                   [RevenueCenterObjectId] AS RevenueCenterId,
                   CONCAT([AuthorizedByFirstName], ' ', [AuthorizedByLastName]) AS AuthorizedByName
            FROM [Report].[NoSales] ns
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = ns.[RevenueCenterObjectId]
            WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate
            AND [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            AND [UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
            UNION ALL
            SELECT [Name],
                   -[Amount] AS Amount,
                   [LocalCreatedDateTime] AS CreatedDateTime,
                   [TerminalName],
                   [OwnerObjectId] AS UserId,
                   CONCAT([OwnerFirstName], ' ', [OwnerLastName]) AS EmployeeName,
                   [RevenueCenterName],
                   [RevenueCenterObjectId] AS RevenueCenterId,
                   CONCAT([AuthorizedByFirstName], ' ', [AuthorizedByLastName]) AS AuthorizedByName
            FROM [Report].[Tips] t
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = t.[RevenueCenterObjectId]
            WHERE [TipType] = 'Payout' 
            AND [BusinessDate] BETWEEN @StartDate AND @EndDate
            AND [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            AND [OwnerObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
            ORDER BY [LocalCreatedDateTime]
        END
        -- When terminals are selected.
        ELSE IF([dbo].[HasValues](@TerminalIds) = 1)
        BEGIN
            SELECT [Name], 
                   IIF([ActionType] = 'PayOut', -[Amount], [Amount]) AS Amount, 
                   [LocalCreatedDateTime] AS CreatedDateTime, 
                   [TerminalName], 
                   [UserObjectId] AS UserId,
                   CONCAT([FirstName], ' ', [LastName]) AS EmployeeName,
                   [RevenueCenterName],
                   [RevenueCenterObjectId] AS RevenueCenterId,
                   CONCAT([AuthorizedByFirstName], ' ', [AuthorizedByLastName]) AS AuthorizedByName
            FROM [Report].[NoSales] ns
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = ns.[RevenueCenterObjectId]
            WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate
            AND [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            UNION ALL
            SELECT [Name],
                   -[Amount] AS Amount,
                   [LocalCreatedDateTime] AS CreatedDateTime,
                   [TerminalName],
                   [OwnerObjectId] AS UserId,
                   CONCAT([OwnerFirstName], ' ', [OwnerLastName]) AS EmployeeName,
                   [RevenueCenterName],
                   [RevenueCenterObjectId] AS RevenueCenterId,
                   CONCAT([AuthorizedByFirstName], ' ', [AuthorizedByLastName]) AS AuthorizedByName
            FROM [Report].[Tips] t
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = t.[RevenueCenterObjectId]
            WHERE [TipType] = 'Payout' 
            AND [BusinessDate] BETWEEN @StartDate AND @EndDate
            AND [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            ORDER BY [LocalCreatedDateTime]
        END
        -- When users are selected.
        ELSE IF([dbo].[HasValues](@UserIds) = 1)
        BEGIN
            SELECT [Name], 
                   IIF([ActionType] = 'PayOut', -[Amount], [Amount]) AS Amount, 
                   [LocalCreatedDateTime] AS CreatedDateTime, 
                   [TerminalName], 
                   [UserObjectId] AS UserId,
                   CONCAT([FirstName], ' ', [LastName]) AS EmployeeName,
                   [RevenueCenterName],
                   [RevenueCenterObjectId] AS RevenueCenterId,
                   CONCAT([AuthorizedByFirstName], ' ', [AuthorizedByLastName]) AS AuthorizedByName
            FROM [Report].[NoSales] ns
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = ns.[RevenueCenterObjectId]
            WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate
            AND [UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
            UNION ALL
            SELECT [Name],
                   -[Amount] AS Amount,
                   [LocalCreatedDateTime] AS CreatedDateTime,
                   [TerminalName],
                   [OwnerObjectId] AS UserId,
                   CONCAT([OwnerFirstName], ' ', [OwnerLastName]) AS EmployeeName,
                   [RevenueCenterName],
                   [RevenueCenterObjectId] AS RevenueCenterId,
                   CONCAT([AuthorizedByFirstName], ' ', [AuthorizedByLastName]) AS AuthorizedByName
            FROM [Report].[Tips] t
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = t.[RevenueCenterObjectId]
            WHERE [TipType] = 'Payout' 
            AND [BusinessDate] BETWEEN @StartDate AND @EndDate
            AND [OwnerObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
            ORDER BY [LocalCreatedDateTime]
        END
        -- When neither are selected.
        ELSE
        BEGIN
            SELECT [Name], 
                   IIF([ActionType] = 'PayOut', -[Amount], [Amount]) AS Amount, 
                   [LocalCreatedDateTime] AS CreatedDateTime, 
                   [TerminalName], 
                   [UserObjectId] AS UserId,
                   CONCAT([FirstName], ' ', [LastName]) AS EmployeeName,
                   [RevenueCenterName],
                   [RevenueCenterObjectId] AS RevenueCenterId,
                   CONCAT([AuthorizedByFirstName], ' ', [AuthorizedByLastName]) AS AuthorizedByName
            FROM [Report].[NoSales] ns
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = ns.[RevenueCenterObjectId]
            WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate
            UNION ALL
            SELECT [Name],
                   -[Amount] AS Amount,
                   [LocalCreatedDateTime] AS CreatedDateTime,
                   [TerminalName],
                   [OwnerObjectId] AS UserId,
                   CONCAT([OwnerFirstName], ' ', [OwnerLastName]) AS EmployeeName,
                   [RevenueCenterName],
                   [RevenueCenterObjectId] AS RevenueCenterId,
                   CONCAT([AuthorizedByFirstName], ' ', [AuthorizedByLastName]) AS AuthorizedByName
            FROM [Report].[Tips] t
            INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = t.[RevenueCenterObjectId]
            WHERE [TipType] = 'Payout' 
            AND [BusinessDate] BETWEEN @StartDate AND @EndDate
            ORDER BY [LocalCreatedDateTime]
        END
    END
    ELSE
    BEGIN
        SELECT [Name], 
               IIF([ActionType] = 'PayOut', -[Amount], [Amount]) AS Amount, 
               [LocalCreatedDateTime] AS CreatedDateTime, 
               [TerminalName], 
               [UserObjectId] AS UserId,
               CONCAT([FirstName], ' ', [LastName]) AS EmployeeName,
               [RevenueCenterName],
               [RevenueCenterObjectId] AS RevenueCenterId,
               CONCAT([AuthorizedByFirstName], ' ', [AuthorizedByLastName]) AS AuthorizedByName
        FROM [Report].[NoSales] ns
        INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = ns.[RevenueCenterObjectId]
        WHERE [LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate
        AND (([dbo].[HasValues](@UserIds) = 0) OR [UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)))
        AND (([dbo].[HasValues](@TerminalIds) = 0) OR [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)))
        UNION ALL
        SELECT [Name],
               -[Amount] AS Amount,
               [LocalCreatedDateTime] AS CreatedDateTime,
               [TerminalName],
               [OwnerObjectId] AS UserId,
               CONCAT([OwnerFirstName], ' ', [OwnerLastName]) AS EmployeeName,
               [RevenueCenterName],
               [RevenueCenterObjectId] AS RevenueCenterId,
               CONCAT([AuthorizedByFirstName], ' ', [AuthorizedByLastName]) AS AuthorizedByName
        FROM [Report].[Tips] t
        INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = t.[RevenueCenterObjectId]
        WHERE [TipType] = 'Payout' 
        AND [LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate
        AND (([dbo].[HasValues](@UserIds) = 0) OR [OwnerObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)))
        AND (([dbo].[HasValues](@TerminalIds) = 0) OR [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)))
        ORDER BY [LocalCreatedDateTime]
    END

END