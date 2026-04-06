CREATE FUNCTION [dbo].[SplitString]
( 
    @StringToSplit NVARCHAR(MAX) 
)
RETURNS @ReturnList TABLE ([Value] NVARCHAR(MAX))
AS
BEGIN
    DECLARE @Value NVARCHAR(255)
    DECLARE @Position INT
   
    WHILE CHARINDEX(',', @StringToSplit) > 0
    BEGIN
        SELECT @Position  = CHARINDEX(',', @StringToSplit)
        SELECT @Value = SUBSTRING(@StringToSplit, 1, @Position-1)
    
        INSERT INTO @ReturnList
            SELECT @Value
   
        SELECT @StringToSplit = SUBSTRING(@StringToSplit, @Position+1, LEN(@StringToSplit)-@Position)
    END

    INSERT INTO @ReturnList
        SELECT @StringToSplit

    RETURN
END
GO

