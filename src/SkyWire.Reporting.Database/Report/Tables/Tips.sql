CREATE TABLE [Report].[Tips]
(
    [AffectedFirstName] NVARCHAR(128) NOT NULL, 
    [AffectedLastName] NVARCHAR(128) NOT NULL, 
    [AffectedObjectId] NVARCHAR(128) NOT NULL, 
    [AffectedUserName] NVARCHAR(128) NOT NULL, 
    [Amount] DECIMAL(18, 2) NOT NULL, 
    [ApplicationId] NVARCHAR(128) NOT NULL, 
    [ApplicationName] NVARCHAR(128) NOT NULL, 
    [AuthorizedByFirstName] NVARCHAR(128) NOT NULL, 
    [AuthorizedByLastName] NVARCHAR(128) NOT NULL, 
    [AuthorizedByObjectId] NVARCHAR(128) NOT NULL,
    [AuthorizedByUserName] NVARCHAR(128) NOT NULL, 
    [BusinessDate] DATE NOT NULL, 
    [CreatedDateTime] DATETIME2 NOT NULL, 
    [EnterpriseName] NVARCHAR(128) NOT NULL, 
    [EnterpriseObjectId] NVARCHAR(128) NOT NULL, 
    [Id] UNIQUEIDENTIFIER NOT NULL PRIMARY KEY NONCLUSTERED DEFAULT NEWID(), 
    [LocalCreatedDateTime] DATETIME2 NOT NULL DEFAULT GETDATE(), 
    [Name] NVARCHAR(128) NOT NULL, 
    [ObjectId] NVARCHAR(128) NOT NULL,
    [OwnerFirstName] NVARCHAR(128) NOT NULL, 
    [OwnerLastName] NVARCHAR(128) NOT NULL, 
    [OwnerObjectId] NVARCHAR(128) NOT NULL, 
    [OwnerUserName] NVARCHAR(128) NOT NULL, 
    [RevenueCenterName] NVARCHAR(128) NOT NULL, 
    [RevenueCenterObjectId] NVARCHAR(128) NOT NULL, 
    [SiteName] NVARCHAR(128) NOT NULL, 
    [SiteObjectId] NVARCHAR(128) NOT NULL, 
    [TerminalName] NVARCHAR(128) NOT NULL,
    [TerminalObjectId] NVARCHAR(128) NOT NULL, 
    [TipStatus] NVARCHAR(128) NOT NULL,
    [TipType] NVARCHAR(128) NOT NULL
)

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Primary Identifier',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'Id'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'First Name of User who owns the Tip',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'OwnerFirstName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Last Name of User who owns the Tip',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'OwnerLastName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'UserName of User who owns the Tip',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'OwnerUserName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated User Id of owner',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'OwnerObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'First Name of User who received the Tip',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'AffectedFirstName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Last Name of User who received the Tip',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'AffectedLastName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'UserName of User who receieved the Tip',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'AffectedUserName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated User Id of receiver',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'AffectedObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Amount of the Tip',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'Amount'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'UTC DateTime when Tip was created',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'CreatedDateTime'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The local DateTime of when the Tip was created',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'LocalCreatedDateTime'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Business Date of Tip',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'BusinessDate'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Whether the Tip is Payout or Transfer',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'TipType'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Whether the Tip is Accepted, Pending, or Canceled',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'TipStatus'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated Enterprise Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'EnterpriseObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Name of associated Enterprise',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'EnterpriseName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated Site Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'SiteObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Name of associated Site',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'SiteName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated Revenue Center Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'RevenueCenterObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Name of associated Revenue center',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'RevenueCenterName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated Terminal Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'TerminalObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Name of associated Terminal',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'TerminalName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Name of the Tip',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'Name'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated Application Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'ApplicationId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Name of associated Application',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'ApplicationName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'First Name of User who authorized the Tip',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'AuthorizedByFirstName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Last Name of User who authorized the Tip',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'AuthorizedByLastName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'UserName of User who authorized the Tip',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'AuthorizedByUserName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated TipTransferEvent or TipPayoutEvent Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Tips',
    @level2type = N'COLUMN',
    @level2name = N'ObjectId'
GO
CREATE INDEX [IX_OwnerObjectId] ON [Report].[Tips] ([OwnerObjectId])
GO
CREATE INDEX [IX_AffectedObjectId] ON [Report].[Tips] ([AffectedObjectId])
GO
CREATE INDEX [IX_AuthorizedByObjectId] ON [Report].[Tips] ([AuthorizedByObjectId])
GO
CREATE INDEX [IX_EnterpriseObjectId] ON [Report].[Tips] ([EnterpriseObjectId])
GO
CREATE INDEX [IX_RevenueCenterObjectId] ON [Report].[Tips] ([RevenueCenterObjectId])
GO
CREATE INDEX [IX_ObjectId] ON [Report].[Tips] ([ObjectId])
GO
CREATE INDEX [IX_TerminalObjectId] ON [Report].[Tips] ([TerminalObjectId])
GO
CREATE INDEX [IX_CreatedDateTime] ON [Report].[Tips] ([CreatedDateTime])
GO
CREATE CLUSTERED INDEX [IX_BusinessDate] ON [Report].[Tips] ([BusinessDate])
GO
