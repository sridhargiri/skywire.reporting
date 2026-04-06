CREATE FUNCTION [Timezone].[SwitchZone]
(
    @dto datetimeoffset,
    @tz varchar(50)
)
RETURNS datetimeoffset
AS
BEGIN
    DECLARE @utc datetime2
    SET @utc = CONVERT(datetime2, SWITCHOFFSET(@dto, 0))
    RETURN [Timezone].[UtcToLocal](@utc, @tz)
END