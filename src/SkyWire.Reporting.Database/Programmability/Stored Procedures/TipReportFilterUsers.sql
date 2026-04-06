CREATE PROCEDURE [dbo].[TipReportFilterUsers]
    @OrganizationTier INT,
    @OrganizationId NVARCHAR(128),
    @DateRangeKey NVARCHAR(100),
    @StartDate DATETIME2,
    @EndDate DATETIME2,
    @SiteIds NVARCHAR(MAX),
    @RevenueCenterIds NVARCHAR(MAX),
    @LocalTimeZone NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;

    IF([dbo].[HasValues](@RevenueCenterIds) = 0 AND
	   @OrganizationTier != 3)
	BEGIN
		RETURN
	END

    DECLARE @UseBusinessDay BIT = 0
	SELECT @UseBusinessDay = [dbo].[CheckBusinessDateKey](@DateRangeKey)

    SELECT @StartDate = [StartDate], @EndDate = [EndDate] 
    FROM [dbo].[CalculateDatesFromDateRangeKey](@DateRangeKey, @StartDate, @EndDate, @LocalTimeZone)

    CREATE TABLE #Users
    (
        [ObjectId] NVARCHAR(128),
        [FirstName] NVARCHAR(128),
        [LastName] NVARCHAR(128)
    )
    CREATE INDEX XI_ObjectId ON #Users([ObjectId])
    CREATE INDEX XI_FirstName ON #Users([FirstName])
    CREATE INDEX XI_LastName ON #Users([LastName])

    CREATE TABLE #TipUsers
    (
        [OwnerObjectId] NVARCHAR(128),
        [OwnerFirstName] NVARCHAR(128),
        [OwnerLastName] NVARCHAR(128),
        [AffectedObjectId] NVARCHAR(128),
        [AffectedFirstName] NVARCHAR(128),
        [AffectedLastName] NVARCHAR(128),
        [TipType] NVARCHAR(128),
        [TipStatus] NVARCHAR(128)
    )
    CREATE INDEX XI_OwnerObjectId ON #TipUsers([OwnerObjectId])
    CREATE INDEX XI_AffectedObjectId ON #TipUsers([AffectedObjectId])

    --- Enterprise Tier
    IF (@OrganizationTier = 1)
    BEGIN
        IF(@UseBusinessDay = 1)
        BEGIN
            INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                SELECT DISTINCT [UserObjectId], [FirstName], [LastName]
                FROM [Report].[Checks] 
                WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))

            INSERT INTO #TipUsers
                SELECT DISTINCT [OwnerObjectId], [OwnerFirstName], [OwnerLastName], [AffectedObjectId], [AffectedFirstName], [AffectedLastName], [TipType], [TipStatus]
                FROM [Report].[Tips]
                WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
        END
        ELSE
        BEGIN
            INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                SELECT DISTINCT [UserObjectId], [FirstName], [LastName]
                FROM [Report].[Checks]
                WHERE [ClosedDateTime] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))

            INSERT INTO #TipUsers
                SELECT DISTINCT [OwnerObjectId], [OwnerFirstName], [OwnerLastName], [AffectedObjectId], [AffectedFirstName], [AffectedLastName], [TipType], [TipStatus]
                FROM [Report].[Tips]
                WHERE [CreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
        END
    END

    --- Site Tier
    ELSE IF (@OrganizationTier = 2) 
    BEGIN
        IF(@UseBusinessDay = 1)
        BEGIN
            INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                SELECT DISTINCT [UserObjectId], [FirstName], [LastName]
                FROM [Report].[Checks]
                WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))

            INSERT INTO #TipUsers
                SELECT DISTINCT [OwnerObjectId], [OwnerFirstName], [OwnerLastName], [AffectedObjectId], [AffectedFirstName], [AffectedLastName], [TipType], [TipStatus]
                FROM [Report].[Tips]
                WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
        END
        ELSE
        BEGIN
            INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                SELECT DISTINCT [UserObjectId], [FirstName], [LastName]
                FROM [Report].[Checks]
                WHERE [ClosedDateTime] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))

            INSERT INTO #TipUsers
                SELECT DISTINCT [OwnerObjectId], [OwnerFirstName], [OwnerLastName], [AffectedObjectId], [AffectedFirstName], [AffectedLastName], [TipType], [TipStatus]
                FROM [Report].[Tips]
                WHERE [CreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
        END
    END

    --- Revenue Center Tier
    ELSE IF (@OrganizationTier = 3)
    BEGIN
        IF(@UseBusinessDay = 1)
        BEGIN
            INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                SELECT DISTINCT [UserObjectId], [FirstName], [LastName]
                FROM [Report].[Checks]
                WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] = @OrganizationId

            INSERT INTO #TipUsers
                    SELECT DISTINCT [OwnerObjectId], [OwnerFirstName], [OwnerLastName], [AffectedObjectId], [AffectedFirstName], [AffectedLastName], [TipType], [TipStatus]
                FROM [Report].[Tips]
                WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] = @OrganizationId
        END
        ELSE
        BEGIN
            INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                SELECT DISTINCT [UserObjectId], [FirstName], [LastName]
                FROM [Report].[Checks]
                WHERE [ClosedDateTime] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] = @OrganizationId

            INSERT INTO #TipUsers
                    SELECT DISTINCT [OwnerObjectId], [OwnerFirstName], [OwnerLastName], [AffectedObjectId], [AffectedFirstName], [AffectedLastName], [TipType], [TipStatus]
                FROM [Report].[Tips]
                WHERE [CreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                      [RevenueCenterObjectId] = @OrganizationId
        END
    END

    -- Insert Owner for a pending transfer.
    INSERT INTO #Users
    SELECT DISTINCT [OwnerObjectId], [OwnerFirstName], [OwnerLastName]
    FROM #TipUsers
    WHERE [TipType] = 'Transfer' 

    /*
    Insert Affected for everything else
        1. Accepted Cash Tips
        2. Accepted Paid Out
        3. Accepted Transfer (accepted transfers insert both Owner and Affected)
    */ 
    INSERT INTO #Users
    SELECT DISTINCT [AffectedObjectId], [AffectedFirstName], [AffectedLastName]
    FROM #TipUsers
    WHERE [TipStatus] != 'Pending'

    SELECT DISTINCT [ObjectId] AS ValueMember, CONCAT([LastName], ', ', [FirstName]) AS DisplayMember
    FROM #Users
    ORDER BY DisplayMember
END