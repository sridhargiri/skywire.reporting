CREATE PROCEDURE [dbo].[TipTransferTotalsReport] 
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

    DECLARE @TipType NVARCHAR(8) = 'Transfer',
            @AcceptedStatus NVARCHAR(8) = 'Accepted',
            @PendingStatus NVARCHAR(7) = 'Pending'

    SELECT @StartDate = [StartDate], @EndDate = [EndDate] 
    FROM [dbo].[CalculateDatesFromDateRangeKey](@DateRangeKey, @StartDate, @EndDate, @LocalTimeZone)

    DECLARE @TipTransferTotals TABLE(
        [User] NVARCHAR(128),
        [SentAccepted] DECIMAL(18,2),
        [SentPending] DECIMAL(18,2),
        [ReceivedAccepted] DECIMAL(18,2),
        [ReceivedPending] DECIMAL(18,2),
        [UserObjectId] NVARCHAR(128),
        [TerminalObjectId] NVARCHAR(128)
    )

    IF (@OrganizationTier = 1)
    BEGIN
        IF (@UseBusinessDay = 1)
        BEGIN
            IF ([dbo].[HasValues](@RevenueCenterIds) = 1)
            BEGIN
                -- Owners are inserted with SentAccepted and SentPending as negative values
                INSERT INTO @TipTransferTotals
                SELECT 
                    CONCAT(OwnerFirstName, ' ', OwnerLastName),
                    IIF(t.[TipStatus] = @AcceptedStatus, -t.[Amount], 0),
                    IIF(t.[TipStatus] = @PendingStatus, -t.[Amount], 0),
                    0,
                    0,
                    t.[OwnerObjectId],
                    t.[TerminalObjectId]
                FROM Report.Tips t
                WHERE [TipType] = @TipType
                    AND [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
                    AND [BusinessDate] BETWEEN @StartDate AND @EndDate
                
                -- Affected are inserted with ReceivedAccepted and ReceivedPending as positive values
                INSERT INTO @TipTransferTotals
                SELECT 
                    CONCAT(AffectedFirstName, ' ', AffectedLastName),
                    0,
                    0,
                    IIF(t.[TipStatus] = @AcceptedStatus, t.[Amount], 0),
                    IIF(t.[TipStatus] = @PendingStatus, t.[Amount], 0),
                    t.[AffectedObjectId],
                    t.[TerminalObjectId]
                FROM Report.Tips t
                WHERE [TipType] = @TipType
                    AND [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
                    AND [BusinessDate] BETWEEN @StartDate AND @EndDate

            END
            ELSE IF ([dbo].[HasValues](@SiteIds) = 1)
            BEGIN
                INSERT INTO @TipTransferTotals
                SELECT 
                    CONCAT(OwnerFirstName, ' ', OwnerLastName),
                    IIF(t.[TipStatus] = @AcceptedStatus, -t.[Amount], 0),
                    IIF(t.[TipStatus] = @PendingStatus, -t.[Amount], 0),
                    0,
                    0,
                    t.[OwnerObjectId],
                    t.[TerminalObjectId]
                FROM Report.Tips t
                WHERE [TipType] = @TipType
                    AND [SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds))
                    AND [BusinessDate] BETWEEN @StartDate AND @EndDate

                INSERT INTO @TipTransferTotals
                SELECT 
                    CONCAT(AffectedFirstName, ' ', AffectedLastName),
                    0,
                    0,
                    IIF(t.[TipStatus] = @AcceptedStatus, t.[Amount], 0),
                    IIF(t.[TipStatus] = @PendingStatus, t.[Amount], 0),
                    t.[AffectedObjectId],
                    t.[TerminalObjectId]
                FROM Report.Tips t
                WHERE [TipType] = @TipType
                    AND [SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds))
                    AND [BusinessDate] BETWEEN @StartDate AND @EndDate
            END
            ELSE
            BEGIN
                INSERT INTO @TipTransferTotals
                SELECT 
                    CONCAT(OwnerFirstName, ' ', OwnerLastName),
                    IIF(t.[TipStatus] = @AcceptedStatus, -t.[Amount], 0),
                    IIF(t.[TipStatus] = @PendingStatus, -t.[Amount], 0),
                    0,
                    0,
                    t.[OwnerObjectId],
                    t.[TerminalObjectId]
                FROM Report.Tips t
                WHERE [TipType] = @TipType
                    AND [EnterpriseObjectId] = @OrganizationId
                    AND [BusinessDate] BETWEEN @StartDate AND @EndDate

                INSERT INTO @TipTransferTotals
                SELECT 
                    CONCAT(AffectedFirstName, ' ', AffectedLastName),
                    0,
                    0,
                    IIF(t.[TipStatus] = @AcceptedStatus, t.[Amount], 0),
                    IIF(t.[TipStatus] = @PendingStatus, t.[Amount], 0),
                    t.[AffectedObjectId],
                    t.[TerminalObjectId]
                FROM Report.Tips t
                WHERE [TipType] = @TipType
                    AND [EnterpriseObjectId] = @OrganizationId
                    AND [BusinessDate] BETWEEN @StartDate AND @EndDate
            END
        END
        ELSE
        BEGIN
            IF ([dbo].[HasValues](@RevenueCenterIds) = 1)
            BEGIN
                INSERT INTO @TipTransferTotals
                SELECT 
                    CONCAT(OwnerFirstName, ' ', OwnerLastName),
                    IIF(t.[TipStatus] = @AcceptedStatus, -t.[Amount], 0),
                    IIF(t.[TipStatus] = @PendingStatus, -t.[Amount], 0),
                    0,
                    0,
                    t.[OwnerObjectId],
                    t.[TerminalObjectId]
                FROM Report.Tips t
                WHERE [TipType] = @TipType
                    AND [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
                    AND [LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate

                INSERT INTO @TipTransferTotals
                SELECT 
                    CONCAT(AffectedFirstName, ' ', AffectedLastName),
                    0,
                    0,
                    IIF(t.[TipStatus] = @AcceptedStatus, t.[Amount], 0),
                    IIF(t.[TipStatus] = @PendingStatus, t.[Amount], 0),
                    t.[AffectedObjectId],
                    t.[TerminalObjectId]
                FROM Report.Tips t
                WHERE [TipType] = @TipType
                    AND [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
                    AND [LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate
            END
            ELSE IF ([dbo].[HasValues](@SiteIds) = 1)
            BEGIN
                INSERT INTO @TipTransferTotals
                SELECT 
                    CONCAT(OwnerFirstName, ' ', OwnerLastName),
                    IIF(t.[TipStatus] = @AcceptedStatus, -t.[Amount], 0),
                    IIF(t.[TipStatus] = @PendingStatus, -t.[Amount], 0),
                    0,
                    0,
                    t.[OwnerObjectId],
                    t.[TerminalObjectId]
                FROM Report.Tips t
                WHERE [TipType] = @TipType
                    AND [SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds))
                    AND [LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate

                INSERT INTO @TipTransferTotals
                SELECT 
                    CONCAT(AffectedFirstName, ' ', AffectedLastName),
                    0,
                    0,
                    IIF(t.[TipStatus] = @AcceptedStatus, t.[Amount], 0),
                    IIF(t.[TipStatus] = @PendingStatus, t.[Amount], 0),
                    t.[AffectedObjectId],
                    t.[TerminalObjectId]
                FROM Report.Tips t
                WHERE [TipType] = @TipType
                    AND [SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds))
                    AND [LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate
            END
            ELSE
            BEGIN
                INSERT INTO @TipTransferTotals
                SELECT 
                    CONCAT(OwnerFirstName, ' ', OwnerLastName),
                    IIF(t.[TipStatus] = @AcceptedStatus, -t.[Amount], 0),
                    IIF(t.[TipStatus] = @PendingStatus, -t.[Amount], 0),
                    0,
                    0,
                    t.[OwnerObjectId],
                    t.[TerminalObjectId]
                FROM Report.Tips t
                WHERE [TipType] = @TipType
                    AND [EnterpriseObjectId] = @OrganizationId
                    AND [LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate

                INSERT INTO @TipTransferTotals
                SELECT 
                    CONCAT(AffectedFirstName, ' ', AffectedLastName),
                    0,
                    0,
                    IIF(t.[TipStatus] = @AcceptedStatus, t.[Amount], 0),
                    IIF(t.[TipStatus] = @PendingStatus, t.[Amount], 0),
                    t.[AffectedObjectId],
                    t.[TerminalObjectId]
                FROM Report.Tips t
                WHERE [TipType] = @TipType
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
                INSERT INTO @TipTransferTotals
                SELECT 
                    CONCAT(OwnerFirstName, ' ', OwnerLastName),
                    IIF(t.[TipStatus] = @AcceptedStatus, -t.[Amount], 0),
                    IIF(t.[TipStatus] = @PendingStatus, -t.[Amount], 0),
                    0,
                    0,
                    t.[OwnerObjectId],
                    t.[TerminalObjectId]
                FROM Report.Tips t
                WHERE [TipType] = @TipType
                    AND [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
                    AND [BusinessDate] BETWEEN @StartDate AND @EndDate

                INSERT INTO @TipTransferTotals
                SELECT 
                    CONCAT(AffectedFirstName, ' ', AffectedLastName),
                    0,
                    0,
                    IIF(t.[TipStatus] = @AcceptedStatus, t.[Amount], 0),
                    IIF(t.[TipStatus] = @PendingStatus, t.[Amount], 0),
                    t.[AffectedObjectId],
                    t.[TerminalObjectId]
                FROM Report.Tips t
                WHERE [TipType] = @TipType
                    AND [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
                    AND [BusinessDate] BETWEEN @StartDate AND @EndDate
            END
            ELSE
            BEGIN
                INSERT INTO @TipTransferTotals
                SELECT 
                    CONCAT(OwnerFirstName, ' ', OwnerLastName),
                    IIF(t.[TipStatus] = @AcceptedStatus, -t.[Amount], 0),
                    IIF(t.[TipStatus] = @PendingStatus, -t.[Amount], 0),
                    0,
                    0,
                    t.[OwnerObjectId],
                    t.[TerminalObjectId]
                FROM Report.Tips t
                WHERE [TipType] = @TipType
                    AND [SiteObjectId] = @OrganizationId
                    AND [BusinessDate] BETWEEN @StartDate AND @EndDate

                INSERT INTO @TipTransferTotals
                SELECT 
                    CONCAT(AffectedFirstName, ' ', AffectedLastName),
                    0,
                    0,
                    IIF(t.[TipStatus] = @AcceptedStatus, t.[Amount], 0),
                    IIF(t.[TipStatus] = @PendingStatus, t.[Amount], 0),
                    t.[AffectedObjectId],
                    t.[TerminalObjectId]
                FROM Report.Tips t
                WHERE [TipType] = @TipType
                    AND [SiteObjectId] = @OrganizationId
                    AND [BusinessDate] BETWEEN @StartDate AND @EndDate
            END
        END
        ELSE
        BEGIN
            IF ([dbo].[HasValues](@RevenueCenterIds) = 1)
            BEGIN
                INSERT INTO @TipTransferTotals
                SELECT 
                    CONCAT(OwnerFirstName, ' ', OwnerLastName),
                    IIF(t.[TipStatus] = @AcceptedStatus, -t.[Amount], 0),
                    IIF(t.[TipStatus] = @PendingStatus, -t.[Amount], 0),
                    0,
                    0,
                    t.[OwnerObjectId],
                    t.[TerminalObjectId]
                FROM Report.Tips t
                WHERE [TipType] = @TipType
                    AND [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
                    AND [LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate

                INSERT INTO @TipTransferTotals
                SELECT 
                    CONCAT(AffectedFirstName, ' ', AffectedLastName),
                    0,
                    0,
                    IIF(t.[TipStatus] = @AcceptedStatus, t.[Amount], 0),
                    IIF(t.[TipStatus] = @PendingStatus, t.[Amount], 0),
                    t.[AffectedObjectId],
                    t.[TerminalObjectId]
                FROM Report.Tips t
                WHERE [TipType] = @TipType
                    AND [RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
                    AND [LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate
            END
            ELSE
            BEGIN
                INSERT INTO @TipTransferTotals
                SELECT 
                    CONCAT(OwnerFirstName, ' ', OwnerLastName),
                    IIF(t.[TipStatus] = @AcceptedStatus, -t.[Amount], 0),
                    IIF(t.[TipStatus] = @PendingStatus, -t.[Amount], 0),
                    0,
                    0,
                    t.[OwnerObjectId],
                    t.[TerminalObjectId]
                FROM Report.Tips t
                WHERE [TipType] = @TipType
                    AND [SiteObjectId] = @OrganizationId
                    AND [LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate

                INSERT INTO @TipTransferTotals
                SELECT 
                    CONCAT(AffectedFirstName, ' ', AffectedLastName),
                    0,
                    0,
                    IIF(t.[TipStatus] = @AcceptedStatus, t.[Amount], 0),
                    IIF(t.[TipStatus] = @PendingStatus, t.[Amount], 0),
                    t.[AffectedObjectId],
                    t.[TerminalObjectId]
                FROM Report.Tips t
                WHERE [TipType] = @TipType
                    AND [SiteObjectId] = @OrganizationId
                    AND [LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate
            END
        END
    END
    ELSE
    BEGIN
        IF (@UseBusinessDay = 1)
        BEGIN
            INSERT INTO @TipTransferTotals
            SELECT 
                CONCAT(OwnerFirstName, ' ', OwnerLastName),
                IIF(t.[TipStatus] = @AcceptedStatus, -t.[Amount], 0),
                IIF(t.[TipStatus] = @PendingStatus, -t.[Amount], 0),
                0,
                0,
                t.[OwnerObjectId],
                t.[TerminalObjectId]
            FROM Report.Tips t
            WHERE [TipType] = @TipType
                AND [RevenueCenterObjectId] = @OrganizationId
                AND [BusinessDate] BETWEEN @StartDate AND @EndDate

            INSERT INTO @TipTransferTotals
            SELECT 
                CONCAT(AffectedFirstName, ' ', AffectedLastName),
                0,
                0,
                IIF(t.[TipStatus] = @AcceptedStatus, t.[Amount], 0),
                IIF(t.[TipStatus] = @PendingStatus, t.[Amount], 0),
                t.[AffectedObjectId],
                t.[TerminalObjectId]
            FROM Report.Tips t
            WHERE [TipType] = @TipType
                AND [RevenueCenterObjectId] = @OrganizationId
                AND [BusinessDate] BETWEEN @StartDate AND @EndDate
        END
        ELSE
        BEGIN
            INSERT INTO @TipTransferTotals
            SELECT 
                CONCAT(OwnerFirstName, ' ', OwnerLastName),
                IIF(t.[TipStatus] = @AcceptedStatus, -t.[Amount], 0),
                IIF(t.[TipStatus] = @PendingStatus, -t.[Amount], 0),
                0,
                0,
                t.[OwnerObjectId],
                t.[TerminalObjectId]
            FROM Report.Tips t
            WHERE [TipType] = @TipType
                AND [RevenueCenterObjectId] = @OrganizationId
                AND [LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate

            INSERT INTO @TipTransferTotals
            SELECT 
                CONCAT(AffectedFirstName, ' ', AffectedLastName),
                0,
                0,
                IIF(t.[TipStatus] = @AcceptedStatus, t.[Amount], 0),
                IIF(t.[TipStatus] = @PendingStatus, t.[Amount], 0),
                t.[AffectedObjectId],
                t.[TerminalObjectId]
            FROM Report.Tips t
            WHERE [TipType] = @TipType
                AND [RevenueCenterObjectId] = @OrganizationId
                AND [LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate
        END
    END

    IF ([dbo].[HasValues](@UserIds) = 1 AND [dbo].[HasValues](@TerminalIds) = 1)
    BEGIN
        SELECT
            [User],
            SUM([SentAccepted]) AS SentAccepted,
            SUM([SentPending]) AS SentPending,
            SUM([ReceivedAccepted]) AS ReceivedAccepted,
            SUM([ReceivedPending]) AS ReceivedPending
        FROM @TipTransferTotals
        WHERE [UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
        AND [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
        GROUP BY [User]
        ORDER BY [User]
    END
    ELSE IF ([dbo].[HasValues](@UserIds) = 1)
    BEGIN
        SELECT
            [User],
            SUM([SentAccepted]) AS SentAccepted,
            SUM([SentPending]) AS SentPending,
            SUM([ReceivedAccepted]) AS ReceivedAccepted,
            SUM([ReceivedPending]) AS ReceivedPending
        FROM @TipTransferTotals
        WHERE [UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
        GROUP BY [User]
        ORDER BY [User]
    END
    ELSE IF ([dbo].[HasValues](@TerminalIds) = 1)
    BEGIN
        SELECT
            [User],
            SUM([SentAccepted]) AS SentAccepted,
            SUM([SentPending]) AS SentPending,
            SUM([ReceivedAccepted]) AS ReceivedAccepted,
            SUM([ReceivedPending]) AS ReceivedPending
        FROM @TipTransferTotals
        WHERE [TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
        GROUP BY [User]
        ORDER BY [User]
    END
    ELSE
    BEGIN
        SELECT
            [User],
            SUM([SentAccepted]) AS SentAccepted,
            SUM([SentPending]) AS SentPending,
            SUM([ReceivedAccepted]) AS ReceivedAccepted,
            SUM([ReceivedPending]) AS ReceivedPending
        FROM @TipTransferTotals
        GROUP BY [User]
        ORDER BY [User]
    END
END