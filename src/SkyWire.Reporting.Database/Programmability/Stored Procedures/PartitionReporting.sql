CREATE PROCEDURE [dbo].[PartitionReporting]
AS
	-- Get SSMS Data path
	DECLARE @ssmsPath NVARCHAR(MAX);
	SELECT @ssmsPath = CONVERT(NVARCHAR(MAX), SERVERPROPERTY('instancedefaultdatapath'));

	/**
	 * Create range of months for two years and one month into the future.
	 */
	DECLARE @startDate DATE;
	DECLARE @endDate DATE = DATEADD(mm, 1, GETDATE());
	SELECT @startDate = DATEADD(mm, DATEDIFF(mm, 0, @endDate) -24, 0);

	DECLARE @script NVARCHAR(MAX);
	DECLARE @months TABLE (
		[MonthKey] NVARCHAR(100),
		[MonthDate] NVARCHAR(100)
	);

	;WITH Months (DATE)
	AS
	(
		SELECT @startDate
		UNION ALL
		SELECT DATEADD(MONTH, 1, DATE)
		FROM Months
		WHERE DATEADD(MONTH, 1, DATE) < @endDate
	)
	INSERT INTO @months ([MonthKey], [MonthDate])
	SELECT RIGHT('000000' + CONCAT(DATEPART(mm, DATE), DATEPART(yy, DATE)), 6) AS MonthKey,
		   DATE AS MonthDate
	FROM Months

	-- If the partition function does not exist assume that we are building from scratch
	IF NOT EXISTS(SELECT [name] FROM sys.partition_functions WHERE [name] = 'PF_MonthlyPartition')
	BEGIN
		DECLARE @createScript NVARCHAR(MAX);
		-- Create filegroups and files for each month
		SELECT @createScript = CONCAT(
			@createScript, 
			'ALTER DATABASE SkyWireReporting
			ADD FILEGROUP FG_', [MonthKey],
			' ',
			'ALTER DATABASE SkyWireReporting
			ADD FILE
			(
				Name = [File_', [MonthKey], '],
				FILENAME = ''', CONCAT(@ssmsPath, 'File_', [MonthKey], '.ndf'), ''',
				SIZE = 8 MB,
				MAXSIZE = UNLIMITED,
				FILEGROWTH = 64 MB
			) TO FILEGROUP FG_', [MonthKey], 
			' ')
		FROM @months

		DECLARE @monthFormatted NVARCHAR(MAX);
		SELECT @monthFormatted = CONCAT(
			@monthFormatted,
			'''', [MonthDate], ''',')
		FROM @months
		WHERE [MonthDate] < (SELECT MAX([MonthDate]) FROM @months)

		SELECT @monthFormatted = 
			REVERSE(
				STUFF(
					REVERSE(LTRIM(RTRIM(@monthFormatted))), 1, 
					CASE WHEN SUBSTRING((REVERSE(LTRIM(RTRIM(@monthFormatted)))), 1, 1) = ',' THEN 1 ELSE 0 END, 
					''
				)
			)

		DECLARE @monthKeys NVARCHAR(MAX);
		SELECT @monthKeys = CONCAT(
			@monthKeys,
			'''FG_', [MonthKey], ''','
		)
		FROM @months

		SELECT @monthKeys = 
			REVERSE(
				STUFF(
					REVERSE(LTRIM(RTRIM(@monthKeys))), 1, 
					CASE WHEN SUBSTRING((REVERSE(LTRIM(RTRIM(@monthKeys)))), 1, 1) = ',' THEN 1 ELSE 0 END, 
					''
				)
			)

		SELECT @createScript = CONCAT(
			@createScript,
			'CREATE PARTITION FUNCTION [PF_MonthlyPartition] (DATE)
			AS RANGE RIGHT FOR VALUES
			(', @monthFormatted, ') ');

		SELECT @createScript = CONCAT(
			@createScript,
			'CREATE PARTITION SCHEME PS_MonthlyPartition
			AS PARTITION PF_MonthlyPartition TO
			(', @monthKeys, ') ');

		EXEC sp_executesql @createScript
	END

	-- Validate tables clustered indexes on PS_MonthlyPartition
	DECLARE @indexScript NVARCHAR(MAX);

	SELECT @indexScript = CONCAT(
		@indexScript,
		'CREATE CLUSTERED INDEX [IX_BusinessDate] ON [Report].[', [TABLE_NAME], ']
		(
			[BusinessDate] ASC
		) WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, SORT_IN_TEMPDB = OFF, DROP_EXISTING = ON, ONLINE = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON)
		ON [PS_MonthlyPartition]([BusinessDate]) ')
	FROM INFORMATION_SCHEMA.TABLE_CONSTRAINTS
	WHERE [CONSTRAINT_TYPE] = 'Primary Key'
	AND [CONSTRAINT_SCHEMA] = 'Report'
	AND [TABLE_NAME] != 'Events'
	AND [TABLE_NAME] NOT IN (
		SELECT DISTINCT o.[Name]
		FROM sys.partitions p
		INNER JOIN sys.indexes i ON p.object_id = i.object_id AND p.index_id = i.index_id
		INNER JOIN sys.objects o ON p.object_id = o.object_id
		INNER JOIN sys.system_internals_allocation_units au ON p.partition_id = au.container_id
		INNER JOIN sys.partition_schemes ps ON ps.data_space_id = i.data_space_id
		INNER JOIN sys.partition_functions f ON f.function_id = ps.function_id)

	IF (@indexScript IS NOT NULL)
	BEGIN
		BEGIN TRANSACTION
		EXEC sp_executesql @indexScript
		COMMIT;
	END

	/**
	 * Determine if merge and split is required
	 */
	DECLARE @currentMonth DATE = DATEADD(mm, DATEDIFF(mm, 0, GETDATE()), 0);
	DECLARE @currentMonthKey NVARCHAR(6) = RIGHT('000000' + CONCAT(DATEPART(mm, @currentMonth), DATEPART(yy, @currentMonth)), 6)

	IF NOT EXISTS (
		SELECT DISTINCT rv.value
		FROM sys.partitions p
		INNER JOIN sys.indexes i ON p.object_id = i.object_id AND p.index_id = i.index_id
		INNER JOIN sys.objects o ON p.object_id = o.object_id
		INNER JOIN sys.system_internals_allocation_units au ON p.partition_id = au.container_id
		INNER JOIN sys.partition_schemes ps ON ps.data_space_id = i.data_space_id
		INNER JOIN sys.partition_functions f ON f.function_id = ps.function_id
		INNER JOIN sys.destination_data_spaces dds ON dds.partition_scheme_id = ps.data_space_id AND dds.destination_id = p.partition_number
		INNER JOIN sys.filegroups fg ON dds.data_space_id = fg.data_space_id 
		LEFT OUTER JOIN sys.partition_range_values rv ON f.function_id = rv.function_id AND p.partition_number = rv.boundary_id
		WHERE rv.value = @currentMonth)
	BEGIN
		-- Merge end of partition
		DECLARE @lastKey SQL_VARIANT;
		DECLARE @lastMonthBoundary NVARCHAR(10);

		SELECT TOP 1 @lastKey = rv.[value]
		FROM sys.partitions p
		INNER JOIN sys.indexes i ON p.object_id = i.object_id AND p.index_id = i.index_id
		INNER JOIN sys.objects o ON p.object_id = o.object_id
		INNER JOIN sys.system_internals_allocation_units au ON p.partition_id = au.container_id
		INNER JOIN sys.partition_schemes ps ON ps.data_space_id = i.data_space_id
		INNER JOIN sys.partition_functions f ON f.function_id = ps.function_id
		INNER JOIN sys.destination_data_spaces dds ON dds.partition_scheme_id = ps.data_space_id AND dds.destination_id = p.partition_number
		INNER JOIN sys.filegroups fg ON dds.data_space_id = fg.data_space_id 
		LEFT OUTER JOIN sys.partition_range_values rv ON f.function_id = rv.function_id AND p.partition_number = rv.boundary_id
		WHERE rv.[value] IS NOT NULL
		ORDER BY rv.[value]

		SELECT @lastMonthBoundary = LEFT(CONVERT(NVARCHAR(10), @lastKey, 20), 10) 

		DECLARE @removedFileGroupName NVARCHAR(10);
		SELECT TOP 1 @removedFileGroupName = RIGHT(fg.[name], 6)
		FROM sys.partitions p
		INNER JOIN sys.indexes i ON p.object_id = i.object_id AND p.index_id = i.index_id
		INNER JOIN sys.objects o ON p.object_id = o.object_id
		INNER JOIN sys.system_internals_allocation_units au ON p.partition_id = au.container_id
		INNER JOIN sys.partition_schemes ps ON ps.data_space_id = i.data_space_id
		INNER JOIN sys.partition_functions f ON f.function_id = ps.function_id
		INNER JOIN sys.destination_data_spaces dds ON dds.partition_scheme_id = ps.data_space_id AND dds.destination_id = p.partition_number
		INNER JOIN sys.filegroups fg ON dds.data_space_id = fg.data_space_id 
		LEFT OUTER JOIN sys.partition_range_values rv ON f.function_id = rv.function_id AND p.partition_number = rv.boundary_id
		WHERE rv.[value] IS NOT NULL AND rv.[value] != @lastKey
		ORDER BY rv.[value]

		ALTER PARTITION FUNCTION PF_MonthlyPartition()
		MERGE RANGE(@lastMonthBoundary)

		-- Create new filegroup for next month
		DECLARE @nextMonth DATE = DATEADD(mm, 1, @currentMonth);
		DECLARE @nextMonthKey NVARCHAR(6) = RIGHT('000000' + CONCAT(DATEPART(mm, @nextMonth), DATEPART(yy, @nextMonth)), 6)
		DECLARE @newGroupScript NVARCHAR(MAX);

		SELECT @newGroupScript = CONCAT(
			'ALTER DATABASE SkyWireReporting
			ADD FILEGROUP FG_', @nextMonthKey,
			' ',
			'ALTER DATABASE SkyWireReporting
			ADD FILE
			(
				Name = [File_', @nextMonthKey, '],
				FILENAME = ''', CONCAT(@ssmsPath, 'File_', @nextMonthKey, '.ndf'), ''',
				SIZE = 8 MB,
				MAXSIZE = UNLIMITED,
				FILEGROWTH = 64 MB
			) TO FILEGROUP FG_', @nextMonthKey, 
			' ',
			'ALTER PARTITION SCHEME PS_MonthlyPartition
			NEXT USED FG_', @nextMonthKey, ' ',
			'ALTER PARTITION FUNCTION PF_MonthlyPartition()
			SPLIT RANGE(''', @currentMonth, ''') ',
			'DBCC SHRINKFILE (''File_', @removedFileGroupName, ''', EMPTYFILE) 
			ALTER DATABASE SkyWireReporting
			REMOVE FILE File_', @removedFileGroupName, ' ');

		EXEC sp_executesql @newGroupScript

	END
