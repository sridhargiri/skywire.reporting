CREATE PROCEDURE [dbo].[OpenCheckReportFilterTerminals]
    @OrganizationTier INT,
    @OrganizationId NVARCHAR(128),
    @SiteIds NVARCHAR(MAX),
    @RevenueCenterIds NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    IF([dbo].[HasValues](@RevenueCenterIds) = 0 AND
	   @OrganizationTier != 3)
	BEGIN
		RETURN
	END

    --- Enterprise Tier
    IF (@OrganizationTier = 1) 
    BEGIN
        SELECT DISTINCT 
            [TerminalObjectId] AS ValueMember, 
            [TerminalName] AS DisplayMember
        FROM [Staged].[OpenChecks]
        WHERE [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
    END

    --- Site Tier
    ELSE IF (@OrganizationTier = 2)
    BEGIN
        SELECT DISTINCT 
            [TerminalObjectId] AS ValueMember, 
            [TerminalName] AS DisplayMember
        FROM [Staged].[OpenChecks]
        WHERE [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
    END

    --- Revenue Center Tier
    ELSE IF (@OrganizationTier = 3)
    BEGIN
        SELECT DISTINCT 
            [TerminalObjectId] AS ValueMember, 
            [TerminalName] AS DisplayMember
        FROM [Staged].[OpenChecks]
        WHERE [RevenueCenterObjectId] = @OrganizationId
    END
END