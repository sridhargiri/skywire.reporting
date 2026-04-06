CREATE TABLE [Configuration].[UserRoles]
(
    [Id] UNIQUEIDENTIFIER NOT NULL PRIMARY KEY DEFAULT NEWID(), 
    [UserId] UNIQUEIDENTIFIER NOT NULL, 
    [ObjectId] NVARCHAR(128) NOT NULL,
    [ApplicationName] NVARCHAR(128) NOT NULL,
    [ApplicationId] NVARCHAR(128) NOT NULL,
    [OrganizationTier] NVARCHAR(128) NOT NULL,
    [OrganizationName] NVARCHAR(128) NOT NULL,
    [OrganizationObjectId] NVARCHAR(128) NOT NULL,
    [Name] NVARCHAR(128) NOT NULL, 
    CONSTRAINT [FK_UserRoles_Users] FOREIGN KEY ([UserId]) REFERENCES [Configuration].[Users]([Id]) ON DELETE CASCADE
)
GO
CREATE INDEX [IX_UserRoles_ObjectId] ON [Configuration].[UserRoles] ([ObjectId])
GO
CREATE INDEX [IX_UserRoles_OrganizationObjectId] ON [Configuration].[UserRoles] ([OrganizationObjectId])

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Primary key',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'UserRoles',
    @level2type = N'COLUMN',
    @level2name = N'Id'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Foreign key',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'UserRoles',
    @level2type = N'COLUMN',
    @level2name = N'UserId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'External identifier for the role',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'UserRoles',
    @level2type = N'COLUMN',
    @level2name = N'ObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The application name',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'UserRoles',
    @level2type = N'COLUMN',
    @level2name = N'ApplicationName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The application identifier',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'UserRoles',
    @level2type = N'COLUMN',
    @level2name = N'ApplicationId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The organization tier (Enterprise, Site, or Revenue Center)',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'UserRoles',
    @level2type = N'COLUMN',
    @level2name = N'OrganizationTier'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The name of the organization',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'UserRoles',
    @level2type = N'COLUMN',
    @level2name = N'OrganizationName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The external identifier of the organization',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'UserRoles',
    @level2type = N'COLUMN',
    @level2name = N'OrganizationObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The name of the role',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'UserRoles',
    @level2type = N'COLUMN',
    @level2name = N'Name'