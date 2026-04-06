CREATE PROCEDURE [dbo].[TipReportFilterSites]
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

    SELECT @StartDate = [StartDate], @EndDate = [EndDate] 
    FROM [dbo].[CalculateDatesFromDateRangeKey](@DateRangeKey, @StartDate, @EndDate, @LocalTimeZone)

    --- Enterprise Tier
    IF (@OrganizationTier = 1) 
    BEGIN
        IF(@UseBusinessDay = 1)
        BEGIN
            SELECT DISTINCT r.[SiteObjectId] AS ValueMember, r.[SiteName] AS DisplayMember
            FROM [Configuration].[RevenueCenters] r
            INNER JOIN
            (
                SELECT DISTINCT c.[SiteObjectId]
                FROM [Report].[Checks] c
                WHERE c.[EnterpriseObjectId] = @OrganizationId AND
                      c.[BusinessDate] BETWEEN @StartDate AND @EndDate 
            ) AS s
            ON s.[SiteObjectId] = r.[SiteObjectId]
            INNER JOIN
            (
                SELECT DISTINCT t.[SiteObjectId]
                FROM [Report].[Tips] t
                WHERE t.[EnterpriseObjectId] = @OrganizationId AND
                      t.[BusinessDate] BETWEEN @StartDate AND @EndDate
            ) AS t
            ON t.[SiteObjectId] = r.[SiteObjectId]
            ORDER BY r.[SiteName]
        END
        ELSE
        BEGIN
            SELECT DISTINCT r.[SiteObjectId] AS ValueMember, r.[SiteName] AS DisplayMember
            FROM [Configuration].[RevenueCenters] r
            INNER JOIN
            (
                SELECT DISTINCT c.[SiteObjectId]
                FROM [Report].[Checks] c
                WHERE c.[EnterpriseObjectId] = @OrganizationId AND
                      c.[ClosedDateTime] BETWEEN @StartDate AND @EndDate
            ) AS s
            ON s.[SiteObjectId] = r.[SiteObjectId]
            INNER JOIN
            (
                SELECT DISTINCT t.[SiteObjectId]
                FROM [Report].[Tips] t
                WHERE t.[EnterpriseObjectId] = @OrganizationId AND
                      t.[CreatedDateTime] BETWEEN @StartDate AND @EndDate
            ) AS t
            ON t.[SiteObjectId] = r.[SiteObjectId]
            ORDER BY r.[SiteName]
        END
    END

    --- Site Tier
    ELSE IF (@OrganizationTier = 2) 
    BEGIN
        SELECT DISTINCT @OrganizationId AS ValueMember, [SiteName] AS DisplayMember
        FROM [Configuration].[RevenueCenters]
        WHERE [SiteObjectId] = @OrganizationId
    END

    --- Revenue Center Tier
    ELSE IF (@OrganizationTier = 3) 
    BEGIN
        SELECT DISTINCT [SiteObjectId] AS ValueMember, [SiteName] AS DisplayMember
        FROM [Configuration].[RevenueCenters]
        WHERE [ObjectId] = @OrganizationId
    END
END