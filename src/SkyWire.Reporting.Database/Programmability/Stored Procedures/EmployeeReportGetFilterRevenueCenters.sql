CREATE PROCEDURE [dbo].[EmployeeReportGetFilterRevenueCenters]
    @OrganizationTier INT,
    @OrganizationId NVARCHAR(128),
    @SiteIds NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    --- Enterprise Tier
    IF (@OrganizationTier = 1)
    BEGIN
        IF([dbo].[HasValues](@SiteIds) = 1)
        BEGIN
            SELECT r.[ObjectId] AS ValueMember, r.[Name] AS DisplayMember
            FROM [Configuration].[RevenueCenters] r
            WHERE r.[SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds))
            ORDER BY r.[Name]
        END

        ELSE
        BEGIN
            SELECT r.[ObjectId] AS ValueMember, r.[Name] AS DisplayMember
            FROM [Configuration].[RevenueCenters] r
            WHERE r.[EnterpriseObjectId] = @OrganizationId
            ORDER BY r.[Name]
        END
    END

    --- Site Tier
    ELSE IF (@OrganizationTier = 2)
    BEGIN
        SELECT r.[ObjectId] AS ValueMember, r.[Name] AS DisplayMember
        FROM [Configuration].[RevenueCenters] r
        WHERE r.[SiteObjectId] = @OrganizationId
        ORDER BY r.[Name]
    END

    --- Revenue Center Tier
    ELSE IF (@OrganizationTier = 3)
    BEGIN
        SELECT [ObjectId] AS ValueMember, [Name] AS DisplayMember
        FROM [Configuration].[RevenueCenters]
        WHERE [ObjectId] = @OrganizationId
    END
END