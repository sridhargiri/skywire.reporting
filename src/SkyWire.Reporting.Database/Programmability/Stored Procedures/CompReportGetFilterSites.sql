CREATE PROCEDURE [dbo].[CompReportGetFilterSites]
    @OrganizationTier INT,
    @OrganizationId NVARCHAR(128),
    @DateRangeKey NVARCHAR(100),
    @StartDate DATETIME2,
    @EndDate DATETIME2,
    @LocalTimeZone NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @UseBusinessDay BIT = 0
    SELECT @UseBusinessDay = [dbo].[CheckBusinessDateKey](@DateRangeKey)

    SELECT @StartDate = [StartDate], @EndDate = [EndDate] FROM [dbo].[CalculateDatesFromDateRangeKey](@DateRangeKey, @StartDate, @EndDate, @LocalTimeZone)

    
    IF (@OrganizationTier = 1) -- Enterprise Tier
        SELECT DISTINCT o.[SiteObjectId] AS ValueMember, o.[SiteName] AS DisplayMember
        FROM [Report].[Sales] s
            INNER JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
            INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]
            INNER JOIN [Report].[Discounts] d ON s.[Id] = d.[SaleId]
        WHERE (
                (@UseBusinessDay = 0  AND d.[CreatedDateTime] BETWEEN @StartDate AND @EndDate)
                OR (@UseBusinessDay = 1 AND d.[BusinessDate] BETWEEN @StartDate AND @EndDate)
            )
            AND o.[EnterpriseObjectId] = @OrganizationId
            AND s.[SaleStatus] = 'Comped' 
        ORDER BY DisplayMember

    ELSE IF (@OrganizationTier = 2) -- Site Tier
        SELECT DISTINCT @OrganizationId AS ValueMember, [SiteName] AS DisplayMember
        FROM [Configuration].[RevenueCenters]
        WHERE [SiteObjectId] = @OrganizationId

    ELSE IF (@OrganizationTier = 3) -- Revenue Center Tier
        SELECT DISTINCT [SiteObjectId] AS ValueMember, [SiteName] AS DisplayMember
        FROM [Configuration].[RevenueCenters]
        WHERE [ObjectId] = @OrganizationId
        ORDER BY DisplayMember

END