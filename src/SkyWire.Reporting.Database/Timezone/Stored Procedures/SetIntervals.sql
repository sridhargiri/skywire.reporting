CREATE PROCEDURE [Timezone].[SetIntervals]
    @ZoneId int,
    @Intervals [Timezone].[IntervalTable] READONLY
AS
DELETE FROM [Timezone].[Intervals] WHERE [ZoneId] = @ZoneId
INSERT INTO [Timezone].[Intervals] ([ZoneId], [UtcStart], [UtcEnd], [LocalStart], [LocalEnd], [OffsetMinutes], [Abbreviation])
SELECT @ZoneId as [ZoneId], [UtcStart], [UtcEnd], [LocalStart], [LocalEnd], [OffsetMinutes], [Abbreviation]
FROM @Intervals