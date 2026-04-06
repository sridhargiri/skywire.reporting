CREATE TABLE [Report].[Taxes]
(
    [Id] UNIQUEIDENTIFIER NOT NULL PRIMARY KEY NONCLUSTERED DEFAULT NEWID(), 
    [SaleId] UNIQUEIDENTIFIER NOT NULL, 
    [Amount] DECIMAL(18, 2) NOT NULL, 
    [Quantity] INT NOT NULL, 
    [Rate] DECIMAL(18, 10) NOT NULL, 
    [Name] NVARCHAR(128) NOT NULL, 
    [IsPercentage] BIT NOT NULL, 
    [SourceType] NVARCHAR(128) NOT NULL, 
    [UserName] NVARCHAR(128) NOT NULL, 
    [FirstName] NVARCHAR(128) NOT NULL, 
    [LastName] NVARCHAR(128) NOT NULL, 
    [TerminalObjectId] NVARCHAR(128) NOT NULL, 
    [TerminalName] NVARCHAR(128) NOT NULL, 
    [CreatedDateTime] DATETIME2 NOT NULL, 
    [BusinessDate] DATE NOT NULL, 
    [UserObjectId] NVARCHAR(128) NOT NULL, 
    [ObjectId] NVARCHAR(128) NOT NULL, 
    [TaxType] NVARCHAR(50) NOT NULL, 
    [LocalCreatedDateTime] DATETIME2 NOT NULL DEFAULT GETDATE(), 
    [AuthorizedByUserName] NVARCHAR(128) NULL, 
    [AuthorizedByFirstName] NVARCHAR(128) NULL, 
    [AuthorizedByLastName] NVARCHAR(128) NULL, 
    [ApplicationId] NVARCHAR(128) NULL,
    [ApplicationName] NVARCHAR(128) NULL,
    [EnterpriseObjectId] NVARCHAR(128) NULL,
    [EnterpriseName] NVARCHAR(128) NULL,
    [SiteObjectId] NVARCHAR(128) NULL, 
    [SiteName] NVARCHAR(128) NULL,
    [RevenueCenterObjectId] NVARCHAR(128) NULL, 
    [RevenueCenterName] NVARCHAR(128) NULL,
    CONSTRAINT [FK_Taxes_Sales] FOREIGN KEY ([SaleId]) REFERENCES [Report].[Sales]([Id]) ON DELETE CASCADE
)

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Primary Identifier',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = N'Id'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated Sale Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = N'SaleId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Tax amount',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = N'Amount'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Total count of this Tax on associated Sale',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = N'Quantity'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Tax percentage rate',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = N'Rate'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Tax name',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = N'Name'
GO

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Whether the Tax is percentage or flat',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = N'IsPercentage'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Whether the source of the Tax is from a Product or a Service Charge',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = N'SourceType'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'User Name of User who applied the Tax',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = N'UserName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'First Name of User who applied the Tax',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = N'FirstName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Last Name of User who applied the Tax',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = N'LastName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated Terminal Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = 'TerminalObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Name of associated Terminal',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = N'TerminalName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'UTC DateTime when the Tax was created',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = N'CreatedDateTime'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'UTC Business Date of the Tax',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = N'BusinessDate'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated User Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = 'UserObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'External Identifier for Tax',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = N'ObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Inclusive or Exclusive Tax',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = N'TaxType'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The local DateTime of when the Tax was created.',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = N'LocalCreatedDateTime'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The user name of the User who had permission to apply the Tax',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = N'AuthorizedByUserName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The first name of the User who had permission to apply the Tax',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = N'AuthorizedByFirstName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The last name of the User who had permssion to apply the Tax',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Taxes',
    @level2type = N'COLUMN',
    @level2name = N'AuthorizedByLastName'
GO
CREATE INDEX [IX_SaleId] ON [Report].[Taxes]([SaleId])
GO
CREATE INDEX [IX_CreatedDateTime] ON [Report].[Taxes]([CreatedDateTime])
GO
CREATE CLUSTERED INDEX [IX_BusinessDate] ON [Report].[Taxes]([BusinessDate])
GO
CREATE INDEX [IX_TaxType] ON [Report].[Taxes]([TaxType])
GO
CREATE INDEX [IX_SourceType] ON [Report].[Taxes]([SourceType])
GO
CREATE INDEX [IX_EnterpriseObjectId] ON [Report].[Taxes]([EnterpriseObjectId])
GO
CREATE INDEX [IX_RevenueCenterObjectId] ON [Report].[Taxes]([RevenueCenterObjectId])
GO
CREATE INDEX [IX_SiteObjectId] ON [Report].[Taxes]([SiteObjectId])