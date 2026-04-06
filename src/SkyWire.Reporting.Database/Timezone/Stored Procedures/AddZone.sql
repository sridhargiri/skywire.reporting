CREATE PROCEDURE [Timezone].[AddZone]
    @Name varchar(50)
AS
DECLARE @id int
SELECT @id = [Id] FROM [Timezone].[Zones] WHERE [Name] = @Name
IF @id is null
BEGIN
    INSERT INTO [Timezone].[Zones] ([Name]) VALUES (@Name)
    SET @id = SCOPE_IDENTITY()
END
SELECT @id as [Id]