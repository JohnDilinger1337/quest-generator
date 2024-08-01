-- =============================================
-- Table: ERRORLOG
-- Description: Stores error information from quest generation procedures
-- =============================================
IF OBJECT_ID('dbo.ERRORLOG', 'U') IS NOT NULL
    DROP TABLE dbo.ERRORLOG;

CREATE TABLE [dbo].[ERRORLOG](
    [QuestCodeName128] [varchar](128) NULL,
    [ERROR_NUMBER] [bigint] NULL,
    [ERROR_SEVERITY] [int] NULL,
    [ERROR_STATE] [int] NULL,
    [ERROR_PROCEDURE] [varchar](max) NULL,
    [ERROR_LINE] [int] NULL,
    [ERROR_MESSAGE] [varchar](max) NULL,
    [ERROR_TIME] [datetime] NULL DEFAULT (getdate())
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO

-- Add index on error time for better query performance
IF NOT EXISTS (SELECT * FROM sys.indexes WHERE name = 'IX_ERRORLOG_ERROR_TIME' AND object_id = OBJECT_ID('dbo.ERRORLOG'))
CREATE NONCLUSTERED INDEX [IX_ERRORLOG_ERROR_TIME] ON [dbo].[ERRORLOG]
(
    [ERROR_TIME] DESC
) ON [PRIMARY]
GO

-- Add comments for better documentation
EXEC sys.sp_addextendedproperty 
    @name = N'MS_Description', 
    @value = N'Stores error information from quest generation procedures', 
    @level0type = N'SCHEMA', @level0name = N'dbo', 
    @level1type = N'TABLE',  @level1name = N'ERRORLOG';

EXEC sys.sp_addextendedproperty 
    @name = N'MS_Description', 
    @value = N'Name of the quest that caused the error', 
    @level0type = N'SCHEMA', @level0name = N'dbo', 
    @level1type = N'TABLE',  @level1name = N'ERRORLOG',
    @level2type = N'COLUMN', @level2name = N'QuestCodeName128';

PRINT 'Table ERRORLOG created successfully.';
GO
