CREATE PROCEDURE [dbo].[EmployeeAccessReport] 
    @EnterpriseId NVARCHAR(128),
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

    IF ([dbo].[HasValues](@UserIds) = 1)
    BEGIN
        SELECT DISTINCT
            u.[FirstName],
            u.[LastName],
            u.[UserName],
            r.[Name] AS Role,
            r.[OrganizationName] AS OrganizationTier,
            urp.[Name] AS Permission

        FROM [Configuration].[Users] u
        JOIN [Configuration].[UserRoles] r ON u.[Id] = r.[UserId]
        JOIN [Configuration].[UserRolePermissions] urp ON r.[Id] = urp.[UserRoleId]
        JOIN @FilteredOrganizationIds f ON f.[OrganizationId] = urp.[OrganizationObjectId]
        WHERE (u.[ObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)))
            AND u.[IsTerminated] = 0
        ORDER BY u.[LastName], u.[FirstName], r.[OrganizationName], r.[Name], urp.[Name]
    END

    ELSE 
    BEGIN
        SELECT DISTINCT
            u.[FirstName],
            u.[LastName],
            u.[UserName],
            r.[Name] AS Role,
            r.[OrganizationName] AS OrganizationTier,
            urp.[Name] AS Permission

        FROM [Configuration].[Users] u
        JOIN [Configuration].[UserRoles] r ON u.[Id] = r.[UserId]
        JOIN [Configuration].[UserRolePermissions] urp ON r.[Id] = urp.[UserRoleId]
        JOIN @FilteredOrganizationIds f ON f.[OrganizationId] = urp.[OrganizationObjectId]
        WHERE u.[IsTerminated] = 0
        ORDER BY u.[LastName], u.[FirstName], r.[OrganizationName], r.[Name], urp.[Name]
    END
END

