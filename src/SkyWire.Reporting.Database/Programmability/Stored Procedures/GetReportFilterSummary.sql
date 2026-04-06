CREATE PROCEDURE [dbo].[GetReportFilterSummary]
    @OrganizationTier INT,
    @OrganizationId NVARCHAR(128),
    @SelectedEnterpriseId NVARCHAR(128),
    @DateRangeKey NVARCHAR(100),
    @StartDate DATETIME2,
    @EndDate DATETIME2,
    @SiteIds NVARCHAR(MAX),
    @RevenueCenterIds NVARCHAR(MAX),
    @UserIds NVARCHAR(MAX),
    @TerminalIds NVARCHAR(MAX),
    @LocalTimeZone NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Summary NVARCHAR(MAX) = ''
    DECLARE @HasSites BIT,
            @HasRevenueCenters BIT,
            @HasUsers BIT,
            @HasTerminals BIT,
            @LocalStartDate DATETIME2,
            @LocalEndDate DATETIME2

    SELECT @HasSites = [dbo].[HasValues](@SiteIds),
           @HasRevenueCenters = [dbo].[HasValues](@RevenueCenterIds),
           @HasUsers = [dbo].[HasValues](@UserIds),
           @HasTerminals = [dbo].[HasValues](@TerminalIds),
           @LocalStartDate = [Timezone].[UtcToLocal](@StartDate, COALESCE(@LocalTimeZone, 'UTC')),
           @LocalEndDate = [Timezone].[UtcToLocal](@EndDate, COALESCE(@LocalTimeZone, 'UTC'))

    SELECT @Summary = 'Enterprise: ' + [EnterpriseName] + CHAR(13)
    FROM [Configuration].[RevenueCenters] 
    WHERE [EnterpriseObjectId] = @SelectedEnterpriseId

    IF (@HasSites = 0 AND @HasRevenueCenters = 0 AND @HasUsers = 0 AND @HasTerminals = 0) BEGIN
        IF (@OrganizationTier = 2) BEGIN
            SELECT DISTINCT @Summary = @Summary + 'Property: ' + [SiteName] + CHAR(13)
            FROM [Configuration].[RevenueCenters] 
            WHERE [SiteObjectId] = @OrganizationId
        END

        IF (@OrganizationTier = 3) BEGIN
            SELECT DISTINCT @Summary = @Summary + 'Profit Center: ' + [Name] + CHAR(13)
            FROM [Configuration].[RevenueCenters] 
            WHERE [ObjectId] = @OrganizationId
        END
    END

    IF (@HasSites = 1) BEGIN
        SELECT @Summary = @Summary + IIF(CHARINDEX(',', @SiteIds) > 0, 'Properties: ', 'Property: ') + 
            STUFF(
                REPLACE((
                    SELECT DISTINCT '#!' + LTRIM(RTRIM([SiteName])) AS 'data()' 
                    FROM [Configuration].[RevenueCenters] 
                    WHERE [SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds)) 
                    FOR XML PATH('')
                ), ' #!',', '), 
            1, 2, '')
            + CHAR(13)
    END

    IF (@HasRevenueCenters = 1) BEGIN
        SELECT @Summary = @Summary + IIF(CHARINDEX(',', @RevenueCenterIds) > 0, 'Profit Centers: ', 'Profit Center: ') + 
            STUFF(
                REPLACE((
                    SELECT DISTINCT '#!' + LTRIM(RTRIM([Name])) AS 'data()' 
                    FROM [Configuration].[RevenueCenters] 
                    WHERE [ObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
                    FOR XML PATH('')
                ), ' #!',', '), 
            1, 2, '')
            + CHAR(13)
    END

    IF (@HasTerminals = 1) BEGIN
        SELECT @Summary = @Summary + IIF(CHARINDEX(',', @TerminalIds) > 0, 'Terminals: ', 'Terminal: ') + 
            STUFF(
                REPLACE((
                    SELECT DISTINCT '#!' + LTRIM(RTRIM([TerminalName])) AS 'data()' 
                    FROM [Report].[UsersAndTerminalsForAllOrderData] 
                    WHERE [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)) 
                    ORDER BY '#!' + LTRIM(RTRIM([TerminalName]))
                    FOR XML PATH('')
                ), ' #!',', '), 
            1, 2, '')
            + CHAR(13)
    END 

    IF (@HasUsers = 1) BEGIN
        SELECT @Summary = @Summary + IIF(CHARINDEX(',', @UserIds) > 0, 'Employees: ', 'Employee: ') + 
            STUFF(
                REPLACE((
                    SELECT '#!' + LTRIM(RTRIM([FirstName])) + ' ' + LTRIM(RTRIM([LastName])) AS 'data()' 
                    FROM (
                        SELECT DISTINCT [FirstName], [LastName]
                        FROM [Report].[UsersAndTerminalsForAllOrderData]
                        WHERE [UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)) 
                    ) s
                    ORDER BY [LastName], [FirstName]
                    FOR XML PATH('')
                ), ' #!',', '), 
            1, 2, '')
            + CHAR(13)
    END

    DECLARE @IsBusinessDay BIT
	SELECT @IsBusinessDay = [dbo].[CheckBusinessDateKey](@DateRangeKey)

    SELECT @Summary = @Summary + 'Date Range: '
    IF (@IsBusinessDay = 0) BEGIN
        SELECT @Summary = @Summary + FORMAT(@LocalStartDate, 'M/d/yyyy hh:mm tt') + ' - ' + FORMAT(@LocalEndDate, 'M/d/yyyy hh:mm tt')
    END ELSE BEGIN
        SELECT @Summary = @Summary + FORMAT([StartDate], 'M/d/yyyy') + ' - ' + FORMAT([EndDate], 'M/d/yyyy') FROM [dbo].[CalculateDatesFromDateRangeKey](@DateRangeKey, @StartDate, @EndDate, @LocalTimeZone)
    END

    SELECT COALESCE(@Summary, 'No report filters set') AS Summary
END
GO
