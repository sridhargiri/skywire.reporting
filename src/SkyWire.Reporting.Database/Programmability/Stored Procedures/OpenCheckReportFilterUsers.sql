CREATE PROCEDURE [dbo].[OpenCheckReportFilterUsers]
    @OrganizationTier INT,
    @OrganizationId NVARCHAR(128),
    @SiteIds NVARCHAR(MAX),
    @RevenueCenterIds NVARCHAR(MAX),
    @TerminalIds NVARCHAR(MAX)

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
        IF([dbo].[HasValues](@TerminalIds) = 1)
        BEGIN
            SELECT DISTINCT 
                [UserObjectId] AS ValueMember, 
                CONCAT([LastName], ', ', [FirstName]) AS DisplayMember
            FROM [Staged].[OpenChecks]
            WHERE [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            ORDER BY CONCAT([LastName], ', ', [FirstName])
        END
        ELSE IF([dbo].[HasValues](@RevenueCenterIds) = 1)
        BEGIN
            SELECT DISTINCT 
                [UserObjectId] AS ValueMember, 
                CONCAT([LastName], ', ', [FirstName]) AS DisplayMember
            FROM [Staged].[OpenChecks]
            WHERE [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
            ORDER BY CONCAT([LastName], ', ', [FirstName])
        END
    END

    --- Site Tier
    ELSE IF (@OrganizationTier = 2) 
    BEGIN
        IF([dbo].[HasValues](@TerminalIds) = 1)
        BEGIN
            SELECT DISTINCT 
                [UserObjectId] AS ValueMember, 
                CONCAT([LastName], ', ', [FirstName]) AS DisplayMember
            FROM [Staged].[OpenChecks]
            WHERE [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            ORDER BY CONCAT([LastName], ', ', [FirstName])
        END
        ELSE IF([dbo].[HasValues](@RevenueCenterIds) = 1)
        BEGIN
            SELECT DISTINCT 
                [UserObjectId] AS ValueMember, 
                CONCAT([LastName], ', ', [FirstName]) AS DisplayMember
            FROM [Staged].[OpenChecks]
            WHERE [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
            ORDER BY CONCAT([LastName], ', ', [FirstName])
        END
    END

    --- Revenue Center Tier
    ELSE IF (@OrganizationTier = 3)
    BEGIN
        IF([dbo].[HasValues](@TerminalIds) = 1)
        BEGIN
            SELECT DISTINCT 
                [UserObjectId] AS ValueMember, 
                CONCAT([LastName], ', ', [FirstName]) AS DisplayMember
            FROM [Staged].[OpenChecks]
            WHERE [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            ORDER BY CONCAT([LastName], ', ', [FirstName])
        END
        ELSE
        BEGIN
            SELECT DISTINCT 
                [UserObjectId] AS ValueMember, 
                CONCAT([LastName], ', ', [FirstName]) AS DisplayMember
            FROM [Staged].[OpenChecks]
            WHERE [RevenueCenterObjectId] = @OrganizationId
            ORDER BY CONCAT([LastName], ', ', [FirstName])
        END
    END
END
