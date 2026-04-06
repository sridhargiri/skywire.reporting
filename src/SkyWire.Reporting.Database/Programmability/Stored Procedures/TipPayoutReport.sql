CREATE PROCEDURE [dbo].[TipPayoutReport] 
    @OrganizationId NVARCHAR(128),
    @OrganizationTier INT,
    @DateRangeKey NVARCHAR(100),
    @StartDate DATETIME2,
    @EndDate DATETIME2,
    @SiteIds NVARCHAR(MAX),
    @RevenueCenterIds NVARCHAR(MAX),
    @TerminalIds NVARCHAR(MAX),
    @UserIds NVARCHAR(MAX),
    @LocalTimeZone NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @UseBusinessDay BIT = 0
	SELECT @UseBusinessDay = [dbo].[CheckBusinessDateKey](@DateRangeKey)

    SELECT @StartDate = [StartDate], @EndDate = [EndDate] 
    FROM [dbo].[CalculateDatesFromDateRangeKey](@DateRangeKey, @StartDate, @EndDate, @LocalTimeZone)

    DECLARE @FilteredTipPayouts TABLE(
        [Amount] DECIMAL(18,2) NOT NULL,
        [Recipient] NVARCHAR(128) NOT NULL,
        [Owner] NVARCHAR(128) NOT NULL,
        [LocalCreatedDateTime] DATETIME2 NOT NULL,
        [OwnerObjectId] NVARCHAR(128) NOT NULL,
        [TerminalObjectId] NVARCHAR(128) NOT NULL
    )

    IF (@OrganizationTier = 1)
    BEGIN
        IF (@UseBusinessDay = 1)
        BEGIN
            IF ([dbo].[HasValues](@RevenueCenterIds) = 1)
            BEGIN
                INSERT INTO @FilteredTipPayouts
                SELECT 
                    [Amount], 
                    [AffectedFirstName] + ' ' + [AffectedLastName],
                    [OwnerFirstName] + ' ' + [OwnerLastName],
                    [LocalCreatedDateTime],
                    [OwnerObjectId],
                    [TerminalObjectId]
                FROM [Report].[Tips] t
                WHERE [Amount] != 0
                    AND [TipType] = 'Payout'
                    AND [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
                    AND [BusinessDate] BETWEEN @StartDate AND @EndDate
            END
            ELSE IF ([dbo].[HasValues](@SiteIds) = 1)
            BEGIN
                INSERT INTO @FilteredTipPayouts
                SELECT 
                    [Amount], 
                    [AffectedFirstName] + ' ' + [AffectedLastName],
                    [OwnerFirstName] + ' ' + [OwnerLastName],
                    [LocalCreatedDateTime],
                    [OwnerObjectId],
                    [TerminalObjectId]
                FROM [Report].[Tips]
                WHERE [Amount] != 0
                    AND [TipType] = 'Payout'
                    AND [SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds))
                    AND [BusinessDate] BETWEEN @StartDate AND @EndDate
            END
            ELSE
            BEGIN
                INSERT INTO @FilteredTipPayouts
                SELECT 
                    [Amount], 
                    [AffectedFirstName] + ' ' + [AffectedLastName],
                    [OwnerFirstName] + ' ' + [OwnerLastName],
                    [LocalCreatedDateTime],
                    [OwnerObjectId],
                    [TerminalObjectId]
                FROM [Report].[Tips]
                WHERE [Amount] != 0
                    AND [TipType] = 'Payout'
                    AND [EnterpriseObjectId] = @OrganizationId
                    AND [BusinessDate] BETWEEN @StartDate AND @EndDate
            END
        END
        ELSE
        BEGIN
            IF ([dbo].[HasValues](@RevenueCenterIds) = 1)
            BEGIN
                INSERT INTO @FilteredTipPayouts
                SELECT 
                    [Amount], 
                    [AffectedFirstName] + ' ' + [AffectedLastName],
                    [OwnerFirstName] + ' ' + [OwnerLastName],
                    [LocalCreatedDateTime],
                    [OwnerObjectId],
                    [TerminalObjectId]
                FROM [Report].[Tips]
                WHERE [Amount] != 0
                    AND [TipType] = 'Payout'
                    AND [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
                    AND [LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate
            END
            ELSE IF ([dbo].[HasValues](@SiteIds) = 1)
            BEGIN
                INSERT INTO @FilteredTipPayouts
                SELECT 
                    [Amount], 
                    [AffectedFirstName] + ' ' + [AffectedLastName],
                    [OwnerFirstName] + ' ' + [OwnerLastName],
                    [LocalCreatedDateTime],
                    [OwnerObjectId],
                    [TerminalObjectId]
                FROM [Report].[Tips]
                WHERE [Amount] != 0
                    AND [TipType] = 'Payout'
                    AND [SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds))
                    AND [LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate
            END
            ELSE
            BEGIN
                INSERT INTO @FilteredTipPayouts
                SELECT 
                    [Amount], 
                    [AffectedFirstName] + ' ' + [AffectedLastName],
                    [OwnerFirstName] + ' ' + [OwnerLastName],
                    [LocalCreatedDateTime],
                    [OwnerObjectId],
                    [TerminalObjectId]
                FROM [Report].[Tips]
                WHERE [Amount] != 0
                    AND [TipType] = 'Payout'
                    AND [EnterpriseObjectId] = @OrganizationId
                    AND [LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate
            END
        END
    END
    ELSE IF (@OrganizationTier = 2)
    BEGIN
        IF (@UseBusinessDay = 1)
        BEGIN
            IF ([dbo].[HasValues](@RevenueCenterIds) = 1)
            BEGIN
                INSERT INTO @FilteredTipPayouts
                SELECT 
                    [Amount], 
                    [AffectedFirstName] + ' ' + [AffectedLastName],
                    [OwnerFirstName] + ' ' + [OwnerLastName],
                    [LocalCreatedDateTime],
                    [OwnerObjectId],
                    [TerminalObjectId]
                FROM [Report].[Tips]
                WHERE [Amount] != 0
                    AND [TipType] = 'Payout'
                    AND [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
                    AND [BusinessDate] BETWEEN @StartDate AND @EndDate
            END
            ELSE
            BEGIN
                INSERT INTO @FilteredTipPayouts
                SELECT 
                    [Amount], 
                    [AffectedFirstName] + ' ' + [AffectedLastName],
                    [OwnerFirstName] + ' ' + [OwnerLastName],
                    [LocalCreatedDateTime],
                    [OwnerObjectId],
                    [TerminalObjectId]
                FROM [Report].[Tips]
                WHERE [Amount] != 0
                    AND [TipType] = 'Payout'
                    AND [SiteObjectId] = @OrganizationId
                    AND [BusinessDate] BETWEEN @StartDate AND @EndDate
            END
        END
        ELSE
        BEGIN
            IF ([dbo].[HasValues](@RevenueCenterIds) = 1)
            BEGIN
                INSERT INTO @FilteredTipPayouts
                SELECT 
                    [Amount], 
                    [AffectedFirstName] + ' ' + [AffectedLastName],
                    [OwnerFirstName] + ' ' + [OwnerLastName],
                    [LocalCreatedDateTime],
                    [OwnerObjectId],
                    [TerminalObjectId]
                FROM [Report].[Tips]
                WHERE [Amount] != 0
                    AND [TipType] = 'Payout'
                    AND [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
                    AND [LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate
            END
            ELSE
            BEGIN
                INSERT INTO @FilteredTipPayouts
                SELECT 
                    [Amount], 
                    [AffectedFirstName] + ' ' + [AffectedLastName],
                    [OwnerFirstName] + ' ' + [OwnerLastName],
                    [LocalCreatedDateTime],
                    [OwnerObjectId],
                    [TerminalObjectId]
                FROM [Report].[Tips]
                WHERE [Amount] != 0
                    AND [TipType] = 'Payout'
                    AND [SiteObjectId] = @OrganizationId
                    AND [LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate
            END
        END
    END
    ELSE
    BEGIN
        IF (@UseBusinessDay = 1)
        BEGIN
            INSERT INTO @FilteredTipPayouts
            SELECT 
                [Amount], 
                [AffectedFirstName] + ' ' + [AffectedLastName],
                [OwnerFirstName] + ' ' + [OwnerLastName],
                [LocalCreatedDateTime],
                [OwnerObjectId],
                [TerminalObjectId]
            FROM [Report].[Tips]
            WHERE [Amount] != 0
                AND [TipType] = 'Payout'
                AND [RevenueCenterObjectId] = @OrganizationId
                AND [BusinessDate] BETWEEN @StartDate AND @EndDate
        END
        ELSE
        BEGIN
            INSERT INTO @FilteredTipPayouts
            SELECT 
                [Amount], 
                [AffectedFirstName] + ' ' + [AffectedLastName],
                [OwnerFirstName] + ' ' + [OwnerLastName],
                [LocalCreatedDateTime],
                [OwnerObjectId],
                [TerminalObjectId]
            FROM [Report].[Tips]
            WHERE [Amount] != 0
                AND [TipType] = 'Payout'
                AND [RevenueCenterObjectId] = @OrganizationId
                AND [LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate
        END
    END

	IF ([dbo].[HasValues](@UserIds) = 1 AND [dbo].[HasValues](@TerminalIds) = 1)
    BEGIN
        SELECT
            [Amount],
            [Recipient],
            [Owner],
            [LocalCreatedDateTime]
        FROM @FilteredTipPayouts
        WHERE [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
        AND [OwnerObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
        ORDER BY 
            [Owner],
            [Recipient],
            [LocalCreatedDateTime] DESC
    END
    ELSE IF ([dbo].[HasValues](@UserIds) = 1)
    BEGIN
        SELECT
            [Amount],
            [Recipient],
            [Owner],
            [LocalCreatedDateTime]
        FROM @FilteredTipPayouts
        WHERE [OwnerObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
        ORDER BY 
            [Owner],
            [Recipient],
            [LocalCreatedDateTime] DESC
    END
    ELSE IF ([dbo].[HasValues](@TerminalIds) = 1)
    BEGIN
        SELECT
            [Amount],
            [Recipient],
            [Owner],
            [LocalCreatedDateTime]
        FROM @FilteredTipPayouts
        WHERE [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
        ORDER BY 
            [Owner],
            [Recipient],
            [LocalCreatedDateTime] DESC
    END
    ELSE
    BEGIN
        SELECT
            [Amount],
            [Recipient],
            [Owner],
            [LocalCreatedDateTime]
        FROM @FilteredTipPayouts
        ORDER BY 
            [Owner],
            [Recipient],
            [LocalCreatedDateTime] DESC
    END
END