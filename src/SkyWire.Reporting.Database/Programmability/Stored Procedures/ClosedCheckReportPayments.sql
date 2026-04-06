CREATE PROCEDURE [dbo].[ClosedCheckReportPayments]
	@OrderId UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @ClosedCheckPayments TABLE 
    (
        [TenderName] NVARCHAR(128),
        [Reference] NVARCHAR(128),
        [Amount] DECIMAL(18, 2),
        [Tip] DECIMAL(18, 2),
        [AmountOwnerUserName] NVARCHAR(128),
        [CreatedDateTime] DATETIME2,
		[PaymentStatus] NVARCHAR(128)
    )

    INSERT INTO @ClosedCheckPayments
    SELECT 
		p.[TenderArbDisplayName] AS TenderName, 
        COALESCE(p.[Details], CONCAT_WS(' | ', p.[Reference], RIGHT(p.[CardNumber], 4))) AS Reference, 
        p.[Amount], 
        p.[Tip], 
        p.[AmountOwnerUserName], 
        p.[CreatedDateTime], 
        p.[PaymentStatus]
    FROM [Report].[Payments] p
    INNER JOIN [Report].[Checks] c ON c.[Id] = p.[CheckId]
    WHERE c.[OrderId] = @OrderId

    SELECT [TenderName], [Reference], [Amount], [Tip], [AmountOwnerUserName], [CreatedDateTime]
    FROM @ClosedCheckPayments
    UNION ALL
    SELECT ([TenderName] + ' - Void') AS TenderName, [Reference], -[Amount], -[Tip], [AmountOwnerUserName], [CreatedDateTime]
    FROM @ClosedCheckPayments
	WHERE [PaymentStatus] = 'Voided'
	ORDER BY [CreatedDateTime], [TenderName]
END
