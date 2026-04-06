-- This file ensures that the database has the current timezone data
:r timezone_seed_data.sql

DECLARE @POSApplicationId NVARCHAR(36) = '15b35a2e-9d23-443d-a25c-ac65363a66ca'
DECLARE @POSApplicationName NVARCHAR(10) = 'SkyWirePOS'

IF NOT EXISTS(SELECT TOP 1 [MigrationId] FROM [dbo].[__MigrationHistory] WHERE [MigrationId] = '20190918_ObjectIds')
BEGIN
    UPDATE [Report].[Orders]
    SET [ApplicationId] = @POSApplicationId,
        [ApplicationName] = @POSApplicationName

    UPDATE [Report].[Payments]
    SET [ApplicationId] = @POSApplicationId,
        [ApplicationName] = @POSApplicationName

    UPDATE c
    SET c.[EnterpriseObjectId] = o.[EnterpriseObjectId],
        c.[EnterpriseName] = o.[EnterpriseName],
        c.[SiteObjectId] = o.[SiteObjectId],
        c.[SiteName] = o.[SiteName],
        c.[RevenueCenterObjectId] = o.[RevenueCenterObjectId],
        c.[RevenueCenterName] = o.[RevenueCenterName],
        c.[TerminalObjectId] = o.[TerminalObjectId],
        c.[TerminalName] = o.[TerminalName],
        c.[ApplicationId] = @POSApplicationId,
        c.[ApplicationName] = @POSApplicationName
    FROM [Report].[Checks] c
    INNER JOIN [Report].[Orders] o ON o.[Id] = c.[OrderId]

    UPDATE a
    SET a.[EnterpriseObjectId] = c.[EnterpriseObjectId],
        a.[EnterpriseName] = c.[EnterpriseName],
        a.[SiteObjectId] = c.[SiteObjectId],
        a.[SiteName] = c.[SiteName],
        a.[RevenueCenterObjectId] = c.[RevenueCenterObjectId],
        a.[RevenueCenterName] = c.[RevenueCenterName],
        a.[TerminalObjectId] = c.[TerminalObjectId],
        a.[TerminalName] = c.[TerminalName],
        a.[ApplicationId] = @POSApplicationId,
        a.[ApplicationName] = @POSApplicationName
    FROM [Report].[Accounts] a
    INNER JOIN [Report].[Checks] c ON c.[Id] = a.[CheckId]

    UPDATE s
    SET s.[EnterpriseObjectId] = c.[EnterpriseObjectId],
        s.[EnterpriseName] = c.[EnterpriseName],
        s.[SiteObjectId] = c.[SiteObjectId],
        s.[SiteName] = c.[SiteName],
        s.[RevenueCenterObjectId] = c.[RevenueCenterObjectId],
        s.[RevenueCenterName] = c.[RevenueCenterName],
        s.[TerminalObjectId] = c.[TerminalObjectId],
        s.[TerminalName] = c.[TerminalName],
        s.[ApplicationId] = @POSApplicationId,
        s.[ApplicationName] = @POSApplicationName
    FROM [Report].[Sales] s
    INNER JOIN [Report].[Checks] c ON c.[Id] = s.[CheckId]

    UPDATE d
    SET d.[EnterpriseObjectId] = s.[EnterpriseObjectId],
        d.[EnterpriseName] = s.[EnterpriseName],
        d.[SiteObjectId] = s.[SiteObjectId],
        d.[SiteName] = s.[SiteName],
        d.[RevenueCenterObjectId] = s.[RevenueCenterObjectId],
        d.[RevenueCenterName] = s.[RevenueCenterName],
        d.[TerminalObjectId] = s.[TerminalObjectId],
        d.[TerminalName] = s.[TerminalName],
        d.[ApplicationId] = @POSApplicationId,
        d.[ApplicationName] = @POSApplicationName
    FROM [Report].[Discounts] d
    INNER JOIN [Report].[Sales] s ON s.[Id] = d.[SaleId]

    UPDATE g
    SET g.[EnterpriseObjectId] = s.[EnterpriseObjectId],
        g.[EnterpriseName] = s.[EnterpriseName],
        g.[SiteObjectId] = s.[SiteObjectId],
        g.[SiteName] = s.[SiteName],
        g.[RevenueCenterObjectId] = s.[RevenueCenterObjectId],
        g.[RevenueCenterName] = s.[RevenueCenterName],
        g.[TerminalObjectId] = s.[TerminalObjectId],
        g.[TerminalName] = s.[TerminalName],
        g.[ApplicationId] = @POSApplicationId,
        g.[ApplicationName] = @POSApplicationName
    FROM [Report].[Gratuities] g
    INNER JOIN [Report].[Sales] s ON s.[Id] = g.[SaleId]

    UPDATE sc
    SET sc.[EnterpriseObjectId] = s.[EnterpriseObjectId],
        sc.[EnterpriseName] = s.[EnterpriseName],
        sc.[SiteObjectId] = s.[SiteObjectId],
        sc.[SiteName] = s.[SiteName],
        sc.[RevenueCenterObjectId] = s.[RevenueCenterObjectId],
        sc.[RevenueCenterName] = s.[RevenueCenterName],
        sc.[TerminalObjectId] = s.[TerminalObjectId],
        sc.[TerminalName] = s.[TerminalName],
        sc.[ApplicationId] = @POSApplicationId,
        sc.[ApplicationName] = @POSApplicationName
    FROM [Report].[ServiceCharges] sc
    INNER JOIN [Report].[Sales] s ON s.[Id] = sc.[SaleId]

    UPDATE t
    SET t.[EnterpriseObjectId] = s.[EnterpriseObjectId],
        t.[EnterpriseName] = s.[EnterpriseName],
        t.[SiteObjectId] = s.[SiteObjectId],
        t.[SiteName] = s.[SiteName],
        t.[RevenueCenterObjectId] = s.[RevenueCenterObjectId],
        t.[RevenueCenterName] = s.[RevenueCenterName],
        t.[TerminalObjectId] = s.[TerminalObjectId],
        t.[TerminalName] = s.[TerminalName],
        t.[ApplicationId] = @POSApplicationId,
        t.[ApplicationName] = @POSApplicationName
    FROM [Report].[Taxes] t
    INNER JOIN [Report].[Sales] s ON s.[Id] = t.[SaleId]

    UPDATE pa
    SET pa.[EnterpriseObjectId] = p.[EnterpriseObjectId],
        pa.[EnterpriseName] = p.[EnterpriseName],
        pa.[SiteObjectId] = p.[SiteObjectId],
        pa.[SiteName] = p.[SiteName],
        pa.[RevenueCenterObjectId] = p.[RevenueCenterObjectId],
        pa.[RevenueCenterName] = p.[RevenueCenterName],
        pa.[TerminalObjectId] = p.[TerminalObjectId],
        pa.[TerminalName] = p.[TerminalName],
        pa.[ApplicationId] = @POSApplicationId,
        pa.[ApplicationName] = @POSApplicationName
    FROM [Report].[PaymentAccounts] pa
    INNER JOIN [Report].[Payments] p ON p.[Id] = pa.[PaymentId]

    INSERT [__MigrationHistory] 
    VALUES('20190918_ObjectIds', 'Skywire.Pos.Persistence.EntityFramework.MigrationsConfiguration', 0x, '4.25.0.0')
