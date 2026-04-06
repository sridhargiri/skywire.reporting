CREATE TABLE [Configuration].[Users]
(
    [Id] UNIQUEIDENTIFIER NOT NULL PRIMARY KEY DEFAULT NEWID(), 
    [ObjectId] NVARCHAR(128) NOT NULL,
    [UserName] NVARCHAR(128) NOT NULL, 
    [FirstName] NVARCHAR(128) NOT NULL, 
    [LastName] NVARCHAR(128) NOT NULL, 
    [ScreenName] NVARCHAR(128) NULL, 
    [Email] NVARCHAR(128) NULL,
    [ApplicationName] NVARCHAR(128) NOT NULL,
    [ApplicationId] NVARCHAR(128) NOT NULL,
    [EnterpriseName] NVARCHAR(128) NOT NULL,
    [EnterpriseObjectId] NVARCHAR(128) NOT NULL,
    [HiredDateTime] DATETIME2 NOT NULL, 
    [LocalHiredDateTime] DATETIME2 NOT NULL, 
    [PayrollId] NVARCHAR(128) NULL, 
    [IsTerminated] BIT NOT NULL
)
GO
CREATE INDEX [IX_Users_ObjectId] ON [Configuration].[Users] ([ObjectId])
GO
CREATE INDEX [IX_Users_EnterpriseObjectId] ON [Configuration].[Users] ([EnterpriseObjectId])

GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Primary key',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Users',
    @level2type = N'COLUMN',
    @level2name = N'Id'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'External identifier for a user',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Users',
    @level2type = N'COLUMN',
    @level2name = N'ObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The username',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Users',
    @level2type = N'COLUMN',
    @level2name = N'UserName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The users first name',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Users',
    @level2type = N'COLUMN',
    @level2name = N'FirstName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The users last name',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Users',
    @level2type = N'COLUMN',
    @level2name = N'LastName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The users visible name',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Users',
    @level2type = N'COLUMN',
    @level2name = N'ScreenName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The users email address',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Users',
    @level2type = N'COLUMN',
    @level2name = N'Email'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The application name',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Users',
    @level2type = N'COLUMN',
    @level2name = N'ApplicationName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The application identifier',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Users',
    @level2type = N'COLUMN',
    @level2name = N'ApplicationId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The name of the enterprise the user belongs to',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Users',
    @level2type = N'COLUMN',
    @level2name = N'EnterpriseName'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'The external identifier for enterprise',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Users',
    @level2type = N'COLUMN',
    @level2name = N'EnterpriseObjectId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'When the user was hired in the enterprise represented in UTC',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Users',
    @level2type = N'COLUMN',
    @level2name = N'HiredDateTime'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'When the user was hired in the enterprise represented in the local to the clients time ',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Users',
    @level2type = N'COLUMN',
    @level2name = N'LocalHiredDateTime'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'A payroll identifier for the user',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Users',
    @level2type = N'COLUMN',
    @level2name = N'PayrollId'
GO
EXEC sp_addextendedproperty @name = N'MS_Description',
    @value = N'Whether the user is terminated',
    @level0type = N'SCHEMA',
    @level0name = N'Configuration',
    @level1type = N'TABLE',
    @level1name = N'Users',
    @level2type = N'COLUMN',
    @level2name = N'IsTerminated'