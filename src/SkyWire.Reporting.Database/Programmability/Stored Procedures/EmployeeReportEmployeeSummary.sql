CREATE PROCEDURE [dbo].[EmployeeReportEmployeeSummary]
    @UserIds NVARCHAR(MAX)

AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @Summary NVARCHAR(MAX) = ''
    DECLARE @HasUsers BIT

    SELECT  @HasUsers = [dbo].[HasValues](@UserIds)

    IF (@HasUsers = 1) BEGIN
        SELECT 
            STUFF(
                REPLACE((
                    SELECT '#!' + LTRIM(RTRIM([FirstName])) + ' ' + LTRIM(RTRIM([LastName])) AS 'data()' 
                    FROM (
                        SELECT DISTINCT [FirstName], [LastName]
                        FROM [Configuration].[Users] u
                        WHERE u.[ObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)) 
                    ) s
                    ORDER BY [LastName], [FirstName]
                    FOR XML PATH('')
                ), ' #!',', '), 
            1, 2, '') AS Summary
    END
END

