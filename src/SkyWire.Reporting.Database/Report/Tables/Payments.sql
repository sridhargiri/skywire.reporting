CREATE TABLE [Report].[Payments]
(
    [Id] UNIQUEIDENTIFIER NOT NULL PRIMARY KEY NONCLUSTERED DEFAULT NEWID(), 
    [CheckId] UNIQUEIDENTIFIER NOT NULL, 
    [Amount] DECIMAL(18, 2) NOT NULL, 
    [Tip] DECIMAL(18, 2) NOT NULL, 
    [PromptedAmount] DECIMAL(18, 2) NOT NULL, 
    [Tax] DECIMAL(18, 2) NOT NULL,
    [TenderArbDisplayName] NVARCHAR(128) NOT NULL, 
    [TenderConfigurationName] NVARCHAR(128) NOT NULL, 
    [TenderCategory] NVARCHAR(50) NOT NULL, 
    [InterfaceName] NVARCHAR(50) NOT NULL, 
    [PaymentType] NVARCHAR(128) NOT NULL, 
    [Reference] NVARCHAR(128) NULL, 
    [TerminalObjectId] NVARCHAR(128) NOT NULL, 
    [TerminalName] NVARCHAR(128) NOT NULL, 
    [EnterpriseObjectId] NVARCHAR(128) NOT NULL, 
    [EnterpriseName] NVARCHAR(128) NOT NULL, 
    [SiteObjectId] NVARCHAR(128) NOT NULL, 
    [SiteName] NVARCHAR(128) NOT NULL, 
    [RevenueCenterObjectId] NVARCHAR(128) NOT NULL, 
    [RevenueCenterName] NVARCHAR(128) NOT NULL, 
    [TipOwnerUserName] NVARCHAR(128) NOT NULL, 
    [TipOwnerFirstName] NVARCHAR(128) NOT NULL, 
    [TipOwnerLastName] NVARCHAR(128) NOT NULL, 
    [AmountOwnerUserName] NVARCHAR(128) NOT NULL, 
    [AmountOwnerFirstName] NVARCHAR(128) NOT NULL, 
    [AmountOwnerLastName] NVARCHAR(128) NOT NULL, 
    [UserName] NVARCHAR(128) NOT NULL, 
    [FirstName] NVARCHAR(128) NOT NULL, 
    [LastName] NVARCHAR(128) NOT NULL, 
    [CreatedDateTime] DATETIME2 NOT NULL, 
    [BusinessDate] DATE NOT NULL, 
    [TimeZone] NVARCHAR(50) NOT NULL,
    [UserObjectId] NVARCHAR(128) NOT NULL, 
    [TipOwnerUserObjectId] NVARCHAR(128) NOT NULL, 
    [AmountOwnerUserObjectId] NVARCHAR(128) NOT NULL, 
    [PaymentStatus] NVARCHAR(128) NOT NULL, 
    [ObjectId] NVARCHAR(128) NOT NULL, 
    [LocalCreatedDateTime] DATETIME2 NOT NULL DEFAULT GETDATE(), 
    [Notes] NVARCHAR(MAX) NULL, 
    [AuthorizedByUserName] NVARCHAR(128) NULL, 
    [AuthorizedByFirstName] NVARCHAR(128) NULL, 
    [AuthorizedByLastName] NVARCHAR(128) NULL, 
    [ApplicationId] NVARCHAR(128) NULL,
    [ApplicationName] NVARCHAR(128) NULL,
    [CardNumber] NVARCHAR(128) NULL, 
    [Details] NVARCHAR(MAX) NULL,
    CONSTRAINT [FK_Payments_Checks] FOREIGN KEY ([CheckId]) REFERENCES [Report].[Checks]([Id]) ON DELETE CASCADE 
)

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated Check Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'CheckId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'User Name of User who receives the tips from Payment',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'TipOwnerUserName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'First Name of User who receives the tips from Payment',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'TipOwnerFirstName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Last Name of User who receives the tips from Payment',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'TipOwnerLastName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'UserName of User who received the amount from Payment',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'AmountOwnerUserName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'First Name of User who received the amount from Payment',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'AmountOwnerFirstName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Last Name of User who received the amount from Payment',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'AmountOwnerLastName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'User Name of User who created the Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'UserName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'First Name of User who created the Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'FirstName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Last Name of User who created the Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'LastName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Authorized amount on Payment',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'Amount'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Tips received on Payment',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'Tip'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Calculated amounted owed on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'PromptedAmount'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Tax amount on Payment',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'Tax'
GO

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Ex. PaymentType cash are all "Cash", Tender display names are inferred from Tender Config, CC Payments are the Card Brand.',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = 'TenderArbDisplayName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'User configured Tender name',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'TenderConfigurationName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Built in tender category',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'TenderCategory'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Plugin name',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'InterfaceName'

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Type of Payment',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'PaymentType'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Payment cross reference',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'Reference'
GO

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated Enterprise Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'EnterpriseObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated Site Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'SiteObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated Revenue Center Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = 'RevenueCenterObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Primary Identifier',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'Id'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated Terminal Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'TerminalObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Name of associated Terminal',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'TerminalName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Name of associated Enterprise',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'EnterpriseName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Name of associated Site',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'SiteName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Name of associated Revenue Center',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'RevenueCenterName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'UTC DateTime when Payment was created',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'CreatedDateTime'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Business Date of Payment',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'BusinessDate'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Time Zone of Payment',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'TimeZone'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated User Id of the User who created the Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = 'UserObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated User Id of the User who receives the tips from Payment',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = 'TipOwnerUserObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated User Id of the User who received the amount from Payment',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = 'AmountOwnerUserObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Whether Payment status is Approved or Voided',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'PaymentStatus'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'External Identifier for Payment',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'ObjectId'

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The local DateTime of when the Payment was created',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'LocalCreatedDateTime'

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Additional Payment Notes, includes inquiry information',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'Notes'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The user name of the user who had permission to apply the Payment',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'AuthorizedByUserName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The first name of the user who had permission to apply the Payment',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'AuthorizedByFirstName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The last name of the user who had permission to apply the Payment',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'AuthorizedByLastName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The human readable details of the Payment',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Payments',
    @level2type = N'COLUMN',
    @level2name = N'Details'
