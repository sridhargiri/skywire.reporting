CREATE FUNCTION [dbo].[HasValues]
(
    @ValueList NVARCHAR(MAX)
)
RETURNS BIT
AS
BEGIN
    SELECT @ValueList = COALESCE(LTRIM(RTRIM(@ValueList)), '')
    IF (LEN(@ValueList) > 0)
        RETURN 1
    
    RETURN 0
END
