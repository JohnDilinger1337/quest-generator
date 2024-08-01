-- =============================================
-- Table: MEDIA_STRINGS
-- Description: Contains all text strings used in quests (titles, descriptions, dialogs)
-- =============================================
IF OBJECT_ID('dbo.MEDIA_STRINGS', 'U') IS NOT NULL
    DROP TABLE dbo.MEDIA_STRINGS;

CREATE TABLE [dbo].[MEDIA_STRINGS](
    [QuestCodeName] [varchar](128) NOT NULL,
    [QuestName] [varchar](128) NOT NULL,
    [MissionContentString] [varchar](max) NOT NULL,
    [MissionAcceptString] [varchar](max) NOT NULL,
    [MissionDenyString] [varchar](max) NOT NULL,
    [MissionOngoingString] [varchar](max) NOT NULL,
    [MissionCompleteString] [varchar](max) NOT NULL,
    [MissionDeliverString] [varchar](max) NOT NULL,
    [InventoryFullString] [varchar](max) NOT NULL,
    CONSTRAINT [PK_MEDIA_STRINGS] PRIMARY KEY CLUSTERED 
    (
        [QuestCodeName] ASC
    )
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

-- Add foreign key constraint to ensure quest exists
IF EXISTS (SELECT * FROM sys.tables WHERE name = 'MISSION_TYPE_DELIVER_ITEM')
ALTER TABLE [dbo].[MEDIA_STRINGS] WITH CHECK ADD 
    CONSTRAINT [FK_MEDIA_STRINGS_QuestCodeName] 
    FOREIGN KEY([QuestCodeName]) 
    REFERENCES [dbo].[MISSION_TYPE_DELIVER_ITEM] ([QuestCodeName])
    ON DELETE CASCADE
GO

-- Add index on quest name for better search performance
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_MEDIA_STRINGS_QuestName' AND object_id = OBJECT_ID('dbo.MEDIA_STRINGS'))
CREATE NONCLUSTERED INDEX [IX_MEDIA_STRINGS_QuestName] ON [dbo].[MEDIA_STRINGS]
(
    [QuestName] ASC
) ON [PRIMARY]
GO

-- Add comments for better documentation
EXEC sys.sp_addextendedproperty 
    @name = N'MS_Description', 
    @value = N'Contains all text strings used in quests (titles, descriptions, dialogs)', 
    @level0type = N'SCHEMA', @level0name = N'dbo', 
    @level1type = N'TABLE',  @level1name = N'MEDIA_STRINGS';

EXEC sys.sp_addextendedproperty 
    @name = N'MS_Description', 
    @value = N'Unique identifier for the quest (matches QuestCodeName in quest tables)', 
    @level0type = N'SCHEMA', @level0name = N'dbo', 
    @level1type = N'TABLE',  @level1name = N'MEDIA_STRINGS',
    @level2type = N'COLUMN', @level2name = N'QuestCodeName';

PRINT 'Table MEDIA_STRINGS created successfully.';
GO