GO
CREATE INDEX [IX_CheckId] ON [Report].[Payments]([CheckId])
GO
CREATE INDEX [IX_CreatedDateTime] ON [Report].[Payments]([CreatedDateTime])
GO
CREATE CLUSTERED INDEX [IX_BusinessDate] ON [Report].[Payments]([BusinessDate])
GO
CREATE INDEX [IX_EnterpriseObjectId] ON [Report].[Payments]([EnterpriseObjectId])
GO
CREATE INDEX [IX_RevenueCenterObjectId] ON [Report].[Payments]([RevenueCenterObjectId])
GO
CREATE INDEX [IX_SiteObjectId] ON [Report].[Payments]([SiteObjectId])
GO
CREATE INDEX [IX_TerminalObjectId] ON [Report].[Payments]([TerminalObjectId])
GO
CREATE INDEX [IX_TerminalName] ON [Report].[Payments]([TerminalName])
GO
CREATE INDEX [IX_AmountOwnerUserObjectId] ON [Report].[Payments]([AmountOwnerUserObjectId])
GO
CREATE INDEX [IX_AmountOwnerFirstName] ON [Report].[Payments]([AmountOwnerFirstName])
GO
CREATE INDEX [IX_AmountOwnerLastName] ON [Report].[Payments]([AmountOwnerLastName])
GO
CREATE INDEX [IX_TipOwnerUserObjectId] ON [Report].[Payments]([TipOwnerUserObjectId])