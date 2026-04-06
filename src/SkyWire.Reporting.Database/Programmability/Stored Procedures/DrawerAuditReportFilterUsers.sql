CREATE PROCEDURE [dbo].[DrawerAuditReportFilterUsers]
    @OrganizationTier INT,
    @OrganizationId NVARCHAR(128),
    @DateRangeKey NVARCHAR(100),
    @StartDate DATETIME2,
    @EndDate DATETIME2,
    @RevenueCenterIds NVARCHAR(MAX),
    @TerminalIds NVARCHAR(MAX),
    @LocalTimeZone NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    IF([dbo].[HasValues](@RevenueCenterIds) = 0 AND
       @OrganizationTier != 3)
    BEGIN
        RETURN
    END

    DECLARE @UseBusinessDay BIT = 0
    SELECT @UseBusinessDay = [dbo].[CheckBusinessDateKey](@DateRangeKey)

    SELECT @StartDate = [StartDate], @EndDate = [EndDate] 
    FROM [dbo].[CalculateDatesFromDateRangeKey](@DateRangeKey, @StartDate, @EndDate, @LocalTimeZone)

    IF(@UseBusinessDay = 1)
    BEGIN
        IF([dbo].[HasValues](@TerminalIds) = 1)
        BEGIN
            SELECT DISTINCT
                [UserObjectId] AS ValueMember, 
                CONCAT([LastName], ', ', [FirstName]) AS DisplayMember
            FROM [Report].[NoSales]
            WHERE [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            AND [BusinessDate] BETWEEN @StartDate AND @EndDate
            UNION
            SELECT DISTINCT 
                [OwnerObjectId] AS ValueMember, 
                CONCAT([OwnerLastName], ', ', [OwnerFirstName]) AS DisplayMember
            FROM [Report].[Tips]
            WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate 
            AND [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            AND [TipType] = 'Payout'
            ORDER BY DisplayMember
        END
        ELSE IF([dbo].[HasValues](@RevenueCenterIds) = 1)
        BEGIN
            SELECT DISTINCT
                [UserObjectId] AS ValueMember, 
                CONCAT([LastName], ', ', [FirstName]) AS DisplayMember
            FROM [Report].[NoSales]
            WHERE [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
            AND [BusinessDate] BETWEEN @StartDate AND @EndDate
            UNION
            SELECT DISTINCT 
                [OwnerObjectId] AS ValueMember, 
                CONCAT([OwnerLastName], ', ', [OwnerFirstName]) AS DisplayMember
            FROM [Report].[Tips]
            WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate 
            AND [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
            AND [TipType] = 'Payout'
            ORDER BY DisplayMember
        END
    END
    ELSE
    BEGIN
        IF([dbo].[HasValues](@TerminalIds) = 1)
        BEGIN
            SELECT DISTINCT
                [UserObjectId] AS ValueMember, 
                CONCAT([LastName], ', ', [FirstName]) AS DisplayMember
            FROM [Report].[NoSales]
            WHERE [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            AND [CreatedDateTime] BETWEEN @StartDate AND @EndDate
            UNION
            SELECT DISTINCT 
                [OwnerObjectId] AS ValueMember, 
                CONCAT([OwnerLastName], ', ', [OwnerFirstName]) AS DisplayMember
            FROM [Report].[Tips]
            WHERE [CreatedDateTime] BETWEEN @StartDate AND @EndDate 
            AND [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            AND [TipType] = 'Payout'
            ORDER BY DisplayMember
        END
        ELSE IF([dbo].[HasValues](@RevenueCenterIds) = 1)
        BEGIN
            SELECT DISTINCT
                [UserObjectId] AS ValueMember, 
                CONCAT([LastName], ', ', [FirstName]) AS DisplayMember
            FROM [Report].[NoSales]
            WHERE [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
            AND [CreatedDateTime] BETWEEN @StartDate AND @EndDate
            UNION
            SELECT DISTINCT 
                [OwnerObjectId] AS ValueMember, 
                CONCAT([OwnerLastName], ', ', [OwnerFirstName]) AS DisplayMember
            FROM [Report].[Tips]
            WHERE [CreatedDateTime] BETWEEN @StartDate AND @EndDate 
            AND [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
            AND [TipType] = 'Payout'
            ORDER BY DisplayMember
        END
    END
END
