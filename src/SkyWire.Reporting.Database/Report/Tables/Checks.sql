CREATE TABLE [Report].[Checks]
(
    [Id] UNIQUEIDENTIFIER NOT NULL PRIMARY KEY NONCLUSTERED DEFAULT NEWID(), 
    [Number] BIGINT NOT NULL, 
    [GuestsCount] INT NOT NULL, 
    [OrderId] UNIQUEIDENTIFIER NOT NULL, 
    [OpenDateTime] DATETIME2 NOT NULL, 
    [ClosedDateTime] DATETIME2 NOT NULL, 
    [PaymentsTotal] DECIMAL(18, 2) NOT NULL, 
    [NetSalesTotal] DECIMAL(18, 2) NOT NULL, 
    [GrossSalesTotal] DECIMAL(18, 2) NOT NULL, 
    [DiscountsTotal] DECIMAL(18, 2) NOT NULL, 
    [DiscountsCount] INT NOT NULL, 
    [CompsTotal] DECIMAL(18, 2) NOT NULL, 
    [CompsCount] INT NOT NULL, 
    [VoidsTotal] DECIMAL(18, 2) NOT NULL, 
    [VoidsCount] INT NOT NULL, 
    [AutoGratuitiesTotal] DECIMAL(18, 2) NOT NULL, 
    [AutoGratuitiesCount] INT NOT NULL, 
    [ManualGratuitiesTotal] DECIMAL(18, 2) NOT NULL, 
    [ManualGratuitiesCount] INT NOT NULL, 
    [ServiceChargesTotal] DECIMAL(18, 2) NOT NULL, 
    [ServiceChargesCount] INT NOT NULL, 
    [ServiceChargeTaxesTotal] DECIMAL(18, 2) NOT NULL, 
    [ServiceChargeTaxesCount] INT NOT NULL, 
    [ExclusiveTaxesTotal] DECIMAL(18, 2) NOT NULL, 
    [InclusiveTaxesTotal] DECIMAL(18, 2) NOT NULL, 
    [AllTaxTotals] DECIMAL(18, 2) NOT NULL, 
    [TipsTotal] DECIMAL(18, 2) NOT NULL, 
    [AllGratuityTotals] DECIMAL(18, 2) NOT NULL, 
    [IsNonSalesRevenueTotal] DECIMAL(18, 2) NOT NULL, 
    [SalesCount] INT NOT NULL, 
    [UserName] NVARCHAR(128) NOT NULL, 
    [FirstName] NVARCHAR(128) NOT NULL, 
    [LastName] NVARCHAR(128) NOT NULL, 
    [IsRefund] BIT NOT NULL, 
    [Memo] NVARCHAR(128) NULL, 
    [BusinessDate] DATE NOT NULL, 
    [UserObjectId] NVARCHAR(128) NOT NULL, 
    [AllTaxesCount] INT NOT NULL, 
    [ExclusiveTaxesCount] INT NOT NULL, 
    [InclusiveTaxesCount] INT NOT NULL, 
    [ObjectId] NVARCHAR(128) NOT NULL, 
    [LocalClosedDateTime] DATETIME2 NOT NULL DEFAULT GETDATE(), 
    [LocalOpenDateTime] DATETIME2 NOT NULL DEFAULT GETDATE(), 
    [Daypart] NVARCHAR(128) NULL, 
    [Name] NVARCHAR(128) NULL, 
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
    [TerminalObjectId] NVARCHAR(128) NULL,
    [TerminalName] NVARCHAR(128) NULL,
    [Count] INT NOT NULL DEFAULT 0,
    [RefundReason] NVARCHAR(50) NULL, 
    [OrderType] INT NULL, 
    [TerminalType] INT NOT NULL DEFAULT 0, 
    CONSTRAINT [FK_Checks_Orders] FOREIGN KEY ([OrderId]) REFERENCES [Report].[Orders]([Id]) ON DELETE CASCADE
)

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Primary Identifier',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'Id'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Check number',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'Number'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Obsolete (see Orders table)',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = 'GuestsCount'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated Order Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'OrderId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'UTC DateTime when Check was opened',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'OpenDateTime'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'UTC DateTime when Check was closed',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'ClosedDateTime'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Aggregate total of all Payments on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = 'PaymentsTotal'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Aggregate total of Gross Sales on Check minus deductions',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'NetSalesTotal'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Aggregate total of all Gross Sales on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'GrossSalesTotal'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Aggregate total of all discounted Sales on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = 'DiscountsTotal'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Total count of discounted Sales on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = 'DiscountsCount'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Aggregate total of all comped Sales on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = 'CompsTotal'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Total count of comped Sales on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = 'CompsCount'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Aggregate total of all voided Sales on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = 'VoidsTotal'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Total count of voided Sales on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = 'VoidsCount'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Aggregate total of all Gratuities of type Auto in Sales on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = 'AutoGratuitiesTotal'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Total count of Gratuities of type Auto in Sales on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = 'AutoGratuitiesCount'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Aggregate total of all Gratuities of type Manual in Sales on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = 'ManualGratuitiesTotal'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Total count of Gratuities of type Manual in Sales on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = 'ManualGratuitiesCount'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Aggregate total of all Service Charges in Sales on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = 'ServiceChargesTotal'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Total count of Service Charges in Sales on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = 'ServiceChargesCount'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Aggregate total of all Service Charge Taxes in Sales on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = 'ServiceChargeTaxesTotal'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Total count of all Service Charge Taxes in Sales on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = 'ServiceChargeTaxesCount'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Total count of all Exclusive Taxes in Sales on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'ExclusiveTaxesTotal'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Total count of all Inclusive Taxes in Sales on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'InclusiveTaxesTotal'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Aggregate total of InclusiveTaxes + ExclusiveTaxes + ServiceChargeTaxes',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'AllTaxTotals'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Aggregate total of all Tips in Payments on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'TipsTotal'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Aggregate total of AutoGratuities + ManualGratuities',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'AllGratuityTotals'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Aggregate total of Sales where IsNonSalesRevenue is true',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'IsNonSalesRevenueTotal'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Total count of Sales on Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'SalesCount'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'User Name of User who created the Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'UserName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'First Name of User who created the Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'FirstName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Last Name of User who created the Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'LastName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Whether the Check is a refund check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'IsRefund'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Memo note written to the Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'Memo'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'UTC Business Date of Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'BusinessDate'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Associated User Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = 'UserObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The number of Taxes on the Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = 'AllTaxesCount'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The number of Exclusive Taxes on the Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'ExclusiveTaxesCount'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The number of Inclusive Taxes on the Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'InclusiveTaxesCount'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'External Identifier for the Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'ObjectId'
GO

EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The local DateTime of when the Check was closed',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'LocalClosedDateTime'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The local DateTime of when the Check was created',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'LocalOpenDateTime'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The user name of the User who had permission to create the Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'AuthorizedByUserName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The first name of the User who had permission to create the Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'AuthorizedByFirstName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The last name of the User who had permssion to create the Check',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'AuthorizedByLastName'
GO
CREATE INDEX [IX_OrderId] ON [Report].[Checks]([OrderId])
GO
CREATE INDEX [IX_ClosedDateTime] ON [Report].[Checks]([ClosedDateTime])
GO
CREATE CLUSTERED INDEX [IX_BusinessDate] ON [Report].[Checks]([BusinessDate])
GO
CREATE INDEX [IX_UserObjectId] ON [Report].[Checks] ([UserObjectId])
GO
CREATE INDEX [IX_UserFirstName] ON [Report].[Checks] ([FirstName])
GO
CREATE INDEX [IX_UserLastName] ON [Report].[Checks] ([LastName])
GO
CREATE INDEX [IX_EnterpriseObjectId] ON [Report].[Checks] ([EnterpriseObjectId])
GO
CREATE INDEX [IX_SiteObjectId] ON [Report].[Checks] ([SiteObjectId])
GO
CREATE INDEX [IX_RevenueCenterObjectId] ON [Report].[Checks] ([RevenueCenterObjectId])
GO
CREATE INDEX [IX_TerminalObjectId] ON [Report].[Checks] ([TerminalObjectId])
GO
CREATE INDEX [IX_TerminalName] ON [Report].[Checks] ([TerminalName])


GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The check count',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'Count'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The reason that the check was refunded in POS',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'Checks',
    @level2type = N'COLUMN',
    @level2name = N'RefundReason'