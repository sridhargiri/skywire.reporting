CREATE PROCEDURE [dbo].[MasterSalesReportSnapshotSummary]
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

	CREATE TABLE #FilteredChecks ([CheckId] UNIQUEIDENTIFIER NOT NULL)

    --Pull TotalPayments from Payments table so cashiers get included
    DECLARE @TotalPayments DECIMAL (18,2)
    DECLARE @NoSalesCount INT

    IF (@OrganizationTier = 1)
	BEGIN
		IF (@IsBusinessDay = 1)
		BEGIN
			IF ([dbo].[HasValues](@TerminalIds) = 1)
			BEGIN
				IF ([dbo].[HasValues](@UserIds) = 1)
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
						AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND p.[AmountOwnerUserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))		
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))

					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)) AND
						  s.[BusinessDate] BETWEEN @StartDate AND @EndDate AND
						 (s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)) OR
						  s.[AuthorizedByObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))) AND
						  s.[ActionType] = 'NoSale'

				END
				ELSE
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
						AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)) AND
						  s.[BusinessDate] BETWEEN @StartDate AND @EndDate AND
						  s.[ActionType] = 'NoSale'
				END
			END
			ELSE IF ([dbo].[HasValues](@RevenueCenterIds) = 1)
			BEGIN
				IF ([dbo].[HasValues](@UserIds) = 1)
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
						AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND p.[AmountOwnerUserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds)) AND
						  s.[BusinessDate] BETWEEN @StartDate AND @EndDate AND
						 (s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)) OR
						  s.[AuthorizedByObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))) AND
						  s.[ActionType] = 'NoSale'
				END
				ELSE
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
						AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds)) AND
						  s.[BusinessDate] BETWEEN @StartDate AND @EndDate AND
						  s.[ActionType] = 'NoSale'
				END
			END
			ELSE IF ([dbo].[HasValues](@SiteIds) = 1)
			BEGIN
				IF ([dbo].[HasValues](@UserIds) = 1)
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds))
						AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND p.[AmountOwnerUserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds)) AND
						  s.[BusinessDate] BETWEEN @StartDate AND @EndDate AND
						 (s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)) OR
						  s.[AuthorizedByObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))) AND
						  s.[ActionType] = 'NoSale'
				END
				ELSE
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds))
						AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds)) AND
						  s.[BusinessDate] BETWEEN @StartDate AND @EndDate AND
						  s.[ActionType] = 'NoSale'
                    END
                END
                ELSE
                BEGIN
                    IF ([dbo].[HasValues](@UserIds) = 1)
                    BEGIN
                        SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
                        FROM [Report].[Payments] p
                        JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
                        WHERE p.[EnterpriseObjectId] = @OrganizationId
                            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
                            AND p.[BusinessDate] BETWEEN @StartDate AND @EndDate
                            AND p.[PaymentStatus] != 'Voided'
                            AND p.[AmountOwnerUserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
                            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
                        SELECT @NoSalesCount = Count([Id])
                        FROM [Report].[NoSales] s
                        WHERE s.[EnterpriseObjectId] = @OrganizationId AND
                              s.[BusinessDate] BETWEEN @StartDate AND @EndDate AND
                             (s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)) OR
                              s.[AuthorizedByObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))) AND
                              s.[ActionType] = 'NoSale'
                    END
                    ELSE
                    BEGIN
                        SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
                        FROM [Report].[Payments] p
                        JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
                        WHERE p.[EnterpriseObjectId] = @OrganizationId
                            AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
                            AND p.[BusinessDate] BETWEEN @StartDate AND @EndDate
                            AND p.[PaymentStatus] != 'Voided'
                            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
                        SELECT @NoSalesCount = Count([Id])
                        FROM [Report].[NoSales] s
                        WHERE s.[EnterpriseObjectId] = @OrganizationId AND
                              s.[BusinessDate] BETWEEN @StartDate AND @EndDate AND
                              s.[ActionType] = 'NoSale'
                    END
                END
            END
            ELSE
            BEGIN
                IF ([dbo].[HasValues](@TerminalIds) = 1)
                BEGIN
                    IF ([dbo].[HasValues](@UserIds) = 1)
                    BEGIN
                        SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
                        FROM [Report].[Payments] p
                        JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
                        WHERE p.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
                            AND c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate
                            AND p.[PaymentStatus] != 'Voided'
                            AND p.[AmountOwnerUserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))					
                            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
						SELECT @NoSalesCount = Count([Id])
                        FROM [Report].[NoSales] s
                        WHERE s.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)) AND
                              s.[LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                             (s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)) OR
                              s.[AuthorizedByObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))) AND
                              s.[ActionType] = 'NoSale'
                    END
                    ELSE
                    BEGIN
                        SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
                        FROM [Report].[Payments] p
                        JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
                        WHERE p.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
                            AND c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate
                            AND p.[PaymentStatus] != 'Voided'
                            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
						SELECT @NoSalesCount = Count([Id])
                        FROM [Report].[NoSales] s
                        WHERE s.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)) AND
                              s.[LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                              s.[ActionType] = 'NoSale'
                    END
                END
                ELSE IF ([dbo].[HasValues](@RevenueCenterIds) = 1)
                BEGIN
                    IF ([dbo].[HasValues](@UserIds) = 1)
                    BEGIN
                        SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
                        FROM [Report].[Payments] p
                        JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
                        WHERE p.[RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
                            AND c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate
                            AND p.[PaymentStatus] != 'Voided'
                            AND p.[AmountOwnerUserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
                            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
						SELECT @NoSalesCount = Count([Id])
                        FROM [Report].[NoSales] s
                        WHERE s.[RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds)) AND
                              s.[LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                             (s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)) OR
                              s.[AuthorizedByObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))) AND
                              s.[ActionType] = 'NoSale'
                    END
                    ELSE
                    BEGIN
                        SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
                        FROM [Report].[Payments] p
                        JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
                        WHERE p.[RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
                            AND c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate
                            AND p.[PaymentStatus] != 'Voided'
                            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
						SELECT @NoSalesCount = Count([Id])
                        FROM [Report].[NoSales] s
                        WHERE s.[RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds)) AND
                              s.[LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                              s.[ActionType] = 'NoSale'
                    END
                END
                ELSE IF ([dbo].[HasValues](@SiteIds) = 1)
                BEGIN
                    IF ([dbo].[HasValues](@UserIds) = 1)
                    BEGIN
                        SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
                        FROM [Report].[Payments] p
                        JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
                        WHERE p.[SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds))
                            AND c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate
                            AND p.[PaymentStatus] != 'Voided'
                            AND p.[AmountOwnerUserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
                            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
						SELECT @NoSalesCount = Count([Id])
                        FROM [Report].[NoSales] s
                        WHERE s.[SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds)) AND
                              s.[LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                             (s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)) OR
                              s.[AuthorizedByObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))) AND
                              s.[ActionType] = 'NoSale'
                    END
                    ELSE
                    BEGIN
                        SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
                        FROM [Report].[Payments] p
                        JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
                        WHERE p.[SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds))
                            AND c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate
                            AND p.[PaymentStatus] != 'Voided'
                            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
						SELECT @NoSalesCount = Count([Id])
                        FROM [Report].[NoSales] s
                        WHERE s.[SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds)) AND
                              s.[LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                              s.[ActionType] = 'NoSale'
                    END
                END
                ELSE
                BEGIN
                    IF ([dbo].[HasValues](@UserIds) = 1)
                    BEGIN
                        SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
                        FROM [Report].[Payments] p
                        JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
                        WHERE p.[EnterpriseObjectId] = @OrganizationId
                            AND c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate
                            AND p.[PaymentStatus] != 'Voided'
                            AND p.[AmountOwnerUserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
                            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
						SELECT @NoSalesCount = Count([Id])
                        FROM [Report].[NoSales] s
                        WHERE s.[EnterpriseObjectId] = @OrganizationId AND
                              s.[LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                             (s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)) OR
                              s.[AuthorizedByObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))) AND
                              s.[ActionType] = 'NoSale'
                    END
                    ELSE
                    BEGIN
                        SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
                        FROM [Report].[Payments] p
                        JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
                        WHERE p.[EnterpriseObjectId] = @OrganizationId
                            AND c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate
                            AND p.[PaymentStatus] != 'Voided'
                            AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
						SELECT @NoSalesCount = Count([Id])
                        FROM [Report].[NoSales] s
                        WHERE s.[EnterpriseObjectId] = @OrganizationId AND
                              s.[LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                              s.[ActionType] = 'NoSale'
                    END
                END
            END
        END
	ELSE IF (@OrganizationTier = 2)
	BEGIN
		IF (@IsBusinessDay = 1)
		BEGIN
			IF ([dbo].[HasValues](@TerminalIds) = 1)
			BEGIN
				IF ([dbo].[HasValues](@UserIds) = 1)
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
						AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND p.[AmountOwnerUserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))					
                        AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)) AND
						  s.[BusinessDate] BETWEEN @StartDate AND @EndDate AND
						 (s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)) OR
						  s.[AuthorizedByObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))) AND
                          s.[ActionType] = 'NoSale'
				END
				ELSE
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
						AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
                        AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)) AND
						  s.[BusinessDate] BETWEEN @StartDate AND @EndDate AND
                          s.[ActionType] = 'NoSale'
				END
			END
			ELSE IF ([dbo].[HasValues](@RevenueCenterIds) = 1)
			BEGIN
				IF ([dbo].[HasValues](@UserIds) = 1)
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
						AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND p.[AmountOwnerUserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
                        AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds)) AND
						  s.[BusinessDate] BETWEEN @StartDate AND @EndDate AND
						 (s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)) OR
						  s.[AuthorizedByObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))) AND
                          s.[ActionType] = 'NoSale'
				END
				ELSE
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
						AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds)) AND
						  s.[BusinessDate] BETWEEN @StartDate AND @EndDate AND
                          s.[ActionType] = 'NoSale'
				END
			END
			ELSE
			BEGIN
				IF ([dbo].[HasValues](@UserIds) = 1)
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[SiteObjectId] = @OrganizationId
						AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND p.[AmountOwnerUserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds)) AND
						  s.[BusinessDate] BETWEEN @StartDate AND @EndDate AND
						 (s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)) OR
						  s.[AuthorizedByObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))) AND
                          s.[ActionType] = 'NoSale'
				END
				ELSE
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[SiteObjectId] = @OrganizationId
						AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds)) AND
						  s.[BusinessDate] BETWEEN @StartDate AND @EndDate AND
                          s.[ActionType] = 'NoSale'
				END
			END
		END
		ELSE
		BEGIN
			IF ([dbo].[HasValues](@TerminalIds) = 1)
			BEGIN
				IF ([dbo].[HasValues](@UserIds) = 1)
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
						AND c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND p.[AmountOwnerUserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))					
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)) AND
						  s.[LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate AND
						 (s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)) OR
						  s.[AuthorizedByObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))) AND
                          s.[ActionType] = 'NoSale'
				END
				ELSE
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
						AND c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)) AND
						  s.[LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                          s.[ActionType] = 'NoSale'
				END
			END
			ELSE IF ([dbo].[HasValues](@RevenueCenterIds) = 1)
			BEGIN
				IF ([dbo].[HasValues](@UserIds) = 1)
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
						AND c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND p.[AmountOwnerUserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds)) AND
						  s.[LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate AND
						 (s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)) OR
						  s.[AuthorizedByObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))) AND
                          s.[ActionType] = 'NoSale'
				END
				ELSE
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds))
						AND c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[RevenueCenterObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@RevenueCenterIds)) AND
						  s.[LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                          s.[ActionType] = 'NoSale'
				END
			END
			ELSE
			BEGIN
				IF ([dbo].[HasValues](@UserIds) = 1)
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[SiteObjectId] = @OrganizationId
						AND c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND p.[AmountOwnerUserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds)) AND
						  s.[LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate AND
						 (s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)) OR
						  s.[AuthorizedByObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))) AND
                          s.[ActionType] = 'NoSale'
				END
				ELSE
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[SiteObjectId] = @OrganizationId
						AND c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[SiteObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@SiteIds)) AND
						  s.[LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                          s.[ActionType] = 'NoSale'
				END
			END
		END
	END
	ELSE
	BEGIN
		IF (@IsBusinessDay = 1)
		BEGIN
			IF ([dbo].[HasValues](@TerminalIds) = 1)
			BEGIN
				IF ([dbo].[HasValues](@UserIds) = 1)
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
						AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND p.[AmountOwnerUserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))					
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)) AND
						  s.[BusinessDate] BETWEEN @StartDate AND @EndDate AND
						 (s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)) OR
						  s.[AuthorizedByObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))) AND
                          s.[ActionType] = 'NoSale'
				END
				ELSE
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
						AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)) AND
						  s.[BusinessDate] BETWEEN @StartDate AND @EndDate AND
                          s.[ActionType] = 'NoSale'
				END
			END
			ELSE
			BEGIN
				IF ([dbo].[HasValues](@UserIds) = 1)
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[RevenueCenterObjectId] = @OrganizationId
						AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND p.[AmountOwnerUserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[RevenueCenterObjectId] = @OrganizationId AND
						  s.[BusinessDate] BETWEEN @StartDate AND @EndDate AND
						 (s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)) OR
						  s.[AuthorizedByObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))) AND
                          s.[ActionType] = 'NoSale'
				END
				ELSE
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[RevenueCenterObjectId] = @OrganizationId
						AND c.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[BusinessDate] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[RevenueCenterObjectId] = @OrganizationId AND
						  s.[BusinessDate] BETWEEN @StartDate AND @EndDate AND
                          s.[ActionType] = 'NoSale'
				END
			END
		END
		ELSE
		BEGIN
			IF ([dbo].[HasValues](@TerminalIds) = 1)
			BEGIN
				IF ([dbo].[HasValues](@UserIds) = 1)
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
						AND c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND p.[AmountOwnerUserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))					
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))AND
						  s.[LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate AND
						 (s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)) OR
						  s.[AuthorizedByObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))) AND
                          s.[ActionType] = 'NoSale'
				END
				ELSE
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
						AND c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))AND
						  s.[LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                          s.[ActionType] = 'NoSale'
				END
			END
			ELSE
			BEGIN
				IF ([dbo].[HasValues](@UserIds) = 1)
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[RevenueCenterObjectId] = @OrganizationId
						AND c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND p.[AmountOwnerUserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[RevenueCenterObjectId] = @OrganizationId AND
						  s.[LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate AND
						 (s.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)) OR
						  s.[AuthorizedByObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))) AND
                          s.[ActionType] = 'NoSale'
				END
				ELSE
				BEGIN
					SELECT @TotalPayments = SUM(p.[Amount] + p.[Tip])
					FROM [Report].[Payments] p
					JOIN [Report].[Checks] c ON p.[CheckId] = c.[Id]
					WHERE p.[RevenueCenterObjectId] = @OrganizationId
						AND c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate
						AND p.[PaymentStatus] != 'Voided'
						AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
					SELECT @NoSalesCount = Count([Id])
					FROM [Report].[NoSales] s
					WHERE s.[RevenueCenterObjectId] = @OrganizationId AND
						  s.[LocalCreatedDateTime] BETWEEN @StartDate AND @EndDate AND
                          s.[ActionType] = 'NoSale'
				END
			END
		END
	END

    DECLARE @GrossSales DECIMAL(18,2),
            @TotalCompsCount INT, 
            @TotalCompsValue DECIMAL(18,2),
            @TotalDiscountsCount INT, 
            @TotalDiscountsValue DECIMAL(18,2),
            @NetSales DECIMAL(18,2),
            @TotalTaxes DECIMAL(18,2),
            @Tips DECIMAL(18,2),
            @Gratuities DECIMAL(18,2),
            @ServiceCharges DECIMAL(18,2),
            @CheckCount INT,
            @CheckAverage DECIMAL(18,2),
            @AverageTime TIME,
            @GuestCount INT,
            @GuestAverage DECIMAL(18,2),
            @TotalVoidsCount INT,
            @TotalVoidsValue DECIMAL(18,2), 
            @NonRevenueSales DECIMAL(18,2)

	-- Partitioned query.
	IF(@IsBusinessDay = 1)
	BEGIN
	  -- When terminals and users are selected.
		IF([dbo].[HasValues](@TerminalIds) = 1 AND [dbo].[HasValues](@UserIds) = 1)
		BEGIN
			SELECT  @GrossSales = SUM([GrossSalesTotal]),
					@TotalCompsCount = SUM([CompsCount]), 
					@TotalCompsValue = SUM([CompsTotal]) ,
					@TotalDiscountsCount = SUM([DiscountsCount]), 
					@TotalDiscountsValue = SUM([DiscountsTotal]),
					@NetSales = SUM([NetSalesTotal]),
					@TotalTaxes = SUM([AllTaxTotals]),
					@Tips = SUM([TipsTotal]),
					@Gratuities = SUM([AllGratuityTotals]),
					@ServiceCharges = SUM([ServiceChargesTotal]),
					@CheckCount = SUM([CheckCount]),
					@GuestCount = SUM([GuestsCount]),
					@TotalVoidsCount = SUM([VoidsCount]),	
					@TotalVoidsValue = SUM([VoidsTotal]), 
					@NonRevenueSales = SUM([IsNonSalesRevenueTotal]),
					@GuestAverage = IIF(@GuestCount != 0, 
						IIF(@GuestCount < 0 AND @NetSales < 0,
							-1 * (@NetSales / @GuestCount),
							@NetSales / @GuestCount),
						0),
					@CheckAverage = IIF(@CheckCount != 0, 
						IIF(@CheckCount < 0 AND @NetSales < 0,
							-1 * (@NetSales / @CheckCount),
							(@NetSales / @CheckCount)), 
						0),
					@AverageTime = CAST(DATEADD(SECOND, AVG([AverageTime]), '1/1/1900') AS TIME)
			FROM (
				SELECT SUM(c.[GrossSalesTotal]) AS GrossSalesTotal,
                    SUM(IIF(c.[IsRefund] = 0, c.[CompsCount], -c.[CompsCount])) AS CompsCount,
					SUM(c.[CompsTotal]) AS CompsTotal,
                    SUM(IIF(c.[IsRefund] = 0, c.[DiscountsCount], -c.[DiscountsCount])) AS DiscountsCount,
					SUM(c.[DiscountsTotal]) AS DiscountsTotal,
					SUM(c.[NetSalesTotal]) AS NetSalesTotal,
					SUM(c.[AllTaxTotals]) AS AllTaxTotals,
					SUM(c.[TipsTotal]) AS TipsTotal,
					SUM(c.[AllGratuityTotals]) AS AllGratuityTotals,
					SUM(c.[ServiceChargesTotal]) AS ServiceChargesTotal,
					SUM(c.[Count]) AS CheckCount,
					o.[GuestsCount],
					o.[ChildOrderObjectId],
					o.[ParentOrderObjectId],
                    SUM(IIF(c.[IsRefund] = 0, c.[VoidsCount], -c.[VoidsCount])) AS VoidsCount,
					SUM(c.[VoidsTotal]) AS VoidsTotal,
					SUM(c.[IsNonSalesRevenueTotal]) AS IsNonSalesRevenueTotal,
					AVG(CAST(IIF(o.[ChildOrderObjectId] IS NOT NULL AND o.[ParentOrderObjectId] IS NOT NULL, 
						NULL, 
						DATEDIFF(SECOND, c.[OpenDateTime], c.[ClosedDateTime])) AS BIGINT)) AS AverageTime
				FROM [Report].[Orders] o
				INNER JOIN [Report].[Checks] c ON o.[Id] = c.[OrderId] 
				INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
				WHERE c.[BusinessDate] BETWEEN @StartDate AND @EndDate
				AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
				AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
				AND c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
				AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
				GROUP BY o.[ObjectId],
					o.[GuestsCount],
					o.[ChildOrderObjectId],
					o.[ParentOrderObjectId]
			) ordrgrp
		END
		-- When terminals are selected.
		ELSE IF([dbo].[HasValues](@TerminalIds) = 1)
		BEGIN
			SELECT  @GrossSales = SUM([GrossSalesTotal]),
					@TotalCompsCount = SUM([CompsCount]), 
					@TotalCompsValue = SUM([CompsTotal]) ,
					@TotalDiscountsCount = SUM([DiscountsCount]), 
					@TotalDiscountsValue = SUM([DiscountsTotal]),
					@NetSales = SUM([NetSalesTotal]),
					@TotalTaxes = SUM([AllTaxTotals]),
					@Tips = SUM([TipsTotal]),
					@Gratuities = SUM([AllGratuityTotals]),
					@ServiceCharges = SUM([ServiceChargesTotal]),
					@CheckCount = SUM([CheckCount]),
					@GuestCount = SUM([GuestsCount]),
					@TotalVoidsCount = SUM([VoidsCount]),	
					@TotalVoidsValue = SUM([VoidsTotal]), 
					@NonRevenueSales = SUM([IsNonSalesRevenueTotal]),
					@GuestAverage = IIF(@GuestCount != 0, 
						IIF(@GuestCount < 0 AND @NetSales < 0,
							-1 * (@NetSales / @GuestCount),
							@NetSales / @GuestCount),
						0),
					@CheckAverage = IIF(@CheckCount != 0, 
						IIF(@CheckCount < 0 AND @NetSales < 0,
							-1 * (@NetSales / @CheckCount),
							(@NetSales / @CheckCount)), 
						0),
					@AverageTime = CAST(DATEADD(SECOND, AVG([AverageTime]), '1/1/1900') AS TIME)
			FROM (
				SELECT SUM(c.[GrossSalesTotal]) AS GrossSalesTotal,
                    SUM(IIF(c.[IsRefund] = 0, c.[CompsCount], -c.[CompsCount])) AS CompsCount,
					SUM(c.[CompsTotal]) AS CompsTotal,
                    SUM(IIF(c.[IsRefund] = 0, c.[DiscountsCount], -c.[DiscountsCount])) AS DiscountsCount,
					SUM(c.[DiscountsTotal]) AS DiscountsTotal,
					SUM(c.[NetSalesTotal]) AS NetSalesTotal,
					SUM(c.[AllTaxTotals]) AS AllTaxTotals,
					SUM(c.[TipsTotal]) AS TipsTotal,
					SUM(c.[AllGratuityTotals]) AS AllGratuityTotals,
					SUM(c.[ServiceChargesTotal]) AS ServiceChargesTotal,
					SUM(c.[Count]) AS CheckCount,
					o.[GuestsCount],
					o.[ChildOrderObjectId],
					o.[ParentOrderObjectId],
                    SUM(IIF(c.[IsRefund] = 0, c.[VoidsCount], -c.[VoidsCount])) AS VoidsCount,
					SUM(c.[VoidsTotal]) AS VoidsTotal,
					SUM(c.[IsNonSalesRevenueTotal]) AS IsNonSalesRevenueTotal,
					AVG(CAST(IIF(o.[ChildOrderObjectId] IS NOT NULL AND o.[ParentOrderObjectId] IS NOT NULL, 
						NULL, 
						DATEDIFF(SECOND, c.[OpenDateTime], c.[ClosedDateTime])) AS BIGINT)) AS AverageTime
				FROM [Report].[Orders] o
				INNER JOIN [Report].[Checks] c ON o.[Id] = c.[OrderId] 
				INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
				WHERE c.[BusinessDate] BETWEEN @StartDate AND @EndDate
				AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
				AND c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds))
				AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
				GROUP BY o.[ObjectId],
					o.[GuestsCount],
					o.[ChildOrderObjectId],
					o.[ParentOrderObjectId]
			) ordrgrp
		END
		-- When users are selected.
		ELSE IF([dbo].[HasValues](@UserIds) = 1)
		BEGIN
			SELECT  @GrossSales = SUM([GrossSalesTotal]),
					@TotalCompsCount = SUM([CompsCount]), 
					@TotalCompsValue = SUM([CompsTotal]) ,
					@TotalDiscountsCount = SUM([DiscountsCount]), 
					@TotalDiscountsValue = SUM([DiscountsTotal]),
					@NetSales = SUM([NetSalesTotal]),
					@TotalTaxes = SUM([AllTaxTotals]),
					@Tips = SUM([TipsTotal]),
					@Gratuities = SUM([AllGratuityTotals]),
					@ServiceCharges = SUM([ServiceChargesTotal]),
					@CheckCount = SUM([CheckCount]),
					@GuestCount = SUM([GuestsCount]),
					@TotalVoidsCount = SUM([VoidsCount]),	
					@TotalVoidsValue = SUM([VoidsTotal]), 
					@NonRevenueSales = SUM([IsNonSalesRevenueTotal]),
					@GuestAverage = IIF(@GuestCount != 0, 
						IIF(@GuestCount < 0 AND @NetSales < 0,
							-1 * (@NetSales / @GuestCount),
							@NetSales / @GuestCount),
						0),
					@CheckAverage = IIF(@CheckCount != 0, 
						IIF(@CheckCount < 0 AND @NetSales < 0,
							-1 * (@NetSales / @CheckCount),
							(@NetSales / @CheckCount)), 
						0),
					@AverageTime = CAST(DATEADD(SECOND, AVG([AverageTime]), '1/1/1900') AS TIME)
			FROM (
				SELECT SUM(c.[GrossSalesTotal]) AS GrossSalesTotal,
                    SUM(IIF(c.[IsRefund] = 0, c.[CompsCount], -c.[CompsCount])) AS CompsCount,
					SUM(c.[CompsTotal]) AS CompsTotal,
                    SUM(IIF(c.[IsRefund] = 0, c.[DiscountsCount], -c.[DiscountsCount])) AS DiscountsCount,
					SUM(c.[DiscountsTotal]) AS DiscountsTotal,
					SUM(c.[NetSalesTotal]) AS NetSalesTotal,
					SUM(c.[AllTaxTotals]) AS AllTaxTotals,
					SUM(c.[TipsTotal]) AS TipsTotal,
					SUM(c.[AllGratuityTotals]) AS AllGratuityTotals,
					SUM(c.[ServiceChargesTotal]) AS ServiceChargesTotal,
					SUM(c.[Count]) AS CheckCount,
					o.[GuestsCount],
					o.[ChildOrderObjectId],
					o.[ParentOrderObjectId],
                    SUM(IIF(c.[IsRefund] = 0, c.[VoidsCount], -c.[VoidsCount])) AS VoidsCount,
					SUM(c.[VoidsTotal]) AS VoidsTotal,
					SUM(c.[IsNonSalesRevenueTotal]) AS IsNonSalesRevenueTotal,
					AVG(CAST(IIF(o.[ChildOrderObjectId] IS NOT NULL AND o.[ParentOrderObjectId] IS NOT NULL, 
						NULL, 
						DATEDIFF(SECOND, c.[OpenDateTime], c.[ClosedDateTime])) AS BIGINT)) AS AverageTime
				FROM [Report].[Orders] o
				INNER JOIN [Report].[Checks] c ON o.[Id] = c.[OrderId] 
				INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
				WHERE c.[BusinessDate] BETWEEN @StartDate AND @EndDate
				AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
				AND c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds))
				AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
				GROUP BY o.[ObjectId],
					o.[GuestsCount],
					o.[ChildOrderObjectId],
					o.[ParentOrderObjectId]
			) ordrgrp
		END
		-- When neither are selected.
		ELSE
		BEGIN
			SELECT  @GrossSales = SUM([GrossSalesTotal]),
					@TotalCompsCount = SUM([CompsCount]), 
					@TotalCompsValue = SUM([CompsTotal]) ,
					@TotalDiscountsCount = SUM([DiscountsCount]), 
					@TotalDiscountsValue = SUM([DiscountsTotal]),
					@NetSales = SUM([NetSalesTotal]),
					@TotalTaxes = SUM([AllTaxTotals]),
					@Tips = SUM([TipsTotal]),
					@Gratuities = SUM([AllGratuityTotals]),
					@ServiceCharges = SUM([ServiceChargesTotal]),
					@CheckCount = SUM([CheckCount]),
					@GuestCount = SUM([GuestsCount]),
					@TotalVoidsCount = SUM([VoidsCount]),	
					@TotalVoidsValue = SUM([VoidsTotal]), 
					@NonRevenueSales = SUM([IsNonSalesRevenueTotal]),
					@GuestAverage = IIF(@GuestCount != 0, 
						IIF(@GuestCount < 0 AND @NetSales < 0,
							-1 * (@NetSales / @GuestCount),
							@NetSales / @GuestCount),
						0),
					@CheckAverage = IIF(@CheckCount != 0, 
						IIF(@CheckCount < 0 AND @NetSales < 0,
							-1 * (@NetSales / @CheckCount),
							(@NetSales / @CheckCount)), 
						0),
					@AverageTime = CAST(DATEADD(SECOND, AVG([AverageTime]), '1/1/1900') AS TIME)
			FROM (
				SELECT SUM(c.[GrossSalesTotal]) AS GrossSalesTotal,
                    SUM(IIF(c.[IsRefund] = 0, c.[CompsCount], -c.[CompsCount])) AS CompsCount,
					SUM(c.[CompsTotal]) AS CompsTotal,
                    SUM(IIF(c.[IsRefund] = 0, c.[DiscountsCount], -c.[DiscountsCount])) AS DiscountsCount,
					SUM(c.[DiscountsTotal]) AS DiscountsTotal,
					SUM(c.[NetSalesTotal]) AS NetSalesTotal,
					SUM(c.[AllTaxTotals]) AS AllTaxTotals,
					SUM(c.[TipsTotal]) AS TipsTotal,
					SUM(c.[AllGratuityTotals]) AS AllGratuityTotals,
					SUM(c.[ServiceChargesTotal]) AS ServiceChargesTotal,
					SUM(c.[Count]) AS CheckCount,
					o.[GuestsCount],
					o.[ChildOrderObjectId],
					o.[ParentOrderObjectId],
                    SUM(IIF(c.[IsRefund] = 0, c.[VoidsCount], -c.[VoidsCount])) AS VoidsCount,
					SUM(c.[VoidsTotal]) AS VoidsTotal,
					SUM(c.[IsNonSalesRevenueTotal]) AS IsNonSalesRevenueTotal,
					AVG(CAST(IIF(o.[ChildOrderObjectId] IS NOT NULL AND o.[ParentOrderObjectId] IS NOT NULL, 
						NULL, 
						DATEDIFF(SECOND, c.[OpenDateTime], c.[ClosedDateTime])) AS BIGINT)) AS AverageTime
				FROM [Report].[Orders] o
				INNER JOIN [Report].[Checks] c ON o.[Id] = c.[OrderId]
				INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
				WHERE c.[BusinessDate] BETWEEN @StartDate AND @EndDate
				AND o.[BusinessDate] BETWEEN @StartDate AND @EndDate
				AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
				GROUP BY o.[ObjectId],
					o.[GuestsCount],
					o.[ChildOrderObjectId],
					o.[ParentOrderObjectId]
			) ordrgrp
		END
	END
	-- Non partitioned query.
	ELSE
	BEGIN
		SELECT  @GrossSales = SUM([GrossSalesTotal]),
				@TotalCompsCount = SUM([CompsCount]), 
				@TotalCompsValue = SUM([CompsTotal]) ,
				@TotalDiscountsCount = SUM([DiscountsCount]), 
				@TotalDiscountsValue = SUM([DiscountsTotal]),
				@NetSales = SUM([NetSalesTotal]),
				@TotalTaxes = SUM([AllTaxTotals]),
				@Tips = SUM([TipsTotal]),
				@Gratuities = SUM([AllGratuityTotals]),
				@ServiceCharges = SUM([ServiceChargesTotal]),
				@CheckCount = SUM([CheckCount]),
				@GuestCount = SUM([GuestsCount]),
				@TotalVoidsCount = SUM([VoidsCount]),	
				@TotalVoidsValue = SUM([VoidsTotal]), 
				@NonRevenueSales = SUM([IsNonSalesRevenueTotal]),
				@GuestAverage = IIF(@GuestCount != 0, 
					IIF(@GuestCount < 0 AND @NetSales < 0,
						-1 * (@NetSales / @GuestCount),
						@NetSales / @GuestCount),
					0),
				@CheckAverage = IIF(@CheckCount != 0, 
					IIF(@CheckCount < 0 AND @NetSales < 0,
						-1 * (@NetSales / @CheckCount),
						(@NetSales / @CheckCount)), 
					0),
				@AverageTime = CAST(DATEADD(SECOND, AVG([AverageTime]), '1/1/1900') AS TIME)
		FROM (
			SELECT SUM(c.[GrossSalesTotal]) AS GrossSalesTotal,
                SUM(IIF(c.[IsRefund] = 0, c.[CompsCount], -c.[CompsCount])) AS CompsCount,
				SUM(c.[CompsTotal]) AS CompsTotal,
                SUM(IIF(c.[IsRefund] = 0, c.[DiscountsCount], -c.[DiscountsCount])) AS DiscountsCount,
				SUM(c.[DiscountsTotal]) AS DiscountsTotal,
				SUM(c.[NetSalesTotal]) AS NetSalesTotal,
				SUM(c.[AllTaxTotals]) AS AllTaxTotals,
				SUM(c.[TipsTotal]) AS TipsTotal,
				SUM(c.[AllGratuityTotals]) AS AllGratuityTotals,
				SUM(c.[ServiceChargesTotal]) AS ServiceChargesTotal,
				SUM(c.[Count]) AS CheckCount,
				o.[GuestsCount],
				o.[ChildOrderObjectId],
				o.[ParentOrderObjectId],
                SUM(IIF(c.[IsRefund] = 0, c.[VoidsCount], -c.[VoidsCount])) AS VoidsCount,
				SUM(c.[VoidsTotal]) AS VoidsTotal,
				SUM(c.[IsNonSalesRevenueTotal]) AS IsNonSalesRevenueTotal,
				AVG(CAST(IIF(o.[ChildOrderObjectId] IS NOT NULL AND o.[ParentOrderObjectId] IS NOT NULL, 
					NULL, 
					DATEDIFF(SECOND, c.[OpenDateTime], c.[ClosedDateTime])) AS BIGINT)) AS AverageTime
			FROM [Report].[Orders] o
			INNER JOIN [Report].[Checks] c ON o.[Id] = c.[OrderId] 
			INNER JOIN @ParsedRevenueCenters r ON r.[ObjectId] = c.[RevenueCenterObjectId]
			WHERE (c.[LocalClosedDateTime] BETWEEN @StartDate AND @EndDate)
			AND (([dbo].[HasValues](@UserIds) = 0) OR c.[UserObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@UserIds)))
			AND (([dbo].[HasValues](@TerminalIds) = 0) OR c.[TerminalObjectId] IN (SELECT [Value] FROM [dbo].[SplitString](@TerminalIds)))
			AND c.[OrderType] IN (SELECT value FROM STRING_SPLIT(@OrderTypeString, ','))
			GROUP BY o.[ObjectId],
				o.[GuestsCount],
				o.[ChildOrderObjectId],
				o.[ParentOrderObjectId]
		) ordrgrp
	END

    SELECT  --Gross Sales
            COALESCE(@GrossSales, 0) AS GrossSales,
            COALESCE(@TotalCompsCount, 0) AS TotalCompsCount, 
            COALESCE(@TotalCompsValue, 0) AS TotalCompsValue,
            COALESCE(@TotalDiscountsCount, 0) AS TotalDiscountsCount, 
            COALESCE(@TotalDiscountsValue, 0) AS TotalDiscountsValue,
            --Net Sales
            COALESCE(@NetSales, 0) AS NetSales,
            COALESCE(@TotalTaxes, 0) AS TotalTaxes,
            COALESCE(@Tips, 0) AS Tips,
            COALESCE(@Gratuities, 0) AS Gratuities,
            COALESCE(@ServiceCharges, 0) AS ServiceCharges,
            COALESCE(@TotalPayments, 0) AS TotalPayments,
            --Guest Metrics
            COALESCE(@CheckCount, 0) AS CheckCount,
            COALESCE(@CheckAverage, 0) AS CheckAverage,
            COALESCE(@AverageTime ,'0:00') AS AverageTime,
            COALESCE(@GuestCount, 0) AS GuestCount,
            COALESCE(@GuestAverage, 0) AS GuestAverage,
            --Misc
            COALESCE(@TotalVoidsCount, 0) AS TotalVoidsCount, 
            COALESCE(@TotalVoidsValue, 0) AS TotalVoidsValue, 
            COALESCE(@NonRevenueSales, 0) AS NonRevenueSales,
            COALESCE(@NoSalesCount, 0) AS NoSalesCount
END
GO