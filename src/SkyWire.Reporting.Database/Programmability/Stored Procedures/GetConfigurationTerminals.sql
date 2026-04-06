CREATE PROCEDURE [dbo].[GetConfigurationTerminals]
    @RevenueCenterIds NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    IF([dbo].[HasValues](@RevenueCenterIds) = 0)
	BEGIN
		RETURN
	END

    DECLARE @ParsedRevenueCenters TABLE ([ObjectId] NVARCHAR(128))
    INSERT INTO @ParsedRevenueCenters
    SELECT [Value]
    FROM [dbo].[SplitString](@RevenueCenterIds)

    SELECT DISTINCT t.[ObjectId] AS ValueMember, t.[Name] AS DisplayMember
    FROM [Configuration].[Terminals] t
    INNER JOIN @ParsedRevenueCenters rc
    ON t.[RevenueCenterObjectId] = rc.[ObjectId]
    ORDER BY t.[Name]
END
