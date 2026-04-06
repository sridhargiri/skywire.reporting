CREATE PROCEDURE [dbo].[GetReportFilterUsers]
    @OrganizationTier INT,
    @OrganizationId NVARCHAR(128),
    @DateRangeKey NVARCHAR(100),
    @StartDate DATETIME2,
    @EndDate DATETIME2,
    @SiteIds NVARCHAR(MAX),
    @RevenueCenterIds NVARCHAR(MAX),
    @TerminalIds NVARCHAR(MAX),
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

    --- Enterprise Tier
    IF (@OrganizationTier = 1)
    BEGIN
        IF(@UseBusinessDay = 1)
        BEGIN
            IF([dbo].[HasValues](@TerminalIds) = 1)
            BEGIN
                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [UserObjectId], [FirstName], [LastName]
                    FROM [Report].[Checks]
                    WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                          [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))

                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [AmountOwnerUserObjectId], [AmountOwnerFirstName], [AmountOwnerLastName]
                    FROM [Report].[Payments]
                    WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                          [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            END
            ELSE IF([dbo].[HasValues](@RevenueCenterIds) = 1)
            BEGIN
                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [UserObjectId], [FirstName], [LastName]
                    FROM [Report].[Checks] 
                    WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                          [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))

                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [AmountOwnerUserObjectId], [AmountOwnerFirstName], [AmountOwnerLastName]
                    FROM [Report].[Payments]
                    WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                          [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
            END
        END
        ELSE
        BEGIN
            IF([dbo].[HasValues](@TerminalIds) = 1)
            BEGIN
                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [UserObjectId], [FirstName], [LastName]
                    FROM [Report].[Checks]
                    WHERE [ClosedDateTime] BETWEEN @StartDate AND @EndDate AND
                          [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))

                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [AmountOwnerUserObjectId], [AmountOwnerFirstName], [AmountOwnerLastName]
                    FROM [Report].[Payments]
                    WHERE [CreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                          [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            END
            ELSE IF([dbo].[HasValues](@RevenueCenterIds) = 1)
            BEGIN
                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [UserObjectId], [FirstName], [LastName]
                    FROM [Report].[Checks]
                    WHERE [ClosedDateTime] BETWEEN @StartDate AND @EndDate AND
                          [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))

                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [AmountOwnerUserObjectId], [AmountOwnerFirstName], [AmountOwnerLastName]
                    FROM [Report].[Payments]
                    WHERE [CreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                          [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
            END
        END
    END

    --- Site Tier
    ELSE IF (@OrganizationTier = 2) 
    BEGIN
        IF(@UseBusinessDay = 1)
        BEGIN
            IF([dbo].[HasValues](@TerminalIds) = 1)
            BEGIN
                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [UserObjectId], [FirstName], [LastName]
                    FROM [Report].[Checks]
                    WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                          [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))

                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [AmountOwnerUserObjectId], [AmountOwnerFirstName], [AmountOwnerLastName]
                    FROM [Report].[Payments]
                    WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                          [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            END
            ELSE IF([dbo].[HasValues](@RevenueCenterIds) = 1)
            BEGIN
                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [UserObjectId], [FirstName], [LastName]
                    FROM [Report].[Checks]
                    WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                          [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))

                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [AmountOwnerUserObjectId], [AmountOwnerFirstName], [AmountOwnerLastName]
                    FROM [Report].[Payments]
                    WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                          [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
            END
        END
        ELSE
        BEGIN
            IF([dbo].[HasValues](@TerminalIds) = 1)
            BEGIN
                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [UserObjectId], [FirstName], [LastName]
                    FROM [Report].[Checks]
                    WHERE [ClosedDateTime] BETWEEN @StartDate AND @EndDate AND
                          [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))

                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [AmountOwnerUserObjectId], [AmountOwnerFirstName], [AmountOwnerLastName]
                    FROM [Report].[Payments]
                    WHERE [CreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                          [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            END
            ELSE IF([dbo].[HasValues](@RevenueCenterIds) = 1)
            BEGIN
                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [UserObjectId], [FirstName], [LastName]
                    FROM [Report].[Checks]
                    WHERE [ClosedDateTime] BETWEEN @StartDate AND @EndDate AND
                          [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))

                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [AmountOwnerUserObjectId], [AmountOwnerFirstName], [AmountOwnerLastName]
                    FROM [Report].[Payments]
                    WHERE [CreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                          [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
            END
        END
    END

    --- Revenue Center Tier
    ELSE IF (@OrganizationTier = 3)
    BEGIN
        IF(@UseBusinessDay = 1)
        BEGIN
            IF([dbo].[HasValues](@TerminalIds) = 1)
            BEGIN
                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [UserObjectId], [FirstName], [LastName]
                    FROM [Report].[Checks]
                    WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                          [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))

                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [AmountOwnerUserObjectId], [AmountOwnerFirstName], [AmountOwnerLastName]
                    FROM [Report].[Payments]
                    WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                          [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            END
            ELSE
            BEGIN
                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [UserObjectId], [FirstName], [LastName]
                    FROM [Report].[Checks]
                    WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                          [RevenueCenterObjectId] = @OrganizationId

                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [AmountOwnerUserObjectId], [AmountOwnerFirstName], [AmountOwnerLastName]
                    FROM [Report].[Payments]
                    WHERE [BusinessDate] BETWEEN @StartDate AND @EndDate AND
                          [RevenueCenterObjectId] = @OrganizationId
            END
        END
        ELSE
        BEGIN
            IF([dbo].[HasValues](@TerminalIds) = 1)
            BEGIN
                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [UserObjectId], [FirstName], [LastName]
                    FROM [Report].[Checks]
                    WHERE [ClosedDateTime] BETWEEN @StartDate AND @EndDate AND
                          [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))

                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [AmountOwnerUserObjectId], [AmountOwnerFirstName], [AmountOwnerLastName]
                    FROM [Report].[Payments]
                    WHERE [CreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                          [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
            END
            ELSE
            BEGIN
                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [UserObjectId], [FirstName], [LastName]
                    FROM [Report].[Checks]
                    WHERE [ClosedDateTime] BETWEEN @StartDate AND @EndDate AND
                          [RevenueCenterObjectId] = @OrganizationId

                INSERT INTO #Users ([ObjectId], [FirstName], [LastName])
                    SELECT DISTINCT [AmountOwnerUserObjectId], [AmountOwnerFirstName], [AmountOwnerLastName]
                    FROM [Report].[Payments]
                    WHERE [CreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                          [RevenueCenterObjectId] = @OrganizationId
            END
        END
    END

    SELECT DISTINCT [ObjectId] AS ValueMember, CONCAT([LastName], ', ', [FirstName]) AS DisplayMember
    FROM #Users
    ORDER BY DisplayMember
END
