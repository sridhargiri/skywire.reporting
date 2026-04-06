CREATE PROCEDURE [dbo].[GetReportSplitDetailParameters]
    @DateRangeKey NVARCHAR(100),
    @StartDate DATETIME2,
    @EndDate DATETIME2,
    @SiteIds NVARCHAR(MAX),
    @SiteNames NVARCHAR(MAX),
    @RevenueCenterIds NVARCHAR(MAX),
    @RevenueCenterNames NVARCHAR(MAX),
    @UserIds NVARCHAR(MAX),
    @UserNames NVARCHAR(MAX),
    @TerminalIds NVARCHAR(MAX),
    @TerminalNames NVARCHAR(MAX),
    @ShowDetail BIT,
    @LocalTimeZone NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT @StartDate = [StartDate], @EndDate = [EndDate] 
    FROM [dbo].[CalculateDatesFromDateRangeKey](@DateRangeKey, @StartDate, @EndDate, @LocalTimeZone)

    DECLARE @Parameters TABLE 
    (
        [StartDate] DATETIME2 NOT NULL,
        [EndDate] DATETIME2 NOT NULL,
        [SiteIds] NVARCHAR(MAX) NULL,
        [SiteNames] NVARCHAR(MAX) NULL,
        [RevenueCenterIds] NVARCHAR(MAX) NULL,
        [RevenueCenterNames] NVARCHAR(MAX) NULL,
        [UserIds] NVARCHAR(MAX) NULL,
        [UserNames] NVARCHAR(MAX) NULL,
        [TerminalIds] NVARCHAR(MAX) NULL,
        [TerminalNames] NVARCHAR(MAX) NULL,
        [Order] INT NOT NULL
    )
    
    --Insert Summary data first
    INSERT INTO @Parameters	
        SELECT @StartDate, @EndDate, @SiteIds, @SiteNames, @RevenueCenterIds, @RevenueCenterNames, @UserIds, @UserNames, @TerminalIds, @TerminalNames, 1

    IF @ShowDetail = 1 
    BEGIN
        --Add detail records
        IF [dbo].[HasValues](@UserIds) = 1 
        BEGIN
            INSERT INTO @Parameters
                SELECT 
                    @StartDate, 
                    @EndDate, 
                    @SiteIds,
                    @SiteNames,
                    @RevenueCenterIds, 
                    @RevenueCenterNames,
                    u.[Value], 
                    un.[Value],
                    @TerminalIds,
                    @TerminalNames,
                    2
                    FROM (
                        SELECT [Value], 
                        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS RowNumber 
                        FROM [dbo].[SplitString](@UserIds)
                    ) u
                    JOIN (
                        SELECT [Value], 
                        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS RowNumber 
                        FROM [dbo].[SplitStringBy](@UserNames, '|')
                    ) un ON u.[RowNumber] = un.[RowNumber]
                WHERE (SELECT COUNT([Value]) FROM [dbo].[SplitString](@UserIds)) > 1
        
        END 

        ELSE IF [dbo].[HasValues](@TerminalIds) = 1 
        BEGIN
            INSERT INTO @Parameters
                SELECT 
                    @StartDate, 
                    @EndDate, 
                    @SiteIds,
                    @SiteNames,
                    @RevenueCenterIds, 
                    @RevenueCenterNames,
                    @UserIds, 
                    @UserNames, 
                    t.[Value],
                    tn.[Value],
                    2
                    FROM (
                        SELECT [Value], 
                        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS RowNumber 
                        FROM [dbo].[SplitString](@TerminalIds)
                    ) t
                    JOIN (
                        SELECT [Value], 
                        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS RowNumber 
                        FROM [dbo].[SplitStringBy](@TerminalNames, '|')
                    ) tn ON t.[RowNumber] = tn.[RowNumber]
                WHERE (SELECT COUNT([Value]) FROM [dbo].[SplitString](@TerminalIds)) > 1
        
        END 

        ELSE IF [dbo].[HasValues](@RevenueCenterIds) = 1 
        BEGIN
            INSERT INTO @Parameters
                SELECT
                    @StartDate, 
                    @EndDate, 
                    @SiteIds,
                    @SiteNames,
                    r.[Value], 
                    rn.[Value],
                    @UserIds, 
                    @UserNames, 
                    @TerminalIds,
                    @TerminalNames,
                    2             
                    FROM (
                        SELECT [Value], 
                        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS RowNumber 
                        FROM [dbo].[SplitString](@RevenueCenterIds)
                    ) r
                    JOIN (
                        SELECT [Value], 
                        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS RowNumber 
                        FROM [dbo].[SplitStringBy](@RevenueCenterNames, '|')
                    ) rn ON r.[RowNumber] = rn.[RowNumber]
                WHERE (SELECT COUNT([Value]) FROM [dbo].[SplitString](@RevenueCenterIds)) > 1
        
        END 
        
        ELSE IF [dbo].[HasValues](@SiteIds) = 1 
        BEGIN
            INSERT INTO @Parameters
                SELECT 
                    @StartDate, 
                    @EndDate, 
                    s.[Value], 
                    sn.[Value],
                    @RevenueCenterIds, 
                    @RevenueCenterNames,
                    @UserIds, 
                    @UserNames, 
                    @TerminalIds,
                    @TerminalNames,
                    2
                    FROM (
                        SELECT [Value], 
                        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS RowNumber 
                        FROM [dbo].[SplitString](@SiteIds)
                    ) s
                    JOIN (
                        SELECT [Value], 
                        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS RowNumber 
                        FROM [dbo].[SplitStringBy](@SiteNames, '|')
                    ) sn ON s.[RowNumber] = sn.[RowNumber]
                WHERE (SELECT COUNT([Value]) FROM [dbo].[SplitString](@SiteIds)) > 1
        END
    END

    --Return parameters
    SELECT 
        [StartDate], 
        [EndDate], 
        [SiteIds], 
        [SiteNames],
        [RevenueCenterIds], 
        [RevenueCenterNames],
        [UserIds], 
        [UserNames],
        [TerminalIds],
        [TerminalNames]
    FROM @Parameters
    ORDER BY [Order]
    
END
