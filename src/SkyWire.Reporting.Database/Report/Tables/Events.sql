CREATE TABLE [Report].[Events]
(
    [Id] UNIQUEIDENTIFIER NOT NULL PRIMARY KEY DEFAULT NEWID(), 
    [Action] NVARCHAR(50) NOT NULL, 
    [ApplicationName] NVARCHAR(128) NOT NULL, 
    [Data] NVARCHAR(MAX) NOT NULL, 
    [Metadata] NVARCHAR(MAX) NULL, 
    [CreatedDateTime] DATETIME2 NOT NULL, 
    [LocalCreatedDateTime] DATETIME2 NOT NULL DEFAULT GETDATE(), 
    [BusinessDate] DATE NOT NULL, 
    [UserName] NVARCHAR(128) NULL, 
    [FirstName] NVARCHAR(128) NULL, 
    [LastName] NVARCHAR(128) NULL, 
    [AuthorizedByUserName] NVARCHAR(128) NULL, 
    [AuthorizedByFirstName] NVARCHAR(128) NULL, 
    [AuthorizedByLastName] NVARCHAR(128) NULL, 
    [Version] NVARCHAR(50) NULL, 
    [UserObjectId] NVARCHAR(128) NULL, 
    [AuthorizedByObjectId] NVARCHAR(128) NULL, 
    [Key] NVARCHAR(512) NULL,
)
GO
CREATE INDEX [IX_Action] ON [Report].[Events]([Action])
GO
CREATE INDEX [IX_CreatedDateTime] ON [Report].[Events]([CreatedDateTime]) INCLUDE([Action])
GO
CREATE INDEX [IX_BusinessDate] ON [Report].[Events]([BusinessDate]) INCLUDE([Action])
GO
CREATE INDEX [IX_Key] ON [Report].[Events]([Key]) 