END

IF NOT EXISTS(SELECT TOP 1 [MigrationId] FROM [dbo].[__MigrationHistory] WHERE [MigrationId] = '20191216_OrderGuestCount')
BEGIN
    UPDATE o
    SET o.[GuestsCount] = chck.[GuestsCount]
    FROM [Report].[Orders] o 
        INNER JOIN (
            SELECT c.[OrderId], c.[GuestsCount]
            FROM [Report].[Checks] c
            GROUP BY
                c.[OrderId],
                c.[GuestsCount]
        ) chck ON chck.[OrderId] = o.[Id]

    INSERT [__MigrationHistory] 
    VALUES('20191216_OrderGuestCount', 'Skywire.Pos.Persistence.EntityFramework.MigrationsConfiguration', 0x, '4.26.0.0')
END

IF NOT EXISTS(SELECT TOP 1 [MigrationId] FROM [dbo].[__MigrationHistory] WHERE [MigrationId] = '20200203_GiftCardRevenueType')
BEGIN
    UPDATE [Report].[Sales]
    SET [RevenueTypeName] = 'Gift Card'
    WHERE [SaleType] = 'GiftCard'
    
    INSERT [__MigrationHistory] 
    VALUES('20200203_GiftCardRevenueType', 'Skywire.Pos.Persistence.EntityFramework.MigrationsConfiguration', 0x, '4.26.0.0')
