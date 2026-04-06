CREATE PROCEDURE [dbo].[HourlySalesReport]
    @OrganizationId NVARCHAR(128),
    @OrganizationTier INT,
    @DateRangeKey NVARCHAR(100),
    @StartDate DATETIME2,
    @EndDate DATETIME2,
    @SiteIds NVARCHAR(MAX),
    @RevenueCenterIds NVARCHAR(MAX),
    @UserIds NVARCHAR(MAX),
    @TerminalIds NVARCHAR(MAX),
    @LocalTimeZone NVARCHAR(50),
    @OrderTypes NVARCHAR(MAX)
AS
BEGIN
	SET NOCOUNT ON;

    -- Get the @OrderType string 
    DECLARE @OrderTypeString NVARCHAR(MAX) = ''
    SELECT @OrderTypeString = [dbo].[GetOrderTypeString](@OrderTypes)

    -- Determine if the a custom date range is being used.
    DECLARE @IsBusinessDay BIT = 0;
	SELECT @IsBusinessDay = [dbo].[CheckBusinessDateKey](@DateRangeKey)

    -- Populate all revenue centers based off organziation tier and selected values.
    DECLARE @ParsedRevenueCenters TABLE ([ObjectId] NVARCHAR(128))
    INSERT INTO @ParsedRevenueCenters
    SELECT [ObjectId]
    FROM [dbo].[GetRevenueCenters](@OrganizationTier, @OrganizationId, @RevenueCenterIds, @SiteIds)

    -- Get start and end dates from selection.
	SELECT @StartDate = [StartDate], @EndDate = [EndDate] 
    FROM [dbo].[CalculateDatesFromDateRangeKey](@DateRangeKey, @StartDate, @EndDate, @LocalTimeZone)

    -- GET Total Net Sales
    DECLARE @ReportNetSales DECIMAL(18,2)

    -- Get Net Sales By Day 
    DECLARE @DayTotals TABLE 
    (
        [SortDate] DATE NOT NULL,
        [NetSales] DECIMAL(18,2) NOT NULL
    )

    IF(@IsBusinessDay = 1)
    BEGIN
		-- When terminals and users are selected.
        IF([dbo].[HasValues](@TerminalIds) = 1 AND [dbo].[HasValues](@UserIds) = 1)
		BEGIN
			SELECT @ReportNetSales = SUM(c.[NetSalesTotal])
			FROM [Report].[Checks] c
			INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            WHERE c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
			AND c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
			AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))

			INSERT INTO @DayTotals
			SELECT CAST(c.[LocalClosedDateTime] AS Date),
				   SUM(c.[NetSalesTotal])
			FROM [Report].[Checks] c
			INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            WHERE c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
			AND c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
			AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
			GROUP BY CAST(c.[LocalClosedDateTime] AS Date)

		    -- Get Report Data
			SELECT rpt.[SortDate] AS DateGroup, 
                   rpt.[DayGroup], 
                   rpt.[SiteName], 
                   rpt.[RevenueCenterName], 
			       rpt.[HourRange], 
                   rpt.[GuestCount], 
                   rpt.[CheckCount], 
                   rpt.[GrossSales], 
                   rpt.[NetSales],
				   dt.[NetSales] AS NetSalesDay, 
                   @ReportNetSales AS NetSalesReport
			FROM (SELECT [SortDate],
						 [SortHour],
						 [DayGroup],
						 [SiteObjectId], 
                         [SiteName],
						 [RevenueCenterObjectId], 
                         [RevenueCenterName],
						 [HourRange],
						 SUM([GuestCount]) AS GuestCount, 
                         SUM([CheckCount]) AS CheckCount,
						 SUM([GrossSales]) AS GrossSales, 
                         SUM([NetSales]) AS NetSales 
				  FROM (SELECT CAST(c.[LocalClosedDateTime] AS DATE) AS SortDate,
						       DATEPART(HOUR, c.[LocalClosedDateTime]) AS SortHour,
							   FORMAT(c.[LocalClosedDateTime], 'dddd, MMMM d, yyyy') AS DayGroup,
							   o.[SiteObjectId], 
						       o.[SiteName],
							   o.[RevenueCenterObjectId], 
						       o.[RevenueCenterName],
							   CASE DATEPART(HOUR, c.[LocalClosedDateTime])
							       WHEN 23 THEN 
								       FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime]), '00:\0\0') + ' - 00:00'
								   ELSE
								       FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime]), '00:\0\0') + ' - ' +  FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime])+1, '00:\0\0')
								   END AS HourRange,
							   o.[GuestsCount] AS GuestCount, 
							   SUM(c.[Count]) AS CheckCount,
							   SUM(c.[GrossSalesTotal]) AS GrossSales, 
                               SUM(c.[NetSalesTotal]) AS NetSales
						 FROM [Report].[Checks] c
						 INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
						 INNER JOIN [Report].[Orders] o ON o.[Id] = c.[OrderId]
						 WHERE c.[BusinessDate] BETWEEN @StartDate AND @EndDate
                         AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
						 AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
						 AND c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
						 AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
						 GROUP BY CAST(c.[LocalClosedDateTime] AS Date),
						          DATEPART(HOUR, c.[LocalClosedDateTime]),
							      FORMAT(c.[LocalClosedDateTime], 'dddd, MMMM d, yyyy'),
							      o.[SiteObjectId], 
								  o.[SiteName],
								  o.[RevenueCenterObjectId], 
								  o.[RevenueCenterName],
								  o.[GuestsCount],
								  o.[ObjectId],
								  CASE DATEPART(HOUR, c.[LocalClosedDateTime])
								      WHEN 23 THEN 
										  FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime]), '00:\0\0') + ' - 00:00'
									  ELSE	
										  FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime]), '00:\0\0') + ' - ' +  FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime])+1, '00:\0\0')
									  END) ordrgrp 
				   GROUP BY [SortHour], 
                            [DayGroup], 
                            [SiteObjectId], 
                            [SiteName], 
                            [RevenueCenterObjectId], 
                            [RevenueCenterName], 
                            [HourRange], 
                            [SortDate]) rpt 
				   INNER JOIN @DayTotals dt ON rpt.[SortDate] = dt.[SortDate]
				   ORDER BY rpt.[SortDate], rpt.[SiteName], rpt.[RevenueCenterName], rpt.[SortHour]
		END
        ELSE IF([dbo].[HasValues](@TerminalIds) = 1)
        BEGIN
			SELECT @ReportNetSales = SUM(c.[NetSalesTotal])
			FROM [Report].[Checks] c
			INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            WHERE c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
			AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))

			INSERT INTO @DayTotals
			SELECT CAST(c.[LocalClosedDateTime] AS Date),
				   SUM(c.[NetSalesTotal])
			FROM [Report].[Checks] c
			INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            WHERE c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
			AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
			GROUP BY CAST(c.[LocalClosedDateTime] AS DATE)

		    -- Get Report Data
			SELECT rpt.[SortDate] AS DateGroup, 
                   rpt.[DayGroup], 
                   rpt.[SiteName], 
                   rpt.[RevenueCenterName], 
			       rpt.[HourRange], 
                   rpt.[GuestCount], 
                   rpt.[CheckCount], 
                   rpt.[GrossSales], 
                   rpt.[NetSales],
				   dt.[NetSales] AS NetSalesDay, 
                   @ReportNetSales AS NetSalesReport
			FROM (SELECT [SortDate],
						 [SortHour],
						 [DayGroup],
						 [SiteObjectId], 
                         [SiteName],
						 [RevenueCenterObjectId], 
                         [RevenueCenterName],
						 [HourRange],
						 SUM([GuestCount]) AS GuestCount, 
                         SUM([CheckCount]) AS CheckCount,
						 SUM([GrossSales]) AS GrossSales, 
                         SUM([NetSales]) AS NetSales 
				  FROM (SELECT CAST(c.[LocalClosedDateTime] AS DATE) AS SortDate,
						       DATEPART(HOUR, c.[LocalClosedDateTime]) AS SortHour,
							   FORMAT(c.[LocalClosedDateTime], 'dddd, MMMM d, yyyy') AS DayGroup,
							   o.[SiteObjectId], 
						       o.[SiteName],
							   o.[RevenueCenterObjectId], 
						       o.[RevenueCenterName],
							   CASE DATEPART(HOUR, c.[LocalClosedDateTime])
							       WHEN 23 THEN 
								       FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime]), '00:\0\0') + ' - 00:00'
								   ELSE
								       FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime]), '00:\0\0') + ' - ' +  FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime])+1, '00:\0\0')
								   END AS HourRange,
							   o.[GuestsCount] AS GuestCount, 
							   SUM(c.[Count]) AS CheckCount,
							   SUM(c.[GrossSalesTotal]) AS GrossSales, 
                               SUM(c.[NetSalesTotal]) AS NetSales
						 FROM [Report].[Checks] c
						 INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
						 INNER JOIN [Report].[Orders] o ON o.[Id] = c.[OrderId]
						 WHERE c.[BusinessDate] BETWEEN @StartDate AND @EndDate
                         AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
						 AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
						 AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
						 GROUP BY CAST(c.[LocalClosedDateTime] AS Date),
						          DATEPART(HOUR, c.[LocalClosedDateTime]),
							      FORMAT(c.[LocalClosedDateTime], 'dddd, MMMM d, yyyy'),
							      o.[SiteObjectId], 
								  o.[SiteName],
								  o.[RevenueCenterObjectId], 
								  o.[RevenueCenterName],
								  o.[GuestsCount],
								  o.[ObjectId],
								  CASE DATEPART(HOUR, c.[LocalClosedDateTime])
								      WHEN 23 THEN 
										  FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime]), '00:\0\0') + ' - 00:00'
									  ELSE	
										  FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime]), '00:\0\0') + ' - ' +  FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime])+1, '00:\0\0')
									  END) ordrgrp 
				   GROUP BY [SortHour], 
                            [DayGroup], 
                            [SiteObjectId], 
                            [SiteName], 
                            [RevenueCenterObjectId], 
                            [RevenueCenterName], 
                            [HourRange], 
                            [SortDate]) rpt 
				   INNER JOIN @DayTotals dt ON rpt.[SortDate] = dt.[SortDate]
				   ORDER BY rpt.[SortDate], rpt.[SiteName], rpt.[RevenueCenterName], rpt.[SortHour]
		END
        ELSE IF([dbo].[HasValues](@UserIds) = 1)
        BEGIN
			SELECT @ReportNetSales = SUM(c.[NetSalesTotal])
			FROM [Report].[Checks] c
			INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            WHERE c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))

			INSERT INTO @DayTotals
			SELECT CAST(c.[LocalClosedDateTime] AS Date),
				   SUM(c.[NetSalesTotal])
			FROM [Report].[Checks] c
			INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            WHERE c.[BusinessDate] BETWEEN @StartDate AND @EndDate
            AND c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
			GROUP BY CAST(c.[LocalClosedDateTime] AS DATE)

            -- Get Report Data
			SELECT rpt.[SortDate] AS DateGroup, 
                   rpt.[DayGroup], 
                   rpt.[SiteName], 
                   rpt.[RevenueCenterName], 
			       rpt.[HourRange], 
                   rpt.[GuestCount], 
                   rpt.[CheckCount], 
                   rpt.[GrossSales], 
                   rpt.[NetSales],
				   dt.[NetSales] AS NetSalesDay, 
                   @ReportNetSales AS NetSalesReport
			FROM (SELECT [SortDate],
						 [SortHour],
						 [DayGroup],
						 [SiteObjectId], 
                         [SiteName],
						 [RevenueCenterObjectId], 
                         [RevenueCenterName],
						 [HourRange],
						 SUM([GuestCount]) AS GuestCount, 
                         SUM([CheckCount]) AS CheckCount,
						 SUM([GrossSales]) AS GrossSales, 
                         SUM([NetSales]) AS NetSales 
				  FROM (SELECT CAST(c.[LocalClosedDateTime] AS DATE) AS SortDate,
						       DATEPART(HOUR, c.[LocalClosedDateTime]) AS SortHour,
							   FORMAT(c.[LocalClosedDateTime], 'dddd, MMMM d, yyyy') AS DayGroup,
							   o.[SiteObjectId], 
						       o.[SiteName],
							   o.[RevenueCenterObjectId], 
						       o.[RevenueCenterName],
							   CASE DATEPART(HOUR, c.[LocalClosedDateTime])
							       WHEN 23 THEN 
								       FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime]), '00:\0\0') + ' - 00:00'
								   ELSE
								       FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime]), '00:\0\0') + ' - ' +  FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime])+1, '00:\0\0')
								   END AS HourRange,
							   o.[GuestsCount] AS GuestCount, 
							   SUM(c.[Count]) AS CheckCount,
							   SUM(c.[GrossSalesTotal]) AS GrossSales, 
                               SUM(c.[NetSalesTotal]) AS NetSales
						 FROM [Report].[Checks] c
						 INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
						 INNER JOIN [Report].[Orders] o ON o.[Id] = c.[OrderId]
						 WHERE c.[BusinessDate] BETWEEN @StartDate AND @EndDate
                         AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
						 AND c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
						 AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
						 GROUP BY CAST(c.[LocalClosedDateTime] AS Date),
						          DATEPART(HOUR, c.[LocalClosedDateTime]),
							      FORMAT(c.[LocalClosedDateTime], 'dddd, MMMM d, yyyy'),
							      o.[SiteObjectId], 
								  o.[SiteName],
								  o.[RevenueCenterObjectId], 
								  o.[RevenueCenterName],
								  o.[GuestsCount],
								  o.[ObjectId],
								  CASE DATEPART(HOUR, c.[LocalClosedDateTime])
								      WHEN 23 THEN 
										  FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime]), '00:\0\0') + ' - 00:00'
									  ELSE	
										  FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime]), '00:\0\0') + ' - ' +  FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime])+1, '00:\0\0')
									  END) ordrgrp 
				   GROUP BY [SortHour], 
                            [DayGroup], 
                            [SiteObjectId], 
                            [SiteName], 
                            [RevenueCenterObjectId], 
                            [RevenueCenterName], 
                            [HourRange], 
                            [SortDate]) rpt 
				   INNER JOIN @DayTotals dt ON rpt.[SortDate] = dt.[SortDate]
				   ORDER BY rpt.[SortDate], rpt.[SiteName], rpt.[RevenueCenterName], rpt.[SortHour]
        END
		-- When neither are selected.
        ELSE
        BEGIN
			SELECT @ReportNetSales = SUM(c.[NetSalesTotal])
			FROM [Report].[Checks] c
			INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            WHERE c.[BusinessDate] BETWEEN @StartDate AND @EndDate
			AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))

			INSERT INTO @DayTotals
			SELECT CAST(c.[LocalClosedDateTime] AS Date),
				   SUM(c.[NetSalesTotal])
			FROM [Report].[Checks] c
			INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
            WHERE c.[BusinessDate] BETWEEN @StartDate AND @EndDate
			AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
			GROUP BY CAST(c.[LocalClosedDateTime] AS DATE)

            -- Get Report Data
			SELECT rpt.[SortDate] AS DateGroup, 
                   rpt.[DayGroup], 
                   rpt.[SiteName], 
                   rpt.[RevenueCenterName], 
			       rpt.[HourRange], 
                   rpt.[GuestCount], 
                   rpt.[CheckCount], 
                   rpt.[GrossSales], 
                   rpt.[NetSales],
				   dt.[NetSales] AS NetSalesDay, 
                   @ReportNetSales AS NetSalesReport
			FROM (SELECT [SortDate],
						 [SortHour],
						 [DayGroup],
						 [SiteObjectId], 
                         [SiteName],
						 [RevenueCenterObjectId], 
                         [RevenueCenterName],
						 [HourRange],
						 SUM([GuestCount]) AS GuestCount, 
                         SUM([CheckCount]) AS CheckCount,
						 SUM([GrossSales]) AS GrossSales, 
                         SUM([NetSales]) AS NetSales 
				  FROM (SELECT CAST(c.[LocalClosedDateTime] AS DATE) AS SortDate,
						       DATEPART(HOUR, c.[LocalClosedDateTime]) AS SortHour,
							   FORMAT(c.[LocalClosedDateTime], 'dddd, MMMM d, yyyy') AS DayGroup,
							   o.[SiteObjectId], 
						       o.[SiteName],
							   o.[RevenueCenterObjectId], 
						       o.[RevenueCenterName],
							   CASE DATEPART(HOUR, c.[LocalClosedDateTime])
							       WHEN 23 THEN 
								       FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime]), '00:\0\0') + ' - 00:00'
								   ELSE
								       FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime]), '00:\0\0') + ' - ' +  FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime])+1, '00:\0\0')
								   END AS HourRange,
							   o.[GuestsCount] AS GuestCount, 
							   SUM(c.[Count]) AS CheckCount,
							   SUM(c.[GrossSalesTotal]) AS GrossSales, 
                               SUM(c.[NetSalesTotal]) AS NetSales
						 FROM [Report].[Checks] c
						 INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
						 INNER JOIN [Report].[Orders] o ON o.[Id] = c.[OrderId]
						 WHERE c.[BusinessDate] BETWEEN @StartDate AND @EndDate
                         AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
                         AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
						 GROUP BY CAST(c.[LocalClosedDateTime] AS Date),
						          DATEPART(HOUR, c.[LocalClosedDateTime]),
							      FORMAT(c.[LocalClosedDateTime], 'dddd, MMMM d, yyyy'),
							      o.[SiteObjectId], 
								  o.[SiteName],
								  o.[RevenueCenterObjectId], 
								  o.[RevenueCenterName],
								  o.[GuestsCount],
								  o.[ObjectId],
								  CASE DATEPART(HOUR, c.[LocalClosedDateTime])
								      WHEN 23 THEN 
										  FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime]), '00:\0\0') + ' - 00:00'
									  ELSE	
										  FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime]), '00:\0\0') + ' - ' +  FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime])+1, '00:\0\0')
									  END) ordrgrp 
				   GROUP BY [SortHour], 
                            [DayGroup], 
                            [SiteObjectId], 
                            [SiteName], 
                            [RevenueCenterObjectId], 
                            [RevenueCenterName], 
                            [HourRange], 
                            [SortDate]) rpt 
				   INNER JOIN @DayTotals dt ON rpt.[SortDate] = dt.[SortDate]
				   ORDER BY rpt.[SortDate], rpt.[SiteName], rpt.[RevenueCenterName], rpt.[SortHour]
        END
    END
    ELSE
    BEGIN
		SELECT @ReportNetSales = SUM(c.[NetSalesTotal])
		FROM [Report].[Checks] c
        INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
        WHERE (c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate)
        AND (([dbo].[HasValues](@UserIds) = 0) OR c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)))
		AND (([dbo].[HasValues](@TerminalIds) = 0) OR c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)))
		AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))

		INSERT INTO @DayTotals
        SELECT CAST(c.[LocalClosedDateTime] AS DATE),
               SUM(c.[NetSalesTotal])
        FROM [Report].[Checks] c
        INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
        WHERE (c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate)
        AND (([dbo].[HasValues](@UserIds) = 0) OR c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)))
		AND (([dbo].[HasValues](@TerminalIds) = 0) OR c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)))
		AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
        GROUP BY CAST(c.[LocalClosedDateTime] AS DATE)

    -- Get Report Data
		SELECT rpt.[SortDate] AS DateGroup, rpt.[DayGroup], rpt.[SiteName], rpt.[RevenueCenterName], 
			rpt.[HourRange], rpt.[GuestCount], rpt.[CheckCount], rpt.[GrossSales], rpt.[NetSales],
			dt.[NetSales] AS NetSalesDay, @ReportNetSales AS NetSalesReport
		FROM (
        SELECT [SortDate],
            [SortHour],
            [DayGroup],
            [SiteObjectId], [SiteName],
            [RevenueCenterObjectId], [RevenueCenterName],
            [HourRange],
            SUM([GuestCount]) AS GuestCount, SUM([CheckCount]) AS CheckCount,
            SUM([GrossSales]) AS GrossSales, SUM([NetSales]) AS NetSales FROM (
                SELECT CAST(c.[LocalClosedDateTime] AS DATE) AS SortDate,
                    DATEPART(HOUR, c.[LocalClosedDateTime]) AS SortHour,
                    FORMAT(c.[LocalClosedDateTime], 'dddd, MMMM d, yyyy') AS DayGroup,
                    o.[SiteObjectId], o.[SiteName],
                    o.[RevenueCenterObjectId], o.[RevenueCenterName],
                    CASE DATEPART(HOUR, c.[LocalClosedDateTime])
                        WHEN 23 THEN 
                            FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime]), '00:\0\0') + ' - 00:00'
                        ELSE
                            FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime]), '00:\0\0') + ' - ' +  FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime])+1, '00:\0\0')
                    END AS HourRange,
                    o.[GuestsCount] AS GuestCount, SUM(c.[Count]) AS CheckCount,
                    SUM(c.[GrossSalesTotal]) AS GrossSales, SUM(c.[NetSalesTotal]) AS NetSales
                FROM [Report].[Orders] o 
				INNER JOIN [Report].[Checks] c ON o.[Id] = c.[OrderId]
				INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
				WHERE (c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate)
				AND (([dbo].[HasValues](@UserIds) = 0) OR c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)))
				AND (([dbo].[HasValues](@TerminalIds) = 0) OR o.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)))
				AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
                GROUP BY CAST(c.[LocalClosedDateTime] AS Date),
                    DATEPART(HOUR, c.[LocalClosedDateTime]),
                    FORMAT(c.[LocalClosedDateTime], 'dddd, MMMM d, yyyy'),
                    o.[SiteObjectId], o.[SiteName],
                    o.[RevenueCenterObjectId], o.[RevenueCenterName],
                    o.[GuestsCount],
                    o.[ObjectId],
                    CASE DATEPART(HOUR, c.[LocalClosedDateTime])
                        WHEN 23 THEN 
                            FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime]), '00:\0\0') + ' - 00:00'
                        ELSE
                            FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime]), '00:\0\0') + ' - ' +  FORMAT(DATEPART(HOUR, c.[LocalClosedDateTime])+1, '00:\0\0')
                    END
            ) ordrgrp GROUP BY [SortHour], 
                [DayGroup], 
                [SiteObjectId], 
                [SiteName], 
                [RevenueCenterObjectId], 
                [RevenueCenterName], 
                [HourRange], 
                [SortDate] 
		) rpt INNER JOIN @DayTotals dt ON rpt.[SortDate] = dt.[SortDate]
		ORDER BY rpt.[SortDate], rpt.[SiteName], rpt.[RevenueCenterName], rpt.[SortHour]
    END

END
