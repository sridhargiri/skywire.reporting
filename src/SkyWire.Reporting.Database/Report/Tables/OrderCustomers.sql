CREATE TABLE [Report].[OrderCustomers]
(
    [Id] UNIQUEIDENTIFIER NOT NULL PRIMARY KEY NONCLUSTERED DEFAULT NEWID(), 
    [BusinessDate] DATE NOT NULL, 
    [AccountId] NVARCHAR(128) NOT NULL, 
    [CreatedDateTime] DATETIME2 NOT NULL, 
    [IsDeleted] BIT NOT NULL DEFAULT 0, 
    [Name] NVARCHAR(MAX) NOT NULL, 
    [PluginId] UNIQUEIDENTIFIER NOT NULL , 
    [OrderId] UNIQUEIDENTIFIER NOT NULL  , 
    [LocalCreatedDateTime] DATETIME2 NOT NULL, 
    CONSTRAINT [FK_OrderCustomers_Orders] FOREIGN KEY ([OrderId]) REFERENCES [Report].[Orders]([Id]) ON DELETE CASCADE
)

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Business Date of Order',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'OrderCustomers',
    @level2type = N'COLUMN',
    @level2name = N'BusinessDate'

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Created Date of Order',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'OrderCustomers',
    @level2type = N'COLUMN',
    @level2name = N'CreatedDateTime'

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The Customer Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'OrderCustomers',
    @level2type = N'COLUMN',
    @level2name = 'AccountId'
    
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The Order Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'OrderCustomers',
    @level2type = N'COLUMN',
    @level2name = 'OrderId'

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The Plugin Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'OrderCustomers',
    @level2type = N'COLUMN',
    @level2name = 'PluginId'

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The Name of Customer',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'OrderCustomers',
    @level2type = N'COLUMN',
    @level2name = 'Name'

GO
CREATE CLUSTERED INDEX [IX_BusinessDate] ON [Report].[OrderCustomers]([BusinessDate])
GO
CREATE INDEX [IX_OrderId] ON [Report].[OrderCustomers]([OrderId])
GO
CREATE INDEX [IX_CreatedDateTime] ON [Report].[OrderCustomers]([CreatedDateTime])
