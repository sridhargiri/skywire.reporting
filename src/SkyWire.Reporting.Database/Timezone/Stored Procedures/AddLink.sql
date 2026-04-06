CREATE PROCEDURE [Timezone].[AddLink]
    @LinkZoneId int,
    @CanonicalZoneId int
AS
DECLARE @cid int
SELECT @cid = @CanonicalZoneId FROM [Timezone].[Links] WHERE [LinkZoneId] = @LinkZoneId
IF @cid is null
    INSERT INTO [Timezone].[Links] ([LinkZoneId], [CanonicalZoneId]) VALUES (@LinkZoneId, @CanonicalZoneId)
ELSE IF @cid <> @CanonicalZoneId
    UPDATE [Timezone].[Links] SET [CanonicalZoneId] = @CanonicalZoneId WHERE [LinkZoneId] = @LinkZoneId