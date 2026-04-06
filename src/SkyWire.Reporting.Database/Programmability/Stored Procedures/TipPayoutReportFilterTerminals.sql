CREATE PROCEDURE [dbo].[TipPayoutReportFilterTerminals]
    @OrganizationTier INT,
    @OrganizationId NVARCHAR(128),
    @DateRangeKey NVARCHAR(100),
    @StartDate DATETIME2,
    @EndDate DATETIME2,
    @SiteIds NVARCHAR(MAX),
    @RevenueCenterIds NVARCHAR(MAX),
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

    --- Enterprise Tier
    IF (@OrganizationTier = 1) 
    BEGIN
        IF(@UseBusinessDay = 1)
        BEGIN
            SELECT DISTINCT 
                [TerminalObjectId] AS ValueMember, 
                [TerminalName] AS DisplayMember
            FROM [Report].[Tips]
            WHERE [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
                AND [BusinessDate] BETWEEN @StartDate AND @EndDate
                AND [TipType] = 'Payout'
        END
        ELSE
        BEGIN
            SELECT DISTINCT 
                [TerminalObjectId] AS ValueMember, 
                [TerminalName] AS DisplayMember
            FROM [Report].[Tips]
            WHERE [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
                AND [CreatedDateTime] BETWEEN @StartDate AND @EndDate
                AND [TipType] = 'Payout'
        END
    END

    --- Site Tier
    ELSE IF (@OrganizationTier = 2)
    BEGIN
        IF(@UseBusinessDay = 1)
        BEGIN
            SELECT DISTINCT 
                [TerminalObjectId] AS ValueMember, 
                [TerminalName] AS DisplayMember
            FROM [Report].[Tips]
            WHERE [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
                AND [BusinessDate] BETWEEN @StartDate AND @EndDate
                AND [TipType] = 'Payout'
        END
        ELSE
        BEGIN
            SELECT DISTINCT 
                [TerminalObjectId] AS ValueMember, 
                [TerminalName] AS DisplayMember
            FROM [Report].[Tips]
            WHERE [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
                AND [CreatedDateTime] BETWEEN @StartDate AND @EndDate
                AND [TipType] = 'Payout'
        END
    END

    --- Revenue Center Tier
    ELSE IF (@OrganizationTier = 3)
    BEGIN
        IF(@UseBusinessDay = 1)
        BEGIN
            SELECT DISTINCT 
                [TerminalObjectId] AS ValueMember, 
                [TerminalName] AS DisplayMember
            FROM [Report].[Tips]
            WHERE [RevenueCenterObjectId] = @OrganizationId
                AND [BusinessDate] BETWEEN @StartDate AND @EndDate
                AND [TipType] = 'Payout'
        END
        ELSE
        BEGIN
            SELECT DISTINCT 
                [TerminalObjectId] AS ValueMember, 
                [TerminalName] AS DisplayMember
            FROM [Report].[Tips]
            WHERE [RevenueCenterObjectId] = @OrganizationId
                AND [CreatedDateTime] BETWEEN @StartDate AND @EndDate
                AND [TipType] = 'Payout'
        END

    END
END
