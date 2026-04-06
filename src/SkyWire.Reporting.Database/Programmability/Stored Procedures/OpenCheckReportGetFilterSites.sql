CREATE PROCEDURE [dbo].[OpenCheckReportGetFilterSites]
    @OrganizationTier INT,
    @OrganizationId NVARCHAR(128)
AS
BEGIN
    SET NOCOUNT ON;

    --- Enterprise Tier
    IF (@OrganizationTier = 1) 
    BEGIN
        SELECT DISTINCT 
            [SiteObjectId] AS ValueMember, 
            [SiteName] AS DisplayMember
        FROM [Staged].[OpenChecks]
        WHERE [EnterpriseObjectId] = @OrganizationId
        ORDER BY [SiteName]
    END

    --- Site Tier
    ELSE IF (@OrganizationTier = 2) 
    BEGIN
        SELECT DISTINCT 
            @OrganizationId AS ValueMember, 
            [SiteName] AS DisplayMember
        FROM [Staged].[OpenChecks]
        WHERE [SiteObjectId] = @OrganizationId
    END

    --- Revenue Center Tier
    ELSE IF (@OrganizationTier = 3) 
    BEGIN
        SELECT 
            [SiteObjectId] AS ValueMember, 
            [SiteName] AS DisplayMember
        FROM [Staged].[OpenChecks]
        WHERE [RevenueCenterObjectId] = @OrganizationId
    END
END
