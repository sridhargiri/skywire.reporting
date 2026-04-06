CREATE FUNCTION [dbo].[GetOrderTypeString]
(
    @OrderType NVARCHAR(MAX)
)
RETURNS NVARCHAR(MAX)
AS
BEGIN
    DECLARE @OrderTypeTable TABLE (OrderType INT)
    DECLARE @OrderTypeString NVARCHAR(MAX) = ''

    -- Insert the individual numbers into the table
    INSERT INTO @OrderTypeTable (OrderType)
    SELECT CAST(value AS INT)
    FROM STRING_SPLIT(@OrderType, ',')

    -- Create a string of comma-separated values for use in dynamic SQL
    SELECT @OrderTypeString = STRING_AGG(CAST(OrderType AS NVARCHAR), ',') 
    FROM @OrderTypeTable

    -- Return the result
    RETURN @OrderTypeString
END

