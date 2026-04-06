CREATE FUNCTION [Timezone].GetZoneId_Inline
(
    @tz VARCHAR(50)
) 
RETURNS TABLE WITH SCHEMABINDING AS 
RETURN (
    SELECT ISNULL(l.CanonicalZoneId, z.Id) AS ZoneId
    FROM Timezone.Zones z LEFT JOIN Timezone.Links l ON l.LinkZoneId = z.Id
    WHERE z.Name = @tz
)