CREATE TABLE [Configuration].[UserRolePermissions]
(
    [Id] UNIQUEIDENTIFIER NOT NULL PRIMARY KEY DEFAULT NEWID(), 
    [UserRoleId] UNIQUEIDENTIFIER NOT NULL, 
    [ObjectId] NVARCHAR(128) NOT NULL,
    [ApplicationName] NVARCHAR(128) NOT NULL,
    [ApplicationId] NVARCHAR(128) NOT NULL,
    [OrganizationTier] NVARCHAR(128) NOT NULL,
    [OrganizationName] NVARCHAR(128) NOT NULL,
    [OrganizationObjectId] NVARCHAR(128) NOT NULL,
    [Name] NVARCHAR(128) NOT NULL, 
    CONSTRAINT [FK_UserRolePermissions_UserRoles] FOREIGN KEY ([UserRoleId]) REFERENCES [Configuration].[UserRoles]([Id]) ON DELETE CASCADE
)
GO
CREATE INDEX [IX_UserRolePermissions_ObjectId] ON [Configuration].[UserRolePermissions] ([ObjectId])
GO
CREATE INDEX [IX_UserRolePermissions_OrganizationObjectId] ON [Configuration].[UserRolePermissions] ([OrganizationObjectId])

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Primary key',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'UserRolePermissions',
    @level2type = N'COLUMN',
    @level2name = N'Id'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Foreign key',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'UserRolePermissions',
    @level2type = N'COLUMN',
    @level2name = N'UserRoleId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'External identifier for permission',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'UserRolePermissions',
    @level2type = N'COLUMN',
    @level2name = N'ObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The Application name',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'UserRolePermissions',
    @level2type = N'COLUMN',
    @level2name = N'ApplicationName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The Application identifier',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'UserRolePermissions',
    @level2type = N'COLUMN',
    @level2name = N'ApplicationId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The organization tier (Enterprise, Site, or Revenue Center)',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'UserRolePermissions',
    @level2type = N'COLUMN',
    @level2name = N'OrganizationTier'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The name of the organization',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'UserRolePermissions',
    @level2type = N'COLUMN',
    @level2name = N'OrganizationName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The external identifier of the organization',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'UserRolePermissions',
    @level2type = N'COLUMN',
    @level2name = N'OrganizationObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The name of the permission',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'UserRolePermissions',
    @level2type = N'COLUMN',
    @level2name = N'Name'