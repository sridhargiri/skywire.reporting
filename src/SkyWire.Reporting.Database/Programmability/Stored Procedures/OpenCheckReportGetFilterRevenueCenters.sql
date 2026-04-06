CREATE PROCEDURE [dbo].[OpenCheckReportGetFilterRevenueCenters]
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
            SELECT DISTINCT
                c.[RevenueCenterObjectId] AS ValueMember, 
                c.[RevenueCenterName] AS DisplayMember
            FROM [Staged].[OpenChecks] c
            WHERE c.[SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds))
            ORDER BY c.[RevenueCenterName]
        END

        ELSE
        BEGIN
            SELECT DISTINCT 
                c.[RevenueCenterObjectId] AS ValueMember, 
                c.[RevenueCenterName] AS DisplayMember
            FROM [Staged].[OpenChecks] c
            WHERE c.[EnterpriseObjectId] = @OrganizationId
            ORDER BY c.[RevenueCenterName]
        END
    END

    --- Site Tier
    ELSE IF (@OrganizationTier = 2)
    BEGIN
        SELECT DISTINCT
            c.[RevenueCenterObjectId] AS ValueMember, 
            c.[RevenueCenterName] AS DisplayMember
        FROM [Staged].[OpenChecks] c
        WHERE c.[SiteObjectId] = @OrganizationId
        ORDER BY c.[RevenueCenterName]
    END

    --- Revenue Center Tier
    ELSE IF (@OrganizationTier = 3)
    BEGIN
        SELECT DISTINCT
            c.[RevenueCenterObjectId] AS ValueMember, 
            c.[RevenueCenterName] AS DisplayMember
        FROM [Staged].[OpenChecks] c
        WHERE c.[RevenueCenterObjectId] = @OrganizationId
    END
END