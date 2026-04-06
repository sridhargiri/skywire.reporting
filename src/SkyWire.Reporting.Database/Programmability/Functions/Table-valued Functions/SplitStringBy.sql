CREATE FUNCTION [dbo].[SplitStringBy]
( 
    @StringToSplit NVARCHAR(MAX),
    @Delimiter NVARCHAR(1)
)
RETURNS @ReturnList TABLE ([Value] NVARCHAR(MAX))
AS
BEGIN
    DECLARE @Value NVARCHAR(255)
    DECLARE @Position INT
   
    WHILE CHARINDEX(@Delimiter, @StringToSplit) > 0
    BEGIN
        SELECT @Position  = CHARINDEX(@Delimiter, @StringToSplit)
        SELECT @Value = SUBSTRING(@StringToSplit, 1, @Position-1)
    
        INSERT INTO @ReturnList
            SELECT @Value
   
        SELECT @StringToSplit = SUBSTRING(@StringToSplit, @Position+1, LEN(@StringToSplit)-@Position)
    END

    INSERT INTO @ReturnList
        SELECT @StringToSplit

    RETURN
END