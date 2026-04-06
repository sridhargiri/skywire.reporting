CREATE PROCEDURE [dbo].[ClockedInReport]
    @OrganizationTier INT,
    @OrganizationId NVARCHAR(128),
    @SiteIds NVARCHAR(MAX),
    @RevenueCenterIds NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ParsedRevenueCenters TABLE ([Value] NVARCHAR(128))
    DECLARE @HasRevenueCenters BIT
    SELECT @HasRevenueCenters = [dbo].[HasValues](@RevenueCenterIds)
    IF (@HasRevenueCenters = 1)
        INSERT INTO @ParsedRevenueCenters
            SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds)

    DECLARE @ParsedSites TABLE ([Value] NVARCHAR(128))
    DECLARE @HasSites BIT
    SELECT @HasSites = [dbo].[HasValues](@SiteIds)
    IF (@HasSites = 1)
        INSERT INTO @ParsedSites
            SELECT [Value] FROM [dbo].[SplitString](@SiteIds)

    DECLARE @FilteredClockIns TABLE (
        [UserObjectId] NVARCHAR(128) NOT NULL,
        [Name] NVARCHAR(128) NOT NULL,
        [LocalCreatedDateTime] DATETIME2(7) NOT NULL,
        [Balance] DECIMAL(18, 2) NOT NULL,
        [IsCheck] BIT NOT NULL
    )

    IF (@OrganizationTier = 1)
    BEGIN
        IF (@HasRevenueCenters = 1)
        BEGIN
            INSERT INTO @FilteredClockIns
            SELECT
                [UserObjectId],
                CONCAT([LastName], ', ', [FirstName]),
                [LocalCreatedDateTime],
                0.00,
                0
            FROM [Staged].[TimePunches]
                INNER JOIN @ParsedRevenueCenters ON [RevenueCenterObjectId] = [Value]

            INSERT INTO @FilteredClockIns
            SELECT
                oc.[UserObjectId],
                CONCAT(oc.[LastName], ', ', oc.[FirstName]),
                t.[LocalCreatedDateTime],
                ([GrossSalesTotal] + 
                 [InclusiveTaxesTotal] + 
                 [ExclusiveTaxesTotal] + 
                 [AutoGratuitiesTotal] + 
                 [ManualGratuitiesTotal] + 
                 [ServiceChargesTotal] - 
                 [PaymentTotals] -
                 [DiscountsTotal]),
                 1
            FROM [Staged].[OpenChecks] oc
                INNER JOIN @ParsedRevenueCenters ON [RevenueCenterObjectId] = [Value]
                INNER JOIN [Staged].[TimePunches] t ON t.[UserObjectId] = oc.[UserObjectId]
        END

        ELSE IF (@HasSites = 1)
        BEGIN
            INSERT INTO @FilteredClockIns
            SELECT
                [UserObjectId],
                CONCAT([LastName], ', ', [FirstName]),
                [LocalCreatedDateTime],
                0.00,
                0
            FROM [Staged].[TimePunches]
                INNER JOIN @ParsedSites ON [SiteObjectId] = [Value]

            INSERT INTO @FilteredClockIns
            SELECT
                oc.[UserObjectId],
                CONCAT(oc.[LastName], ', ', oc.[FirstName]),
                t.[LocalCreatedDateTime],
                ([GrossSalesTotal] + 
                 [InclusiveTaxesTotal] + 
                 [ExclusiveTaxesTotal] + 
                 [AutoGratuitiesTotal] + 
                 [ManualGratuitiesTotal] + 
                 [ServiceChargesTotal] - 
                 [PaymentTotals] -
                 [DiscountsTotal]),
                 1
            FROM [Staged].[OpenChecks] oc
                INNER JOIN @ParsedSites ON [SiteObjectId] = [Value]
                INNER JOIN [Staged].[TimePunches] t ON t.[UserObjectId] = oc.[UserObjectId]
        END

        ELSE
        BEGIN
            INSERT INTO @FilteredClockIns
            SELECT
                [UserObjectId],
                CONCAT([LastName], ', ', [FirstName]),
                [LocalCreatedDateTime],
                0.00,
                0
            FROM [Staged].[TimePunches]
            WHERE [EnterpriseObjectId] = @OrganizationId 

            INSERT INTO @FilteredClockIns
            SELECT
                oc.[UserObjectId],
                CONCAT(oc.[LastName], ', ', oc.[FirstName]),
                t.[LocalCreatedDateTime],
                ([GrossSalesTotal] + 
                 [InclusiveTaxesTotal] + 
                 [ExclusiveTaxesTotal] + 
                 [AutoGratuitiesTotal] + 
                 [ManualGratuitiesTotal] + 
                 [ServiceChargesTotal] - 
                 [PaymentTotals] -
                 [DiscountsTotal]),
                 1
            FROM [Staged].[OpenChecks] oc
                INNER JOIN [Staged].[TimePunches] t ON t.[UserObjectId] = oc.[UserObjectId]
            WHERE oc.[EnterpriseObjectId] = @OrganizationId
        END
    END

    ELSE IF (@OrganizationTier = 2)
    BEGIN
        IF (@HasRevenueCenters = 1)
        BEGIN
            INSERT INTO @FilteredClockIns
            SELECT
                [UserObjectId],
                CONCAT([LastName], ', ', [FirstName]),
                [LocalCreatedDateTime],
                0.00,
                0
            FROM [Staged].[TimePunches]
                INNER JOIN @ParsedRevenueCenters ON [RevenueCenterObjectId] = [Value]

            INSERT INTO @FilteredClockIns
            SELECT
                oc.[UserObjectId],
                CONCAT(oc.[LastName], ', ', oc.[FirstName]),
                t.[LocalCreatedDateTime],
                ([GrossSalesTotal] + 
                 [InclusiveTaxesTotal] + 
                 [ExclusiveTaxesTotal] + 
                 [AutoGratuitiesTotal] + 
                 [ManualGratuitiesTotal] + 
                 [ServiceChargesTotal] - 
                 [PaymentTotals] -
                 [DiscountsTotal]),
                 1
            FROM [Staged].[OpenChecks] oc
                INNER JOIN @ParsedRevenueCenters ON [RevenueCenterObjectId] = [Value]
                INNER JOIN [Staged].[TimePunches] t ON t.[UserObjectId] = oc.[UserObjectId]
        END

        ELSE
        BEGIN
            INSERT INTO @FilteredClockIns
            SELECT
                [UserObjectId],
                CONCAT([LastName], ', ', [FirstName]),
                [LocalCreatedDateTime],
                0.00,
                0
            FROM [Staged].[TimePunches]
            WHERE [SiteObjectId] = @OrganizationId

            INSERT INTO @FilteredClockIns
            SELECT
                oc.[UserObjectId],
                CONCAT(oc.[LastName], ', ', oc.[FirstName]),
                t.[LocalCreatedDateTime],
                ([GrossSalesTotal] + 
                 [InclusiveTaxesTotal] + 
                 [ExclusiveTaxesTotal] + 
                 [AutoGratuitiesTotal] + 
                 [ManualGratuitiesTotal] + 
                 [ServiceChargesTotal] - 
                 [PaymentTotals] -
                 [DiscountsTotal]),
                 1
            FROM [Staged].[OpenChecks] oc
                INNER JOIN [Staged].[TimePunches] t ON t.[UserObjectId] = oc.[UserObjectId]
            WHERE oc.[SiteObjectId] = @OrganizationId
        END
    END

    ELSE IF (@OrganizationTier = 3)
    BEGIN
        INSERT INTO @FilteredClockIns
        SELECT
            [UserObjectId],
            CONCAT([LastName], ', ', [FirstName]),
            [LocalCreatedDateTime],
            0.00,
            0
        FROM [Staged].[TimePunches]
        WHERE [RevenueCenterObjectId] = @OrganizationId

        INSERT INTO @FilteredClockIns
        SELECT
            oc.[UserObjectId],
            CONCAT(oc.[LastName], ', ', oc.[FirstName]),
            t.[LocalCreatedDateTime],
            ([GrossSalesTotal] + 
             [InclusiveTaxesTotal] + 
             [ExclusiveTaxesTotal] + 
             [AutoGratuitiesTotal] + 
             [ManualGratuitiesTotal] + 
             [ServiceChargesTotal] - 
             [PaymentTotals] -
             [DiscountsTotal]),
             1
        FROM [Staged].[OpenChecks] oc
            INNER JOIN [Staged].[TimePunches] t ON t.[UserObjectId] = oc.[UserObjectId]
        WHERE oc.[RevenueCenterObjectId] = @OrganizationId
    END

    SELECT 
        [Name],
        [LocalCreatedDateTime],
        SUM(
            CASE 
            WHEN [IsCheck] = 1 
                THEN 1 
                ELSE 0 
            END) AS OpenChecks,
        SUM([Balance]) AS OpenBalanceRemaining
    FROM @FilteredClockIns
    GROUP BY [Name], [LocalCreatedDateTime]
    ORDER BY [Name]
END
