CREATE PROCEDURE [dbo].[EmployeeReportGetFilterSites]
    @OrganizationTier INT,
    @OrganizationId NVARCHAR(128)
AS
BEGIN
    SET NOCOUNT ON;

    --- Enterprise Tier
    IF (@OrganizationTier = 1) 
    BEGIN
        SELECT DISTINCT r.[SiteObjectId] AS ValueMember, r.[SiteName] AS DisplayMember
        FROM [Configuration].[RevenueCenters] r
        WHERE [EnterpriseObjectId] = @OrganizationId
        ORDER BY r.[SiteName]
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
        SELECT [SiteObjectId] AS ValueMember, [SiteName] AS DisplayMember
        FROM [Configuration].[RevenueCenters]
        WHERE [ObjectId] = @OrganizationId
    END
END

