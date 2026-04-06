CREATE PROCEDURE [dbo].[OpenCheckReport]
    @OrganizationId NVARCHAR(128),
    @OrganizationTier INT,
    @SiteIds NVARCHAR(MAX),
    @RevenueCenterIds NVARCHAR(MAX),
    @UserIds NVARCHAR(MAX),
    @TerminalIds NVARCHAR(MAX)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ParsedRevenueCenters TABLE ([Value] NVARCHAR(128))
    DECLARE @HasRevenueCenters BIT
    SELECT @HasRevenueCenters = [dbo].[HasValues](@RevenueCenterIds)
    IF (@HasRevenueCenters = 1)
        INSERT INTO @ParsedRevenueCenters
            SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds)

    DECLARE @FilteredOpenChecks TABLE(
        [OrderId] UNIQUEIDENTIFIER NOT NULL,
        [Employee] NVARCHAR(256) NOT NULL,
        [OrderNumber] BIGINT NOT NULL,
        [OriginalOrderNumber] BIGINT NULL,
        [TableName] NVARCHAR(128) NOT NULL,
        [PartyCount] INT NOT NULL,
        [OpenDateTime] DATETIME2 NOT NULL,
        [TimeOpen] TIME NOT NULL,
        [Subtotal] DECIMAL(18,2) NOT NULL,
        [InclusiveTax] DECIMAL(18,2) NOT NULL,
        [ExclusiveTax] DECIMAL(18,2) NOT NULL,
        [Gratuity] DECIMAL(18,2) NOT NULL,
        [ServiceCharges] DECIMAL(18,2) NOT NULL,
        [Discounts] DECIMAL(18,2) NOT NULL,
        [Payments] DECIMAL(18,2) NOT NULL,
        [Amount] DECIMAL(18,2) NOT NULL,
        [UserObjectId] NVARCHAR(128) NOT NULL,
        [TerminalObjectId] NVARCHAR(128) NOT NULL
    )

    -- Enterprise Tier
    IF (@OrganizationTier = 1)
    BEGIN
        IF ([dbo].[HasValues](@RevenueCenterIds) = 1)
        BEGIN
            INSERT INTO @FilteredOpenChecks
            SELECT 
                c.[Id] AS OrderId, 
                c.[LastName] + ', ' + c.[FirstName] AS Employee, 
                c.[OrderNumber] AS OrderNumber, 
                c.[OriginalOrderNumber] AS OriginalOrderNumber, 
                c.[Name] AS TableName,
                SUM(c.[GuestCount]) AS PartyCount, 
                MIN(c.[LocalCreatedDateTime]) AS OpenDateTime, 
                CAST(DATEADD(SECOND, DATEDIFF(SECOND, MIN(c.[LocalCreatedDateTime]), GETDATE()), '1/1/2000') AS TIME) AS TimeOpen,
                SUM(c.[NetSalesTotal]) AS Subtotal, 
                SUM(c.[InclusiveTaxesTotal]) AS InclusiveTax, 
                SUM(c.[ExclusiveTaxesTotal]) AS ExclusiveTax, 
                SUM(c.[AutoGratuitiesTotal] + c.[ManualGratuitiesTotal]) AS Gratuity, 
                SUM(c.[ServiceChargesTotal]) AS ServiceCharges, 
                SUM(c.[DiscountsTotal]) AS Discounts, 
                SUM(c.[PaymentTotals]) AS Payments,
                SUM(c.[NetSalesTotal] + c.[InclusiveTaxesTotal] + c.[ExclusiveTaxesTotal] + c.[ServiceChargesTotal] + c.[DiscountsTotal]) AS Amount,
                c.[UserObjectId],
                c.[TerminalObjectId]

            FROM [Staged].[OpenChecks] c
            WHERE c.[RevenueCenterObjectId] IN (SELECT [Value] FROM @ParsedRevenueCenters)
            GROUP BY 
                c.[Id], 
                c.[LastName] + ', ' + c.[FirstName], 
                c.[OrderNumber], 
                c.[OriginalOrderNumber],
                c.[Name],
                c.[UserObjectId],
                c.[TerminalObjectId]
            ORDER BY c.[OrderNumber]
        END
        ELSE IF ([dbo].[HasValues](@SiteIds) = 1)
        BEGIN
            INSERT INTO @FilteredOpenChecks
            SELECT 
                c.[Id] AS OrderId, 
                c.[LastName] + ', ' + c.[FirstName] AS Employee, 
                c.[OrderNumber] AS OrderNumber, 
                c.[OriginalOrderNumber] AS OriginalOrderNumber, 
                c.[Name] AS TableName,
                SUM(c.[GuestCount]) AS PartyCount, 
                MIN(c.[LocalCreatedDateTime]) AS OpenDateTime, 
                CAST(DATEADD(SECOND, DATEDIFF(SECOND, MIN(c.[LocalCreatedDateTime]), GETDATE()), '1/1/2000') AS TIME) AS TimeOpen,
                SUM(c.[NetSalesTotal]) AS Subtotal, 
                SUM(c.[InclusiveTaxesTotal]) AS InclusiveTax, 
                SUM(c.[ExclusiveTaxesTotal]) AS ExclusiveTax, 
                SUM(c.[AutoGratuitiesTotal] + c.[ManualGratuitiesTotal]) AS Gratuity, 
                SUM(c.[ServiceChargesTotal]) AS ServiceCharges, 
                SUM(c.[DiscountsTotal]) AS Discounts, 
                SUM(c.[PaymentTotals]) AS Payments,
                SUM(c.[NetSalesTotal] + c.[InclusiveTaxesTotal] + c.[ExclusiveTaxesTotal] + c.[ServiceChargesTotal] + c.[DiscountsTotal]) AS Amount,
                c.[UserObjectId],
                c.[TerminalObjectId]

            FROM [Staged].[OpenChecks] c
            WHERE c.[SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds))
            GROUP BY 
                c.[Id], 
                c.[LastName] + ', ' + c.[FirstName], 
                c.[OrderNumber], 
                c.[OriginalOrderNumber],
                c.[Name],
                c.[UserObjectId],
                c.[TerminalObjectId]
            ORDER BY c.[OrderNumber]
        END
        ELSE
        BEGIN
            INSERT INTO @FilteredOpenChecks
            SELECT 
                c.[Id] AS OrderId, 
                c.[LastName] + ', ' + c.[FirstName] AS Employee, 
                c.[OrderNumber] AS OrderNumber, 
                c.[OriginalOrderNumber] AS OriginalOrderNumber, 
                c.[Name] AS TableName,
                SUM(c.[GuestCount]) AS PartyCount, 
                MIN(c.[LocalCreatedDateTime]) AS OpenDateTime, 
                CAST(DATEADD(SECOND, DATEDIFF(SECOND, MIN(c.[LocalCreatedDateTime]), GETDATE()), '1/1/2000') AS TIME) AS TimeOpen,
                SUM(c.[NetSalesTotal]) AS Subtotal, 
                SUM(c.[InclusiveTaxesTotal]) AS InclusiveTax, 
                SUM(c.[ExclusiveTaxesTotal]) AS ExclusiveTax, 
                SUM(c.[AutoGratuitiesTotal] + c.[ManualGratuitiesTotal]) AS Gratuity, 
                SUM(c.[ServiceChargesTotal]) AS ServiceCharges, 
                SUM(c.[DiscountsTotal]) AS Discounts, 
                SUM(c.[PaymentTotals]) AS Payments,
                SUM(c.[NetSalesTotal] + c.[InclusiveTaxesTotal] + c.[ExclusiveTaxesTotal] + c.[ServiceChargesTotal] + c.[DiscountsTotal]) AS Amount,
                c.[UserObjectId],
                c.[TerminalObjectId]

            FROM [Staged].[OpenChecks] c
            WHERE c.[EnterpriseObjectId] = @OrganizationId
            GROUP BY 
                c.[Id], 
                c.[LastName] + ', ' + c.[FirstName], 
                c.[OrderNumber], 
                c.[OriginalOrderNumber],
                c.[Name],
                c.[UserObjectId],
                c.[TerminalObjectId]
            ORDER BY c.[OrderNumber]
        END
    END
    -- Site Tier
    ELSE IF (@OrganizationTier = 2)
    BEGIN
        IF ([dbo].[HasValues](@RevenueCenterIds) = 1)
        BEGIN
            INSERT INTO @FilteredOpenChecks
            SELECT 
                c.[Id] AS OrderId, 
                c.[LastName] + ', ' + c.[FirstName] AS Employee, 
                c.[OrderNumber] AS OrderNumber, 
                c.[OriginalOrderNumber] AS OriginalOrderNumber, 
                c.[Name] AS TableName,
                SUM(c.[GuestCount]) AS PartyCount, 
                MIN(c.[LocalCreatedDateTime]) AS OpenDateTime, 
                CAST(DATEADD(SECOND, DATEDIFF(SECOND, MIN(c.[LocalCreatedDateTime]), GETDATE()), '1/1/2000') AS TIME) AS TimeOpen,
                SUM(c.[NetSalesTotal]) AS Subtotal, 
                SUM(c.[InclusiveTaxesTotal]) AS InclusiveTax, 
                SUM(c.[ExclusiveTaxesTotal]) AS ExclusiveTax, 
                SUM(c.[AutoGratuitiesTotal] + c.[ManualGratuitiesTotal]) AS Gratuity, 
                SUM(c.[ServiceChargesTotal]) AS ServiceCharges, 
                SUM(c.[DiscountsTotal]) AS Discounts, 
                SUM(c.[PaymentTotals]) AS Payments,
                SUM(c.[NetSalesTotal] + c.[InclusiveTaxesTotal] + c.[ExclusiveTaxesTotal] + c.[ServiceChargesTotal] + c.[DiscountsTotal]) AS Amount,
                c.[UserObjectId],
                c.[TerminalObjectId]

            FROM [Staged].[OpenChecks] c
            WHERE c.[RevenueCenterObjectId] IN (SELECT [Value] FROM @ParsedRevenueCenters)
            GROUP BY 
                c.[Id], 
                c.[LastName] + ', ' + c.[FirstName], 
                c.[OrderNumber], 
                c.[OriginalOrderNumber],
                c.[Name],
                c.[UserObjectId],
                c.[TerminalObjectId]
            ORDER BY c.[OrderNumber]
        END
        ELSE
        BEGIN
            INSERT INTO @FilteredOpenChecks
            SELECT 
                c.[Id] AS OrderId, 
                c.[LastName] + ', ' + c.[FirstName] AS Employee, 
                c.[OrderNumber] AS OrderNumber, 
                c.[OriginalOrderNumber] AS OriginalOrderNumber, 
                c.[Name] AS TableName,
                SUM(c.[GuestCount]) AS PartyCount, 
                MIN(c.[LocalCreatedDateTime]) AS OpenDateTime, 
                CAST(DATEADD(SECOND, DATEDIFF(SECOND, MIN(c.[LocalCreatedDateTime]), GETDATE()), '1/1/2000') AS TIME) AS TimeOpen,
                SUM(c.[NetSalesTotal]) AS Subtotal, 
                SUM(c.[InclusiveTaxesTotal]) AS InclusiveTax, 
                SUM(c.[ExclusiveTaxesTotal]) AS ExclusiveTax, 
                SUM(c.[AutoGratuitiesTotal] + c.[ManualGratuitiesTotal]) AS Gratuity, 
                SUM(c.[ServiceChargesTotal]) AS ServiceCharges, 
                SUM(c.[DiscountsTotal]) AS Discounts, 
                SUM(c.[PaymentTotals]) AS Payments,
                SUM(c.[NetSalesTotal] + c.[InclusiveTaxesTotal] + c.[ExclusiveTaxesTotal] + c.[ServiceChargesTotal] + c.[DiscountsTotal]) AS Amount,
                c.[UserObjectId],
                c.[TerminalObjectId]

            FROM [Staged].[OpenChecks] c
            WHERE c.[SiteObjectId] = @OrganizationId
            GROUP BY 
                c.[Id], 
                c.[LastName] + ', ' + c.[FirstName], 
                c.[OrderNumber], 
                c.[OriginalOrderNumber],
                c.[Name],
                c.[UserObjectId],
                c.[TerminalObjectId]
            ORDER BY c.[OrderNumber]
        END
    END
    -- Revenue Center Tier
    ELSE
    BEGIN
        INSERT INTO @FilteredOpenChecks
        SELECT 
            c.[Id] AS OrderId, 
            c.[LastName] + ', ' + c.[FirstName] AS Employee, 
            c.[OrderNumber] AS OrderNumber, 
            c.[OriginalOrderNumber] AS OriginalOrderNumber, 
            c.[Name] AS TableName,
            SUM(c.[GuestCount]) AS PartyCount, 
            MIN(c.[LocalCreatedDateTime]) AS OpenDateTime, 
            CAST(DATEADD(SECOND, DATEDIFF(SECOND, MIN(c.[LocalCreatedDateTime]), GETDATE()), '1/1/2000') AS TIME) AS TimeOpen,
            SUM(c.[NetSalesTotal]) AS Subtotal, 
            SUM(c.[InclusiveTaxesTotal]) AS InclusiveTax, 
            SUM(c.[ExclusiveTaxesTotal]) AS ExclusiveTax, 
            SUM(c.[AutoGratuitiesTotal] + c.[ManualGratuitiesTotal]) AS Gratuity, 
            SUM(c.[ServiceChargesTotal]) AS ServiceCharges, 
            SUM(c.[DiscountsTotal]) AS Discounts, 
            SUM(c.[PaymentTotals]) AS Payments,
            SUM(c.[NetSalesTotal] + c.[InclusiveTaxesTotal] + c.[ExclusiveTaxesTotal] + c.[ServiceChargesTotal] + c.[DiscountsTotal]) AS Amount,
            c.[UserObjectId],
            c.[TerminalObjectId]

        FROM [Staged].[OpenChecks] c
        WHERE c.[RevenueCenterObjectId] = @OrganizationId
        GROUP BY 
            c.[Id], 
            c.[LastName] + ', ' + c.[FirstName], 
            c.[OrderNumber], 
            c.[OriginalOrderNumber],
            c.[Name],
            c.[UserObjectId],
            c.[TerminalObjectId]
        ORDER BY c.[OrderNumber]
    END

    -- User's Filter
    IF ([dbo].[HasValues](@UserIds) = 1)
    BEGIN
        SELECT
            [OrderId],
            [Employee],
            [OrderNumber],
            [OriginalOrderNumber],
            [TableName],
            [PartyCount],
            [OpenDateTime],
            [TimeOpen],
            [Subtotal],
            [InclusiveTax],
            [ExclusiveTax],
            [Gratuity],
            [ServiceCharges],
            [Discounts],
            [Payments],
            [Amount]
        FROM @FilteredOpenChecks c
        WHERE c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
    END

    -- Terminal Filter
    ELSE IF ([dbo].[HasValues](@TerminalIds) = 1)
    BEGIN
        SELECT
            [OrderId],
            [Employee],
            [OrderNumber],
            [OriginalOrderNumber],
            [TableName],
            [PartyCount],
            [OpenDateTime],
            [TimeOpen],
            [Subtotal],
            [InclusiveTax],
            [ExclusiveTax],
            [Gratuity],
            [ServiceCharges],
            [Discounts],
            [Payments],
            [Amount]
        FROM @FilteredOpenChecks c
        WHERE c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
    END

    -- No additional filters
    ELSE
    BEGIN
        SELECT
            [OrderId],
            [Employee],
            [OrderNumber],
            [OriginalOrderNumber],
            [TableName],
            [PartyCount],
            [OpenDateTime],
            [TimeOpen],
            [Subtotal],
            [InclusiveTax],
            [ExclusiveTax],
            [Gratuity],
            [ServiceCharges],
            [Discounts],
            [Payments],
            [Amount]
        FROM @FilteredOpenChecks c
    END
END
