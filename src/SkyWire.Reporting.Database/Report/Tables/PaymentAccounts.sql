CREATE TABLE [Report].[PaymentAccounts]
(
    [PaymentId] UNIQUEIDENTIFIER NOT NULL PRIMARY KEY NONCLUSTERED DEFAULT NEWID(), 
    [AccountType] NVARCHAR(128) NOT NULL, 
    [FirstName] NVARCHAR(128) NULL, 
    [LastName] NVARCHAR(128) NULL, 
    [DisplayName] NVARCHAR(128) NULL, 
    [Number] NVARCHAR(50) NOT NULL, 
    [CreatedDateTime] DATETIME2 NOT NULL, 
    [BusinessDate] DATE NOT NULL, 
    [ObjectId] NVARCHAR(128) NOT NULL, 
    [LocalCreatedDateTime] DATETIME2 NOT NULL DEFAULT GETDATE(), 
    [Balance] DECIMAL(18, 2) NOT NULL, 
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
    CONSTRAINT [FK_PaymentAccounts_Payments] FOREIGN KEY ([PaymentId]) REFERENCES [Report].[Payments]([Id]) ON DELETE CASCADE
)

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Account Type',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'PaymentAccounts',
    @level2type = N'COLUMN',
    @level2name = N'AccountType'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Account number',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'PaymentAccounts',
    @level2type = N'COLUMN',
    @level2name = N'Number'
GO

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Primary Identifier',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'PaymentAccounts',
    @level2type = N'COLUMN',
    @level2name = 'PaymentId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'First name of the Account',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'PaymentAccounts',
    @level2type = N'COLUMN',
    @level2name = 'FirstName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'UTC DateTime when Account was created',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'PaymentAccounts',
    @level2type = N'COLUMN',
    @level2name = N'CreatedDateTime'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Business Date of Account',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'PaymentAccounts',
    @level2type = N'COLUMN',
    @level2name = N'BusinessDate'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'External Identifier for Account',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'PaymentAccounts',
    @level2type = N'COLUMN',
    @level2name = N'ObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The local DateTime of when the Account was created.',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'PaymentAccounts',
    @level2type = N'COLUMN',
    @level2name = N'LocalCreatedDateTime'

GO

EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Last name of the Account',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'PaymentAccounts',
    @level2type = N'COLUMN',
    @level2name = N'LastName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The name of the Account used for display',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'PaymentAccounts',
    @level2type = N'COLUMN',
    @level2name = N'DisplayName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The current balance that is on the Account',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'PaymentAccounts',
    @level2type = N'COLUMN',
    @level2name = N'Balance'
GO
CREATE INDEX [IX_CreatedDateTime] ON [Report].[PaymentAccounts]([CreatedDateTime])
GO
CREATE CLUSTERED INDEX [IX_BusinessDate] ON [Report].[PaymentAccounts]([BusinessDate])
GO
CREATE INDEX [IX_AccountType] ON [Report].[PaymentAccounts]([AccountType])
GO
CREATE INDEX [IX_EnterpriseObjectId] ON [Report].[PaymentAccounts]([EnterpriseObjectId])
GO
CREATE INDEX [IX_RevenueCenterObjectId] ON [Report].[PaymentAccounts]([RevenueCenterObjectId])
GO
CREATE INDEX [IX_SiteObjectId] ON [Report].[PaymentAccounts]([SiteObjectId])
