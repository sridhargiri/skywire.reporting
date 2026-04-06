CREATE TABLE [Configuration].[RevenueCenters]
(
    [Id] UNIQUEIDENTIFIER NOT NULL PRIMARY KEY DEFAULT NEWID(),
    [ObjectId] NVARCHAR(128) NOT NULL,
    [Name] NVARCHAR(128) NOT NULL,
    [SiteName] NVARCHAR(128) NOT NULL,
    [SiteObjectId] NVARCHAR(128) NOT NULL, 
    [EnterpriseName] NVARCHAR(128) NOT NULL, 
    [EnterpriseObjectId] NVARCHAR(128) NOT NULL, 
    [ApplicationName] NVARCHAR(128) NOT NULL, 
    [ApplicationId] NVARCHAR(128) NOT NULL, 
    [GLCode] NVARCHAR(128) NULL, 
    [SiteGLCode] NVARCHAR(128) NULL, 
)

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Name of the Revenue Center',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'RevenueCenters',
    @level2type = N'COLUMN',
    @level2name = N'Name'
GO

EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Primary key',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'RevenueCenters',
    @level2type = N'COLUMN',
    @level2name = N'Id'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The Site name the Revenue Center belongs to',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'RevenueCenters',
    @level2type = N'COLUMN',
    @level2name = N'SiteName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The Enterprise the Revenue Centers Site belongs to',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'RevenueCenters',
    @level2type = N'COLUMN',
    @level2name = N'EnterpriseObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The Enterprise name the Revenue Centers Site belongs to',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'RevenueCenters',
    @level2type = N'COLUMN',
    @level2name = N'EnterpriseName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The Application name for the Revenue Center',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'RevenueCenters',
    @level2type = N'COLUMN',
    @level2name = 'ApplicationName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The Application identifier for the Revenue Center',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'RevenueCenters',
    @level2type = N'COLUMN',
    @level2name = N'ApplicationId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'External Identifier for Site',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'RevenueCenters',
    @level2type = N'COLUMN',
    @level2name = N'SiteObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'External Identifier for Revenue Center',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'RevenueCenters',
    @level2type = N'COLUMN',
    @level2name = N'ObjectId'