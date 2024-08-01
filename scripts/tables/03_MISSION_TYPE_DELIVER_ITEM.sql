-- =============================================
-- Table: MISSION_TYPE_DELIVER_ITEM
-- Description: Defines "Deliver Item" type quests where players need to deliver items to NPCs
-- =============================================
IF OBJECT_ID('dbo.MISSION_TYPE_DELIVER_ITEM', 'U') IS NOT NULL
    DROP TABLE dbo.MISSION_TYPE_DELIVER_ITEM;

CREATE TABLE [dbo].[MISSION_TYPE_DELIVER_ITEM](
    [QuestCodeName] [varchar](128) NOT NULL,
    [StartNpcCodeName] [varchar](128) NOT NULL,
    [DeliverNpcCodeName] [varchar](128) NOT NULL,
    [ItemCodeName] [varchar](128) NOT NULL,
    [Gold] [int] NOT NULL CONSTRAINT [DF_MISSION_TYPE_DELIVER_ITEM_Gold] DEFAULT ((0)),
    [Exp] [int] NOT NULL CONSTRAINT [DF_MISSION_TYPE_DELIVER_ITEM_Exp] DEFAULT ((0)),
    [SP] [int] NOT NULL CONSTRAINT [DF_MISSION_TYPE_DELIVER_ITEM_SP] DEFAULT ((0)),
    [APType] [varchar](64) NOT NULL CONSTRAINT [DF_MISSION_TYPE_DELIVER_ITEM_APType] DEFAULT ('xxx'),
    [AP] [tinyint] NOT NULL CONSTRAINT [DF_MISSION_TYPE_DELIVER_ITEM_AP] DEFAULT ((0)),
    [HwanLevel] [tinyint] NOT NULL CONSTRAINT [DF_MISSION_TYPE_DELIVER_ITEM_HwanLevel] DEFAULT ((0)),
    [InventorySlot] [tinyint] NOT NULL CONSTRAINT [DF_MISSION_TYPE_DELIVER_ITEM_InventorySlot] DEFAULT ((0)),
    [MinLevel] [tinyint] NOT NULL CONSTRAINT [DF_MISSION_TYPE_DELIVER_ITEM_MinLevel] DEFAULT ((1)),
    [MaxLevel] [tinyint] NOT NULL CONSTRAINT [DF_MISSION_TYPE_DELIVER_ITEM_MaxLevel] DEFAULT ((2)),
    [IsDaily] [bit] NOT NULL CONSTRAINT [DF_MISSION_TYPE_DELIVER_ITEM_IsDaily] DEFAULT ((0)),
    [IsTrader] [bit] NOT NULL CONSTRAINT [DF_MISSION_TYPE_DELIVER_ITEM_IsTrader] DEFAULT ((0)),
    [IsHunter] [bit] NOT NULL CONSTRAINT [DF_MISSION_TYPE_DELIVER_ITEM_IsHunter] DEFAULT ((0)),
    [IsThief] [bit] NOT NULL CONSTRAINT [DF_MISSION_TYPE_DELIVER_ITEM_IsThief] DEFAULT ((0)),
    [IsEU] [bit] NOT NULL CONSTRAINT [DF_MISSION_TYPE_DELIVER_ITEM_IsEU] DEFAULT ((0)),
    [IsCH] [bit] NOT NULL CONSTRAINT [DF_MISSION_TYPE_DELIVER_ITEM_IsCH] DEFAULT ((0)),
    CONSTRAINT [PK_MISSION_TYPE_DELIVER_ITEM] PRIMARY KEY CLUSTERED 
    (
        [QuestCodeName] ASC
    )
) ON [PRIMARY]
GO

-- Add check constraints
ALTER TABLE [dbo].[MISSION_TYPE_DELIVER_ITEM] WITH CHECK 
ADD CONSTRAINT [CK_MISSION_TYPE_DELIVER_ITEM] 
CHECK (([APType]='xxx' OR [APType]='TEMPLE_ANUBIS' OR [APType]='TEMPLE_HAROERIS'))
GO

ALTER TABLE [dbo].[MISSION_TYPE_DELIVER_ITEM] WITH CHECK 
ADD CONSTRAINT [CK_MISSION_TYPE_DELIVER_ITEM_01] 
CHECK ((NOT ([IsEU]=(1) AND [IsCH]=(1))))
GO

-- Add comments for better documentation
EXEC sys.sp_addextendedproperty 
    @name = N'MS_Description', 
    @value = N'Defines "Deliver Item" type quests where players need to deliver items to NPCs', 
    @level0type = N'SCHEMA', @level0name = N'dbo', 
    @level1type = N'TABLE',  @level1name = N'MISSION_TYPE_DELIVER_ITEM';

-- Add column descriptions
EXEC sys.sp_addextendedproperty 
    @name = N'MS_Description', 
    @value = N'Unique identifier for the quest', 
    @level0type = N'SCHEMA', @level0name = N'dbo', 
    @level1type = N'TABLE',  @level1name = N'MISSION_TYPE_DELIVER_ITEM',
    @level2type = N'COLUMN', @level2name = N'QuestCodeName';

-- Add more column descriptions as needed...

PRINT 'Table MISSION_TYPE_DELIVER_ITEM created successfully.';
GO