END

IF NOT EXISTS(SELECT TOP 1 [MigrationId] FROM [dbo].[__MigrationHistory] WHERE [MigrationId] = '20200106_Check_Count')
BEGIN
    UPDATE [Staged].[OpenChecks]
    SET [Count] = 1

    UPDATE c
    SET [Count] = IIF(o.[ChildOrderObjectId] IS NOT NULL AND o.[ParentOrderObjectId] IS NOT NULL, -1, 1)
    FROM [Report].[Checks] c
    INNER JOIN [Report].[Orders] o ON o.[Id] = c.[OrderId]

    INSERT [__MigrationHistory] 
    VALUES('20200106_Check_Count', 'Skywire.Pos.Persistence.EntityFramework.MigrationsConfiguration', 0x, '4.27.0.0')
END

IF NOT EXISTS(SELECT TOP 1 [MigrationId] FROM [dbo].[__MigrationHistory] WHERE [MigrationId] = '20201117_BusinessDate')
BEGIN
    UPDATE o
    SET o.[BusinessDate] = c.[BusinessDate]
    FROM [Report].[Orders] o
    INNER JOIN [Report].[Checks] c ON c.[OrderId] = o.[Id]
    WHERE o.[BusinessDate] != c.[BusinessDate]

    UPDATE s
    SET s.[BusinessDate] = c.[BusinessDate]
    FROM [Report].[Sales] s
    INNER JOIN [Report].[Checks] c ON c.[Id] = s.[CheckId]
    WHERE s.[BusinessDate] != c.[BusinessDate]

    UPDATE d
    SET d.[BusinessDate] = c.[BusinessDate]
    FROM [Report].[Discounts] d
    INNER JOIN [Report].[Sales] s ON s.[Id] = d.[SaleId]
    INNER JOIN [Report].[Checks] c ON c.[Id] = s.[CheckId]
    WHERE d.[BusinessDate] != c.[BusinessDate]

    UPDATE g
    SET g.[BusinessDate] = c.[BusinessDate]
    FROM [Report].[Gratuities] g
    INNER JOIN [Report].[Sales] s ON s.[Id] = g.[SaleId]
    INNER JOIN [Report].[Checks] c ON c.[Id] = s.[CheckId]
    WHERE g.[BusinessDate] != c.[BusinessDate]

    UPDATE sc
    SET sc.[BusinessDate] = c.[BusinessDate]
    FROM [Report].[ServiceCharges] sc
    INNER JOIN [Report].[Sales] s ON s.[Id] = sc.[SaleId]
    INNER JOIN [Report].[Checks] c ON c.[Id] = s.[CheckId]
    WHERE sc.[BusinessDate] != c.[BusinessDate]

    UPDATE t
    SET t.[BusinessDate] = c.[BusinessDate]
    FROM [Report].[Taxes] t
    INNER JOIN [Report].[Sales] s ON s.[Id] = t.[SaleId]
    INNER JOIN [Report].[Checks] c ON c.[Id] = s.[CheckId]
    WHERE t.[BusinessDate] != c.[BusinessDate]

    UPDATE a
    SET a.[BusinessDate] = c.[BusinessDate]
    FROM [Report].[Accounts] a
    INNER JOIN [Report].[Checks] c ON c.[Id] = a.[CheckId]
    WHERE a.[BusinessDate] != c.[BusinessDate]

    UPDATE p
    SET p.[BusinessDate] = c.[BusinessDate]
    FROM [Report].[Payments] p
    INNER JOIN [Report].[Checks] c ON c.[Id] = p.[CheckId]
    WHERE p.[BusinessDate] != c.[BusinessDate]

    UPDATE pa
    SET pa.[BusinessDate] = c.[BusinessDate]
    FROM [Report].[PaymentAccounts] pa
    INNER JOIN [Report].[Payments] p ON p.[Id] = pa.[PaymentId]
    INNER JOIN [Report].[Checks] c ON c.[Id] = p.[CheckId]
    WHERE pa.[BusinessDate] != c.[BusinessDate]

    INSERT [__MigrationHistory] 
    VALUES('20201117_BusinessDate', 'Skywire.Pos.Persistence.EntityFramework.MigrationsConfiguration', 0x, '4.28.0.0')
