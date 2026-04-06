CREATE PROCEDURE [dbo].[EmployeeReport] 
    @SiteIds NVARCHAR(MAX),
    @RevenueCenterIds NVARCHAR(MAX),
    @UserIds NVARCHAR(MAX),
    @OrganizationId NVARCHAR(128),
    @OrganizationTier INT
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @FilteredOrganizationIds TABLE (
        [OrganizationId] NVARCHAR(128) NOT NULL
    )

    IF (@OrganizationTier = 1)
    BEGIN
        IF ([dbo].[HasValues](@RevenueCenterIds) = 1)
        BEGIN
            INSERT INTO @FilteredOrganizationIds
                SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds)
        END

        ELSE IF ([dbo].[HasValues](@SiteIds) = 1)
        BEGIN
            INSERT INTO @FilteredOrganizationIds
                SELECT DISTINCT rc.[SiteObjectId]
                FROM [Configuration].[RevenueCenters] rc
                WHERE rc.[SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds))
            INSERT INTO @FilteredOrganizationIds
                SELECT DISTINCT rc.[ObjectId]
                FROM [Configuration].[RevenueCenters] rc
                WHERE rc.[SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds))
        END

        ELSE
        BEGIN
            INSERT INTO @FilteredOrganizationIds
                SELECT DISTINCT rc.[EnterpriseObjectId]
                FROM [Configuration].[RevenueCenters] rc
                WHERE rc.[EnterpriseObjectId] = @OrganizationId
            INSERT INTO @FilteredOrganizationIds
                SELECT DISTINCT rc.[SiteObjectId]
                FROM [Configuration].[RevenueCenters] rc
                WHERE rc.[EnterpriseObjectId] = @OrganizationId
            INSERT INTO @FilteredOrganizationIds
                SELECT DISTINCT rc.[ObjectId]
                FROM [Configuration].[RevenueCenters] rc
                WHERE rc.[EnterpriseObjectId] = @OrganizationId				      		
        END
    END
    ELSE IF (@OrganizationTier = 2)
    BEGIN
        IF ([dbo].[HasValues](@RevenueCenterIds) = 1)
        BEGIN
            INSERT INTO @FilteredOrganizationIds
                SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds)
        END

        ELSE
        BEGIN
            INSERT INTO @FilteredOrganizationIds
                SELECT DISTINCT rc.[SiteObjectId]
                FROM [Configuration].[RevenueCenters] rc
                WHERE rc.[SiteObjectId] = @OrganizationId
            INSERT INTO @FilteredOrganizationIds
                SELECT DISTINCT rc.[ObjectId]
                FROM [Configuration].[RevenueCenters] rc
                WHERE rc.[SiteObjectId] = @OrganizationId		
        END
    END
    ELSE
    BEGIN
        INSERT INTO @FilteredOrganizationIds
            SELECT @OrganizationId
    END

    -- If matching against UserIds, use list of @UserIds against User's Id
    IF ([dbo].[HasValues](@UserIds) = 1)
    BEGIN
        SELECT DISTINCT
            u.[FirstName],
            u.[LastName],
            u.[PayrollId],
            u.[UserName],
            u.[ScreenName],
            u.[Email],
            CONVERT(DATE, u.[HiredDateTime]) AS HiredDateTime,
            STUFF((SELECT ', ' + r.[Name]
                    FROM [Configuration].[Users] ua
                    JOIN [Configuration].[UserRoles] r ON u.[Id] = r.[UserId]
                    JOIN @FilteredOrganizationIds f ON f.OrganizationId = r.[OrganizationObjectId]
                    WHERE ua.[Id] = u.[Id]
                        AND (ua.[ObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)))
                        ORDER BY r.[Name]
                    FOR XML PATH('')), 1, 2, '') as Roles

        FROM [Configuration].[Users] u
        JOIN [Configuration].[UserRoles] r ON u.[Id] = r.[UserId]
        JOIN @FilteredOrganizationIds f ON f.OrganizationId = r.[OrganizationObjectId]
        WHERE (u.[ObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)))
            AND u.[IsTerminated] = 0
        ORDER BY [LastName]
    END

    -- Else match against @FinalOrganizationIdList against Role's OrganizationObjectId
    ELSE 
    BEGIN
        SELECT DISTINCT
            u.[FirstName],
            u.[LastName],
            u.[PayrollId],
            u.[UserName],
            u.[ScreenName],
            u.[Email],
            CONVERT(DATE, u.[HiredDateTime]) AS HiredDateTime,
            STUFF((SELECT ', ' + r.[Name]
                    FROM [Configuration].[Users] ua
                    JOIN [Configuration].[UserRoles] r ON u.[Id] = r.[UserId]
                    JOIN @FilteredOrganizationIds f ON f.OrganizationId = r.[OrganizationObjectId]
                    WHERE ua.[Id] = u.[Id]
                    ORDER BY r.[Name]
                    FOR XML PATH('')), 1, 2, '') as Roles

        FROM [Configuration].[Users] u
        JOIN [Configuration].[UserRoles] r ON u.[Id] = r.UserId
        JOIN @FilteredOrganizationIds f ON f.OrganizationId = r.[OrganizationObjectId]
        WHERE r.[OrganizationObjectId] IN (SELECT [OrganizationId] FROM @FilteredOrganizationIds)
            AND u.[IsTerminated] = 0
        ORDER BY [LastName]

    END
END