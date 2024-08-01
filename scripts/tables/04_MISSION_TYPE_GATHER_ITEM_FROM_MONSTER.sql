-- =============================================
-- Table: MISSION_TYPE_GATHER_ITEM_FROM_MONSTER
-- Description: Defines "Gather Item from Monster" type quests where players need to collect items from monsters
-- =============================================
IF OBJECT_ID('dbo.MISSION_TYPE_GATHER_ITEM_FROM_MONSTER', 'U') IS NOT NULL
    DROP TABLE dbo.MISSION_TYPE_GATHER_ITEM_FROM_MONSTER;

CREATE TABLE [dbo].[MISSION_TYPE_GATHER_ITEM_FROM_MONSTER](
    [QuestCodeName] [varchar](128) NOT NULL,
    [NpcCodeName] [varchar](128) NOT NULL,
    [ItemDataCount] [tinyint] NOT NULL,
    [ItemCodeName1] [varchar](128) NOT NULL,
    [ItemCount1] [tinyint] NOT NULL,
    [ItemCodeName2] [varchar](128) NULL,
    [ItemCount2] [tinyint] NULL,
    [ItemCodeName3] [varchar](128) NULL,
    [ItemCount3] [tinyint] NULL,
    [ItemCodeName4] [varchar](128) NULL,
    [ItemCount4] [tinyint] NULL,
    [MobDataCount] [tinyint] NOT NULL,
    [MobCodeName1] [varchar](128) NOT NULL,
    [MobDropRatio1] [tinyint] NOT NULL,
    [MobCodeName2] [varchar](128) NULL,
    [MobDropRatio2] [tinyint] NULL,
    [MobCodeName3] [varchar](128) NULL,
    [MobDropRatio3] [tinyint] NULL,
    [MobCodeName4] [varchar](128) NULL,
    [MobDropRatio4] [tinyint] NULL,
    [MobCodeName5] [varchar](128) NULL,
    [MobDropRatio5] [tinyint] NULL,
    [Gold] [int] NOT NULL CONSTRAINT [DF_MISSION_TYPE_GATHER_ITEM_FROM_MONSTER_RewardGold] DEFAULT ((0)),
    [Exp] [int] NOT NULL CONSTRAINT [DF_MISSION_TYPE_GATHER_ITEM_FROM_MONSTER_RewardExp] DEFAULT ((0)),
    [SP] [int] NOT NULL CONSTRAINT [DF_MISSION_TYPE_GATHER_ITEM_FROM_MONSTER_RewardSp] DEFAULT ((0)),
    [APType] [varchar](64) NOT NULL CONSTRAINT [DF_MISSION_TYPE_GATHER_ITEM_FROM_MONSTER_APType] DEFAULT ('xxx'),
    [AP] [tinyint] NOT NULL CONSTRAINT [DF_MISSION_TYPE_GATHER_ITEM_FROM_MONSTER_AP] DEFAULT ((0)),
    [HwanLevel] [tinyint] NOT NULL CONSTRAINT [DF_MISSION_TYPE_GATHER_ITEM_FROM_MONSTER_HwanLevel] DEFAULT ((0)),
    [InventorySlot] [tinyint] NOT NULL CONSTRAINT [DF_MISSION_TYPE_GATHER_ITEM_FROM_MONSTER_InventorySlot] DEFAULT ((0)),
    [MinLevel] [tinyint] NOT NULL,
    [MaxLevel] [tinyint] NOT NULL,
    [IsDaily] [bit] NOT NULL CONSTRAINT [DF_MISSION_TYPE_GATHER_ITEM_FROM_MONSTER_IsDaily] DEFAULT ((0)),
    [IsTrader] [bit] NOT NULL CONSTRAINT [DF_MISSION_TYPE_GATHER_ITEM_FROM_MONSTER_IsTrader] DEFAULT ((0)),
    [IsHunter] [bit] NOT NULL CONSTRAINT [DF_MISSION_TYPE_GATHER_ITEM_FROM_MONSTER_IsHunter] DEFAULT ((0)),
    [IsThief] [bit] NOT NULL CONSTRAINT [DF_MISSION_TYPE_GATHER_ITEM_FROM_MONSTER_IsThief] DEFAULT ((0)),
    [IsEU] [bit] NOT NULL CONSTRAINT [DF_MISSION_TYPE_GATHER_ITEM_FROM_MONSTER_IsEU] DEFAULT ((0)),
    [IsCH] [bit] NOT NULL CONSTRAINT [DF_MISSION_TYPE_GATHER_ITEM_FROM_MONSTER_IsCH] DEFAULT ((0)),
    CONSTRAINT [PK_MISSION_TYPE_GATHER_ITEM_FROM_MONSTER] PRIMARY KEY CLUSTERED 
    (
        [QuestCodeName] ASC
    )
) ON [PRIMARY]
GO

-- Add check constraints
ALTER TABLE [dbo].[MISSION_TYPE_GATHER_ITEM_FROM_MONSTER] WITH CHECK 
ADD CONSTRAINT [CK_MISSION_TYPE_GATHER_ITEM_FROM_MONSTER] 
CHECK (([APType]='xxx' OR [APType]='TEMPLE_ANUBIS' OR [APType]='TEMPLE_HAROERIS') 
AND [MobDataCount]<(6) AND [ItemDataCount]<(5))
GO

ALTER TABLE [dbo].[MISSION_TYPE_GATHER_ITEM_FROM_MONSTER] WITH CHECK 
ADD CONSTRAINT [CK_MISSION_TYPE_GATHER_ITEM_FROM_MONSTER_01] 
CHECK ((NOT ([IsEU]=(1) AND [IsCH]=(1))))
GO

-- Add comments for better documentation
EXEC sys.sp_addextendedproperty 
    @name = N'MS_Description', 
    @value = N'Defines "Gather Item from Monster" type quests where players need to collect items from monsters', 
    @level0type = N'SCHEMA', @level0name = N'dbo', 
    @level1type = N'TABLE',  @level1name = N'MISSION_TYPE_GATHER_ITEM_FROM_MONSTER';

-- Add column descriptions
EXEC sys.sp_addextendedproperty 
    @name = N'MS_Description', 
    @value = N'Unique identifier for the quest', 
    @level0type = N'SCHEMA', @level0name = N'dbo', 
    @level1type = N'TABLE',  @level1name = N'MISSION_TYPE_GATHER_ITEM_FROM_MONSTER',
    @level2type = N'COLUMN', @level2name = N'QuestCodeName';

-- Add more column descriptions as needed...

-- Create indexes for better query performance
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_MISSION_TYPE_GATHER_ITEM_FROM_MONSTER_NpcCodeName' AND object_id = OBJECT_ID('dbo.MISSION_TYPE_GATHER_ITEM_FROM_MONSTER'))
CREATE NONCLUSTERED INDEX [IX_MISSION_TYPE_GATHER_ITEM_FROM_MONSTER_NpcCodeName] 
ON [dbo].[MISSION_TYPE_GATHER_ITEM_FROM_MONSTER] ([NpcCodeName])
GO

PRINT 'Table MISSION_TYPE_GATHER_ITEM_FROM_MONSTER created successfully.';
GO
