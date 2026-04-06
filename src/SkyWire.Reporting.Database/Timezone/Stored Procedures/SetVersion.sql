CREATE PROCEDURE [Timezone].[SetVersion]
    @Version char(5)
AS
DELETE FROM [Timezone].[VersionInfo]
INSERT INTO [Timezone].[VersionInfo] ([Version],[Loaded]) VALUES (@Version, GETUTCDATE())