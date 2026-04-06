CREATE FUNCTION [dbo].[GetRevenueCenters]
(
	@OrganizationTier INT,
	@OrganizationId NVARCHAR(128),
	@RevenueCenterIds NVARCHAR(MAX),
	@SiteIds NVARCHAR(MAX)
)
RETURNS @RevenueCenters TABLE
(
	[ObjectId] NVARCHAR(128)
)
AS
BEGIN
	-- When on Revenue Center tier no other option is available.
	IF(@OrganizationTier = 3)
	BEGIN
		INSERT INTO @RevenueCenters
		SELECT @OrganizationId AS ObjectId
	END

	-- When selected Revenue Centers exist use them.
	ELSE IF([dbo].[HasValues](@RevenueCenterIds) = 1)
	BEGIN
		INSERT INTO @RevenueCenters
		SELECT DISTINCT [Value]
		FROM [dbo].[SplitString](@RevenueCenterIds)
	END

	-- When on Site tier select all Revenue Centers for Site.
	ELSE IF(@OrganizationTier = 2)
	BEGIN
		INSERT INTO @RevenueCenters
		SELECT DISTINCT [ObjectId]
		FROM [Configuration].[RevenueCenters]
		WHERE [SiteObjectId] = @OrganizationId
	END

	-- When selected Sites exist find Revenue Centers for Site
	ELSE IF([dbo].[HasValues](@SiteIds) = 1)
	BEGIN
		INSERT INTO @RevenueCenters
		SELECT DISTINCT [ObjectId]
		FROM [Configuration].[RevenueCenters]
		WHERE [SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds))
	END

	-- When on Enterprise Tier and nothing is selected return all Revenue Centers
	ELSE IF(@OrganizationTier = 1)
	BEGIN
		INSERT INTO @RevenueCenters
		SELECT DISTINCT [ObjectId]
		FROM [Configuration].[RevenueCenters]
		WHERE [EnterpriseObjectId] = @OrganizationId
	END

	RETURN
END
