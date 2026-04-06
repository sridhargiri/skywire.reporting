-- Obsolete
CREATE VIEW [Report].[UsersAndTerminalsForAllOrderData]
AS
--Users & Terminals from Sales
SELECT o.[EnterpriseObjectId], o.[SiteObjectId], o.[RevenueCenterObjectId], s.[UserObjectId], 
    s.[FirstName] AS FirstName, s.[LastName] AS LastName, s.[TerminalObjectId], s.[TerminalName], 
    s.[CreatedDateTime], c.[BusinessDate]
FROM [Report].[Sales] s
    INNER JOIN [Report].[Checks] c ON s.[CheckId] = c.[Id]
    INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]

UNION ALL

--Users & Terminals from Checks
SELECT o.[EnterpriseObjectId], o.[SiteObjectId], o.[RevenueCenterObjectId], c.[UserObjectId], 
    c.[FirstName] AS FirstName, c.[LastName] AS LastName, o.[TerminalObjectId], o.[TerminalName], 
    c.[ClosedDateTime] AS CreatedDateTime, c.[BusinessDate]
FROM [Report].[Checks] c 
    INNER JOIN [Report].[Orders] o ON c.[OrderId] = o.[Id]

UNION ALL

--Users & Terminals from Payments (Cashiers)
SELECT [EnterpriseObjectId], [SiteObjectId], [RevenueCenterObjectId], [AmountOwnerUserObjectId] AS UserObjectId, 
    [AmountOwnerFirstName] AS FirstName, [AmountOwnerLastName] AS LastName, [TerminalObjectId], [TerminalName], 
    [CreatedDateTime], [BusinessDate]
FROM [Report].[Payments]
GO
