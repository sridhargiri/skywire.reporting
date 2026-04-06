CREATE PROCEDURE [dbo].[OpenCheckReportPayments]
    @OrderId UNIQUEIDENTIFIER
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @OpenCheckPayments TABLE 
    (
        [TenderName] NVARCHAR(128),
        [Reference] NVARCHAR(128),
        [Amount] DECIMAL(18, 2),
        [Tip] DECIMAL(18, 2),
        [AmountOwnerUserName] NVARCHAR(128),
        [CreatedDateTime] DATETIME2,
		[PaymentStatus] NVARCHAR(128)
    )

    INSERT INTO @OpenCheckPayments
    SELECT 
		[TenderArbDisplayName] AS TenderName, 
        CONCAT_WS(' | ', [Reference], RIGHT([CardNumber], 4)) AS Reference, 
        [Amount], 
        [Tip], 
        [AmountOwnerUserName], 
        p.[CreatedDateTime], 
        [PaymentStatus]
    FROM [Staged].[OpenCheckPayments] p
    JOIN [Staged].[OpenChecks] c ON p.[OpenCheckId] = c.[Id]
    WHERE c.[Id] = @OrderId

    SELECT [TenderName], [Reference], [Amount], [Tip], [AmountOwnerUserName], [CreatedDateTime]
    FROM @OpenCheckPayments
    UNION ALL
    SELECT ([TenderName] + ' - Void') AS TenderName, [Reference], -[Amount], -[Tip], [AmountOwnerUserName], [CreatedDateTime]
    FROM @OpenCheckPayments
	WHERE [PaymentStatus] = 'Voided'
	ORDER BY [CreatedDateTime], [TenderName]
END