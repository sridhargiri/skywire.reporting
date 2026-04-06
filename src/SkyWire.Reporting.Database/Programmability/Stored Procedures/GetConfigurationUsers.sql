CREATE PROCEDURE [dbo].[GetConfigurationUsers]
    @EnterpriseId NVARCHAR(128),
    @SiteIds NVARCHAR(MAX),
    @RevenueCenterIds NVARCHAR(MAX),
    @EmployeeOrganizationTiers NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    IF (LEN(COALESCE(@EmployeeOrganizationTiers, '')) = 0)
    BEGIN
        RETURN
    END

    DECLARE @ParsedRevenueCenters TABLE ([ObjectId] NVARCHAR(128))
    DECLARE @ParsedSites TABLE ([ObjectId] NVARCHAR(128))

    DECLARE @IsEnterpriseEmployeeGroupSelected BIT = (SELECT
        CASE
            WHEN CHARINDEX('Enterprise', @EmployeeOrganizationTiers) > 0
            THEN 1
            ELSE 0
        END)

    DECLARE @IsSiteEmployeeGroupSelected BIT = (SELECT
        CASE
            WHEN CHARINDEX('Site', @EmployeeOrganizationTiers) > 0
            THEN 1
            ELSE 0
        END)

    DECLARE @IsRevenueCenterEmployeeGroupSelected BIT = (SELECT
        CASE
            WHEN CHARINDEX('RevenueCenter', @EmployeeOrganizationTiers) > 0
            THEN 1
            ELSE 0
        END)

    INSERT INTO @ParsedRevenueCenters
    SELECT [Value]
    FROM [dbo].[SplitString](@RevenueCenterIds)

    IF (@IsSiteEmployeeGroupSelected = 1)
    BEGIN
        INSERT INTO @ParsedSites
        SELECT [Value]
        FROM [dbo].[SplitString](@SiteIds) s
        UNION
        SELECT DISTINCT rc.[SiteObjectId]
        FROM [Configuration].[RevenueCenters] rc
        INNER JOIN @ParsedRevenueCenters prc
        ON rc.[ObjectId] = prc.[ObjectId]
    END

    ;WITH userRoles (UserObjectId, DisplayName, OrganizationObjectId)
    AS (
        SELECT u.[ObjectId], u.[LastName] + ', ' + u.[FirstName], r.[OrganizationObjectId]
        FROM [Configuration].[UserRoles] r
        INNER JOIN [Configuration].[Users] u
        ON u.[Id] = r.[UserId]
    )
    SELECT DISTINCT [UserObjectId] AS ValueMember, [DisplayName] AS DisplayMember
    FROM (
        -- Enterprise Users
        SELECT [UserObjectId], [DisplayName]
        FROM userRoles AS r
        WHERE 
            @IsEnterpriseEmployeeGroupSelected = 1 AND 
            r.[OrganizationObjectId] = @EnterpriseId
        -- Site Users
        UNION
        SELECT [UserObjectId], [DisplayName]
        FROM userRoles AS r
        INNER JOIN @ParsedSites s
        ON s.[ObjectId] = r.[OrganizationObjectId]
        WHERE @IsSiteEmployeeGroupSelected = 1
        -- Revenue Center Users
        UNION
        SELECT [UserObjectId], [DisplayName]
        FROM userRoles AS r
        INNER JOIN @ParsedRevenueCenters rc
        ON rc.[ObjectId] = r.[OrganizationObjectId]
        WHERE @IsRevenueCenterEmployeeGroupSelected = 1
    ) u
    ORDER BY [DisplayMember]
END
