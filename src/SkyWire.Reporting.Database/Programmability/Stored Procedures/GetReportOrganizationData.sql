CREATE PROCEDURE [dbo].[GetReportOrganizationData]
    @OrganizationId NVARCHAR(128),
    @OrganizationTier INT
    AS

BEGIN
    IF(@OrganizationTier = 1)
    BEGIN
        SELECT DISTINCT
            [EnterpriseObjectId] AS ValueMember, 
            [EnterpriseName] AS DisplayMember
        FROM [Configuration].[RevenueCenters]
        WHERE [EnterpriseObjectId] = @OrganizationId		
    END
    ELSE IF (@OrganizationTier = 2)
    BEGIN
        SELECT DISTINCT 
            [SiteObjectId] AS ValueMember, 
            [SiteName] AS DisplayMember
        FROM [Configuration].[RevenueCenters]
        WHERE [SiteObjectId] = @OrganizationId	
    END
    ELSE
    BEGIN
        SELECT DISTINCT
            [ObjectId] AS ValueMember, 
            [Name] AS DisplayMember
        FROM [Configuration].[RevenueCenters]
        WHERE [ObjectId] = @OrganizationId
    END
END