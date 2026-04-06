CREATE TABLE [Report].[ServiceCharges]
(
    [Id] UNIQUEIDENTIFIER NOT NULL PRIMARY KEY NONCLUSTERED DEFAULT NEWID(),
    [OrderId] UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID(),
    [CheckId] UNIQUEIDENTIFIER NOT NULL DEFAULT NEWID(),
    [SaleId] UNIQUEIDENTIFIER NULL,
    [Amount] DECIMAL(18, 2) NOT NULL,
    [TaxAmount] DECIMAL(18, 2) NULL,
    [Quantity] INT NOT NULL, 
    [Rate] DECIMAL(18, 10) NOT NULL,
    [TaxRate] DECIMAL(18, 10) NULL,
    [Name] NVARCHAR(128) NOT NULL, 
    [UserName] NVARCHAR(128) NOT NULL, 
    [FirstName] NVARCHAR(128) NOT NULL, 
    [LastName] NVARCHAR(128) NOT NULL, 
    [TerminalObjectId] NVARCHAR(128) NOT NULL, 
    [TerminalName] NVARCHAR(128) NOT NULL,
    [CreatedDateTime] DATETIME2 NOT NULL, 
    [BusinessDate] DATE NOT NULL, 
    [UserObjectId] NVARCHAR(128) NOT NULL, 
    [ObjectId] NVARCHAR(128) NOT NULL, 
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
    [IsPercentage] BIT NOT NULL DEFAULT 1,
    CONSTRAINT [FK_ServiceCharges_Orders] FOREIGN KEY ([OrderId]) REFERENCES [Report].[Orders]([Id]) ON DELETE CASCADE,
    CONSTRAINT [FK_ServiceCharges_Checks] FOREIGN KEY ([CheckId]) REFERENCES [Report].[Checks]([Id]),
    CONSTRAINT [FK_ServiceCharges_Sales] FOREIGN KEY ([SaleId]) REFERENCES [Report].[Sales]([Id]),
)
GO
CREATE INDEX [IX_SaleId] ON [Report].[ServiceCharges]([SaleId])
GO
CREATE INDEX [IX_CheckId] ON [Report].[ServiceCharges]([CheckId])
GO
CREATE INDEX [IX_CreatedDateTime] ON [Report].[ServiceCharges]([CreatedDateTime])
GO
CREATE CLUSTERED INDEX [IX_BusinessDate] ON [Report].[ServiceCharges]([BusinessDate])
GO
CREATE INDEX [IX_EnterpriseObjectId] ON [Report].[ServiceCharges]([EnterpriseObjectId])
GO
CREATE INDEX [IX_RevenueCenterObjectId] ON [Report].[ServiceCharges]([RevenueCenterObjectId])
GO
CREATE INDEX [IX_SiteObjectId] ON [Report].[ServiceCharges]([SiteObjectId])
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Primary Identifier',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'ServiceCharges',
    @level2type = N'COLUMN',
    @level2name = N'Id'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated Sale Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'ServiceCharges',
    @level2type = N'COLUMN',
    @level2name = N'SaleId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Service Charge amount',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'ServiceCharges',
    @level2type = N'COLUMN',
    @level2name = N'Amount'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Total count of this Service Charge on associated Sale',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'ServiceCharges',
    @level2type = N'COLUMN',
    @level2name = N'Quantity'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Service charge percentage rate',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'ServiceCharges',
    @level2type = N'COLUMN',
    @level2name = N'Rate'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Name of Service Charge',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'ServiceCharges',
    @level2type = N'COLUMN',
    @level2name = N'Name'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'User Name of User who applied the Service Charge',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'ServiceCharges',
    @level2type = N'COLUMN',
    @level2name = N'UserName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'First Name of User who applied the Service Charge',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'ServiceCharges',
    @level2type = N'COLUMN',
    @level2name = N'FirstName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Last Name of User who applied the Service Charge',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'ServiceCharges',
    @level2type = N'COLUMN',
    @level2name = N'LastName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated Terminal Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'ServiceCharges',
    @level2type = N'COLUMN',
    @level2name = 'TerminalObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Name of associated Terminal',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'ServiceCharges',
    @level2type = N'COLUMN',
    @level2name = N'TerminalName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'UTC DateTime when Service Charge was created',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'ServiceCharges',
    @level2type = N'COLUMN',
    @level2name = N'CreatedDateTime'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Business Date of Service Charge',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'ServiceCharges',
    @level2type = N'COLUMN',
    @level2name = N'BusinessDate'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated User Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'ServiceCharges',
    @level2type = N'COLUMN',
    @level2name = 'UserObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'External Identifier for Service Charge',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'ServiceCharges',
    @level2type = N'COLUMN',
    @level2name = N'ObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The local DateTime of when the Service Charge was created.',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'ServiceCharges',
    @level2type = N'COLUMN',
    @level2name = N'LocalCreatedDateTime'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The user name of the User who had permission to apply the Service Charge',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'ServiceCharges',
    @level2type = N'COLUMN',
    @level2name = N'AuthorizedByUserName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The first name of the User who had permission to apply the Service Charge',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'ServiceCharges',
    @level2type = N'COLUMN',
    @level2name = N'AuthorizedByFirstName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The last name of the User who had permssion to apply the Serivce Charge',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'ServiceCharges',
    @level2type = N'COLUMN',
    @level2name = N'AuthorizedByLastName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Whether the Service Charge was applied as a percentage of the total',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'ServiceCharges',
    @level2type = N'COLUMN',
    @level2name = N'IsPercentage'
GO
