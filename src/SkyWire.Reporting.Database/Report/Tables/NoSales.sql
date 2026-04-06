CREATE TABLE [Report].[NoSales]
(
	[Id] UNIQUEIDENTIFIER NOT NULL PRIMARY KEY NONCLUSTERED DEFAULT NEWID(), 
    [Name] NVARCHAR(120) NOT NULL, 
    [CreatedDateTime] DATETIME2 NOT NULL, 
    [LocalCreatedDateTime] DATETIME2 NOT NULL, 
    [BusinessDate] DATE NOT NULL, 
    [ApplicationId] NVARCHAR(128) NOT NULL, 
    [ApplicationName] NVARCHAR(128) NOT NULL, 
    [EnterpriseObjectId] NVARCHAR(128) NOT NULL, 
    [EnterpriseName] NVARCHAR(128) NOT NULL, 
    [SiteObjectId] NVARCHAR(128) NOT NULL, 
    [SiteName] NVARCHAR(128) NOT NULL, 
    [RevenueCenterObjectId] NVARCHAR(128) NOT NULL, 
    [RevenueCenterName] NVARCHAR(128) NOT NULL, 
    [TerminalObjectId] NVARCHAR(128) NOT NULL, 
    [TerminalName] NVARCHAR(128) NOT NULL, 
    [ObjectId] NVARCHAR(128) NOT NULL, 
    [UserObjectId] NVARCHAR(128) NOT NULL, 
    [UserName] NVARCHAR(128) NOT NULL, 
    [FirstName] NVARCHAR(128) NOT NULL, 
    [LastName] NVARCHAR(128) NOT NULL, 
    [AuthorizedByObjectId] NVARCHAR(128) NOT NULL, 
    [AuthorizedByUserName] NVARCHAR(128) NOT NULL, 
    [AuthorizedByFirstName] NVARCHAR(128) NOT NULL, 
    [AuthorizedByLastName] NVARCHAR(128) NOT NULL, 
    [TimeZone] NVARCHAR(50) NOT NULL, 
    [Amount] DECIMAL(18, 2) NOT NULL DEFAULT 0, 
    [DrawerName] NVARCHAR(120) NOT NULL DEFAULT '', 
    [ActionType] NVARCHAR(50) NOT NULL DEFAULT '', 
)

GO

CREATE CLUSTERED INDEX [IX_BusinessDate] ON [Report].[NoSales] ([BusinessDate])
GO
CREATE INDEX [IX_RevenueCenterObjectId] ON [Report].[NoSales] ([RevenueCenterObjectId])
GO
CREATE INDEX [IX_TerminalObjectId] ON [Report].[NoSales] ([TerminalObjectId])
GO
CREATE INDEX [IX_UserObjectId] ON [Report].[NoSales] ([UserObjectId])
GO
CREATE INDEX [IX_ActionType] ON [Report].[NoSales] ([ActionType])
