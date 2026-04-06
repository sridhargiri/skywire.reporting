CREATE PROCEDURE [dbo].[TipReportFilterRevenueCenters]
    @OrganizationTier INT,
    @OrganizationId NVARCHAR(128),
    @DateRangeKey NVARCHAR(100),
    @StartDate DATETIME2,
    @EndDate DATETIME2,
    @SiteIds NVARCHAR(MAX),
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
            IF([dbo].[HasValues](@SiteIds) = 1)
            BEGIN
                SELECT DISTINCT r.[ObjectId] AS ValueMember, r.[Name] AS DisplayMember
                FROM [Configuration].[RevenueCenters] r
                INNER JOIN
                (
                    SELECT DISTINCT c.[RevenueCenterObjectId]
                    FROM [Report].[Checks] c
                    WHERE c.[EnterpriseObjectId] = @OrganizationId AND
                          c.[BusinessDate] BETWEEN @StartDate AND @EndDate
                ) AS s
                ON s.[RevenueCenterObjectId] = r.[ObjectId]
                INNER JOIN
                (
                    SELECT DISTINCT t.[RevenueCenterObjectId]
                    FROM [Report].[Tips] t
                    WHERE t.[EnterpriseObjectId] = @OrganizationId AND
                          t.[BusinessDate] BETWEEN @StartDate AND @EndDate
                ) AS t
                ON t.[RevenueCenterObjectId] = r.[ObjectId]
                WHERE r.[SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds))
            ORDER BY r.[Name]
            END
            ELSE
            BEGIN
                SELECT DISTINCT r.[ObjectId] AS ValueMember, r.[Name] AS DisplayMember
                FROM [Configuration].[RevenueCenters] r
                INNER JOIN
                (
                    SELECT DISTINCT c.[RevenueCenterObjectId]
                    FROM [Report].[Checks] c
                    WHERE c.[EnterpriseObjectId] = @OrganizationId AND
                          c.[BusinessDate] BETWEEN @StartDate AND @EndDate
                ) AS s
                ON s.[RevenueCenterObjectId] = r.[ObjectId]
                INNER JOIN
                (
                    SELECT DISTINCT t.[RevenueCenterObjectId]
                    FROM [Report].[Tips] t
                    WHERE t.[EnterpriseObjectId] = @OrganizationId AND
                          t.[BusinessDate] BETWEEN @StartDate AND @EndDate
                ) AS t
                ON t.[RevenueCenterObjectId] = r.[ObjectId]
                ORDER BY r.[Name]
            END
        END
        ELSE
        BEGIN
            IF([dbo].[HasValues](@SiteIds) = 1)
            BEGIN
                SELECT DISTINCT r.[ObjectId] AS ValueMember, r.[Name] AS DisplayMember
                FROM [Configuration].[RevenueCenters] r
                INNER JOIN
                (
                    SELECT DISTINCT c.[RevenueCenterObjectId]
                    FROM [Report].[Checks] c
                    WHERE c.[EnterpriseObjectId] = @OrganizationId AND
                          c.[ClosedDateTime] BETWEEN @StartDate AND @EndDate
                ) AS s
                ON s.[RevenueCenterObjectId] = r.[ObjectId]
                INNER JOIN
                (
                    SELECT DISTINCT t.[RevenueCenterObjectId]
                    FROM [Report].[Tips] t
                    WHERE t.[EnterpriseObjectId] = @OrganizationId AND
                          t.[CreatedDateTime] BETWEEN @StartDate AND @EndDate
                ) AS t
                ON t.[RevenueCenterObjectId] = r.[ObjectId]
                WHERE r.[SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds))
                ORDER BY r.[Name]
            END
            ELSE
            BEGIN
                SELECT r.[ObjectId] AS ValueMember, r.[Name] AS DisplayMember
                FROM [Configuration].[RevenueCenters] r
                INNER JOIN
                (
                    SELECT DISTINCT c.[RevenueCenterObjectId]
                    FROM [Report].[Checks] c
                    WHERE c.[EnterpriseObjectId] = @OrganizationId AND
                          c.[ClosedDateTime] BETWEEN @StartDate AND @EndDate
                ) AS s
                ON s.[RevenueCenterObjectId] = r.[ObjectId]
                INNER JOIN
                (
                    SELECT DISTINCT t.[RevenueCenterObjectId]
                    FROM [Report].[Tips] t
                    WHERE t.[EnterpriseObjectId] = @OrganizationId AND
                          t.[CreatedDateTime] BETWEEN @StartDate AND @EndDate
                ) AS t
                ON t.[RevenueCenterObjectId] = r.[ObjectId]
                ORDER BY r.[Name]
            END
        END
    END

    --- Site Tier
    ELSE IF (@OrganizationTier = 2)
    BEGIN
        IF(@UseBusinessDay = 1)
        BEGIN
            SELECT DISTINCT r.[ObjectId] AS ValueMember, r.[Name] AS DisplayMember
            FROM [Configuration].[RevenueCenters] r
            INNER JOIN
            (
                SELECT DISTINCT c.[RevenueCenterObjectId]
                FROM [Report].[Checks] c
                WHERE c.[SiteObjectId] = @OrganizationId AND
                      c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            ) AS s
            ON s.[RevenueCenterObjectId] = r.[ObjectId]
                INNER JOIN
                (
                    SELECT DISTINCT t.[RevenueCenterObjectId]
                    FROM [Report].[Tips] t
                    WHERE t.[SiteObjectId] = @OrganizationId AND
                          t.[BusinessDate] BETWEEN @StartDate AND @EndDate
                ) AS t
                ON t.[RevenueCenterObjectId] = r.[ObjectId]
            ORDER BY r.[Name]
        END
        ELSE
        BEGIN
            SELECT DISTINCT r.[ObjectId] AS ValueMember, r.[Name] AS DisplayMember
            FROM [Configuration].[RevenueCenters] r
            INNER JOIN
            (
                SELECT DISTINCT c.[RevenueCenterObjectId]
                FROM [Report].[Checks] c
                WHERE c.[SiteObjectId] = @OrganizationId AND
                      c.[ClosedDateTime] BETWEEN @StartDate AND @EndDate 
            ) AS s
            ON s.[RevenueCenterObjectId] = r.[ObjectId]
                INNER JOIN
                (
                    SELECT DISTINCT t.[RevenueCenterObjectId]
                    FROM [Report].[Tips] t
                    WHERE t.[SiteObjectId] = @OrganizationId AND
                          t.[CreatedDateTime] BETWEEN @StartDate AND @EndDate
                ) AS t
                ON t.[RevenueCenterObjectId] = r.[ObjectId]
            ORDER BY r.[Name]
        END
    END

    --- Revenue Center Tier
    ELSE IF (@OrganizationTier = 3)
    BEGIN
        SELECT DISTINCT [ObjectId] AS ValueMember, [Name] AS DisplayMember
        FROM [Configuration].[RevenueCenters]
        WHERE [ObjectId] = @OrganizationId
    END
END