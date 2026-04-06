CREATE TABLE [Report].[Accounts]
(
    [Id] UNIQUEIDENTIFIER NOT NULL PRIMARY KEY NONCLUSTERED DEFAULT NEWID(), 
    [CheckId] UNIQUEIDENTIFIER NOT NULL, 
    [AccountType] NVARCHAR(128) NOT NULL, 
    [FullName] NVARCHAR(128) NULL, 
    [Number] NVARCHAR(50) NOT NULL, 
    [CreatedDateTime] DATETIME2 NOT NULL, 
    [BusinessDate] DATE NOT NULL, 
    [ObjectId] NVARCHAR(128) NOT NULL, 
    [LocalCreatedDateTime] DATETIME2 NOT NULL DEFAULT GETDATE(), 
    [ApplicationId] NVARCHAR(128) NULL,
    [ApplicationName] NVARCHAR(128) NULL,
    [EnterpriseObjectId] NVARCHAR(128) NULL, 
    [EnterpriseName] NVARCHAR(128) NULL,
    [SiteObjectId] NVARCHAR(128) NULL, 
    [SiteName] NVARCHAR(128) NULL,
    [RevenueCenterObjectId] NVARCHAR(128) NULL, 
    [RevenueCenterName] NVARCHAR(128) NULL,
    [TerminalObjectId] NVARCHAR(128) NULL,
    [TerminalName] NVARCHAR(128) NULL,
    CONSTRAINT [FK_Accounts_Checks] FOREIGN KEY ([CheckId]) REFERENCES [Report].[Checks]([Id]) ON DELETE CASCADE
)

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated Check Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Accounts',
    @level2type = N'COLUMN',
    @level2name = N'CheckId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Account Type',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Accounts',
    @level2type = N'COLUMN',
    @level2name = N'AccountType'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Account number',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Accounts',
    @level2type = N'COLUMN',
    @level2name = N'Number'
GO

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Primary Identifier',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Accounts',
    @level2type = N'COLUMN',
    @level2name = N'Id'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Full name of Account',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Accounts',
    @level2type = N'COLUMN',
    @level2name = N'FullName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'UTC DateTime when Account was created',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Accounts',
    @level2type = N'COLUMN',
    @level2name = N'CreatedDateTime'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Business Date of Account',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Accounts',
    @level2type = N'COLUMN',
    @level2name = N'BusinessDate'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'External Identifier for Account',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Accounts',
    @level2type = N'COLUMN',
    @level2name = N'ObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The local DateTime of when the Account was created.',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Accounts',
    @level2type = N'COLUMN',
    @level2name = N'LocalCreatedDateTime'
GO
CREATE INDEX [IX_CheckId] ON [Report].[Accounts]([CheckId])
GO
CREATE INDEX [IX_CreatedDateTime] ON [Report].[Accounts]([CreatedDateTime])
GO
CREATE CLUSTERED INDEX [IX_BusinessDate] ON [Report].[Accounts]([BusinessDate])
GO
CREATE INDEX [IX_EnterpriseObjectId] ON [Report].[Accounts]([EnterpriseObjectId])
GO
CREATE INDEX [IX_RevenueCenterObjectId] ON [Report].[Accounts]([RevenueCenterObjectId])
GO
CREATE INDEX [IX_SiteObjectId] ON [Report].[Accounts]([SiteObjectId])
GO
