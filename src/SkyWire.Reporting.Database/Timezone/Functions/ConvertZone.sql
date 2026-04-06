CREATE FUNCTION [Timezone].[ConvertZone]
(
    @dt datetime2,
    @source_tz varchar(50),
    @dest_tz varchar(50),
    @SkipOnSpringForwardGap bit = 1,
    @FirstOnFallBackOverlap bit = 1
)
RETURNS datetimeoffset
AS
BEGIN
    DECLARE @utc datetimeoffset
    SET @utc = [Timezone].[LocalToUtc](@dt, @source_tz, @SkipOnSpringForwardGap, @FirstOnFallBackOverlap)
    RETURN [Timezone].[UtcToLocal](@utc, @dest_tz)
END