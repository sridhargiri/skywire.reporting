CREATE TABLE [Report].[PaymentResponses]
(
    [Id] UNIQUEIDENTIFIER NOT NULL PRIMARY KEY NONCLUSTERED DEFAULT NEWID(), 
    [BusinessDate] DATE NOT NULL, 
    [AccountId] NVARCHAR(128) NULL, 
    [PaymentId] UNIQUEIDENTIFIER NOT NULL,     
    [CreatedDateTime] DATETIME2 NOT NULL, 
    [IsDeleted] BIT NOT NULL DEFAULT 0, 
    [LocalCreatedDateTime] DATETIME2 NOT NULL, 
    CONSTRAINT [FK_PaymentResponses_Payments] FOREIGN KEY ([PaymentId]) REFERENCES [Report].[Payments]([Id]) ON DELETE CASCADE 
)

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Business Date of Payment',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'PaymentResponses',
    @level2type = N'COLUMN',
    @level2name = N'BusinessDate'

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The Customer Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'PaymentResponses',
    @level2type = N'COLUMN',
    @level2name = 'AccountId'
    
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The Payment Table Id',
    @level0type = N'SCHEMA',
    @level0name = N'Report',
    @level1type = N'TABLE',
    @level1name = N'PaymentResponses',
    @level2type = N'COLUMN',
    @level2name = 'PaymentId'

GO
CREATE CLUSTERED INDEX [IX_BusinessDate] ON [Report].[PaymentResponses]([BusinessDate])
GO
CREATE INDEX [IX_PaymentId] ON [Report].[PaymentResponses]([PaymentId])
GO
CREATE INDEX [IX_CreatedDateTime] ON [Report].[PaymentResponses]([CreatedDateTime])
