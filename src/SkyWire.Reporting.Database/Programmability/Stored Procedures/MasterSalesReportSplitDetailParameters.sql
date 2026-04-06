CREATE PROCEDURE [dbo].[MasterSalesReportSplitDetailParameters]
    @DateRangeKey NVARCHAR(100),
    @StartDate DATETIME2,
    @EndDate DATETIME2,
    @SiteIds NVARCHAR(MAX),
    @RevenueCenterIds NVARCHAR(MAX),
    @UserIds NVARCHAR(MAX),
    @TerminalIds NVARCHAR(MAX),
    @ShowDetail BIT,
    @LocalTimeZone NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT @StartDate = [StartDate], @EndDate = [EndDate] FROM [dbo].[CalculateDatesFromDateRangeKey](@DateRangeKey, @StartDate, @EndDate, @LocalTimeZone)

    DECLARE @Parameters TABLE 
    (
        [StartDate] DATETIME2 NOT NULL,
        [EndDate] DATETIME2 NOT NULL,
        [SiteIds] NVARCHAR(MAX) NULL,
        [RevenueCenterIds] NVARCHAR(MAX) NULL,
        [UserIds] NVARCHAR(MAX) NULL,
        [TerminalIds] NVARCHAR(MAX) NULL
    )

    --Insert Summary data first
    INSERT INTO @Parameters
        SELECT @StartDate, @EndDate, @SiteIds, @RevenueCenterIds, @UserIds, @TerminalIds

    IF @ShowDetail = 1 BEGIN
        --Add detail records
        IF [dbo].[HasValues](@TerminalIds) = 1 BEGIN
            INSERT INTO @Parameters
                SELECT @StartDate, @EndDate, @SiteIds, @RevenueCenterIds, @UserIds, [Value]
                FROM [dbo].[SplitString](@TerminalIds)
                WHERE (SELECT COUNT([Value]) FROM [dbo].[SplitString](@TerminalIds)) > 1
        
        END ELSE IF [dbo].[HasValues](@UserIds) = 1 BEGIN
            INSERT INTO @Parameters
                SELECT @StartDate, @EndDate, @SiteIds, @RevenueCenterIds, [Value], @TerminalIds
                FROM [dbo].[SplitString](@UserIds)
                WHERE (SELECT COUNT([Value]) FROM [dbo].[SplitString](@UserIds)) > 1
        
        END ELSE IF [dbo].[HasValues](@RevenueCenterIds) = 1 BEGIN
            INSERT INTO @Parameters
                SELECT @StartDate, @EndDate, @SiteIds, [Value], @UserIds, @TerminalIds
                FROM [dbo].[SplitString](@UserIds)
                WHERE (SELECT COUNT([Value]) FROM [dbo].[SplitString](@RevenueCenterIds)) > 1
        
        END ELSE IF [dbo].[HasValues](@SiteIds) = 1 BEGIN
            INSERT INTO @Parameters
                SELECT @StartDate, @EndDate, [Value], @RevenueCenterIds, @UserIds, @TerminalIds
                FROM [dbo].[SplitString](@SiteIds)
                WHERE (SELECT COUNT([Value]) FROM [dbo].[SplitString](@SiteIds)) > 1
        END
    END

    --Return parameters
    SELECT [StartDate], [EndDate], [SiteIds], [RevenueCenterIds], [UserIds], [TerminalIds]
    FROM @Parameters
    
END