END

IF NOT EXISTS(SELECT TOP 1 [MigrationId] FROM [dbo].[__MigrationHistory] WHERE [MigrationId] = '20210113_ReopenedRefunds')
BEGIN
    UPDATE c
    SET c.[IsRefund] = 0
    FROM [Report].[Orders] o
    INNER JOIN [Report].[Checks] c ON c.[OrderId] = o.[Id]
    INNER JOIN [Report].[Orders] po ON po.[ObjectId] = o.[ParentOrderObjectId]
    INNER JOIN [Report].[Checks] pc ON pc.[OrderId] = po.[Id] AND pc.[Number] = c.[Number]
    WHERE c.[Count] = -1 AND pc.[IsRefund] = 1

    INSERT [__MigrationHistory] 
    VALUES('20210113_ReopenedRefunds', 'Skywire.Pos.Persistence.EntityFramework.MigrationsConfiguration', 0x, '4.29.0.0') 
END

IF NOT EXISTS(SELECT TOP 1 [MigrationId] FROM [dbo].[__MigrationHistory] WHERE [MigrationId] = '20210115_DiscountCountRepeatQuantity')
BEGIN
    WITH counts
    AS (
        SELECT c.[Id] AS CheckId, SUM(sd.[DiscountCount]) AS DiscountCount
        FROM (
            SELECT s.[CheckId], s.[Quantity] * SUM(d.[Quantity]) AS DiscountCount
            FROM [Report].[Sales] s
            INNER JOIN [Report].[Discounts] d ON d.[SaleId] = s.[Id]
            WHERE s.[SaleStatus] = 'None'
            GROUP BY s.[Id], s.[CheckId], s.[Quantity]
        ) sd INNER JOIN [Report].[Checks] c ON c.[Id] = sd.[CheckId]
        GROUP BY c.[Id]
    )
    UPDATE c
    SET c.[DiscountsCount] = counts.[DiscountCount]
    FROM [Report].[Checks] c
    INNER JOIN counts ON counts.[CheckId] = c.[Id]

    INSERT [__MigrationHistory] 
    VALUES('20210115_DiscountCountRepeatQuantity', 'Skywire.Pos.Persistence.EntityFramework.MigrationsConfiguration', 0x, '4.29.0.0') 
END

IF NOT EXISTS(SELECT TOP 1 [MigrationId] FROM [dbo].[__MigrationHistory] WHERE [MigrationId] = '20210119_DrawerAuditReport')
BEGIN
    UPDATE [Report].[NoSales]
    SET [DrawerName] = [Name]

    UPDATE [Report].[NoSales]
    SET [Name] = 'No Sale', 
        [Amount] = 0,
        [ActionType] = 'NoSale'

    INSERT [__MigrationHistory] 
    VALUES('20210119_DrawerAuditReport', 'Skywire.Pos.Persistence.EntityFramework.MigrationsConfiguration', 0x, '4.29.0.0') 
END

