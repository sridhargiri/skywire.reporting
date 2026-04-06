CREATE TABLE [Report].[GiftCards]
(
    [Id] UNIQUEIDENTIFIER NOT NULL PRIMARY KEY NONCLUSTERED DEFAULT NEWID(), 
    [BusinessDate] DATE NOT NULL, 
    [GiftCardNumber] NVARCHAR(128) NULL, 
    [CreatedDateTime] DATETIME2 NOT NULL, 
    [LocalCreatedDateTime] DATETIME2 NOT NULL, 
    [Amount] DECIMAL(18, 2) NULL, 
    [OrderId] UNIQUEIDENTIFIER NULL, 
    [IsDeleted] BIT NOT NULL DEFAULT 0, 
    [Name] NVARCHAR(128) NULL, 
    CONSTRAINT [FK_GiftCards_Orders] FOREIGN KEY ([OrderId]) REFERENCES [Report].[Orders]([Id]) ON DELETE CASCADE 
)

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The Gift Card Number',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'GiftCards',
    @level2type = N'COLUMN',
    @level2name = 'GiftCardNumber'


GO
CREATE CLUSTERED INDEX [IX_BusinessDate] ON [Report].[GiftCards]([BusinessDate])
GO
CREATE INDEX [IX_OrderId] ON [Report].[GiftCards]([OrderId])
GO
CREATE INDEX [IX_CreatedDateTime] ON [Report].[GiftCards]([CreatedDateTime])
