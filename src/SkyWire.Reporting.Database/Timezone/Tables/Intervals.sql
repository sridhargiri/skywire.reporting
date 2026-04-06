CREATE TABLE [Timezone].[Intervals] (
    [Id]            INT           IDENTITY (1, 1) NOT NULL,
    [ZoneId]        INT           NOT NULL,
    [UtcStart]      DATETIME2 (0) NOT NULL,
    [UtcEnd]        DATETIME2 (0) NOT NULL,
    [LocalStart]    DATETIME2 (0) NOT NULL,
    [LocalEnd]      DATETIME2 (0) NOT NULL,
    [OffsetMinutes] SMALLINT      NOT NULL,
    [Abbreviation]  VARCHAR (10)  NOT NULL,
    CONSTRAINT [PK_Intervals] PRIMARY KEY CLUSTERED ([Id] ASC)
);
GO
ALTER TABLE [Timezone].[Intervals]
    ADD CONSTRAINT [FK_Intervals_Zones] FOREIGN KEY ([ZoneId]) REFERENCES [Timezone].[Zones] ([Id]);
GO
CREATE NONCLUSTERED INDEX [IX_Intervals_Utc]
    ON [Timezone].[Intervals]([ZoneId] ASC, [UtcStart] ASC, [UtcEnd] ASC)
    INCLUDE([OffsetMinutes], [Abbreviation]);
GO
CREATE NONCLUSTERED INDEX [IX_Intervals_Local]
    ON [Timezone].[Intervals]([ZoneId] ASC, [LocalStart] ASC, [LocalEnd] ASC, [UtcStart] ASC)
    INCLUDE([OffsetMinutes], [Abbreviation]);