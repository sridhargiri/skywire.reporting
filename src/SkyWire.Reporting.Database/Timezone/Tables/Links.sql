CREATE TABLE [Timezone].[Links] (
    [LinkZoneId]      INT NOT NULL,
    [CanonicalZoneId] INT NOT NULL,
    CONSTRAINT [PK_Links] PRIMARY KEY CLUSTERED ([LinkZoneId] ASC)
);
GO
ALTER TABLE [Timezone].[Links]
    ADD CONSTRAINT [FK_Links_Zones_1] FOREIGN KEY ([LinkZoneId]) REFERENCES [Timezone].[Zones] ([Id]);
GO
ALTER TABLE [Timezone].[Links]
    ADD CONSTRAINT [FK_Links_Zones_2] FOREIGN KEY ([CanonicalZoneId]) REFERENCES [Timezone].[Zones] ([Id]);