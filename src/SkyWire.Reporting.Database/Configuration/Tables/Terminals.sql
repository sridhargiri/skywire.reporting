CREATE TABLE [Configuration].[Terminals]
(
    [Id] UNIQUEIDENTIFIER NOT NULL PRIMARY KEY DEFAULT NEWID(), 
    [ObjectId] NVARCHAR(128) NOT NULL, 
    [Name] NVARCHAR(128) NOT NULL, 
    [RevenueCenterName] NVARCHAR(128) NOT NULL, 
    [RevenueCenterObjectId] NVARCHAR(128) NOT NULL, 
    [SiteName] NVARCHAR(128) NOT NULL, 
    [SiteObjectId] NVARCHAR(128) NOT NULL, 
    [EnterpriseName] NVARCHAR(128) NOT NULL, 
    [EnterpriseObjectId] NVARCHAR(128) NOT NULL, 
    [ApplicationName] NVARCHAR(128) NOT NULL, 
    [ApplicationId] NVARCHAR(128) NOT NULL
)

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Primary key',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Terminals',
    @level2type = N'COLUMN',
    @level2name = N'Id'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'External Identifier for Terminal',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Terminals',
    @level2type = N'COLUMN',
    @level2name = N'ObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Name of the Terminal',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Terminals',
    @level2type = N'COLUMN',
    @level2name = N'Name'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The Revenue Center name the Terminal belongs to',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Terminals',
    @level2type = N'COLUMN',
    @level2name = N'RevenueCenterName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'External Identifier for Revenue Center',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Terminals',
    @level2type = N'COLUMN',
    @level2name = N'RevenueCenterObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The Site name the Terminal belongs to',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Terminals',
    @level2type = N'COLUMN',
    @level2name = N'SiteName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'External Identifier for Site',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Terminals',
    @level2type = N'COLUMN',
    @level2name = N'SiteObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The Enterprise name the Terminal''s Site belongs to',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Terminals',
    @level2type = N'COLUMN',
    @level2name = N'EnterpriseName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'External Identifier for Enterprise',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Terminals',
    @level2type = N'COLUMN',
    @level2name = N'EnterpriseObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The Application name for the Terminal',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Terminals',
    @level2type = N'COLUMN',
    @level2name = N'ApplicationName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The Application identifier for the Terminal',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Terminals',
    @level2type = N'COLUMN',
    @level2name = N'ApplicationId'