IF NOT EXISTS(SELECT TOP 1 [MigrationId] FROM [dbo].[__MigrationHistory] WHERE [MigrationId] = '20210816_ConfigurationTerminals')
BEGIN
    INSERT INTO [Configuration].[Terminals] (
        [ApplicationId], 
        [ApplicationName], 
        [EnterpriseName], 
        [EnterpriseObjectId], 
        [SiteName], 
        [SiteObjectId], 
        [RevenueCenterName], 
        [RevenueCenterObjectId], 
        [Name], 
        [ObjectId])
    SELECT 
        [ApplicationId], 
        [ApplicationName], 
        [EnterpriseName], 
        [EnterpriseObjectId], 
        [SiteName], 
        [SiteObjectId], 
        [RevenueCenterName], 
        [RevenueCenterObjectId], 
        [TerminalName], 
        [TerminalObjectId]
    FROM (
        SELECT
            [ApplicationId], 
            [ApplicationName], 
            [EnterpriseName], 
            [EnterpriseObjectId], 
            [SiteName], 
            [SiteObjectId], 
            [RevenueCenterName], 
            [RevenueCenterObjectId], 
            [TerminalName], 
            [TerminalObjectId],
            row_number() OVER (PARTITION BY [TerminalObjectId] ORDER BY [CreatedDateTime] DESC) AS RowNumber
        FROM (
            SELECT 
                [ApplicationId], 
                [ApplicationName], 
                [EnterpriseName], 
                [EnterpriseObjectId], 
                [SiteName], 
                [SiteObjectId], 
                [RevenueCenterName], 
                [RevenueCenterObjectId], 
                [TerminalName], 
                [TerminalObjectId], 
                [CreatedDateTime],
                row_number() OVER (PARTITION BY [TerminalObjectId] ORDER BY [CreatedDateTime] DESC) AS RowNumber
            FROM [Report].[Orders]
            UNION
            SELECT 
                [ApplicationId], 
                [ApplicationName], 
                [EnterpriseName], 
                [EnterpriseObjectId], 
                [SiteName], 
                [SiteObjectId], 
                [RevenueCenterName], 
                [RevenueCenterObjectId], 
                [TerminalName], 
                [TerminalObjectId], 
                [CreatedDateTime],
                row_number() OVER (PARTITION BY [TerminalObjectId] ORDER BY [CreatedDateTime] DESC) AS RowNumber
            FROM [Report].[Tips]
        ) t
        WHERE [RowNumber] = 1
    ) t
    WHERE [RowNumber] = 1

    INSERT [__MigrationHistory] 
    VALUES('20210816_ConfigurationTerminals', 'Skywire.Pos.Persistence.EntityFramework.MigrationsConfiguration', 0x, '4.31.0.0') 
END

IF NOT EXISTS(SELECT TOP 1 [MigrationId] FROM [dbo].[__MigrationHistory] WHERE [MigrationId] = '20221012_ORDER_CLOSE_TYPE')
BEGIN
    UPDATE [Report].[Orders]
    SET [CloseType] = 0

    INSERT [__MigrationHistory] 
    VALUES('20221012_ORDER_CLOSE_TYPE', 'Skywire.Pos.Persistence.EntityFramework.MigrationsConfiguration', 0x, '4.35.0.0') 
END

IF NOT EXISTS(SELECT TOP 1 [MigrationId] FROM [dbo].[__MigrationHistory] WHERE [MigrationId] = '20230512_SERVICE_CHARGE_CHECKS')
BEGIN
    -- Populates the new CheckId and OrderId columns on service charges table (both are non nullable)
    UPDATE [Report].[ServiceCharges]
    SET [CheckId] = s.[CheckId], [OrderId] = c.[OrderId]
    FROM [Report].[ServiceCharges] sc
    INNER JOIN [Report].[Sales] s ON s.[Id] = sc.[SaleId]
    INNER JOIN [Report].[Checks] c ON c.[Id] = s.[CheckId]
    
    INSERT [__MigrationHistory]
    VALUES('20230512_SERVICE_CHARGE_CHECKS', 'Skywire.Pos.Persistence.EntityFramework.MigrationsConfiguration', 0x, '4.39.0.0')
END

IF NOT EXISTS(SELECT TOP 1 [MigrationId] FROM [dbo].[__MigrationHistory] WHERE [MigrationId] = '20240531_SERVICE_CHARGE_CHECKS')
    BEGIN
        -- Populates the new CheckId and OrderId columns on service charges table (both are non nullable)
        UPDATE [Report].[Sales]
        SET [ImmediateParentSaleId] = [ParentSaleIdWhenModifier]

        INSERT [__MigrationHistory]
        VALUES('20240531_SERVICE_CHARGE_CHECKS', 'Skywire.Pos.Persistence.EntityFramework.MigrationsConfiguration', 0x, '4.41.0.0')
    END

--PEB-112/POS-10504 - pos add to dacpac
IF NOT EXISTS(SELECT TOP 1 [MigrationId] FROM [dbo].[__MigrationHistory] WHERE [MigrationId] = '20250620_UPDATE_ORDER_TYPE')
BEGIN
    UPDATE [Report].[Checks] set OrderType ='0' where OrderType is null 

    INSERT [__MigrationHistory] 
    VALUES('20250620_UPDATE_ORDER_TYPE', 'Skywire.Pos.Persistence.EntityFramework.MigrationsConfiguration', 0x, '4.36.0.0') 
END

EXEC [dbo].[PartitionReporting]
