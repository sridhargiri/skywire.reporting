CREATE PROCEDURE [dbo].[CompReportGetFilterUsers]
    @OrganizationTier INT,
    @OrganizationId NVARCHAR(128),
    @DateRangeKey NVARCHAR(100),
    @StartDate DATETIME2,
    @EndDate DATETIME2,
    @SiteIds NVARCHAR(MAX),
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

    SELECT @StartDate = [StartDate], @EndDate = [EndDate] FROM [dbo].[CalculateDatesFromDateRangeKey](@DateRangeKey, @StartDate, @EndDate, @LocalTimeZone)

    IF (@OrganizationTier = 1) -- Enterprise Tier
        SELECT DISTINCT d.[UserObjectId] AS ValueMember, d.[LastName] + ', ' + d.[FirstName] AS DisplayMember
        FROM [Report].[Orders] o
            INNER JOIN [Report].[Checks] c ON c.[OrderId] = o.[Id]
            INNER JOIN [Report].[Sales] s ON c.[Id] = s.[CheckId]
            INNER JOIN [Report].[Discounts] d ON  s.[Id] = d.[SaleId]
        WHERE (
                (@UseBusinessDay = 0  AND d.[CreatedDateTime] BETWEEN @StartDate AND @EndDate)
                OR (@UseBusinessDay = 1 AND d.[BusinessDate] BETWEEN @StartDate AND @EndDate)
            )
            AND o.[EnterpriseObjectId] = @OrganizationId
            AND ([dbo].[HasValues](@RevenueCenterIds) = 0 OR o.[RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds)))
            AND ([dbo].[HasValues](@TerminalIds) = 0 OR d.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)))
            AND s.[SaleStatus] = 'Comped' 
        ORDER BY DisplayMember

    ELSE IF (@OrganizationTier = 2) -- Site Tier
        SELECT DISTINCT d.[UserObjectId] AS ValueMember, d.[LastName] + ', ' + d.[FirstName] AS DisplayMember
        FROM [Report].[Orders] o
            INNER JOIN [Report].[Checks] c ON c.[OrderId] = o.[Id]
            INNER JOIN [Report].[Sales] s ON c.[Id] = s.[CheckId]
            INNER JOIN [Report].[Discounts] d ON  s.[Id] = d.[SaleId]
        WHERE (
                (@UseBusinessDay = 0  AND d.[CreatedDateTime] BETWEEN @StartDate AND @EndDate)
                OR (@UseBusinessDay = 1 AND d.[BusinessDate] BETWEEN @StartDate AND @EndDate)
            )
            AND o.[SiteObjectId] = @OrganizationId
            AND ([dbo].[HasValues](@RevenueCenterIds) = 0 OR o.[RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds)))
            AND ([dbo].[HasValues](@TerminalIds) = 0 OR d.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)))
            AND s.[SaleStatus] = 'Comped' 
        ORDER BY DisplayMember

    ELSE IF (@OrganizationTier = 3) -- Revenue Center Tier
        SELECT DISTINCT d.[UserObjectId] AS ValueMember, d.[LastName] + ', ' + d.[FirstName] AS DisplayMember
        FROM [Report].[Orders] o
            INNER JOIN [Report].[Checks] c ON c.[OrderId] = o.[Id]
            INNER JOIN [Report].[Sales] s ON c.[Id] = s.[CheckId]
            INNER JOIN [Report].[Discounts] d ON  s.[Id] = d.[SaleId]
        WHERE (
                (@UseBusinessDay = 0  AND d.[CreatedDateTime] BETWEEN @StartDate AND @EndDate)
                OR (@UseBusinessDay = 1 AND d.[BusinessDate] BETWEEN @StartDate AND @EndDate)
            )
            AND o.[RevenueCenterObjectId] = @OrganizationId
            AND ([dbo].[HasValues](@TerminalIds) = 0 OR d.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)))
            AND s.[SaleStatus] = 'Comped' 
        ORDER BY DisplayMember

END