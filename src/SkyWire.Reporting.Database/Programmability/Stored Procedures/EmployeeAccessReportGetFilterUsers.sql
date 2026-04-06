CREATE PROCEDURE [dbo].[EmployeeAccessReportGetFilterUsers]
    @OrganizationId NVARCHAR(128),
    @OrganizationTier INT,
    @SiteIds NVARCHAR(MAX),
    @RevenueCenterIds NVARCHAR(MAX)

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

    SELECT DISTINCT 
        u.[ObjectId] AS ValueMember, 
        CONCAT([LastName], ', ', [FirstName]) AS DisplayMember
    FROM [Configuration].Users u
    JOIN [Configuration].UserRoles ur ON u.Id = ur.UserId
    JOIN [Configuration].[UserRolePermissions] urp ON urp.[UserRoleId] = ur.[Id]
    JOIN @FilteredOrganizationIds f ON f.[OrganizationId] = urp.[OrganizationObjectId] 
    WHERE u.[IsTerminated] = 0
    ORDER BY CONCAT([LastName], ', ', [FirstName])

END

