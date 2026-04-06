CREATE TABLE [Report].[Sales]
(
    [Id] UNIQUEIDENTIFIER NOT NULL PRIMARY KEY NONCLUSTERED DEFAULT NEWID(), 
    [CheckId] UNIQUEIDENTIFIER NOT NULL, 
    [Amount] DECIMAL(18, 2) NOT NULL, 
    [Quantity] DECIMAL(18, 2) NOT NULL, 
    [Cost] DECIMAL(18, 2) NOT NULL, 
    [OriginalAmount] DECIMAL(18, 2) NOT NULL, 
    [ProductName] NVARCHAR(128) NOT NULL, 
    [RevenueTypeName] NVARCHAR(128) NOT NULL, 
    [SaleType] NVARCHAR(50) NOT NULL, 
    [SaleStatus] NVARCHAR(50) NOT NULL, 
    [IsNonSalesRevenue] BIT NOT NULL, 
    [NetSales] DECIMAL(18, 2) NOT NULL, 
    [ParentSaleIdWhenModifier] UNIQUEIDENTIFIER NULL,
    [ImmediateParentSaleId] UNIQUEIDENTIFIER NULL,
    [PriceLevelName] NVARCHAR(128) NULL, 
    [Tags] NVARCHAR(256) NULL, 
    [TerminalObjectId] NVARCHAR(128) NOT NULL, 
    [TerminalName] NVARCHAR(128) NOT NULL, 
    [UserName] NVARCHAR(128) NOT NULL, 
    [FirstName] NVARCHAR(128) NOT NULL, 
    [LastName] NVARCHAR(128) NOT NULL, 
    [CreatedDateTime] DATETIME2 NOT NULL, 
    [BusinessDate] DATE NOT NULL, 
    [UserObjectId] NVARCHAR(128) NOT NULL, 
    [ObjectId] NVARCHAR(128) NOT NULL, 
    [LocalCreatedDateTime] DATETIME2 NOT NULL DEFAULT GETDATE(), 
    [GrossSales] DECIMAL(18, 2) NOT NULL DEFAULT 0, 
    [ProductGroupName] NVARCHAR(128) NULL, 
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
    [SplitGroupId] UNIQUEIDENTIFIER NULL, 
    [CustomerDateOfBirth] DATETIME2 NULL, 
    CONSTRAINT [FK_Sales_CheckId] FOREIGN KEY ([CheckId]) REFERENCES [Report].[Checks]([Id]) ON DELETE CASCADE
)

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Primary Identifier',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'Id'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated Check Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'CheckId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Final adjusted Sale amount',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'Amount'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Total count of this Sale on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'Quantity'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Configured product cost of Sale',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'Cost'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Configured original amount of Sale',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'OriginalAmount'
GO

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Name of product sold',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'ProductName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Name of Revenue Type of Sale',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'RevenueTypeName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Whether Sale is a Product, Exception Modifier, or Forced Modifier',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'SaleType'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Whether Sale status is Void, Comp, or None',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'SaleStatus'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Whether Sale is Non-Sales Revenue',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'IsNonSalesRevenue'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Calculated Net amount of Sale',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'NetSales'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Parent Sale Id if SaleType is modifier',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'ParentSaleIdWhenModifier'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Name of the Price Level associated to Sale',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'PriceLevelName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'All Tags associated to Sale',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'Tags'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated Terminal Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = 'TerminalObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Name of associated Terminal',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'TerminalName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'User Name of User who created the Sale',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'UserName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'First Name of User who created the Sale',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'FirstName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Last Name of User who created the Sale',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'LastName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'UTC DateTime when Sale was created',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = 'CreatedDateTime'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'UTC Business Date of Sale',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'BusinessDate'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated User Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = 'UserObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'External Identifier for Sale',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'ObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The local DateTime of when the Sale was created',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'LocalCreatedDateTime'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Calculated Gross Sales amount of the Sale',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'GrossSales'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The user name of the User who had permission to create the Sale',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'AuthorizedByUserName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The first name of the User who had permission to create the Sale',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'AuthorizedByFirstName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The last name of the User who had permssion to create the Sale',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'AuthorizedByLastName'
GO
CREATE INDEX [IX_CheckId] ON [Report].[Sales]([CheckId])
GO
CREATE INDEX [IX_CreatedDateTime] ON [Report].[Sales]([CreatedDateTime])
GO
CREATE CLUSTERED INDEX [IX_BusinessDate] ON [Report].[Sales]([BusinessDate])
GO
CREATE INDEX [IX_SaleStatus] ON [Report].[Sales]([SaleStatus])
GO
CREATE INDEX [IX_SaleType] ON [Report].[Sales]([SaleType])
GO
CREATE INDEX [IX_EnterpriseObjectId] ON [Report].[Sales]([EnterpriseObjectId])
GO
CREATE INDEX [IX_RevenueCenterObjectId] ON [Report].[Sales]([RevenueCenterObjectId])
GO
CREATE INDEX [IX_SiteObjectId] ON [Report].[Sales]([SiteObjectId])

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Represents the shared id of all sales which are part of the same split',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'SplitGroupId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Represents the date of birth of the customer. Typically used when products have an age restriction for the sake of reporting',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Sales',
    @level2type = N'COLUMN',
    @level2name = N'CustomerDateOfBirth'