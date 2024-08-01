-- =============================================
-- Table: SETTINGS
-- Description: Stores configuration values for the quest system
-- =============================================
IF OBJECT_ID('dbo.SETTINGS', 'U') IS NOT NULL
    DROP TABLE dbo.SETTINGS;

CREATE TABLE [dbo].[SETTINGS](
    [CodeName128] [varchar](128) NOT NULL,
    [Value] [varchar](max) NOT NULL,
    CONSTRAINT [PK_SETTINGS] PRIMARY KEY CLUSTERED 
    (
        [CodeName128] ASC
    )
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

-- Add check constraints
ALTER TABLE [dbo].[SETTINGS] WITH CHECK 
ADD CONSTRAINT [CK_SETTINGS_01] 
CHECK (([CodeName128]<>'SERVER_TYPE' OR ([Value]='VSRO' OR [Value]='ISRO')))
GO

-- Add comments for better documentation
EXEC sys.sp_addextendedproperty 
    @name = N'MS_Description', 
    @value = N'Stores configuration values for the quest system', 
    @level0type = N'SCHEMA', @level0name = N'dbo', 
    @level1type = N'TABLE',  @level1name = N'SETTINGS';

-- Add column descriptions
EXEC sys.sp_addextendedproperty 
    @name = N'MS_Description', 
    @value = N'Unique identifier for the setting', 
    @level0type = N'SCHEMA', @level0name = N'dbo', 
    @level1type = N'TABLE',  @level1name = N'SETTINGS',
    @level2type = N'COLUMN', @level2name = N'CodeName128';

EXEC sys.sp_addextendedproperty 
    @name = N'MS_Description', 
    @value = N'Value of the setting', 
    @level0type = N'SCHEMA', @level0name = N'dbo', 
    @level1type = N'TABLE',  @level1name = N'SETTINGS',
    @level2type = N'COLUMN', @level2name = N'Value';

-- Insert default settings
INSERT INTO [dbo].[SETTINGS] ([CodeName128], [Value])
VALUES 
    ('SERVER_TYPE', 'VSRO'),
    ('EXPORT_PATH', 'C:\QuestExports'),
    ('SHARD_DATABASE', 'SRO_VT_SHARD');

PRINT 'Table SETTINGS created and populated with default values.';
GO
