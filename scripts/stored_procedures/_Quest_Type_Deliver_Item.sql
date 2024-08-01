-- =============================================
-- Stored Procedure: _Quest_Type_Deliver_Item
-- Description: Generates quest files for "Deliver Item" type quests
-- =============================================
IF OBJECT_ID('dbo._Quest_Type_Deliver_Item', 'P') IS NOT NULL
    DROP PROCEDURE dbo._Quest_Type_Deliver_Item;
GO

CREATE PROCEDURE [dbo].[_Quest_Type_Deliver_Item]
AS
BEGIN
    SET NOCOUNT ON;
    
    BEGIN TRY
        DECLARE @QuestCodeName VARCHAR(128), @QuestID INT, @StartNpcCodeName VARCHAR(128), 
                @DeliverNpcCodeName VARCHAR(128), @ItemCodeName VARCHAR(128), @IsDaily BIT,
                @IsThief BIT, @IsHunter BIT, @IsTrader BIT, @IsCH BIT, @IsEU BIT, 
                @MinLvl TINYINT, @MaxLvl TINYINT, @Gold INT, @Exp INT, @SP INT, 
                @APType VARCHAR(64), @AP TINYINT, @HwanLevel TINYINT, @InventorySlot TINYINT,
                @QuestName VARCHAR(128), @MissionContentString VARCHAR(MAX), 
                @MissionAcceptString VARCHAR(MAX), @MissionDenyString VARCHAR(MAX), 
                @MissionOngoingString VARCHAR(MAX), @MissionCompleteString VARCHAR(MAX), 
                @MissionDeliverString VARCHAR(MAX), @InventoryFullString VARCHAR(MAX);

        DECLARE @Command AS VARCHAR(8000), 
                @Directory VARCHAR(1000) = (SELECT [Value] FROM SETTINGS WHERE CodeName128 = 'EXPORT_PATH') + '\Quest_Type_Deliver_Item',
                @ShardDatabase VARCHAR(129) = (SELECT [Value] FROM SETTINGS WHERE CodeName128 = 'SHARD_DATABASE'),
                @ServerType VARCHAR(15) = (SELECT [Value] FROM SETTINGS WHERE CodeName128 = 'SERVER_TYPE');

        -- Create output directory if it doesn't exist
        SET @Command = 'IF NOT EXIST "' + @Directory + '" MKDIR "' + @Directory + '"'
        EXEC xp_cmdshell @Command, NO_OUTPUT

        -- Initialize output files
        SET @Command = 'echo // Generated on ' + CONVERT(VARCHAR, GETDATE(), 120) + ' > ' + @Directory + '\@QuestList.lua' +
                      '& echo function QUEST_LIST() >> ' + @Directory + '\@QuestList.lua' +
                      '& echo  TYPE_ID = 1 >> ' + @Directory + '\@QuestList.lua' +
                      '& echo // Quest Content Data > ' + @Directory + '\questcontentdata.txt' +
                      '& echo // Quest Strings > ' + @Directory + '\textquest_queststring.txt' +
                      '& echo // Speech & Names > ' + @Directory + '\textquest_speech&name.txt' +
                      '& echo // Other Strings > ' + @Directory + '\textquest_otherstring.txt' +
                      '& echo // Quest Data > ' + @Directory + '\questdata.txt'
        EXEC xp_cmdshell @Command, NO_OUTPUT

        -- Cursor to iterate through all deliver item quests
        DECLARE QuestCursor CURSOR FOR
        SELECT M.QuestCodeName, M.StartNpcCodeName, M.DeliverNpcCodeName, M.ItemCodeName, 
               M.Gold, M.Exp, M.SP, M.APType, M.AP, M.HwanLevel, M.InventorySlot, 
               M.MinLevel, M.MaxLevel, M.IsDaily, M.IsTrader, M.IsHunter, M.IsThief, M.IsCH, M.IsEU,
               S.QuestName, S.MissionContentString, S.MissionAcceptString, 
               S.MissionDenyString, S.MissionOngoingString, S.MissionCompleteString, 
               S.MissionDeliverString, S.InventoryFullString
        FROM MISSION_TYPE_DELIVER_ITEM M
        INNER JOIN MEDIA_STRINGS S ON M.QuestCodeName = S.QuestCodeName
        
        OPEN QuestCursor
        FETCH NEXT FROM QuestCursor INTO 
            @QuestCodeName, @StartNpcCodeName, @DeliverNpcCodeName, @ItemCodeName, 
            @Gold, @Exp, @SP, @APType, @AP, @HwanLevel, @InventorySlot, 
            @MinLvl, @MaxLvl, @IsDaily, @IsTrader, @IsHunter, @IsThief, @IsCH, @IsEU,
            @QuestName, @MissionContentString, @MissionAcceptString, 
            @MissionDenyString, @MissionOngoingString, @MissionCompleteString, 
            @MissionDeliverString, @InventoryFullString
            
        WHILE @@FETCH_STATUS = 0
        BEGIN
            -- Generate quest script
            SET @Command = 'echo function ' + @QuestCodeName + '() > ' + @Directory + '\@SN_' + @QuestCodeName + '.lua' +
                         '& echo    QUESTID = LuaGetQuestID("' + @QuestCodeName + '") >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua' +
                         '& echo    LuaSetStartCodition(2, QSC_QUEST, QSC_LEVEL, ' + CAST(@MinLvl AS VARCHAR) + ', ' + CAST(@MaxLvl AS VARCHAR) + ') >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua'
            
            -- Add race condition if specified
            IF @IsCH = 1
                SET @Command = @Command + '& echo    LuaSetRaceStartCodition(QSC_RACE, COUNTRY_CHINA) >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua'
            ELSE IF @IsEU = 1
                SET @Command = @Command + '& echo    LuaSetRaceStartCodition(QSC_RACE, COUNTRY_EUROPE) >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua'
            
            -- Add job type conditions
            IF @IsThief = 1
                SET @Command = @Command + '& echo    LuaSetJobTypeStartCondition(1, OBJ_JOBSTATE_ROBBER, 1) >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua'
            IF @IsHunter = 1
                SET @Command = @Command + '& echo    LuaSetJobTypeStartCondition(1, OBJ_JOBSTATE_HUNTER, 1) >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua'
            IF @IsTrader = 1
                SET @Command = @Command + '& echo    LuaSetJobTypeStartCondition(1, OBJ_JOBSTATE_TRADER, 1) >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua'
            
            -- Add daily quest setting if needed
            IF @IsDaily = 1
                SET @Command = @Command + '& echo    LuaSetDivideType(5) >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua' +
                                             '& echo    LuaSetRealTime() >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua'
            
            -- Add quest NPC and rewards
            SET @Command = @Command +
                         '& echo    QM_CONVERSATION = 1 >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua' +
                         '& echo    LuaSetStartMethod(QM_CONVERSATION, 1, "' + @StartNpcCodeName + '") >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua' +
                         '& echo    LuaInsertMissionOrCompleteNpc("' + @DeliverNpcCodeName + '") >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua' +
                         '& echo    LuaQuestInsertNpc(1, "' + @StartNpcCodeName + '") >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua' +
                         '& echo    LuaSetAchievementLimit(1) >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua' +
                         '& echo    LuaSetMissionDataSize(QUESTID, 1) >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua' +
                         '& echo    LuaSetMissionData_EX(QUESTID, 0, MISSION_TYPE_DELIVER_ITEM, "SN_CON_' + @QuestCodeName + '", 1, "' + @ItemCodeName + '", 0, 1, 0, 1) >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua' +
                         '& echo    InsertQuestMenuStringList("' + @StartNpcCodeName + '", 8, "BASIC_MENUSTRING_GREETING", "SN_' + @StartNpcCodeName + '_QS", "BASIC_MENUSTRING_REQUEST_ACCEPT_QUEST", "SN_TALK_' + @QuestCodeName + '_01", "BASIC_MENUSTRING_AT_ACCEPT", "SN_TALK_' + @QuestCodeName + '_02", "BASIC_MENUSTRING_AT_DENY", "SN_TALK_' + @QuestCodeName + '_03", "BASIC_MENUSTRING_NOT_ACHIEVED", "SN_TALK_' + @QuestCodeName + '_04", "BASIC_MENUSTRING_INVENTORY_FULL", "SN_TALK_' + @QuestCodeName + '_05", "BASIC_MENUSTRING_ACHIEVED", "SN_TALK_' + @QuestCodeName + '_06", "BASIC_MENUSTRING_ACHIEVED_NOW", "SN_TALK_' + @QuestCodeName + '_07") >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua' +
                         '& echo    LuaSetMissionCompleteNum(0) >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua' +
                         '& echo    PAY_ITEM_METHOD_EXACT = 1 >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua' +
                         '& echo    LuaSetAchievedItem(0, ' + CAST(@Exp AS VARCHAR) + ', 0, ' + CAST(@Gold AS VARCHAR) + ', 0, 0) >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua'
            
            -- Add SP or Hwan level if specified
            IF @SP > 0
                SET @Command = @Command + '& echo    LuaSetAchievedSkillPont(' + CAST(@SP AS VARCHAR) + ') >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua'
            ELSE IF @HwanLevel > 0
                SET @Command = @Command + '& echo    LuaSetHwanLevel(' + CAST(@HwanLevel AS VARCHAR) + ') >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua'
            
            -- Close the function
            SET @Command = @Command + '& echo end >> ' + @Directory + '\@SN_' + @QuestCodeName + '.lua'
            
            -- Execute the command to generate the quest file
            EXEC xp_cmdshell @Command, NO_OUTPUT
            
            -- Generate quest content data
            IF @ServerType = 'ISRO'
                SET @Command = 'echo ' + @QuestCodeName + '    DESC    3    xxx    1    SN_CON_' + @QuestCodeName + '    xxx    xxx    xxx    xxx    xxx    xxx    xxx    0    ' + CAST(@MaxLvl AS NVARCHAR) + '    xxx    0    ' + @StartNpcCodeName + '    ' + @DeliverNpcCodeName + ' >> ' + @Directory + '\questcontentdata.txt'
            ELSE
                SET @Command = 'echo ' + @QuestCodeName + '    0    0    xxx    1    SN_CON_' + @QuestCodeName + '    xxx    xxx    xxx    xxx    xxx    xxx    xxx    0    xxx    xxx    0 >> ' + @Directory + '\questcontentdata.txt'
            
            EXEC xp_cmdshell @Command, NO_OUTPUT
            
            -- Generate quest strings
            DECLARE @QuestStrings TABLE (ID INT IDENTITY(1,1), StringType VARCHAR(10), StringValue VARCHAR(MAX))
            INSERT INTO @QuestStrings (StringType, StringValue)
            VALUES 
                ('01', @MissionContentString),
                ('02', @MissionAcceptString),
                ('03', @MissionDenyString),
                ('04', @MissionOngoingString),
                ('05', @InventoryFullString),
                ('06', @MissionDeliverString),
                ('07', @MissionCompleteString)
            
            -- Generate string files
            DECLARE @i INT = 1, @StringType VARCHAR(10), @StringValue VARCHAR(MAX)
            WHILE @i <= 7
            BEGIN
                SELECT @StringType = StringType, @StringValue = StringValue 
                FROM @QuestStrings 
                WHERE ID = @i
                
                IF @ServerType = 'ISRO'
                    SET @Command = 'echo 1    (INSERT_ID_HERE)    SN_TALK_' + @QuestCodeName + '_' + @StringType + '    0    0    0    0    0    0    ' + @StringValue + '    0    0    0    0    0    0    0 >> ' + @Directory + '\textquest_queststring.txt'
                ELSE
                    SET @Command = 'echo 1    SN_TALK_' + @QuestCodeName + '_' + @StringType + '                ' + @StringValue + '                                        >> ' + @Directory + '\textquest_queststring.txt'
                
                EXEC xp_cmdshell @Command, NO_OUTPUT
                SET @i = @i + 1
            END
            
            -- Add to quest list
            SET @Command = 'echo  LuaInsertQuest(TYPE_ID, "SN_' + @QuestCodeName + '.lua", "' + @QuestCodeName + '") >> ' + @Directory + '\@QuestList.lua'
            EXEC xp_cmdshell @Command, NO_OUTPUT
            
            FETCH NEXT FROM QuestCursor INTO 
                @QuestCodeName, @StartNpcCodeName, @DeliverNpcCodeName, @ItemCodeName, 
                @Gold, @Exp, @SP, @APType, @AP, @HwanLevel, @InventorySlot, 
                @MinLvl, @MaxLvl, @IsDaily, @IsTrader, @IsHunter, @IsThief, @IsCH, @IsEU,
                @QuestName, @MissionContentString, @MissionAcceptString, 
                @MissionDenyString, @MissionOngoingString, @MissionCompleteString, 
                @MissionDeliverString, @InventoryFullString
        END
        
        -- Close and deallocate cursor
        CLOSE QuestCursor
        DEALLOCATE QuestCursor
        
        -- Finalize quest list
        SET @Command = 'echo end >> ' + @Directory + '\@QuestList.lua'
        EXEC xp_cmdshell @Command, NO_OUTPUT
        
        PRINT 'Successfully generated Deliver Item quest files in: ' + @Directory
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE()
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY()
        DECLARE @ErrorState INT = ERROR_STATE()
        
        -- Log error
        INSERT INTO ERRORLOG (QuestCodeName, ERROR_NUMBER, ERROR_SEVERITY, ERROR_STATE, 
                             ERROR_PROCEDURE, ERROR_LINE, ERROR_MESSAGE, ERROR_TIME)
        VALUES (ISNULL(@QuestCodeName, 'N/A'), ERROR_NUMBER(), ERROR_SEVERITY(), ERROR_STATE(),
                ERROR_PROCEDURE(), ERROR_LINE(), ERROR_MESSAGE(), GETDATE())
        
        -- Close cursor if it's still open
        IF CURSOR_STATUS('global', 'QuestCursor') >= 0
        BEGIN
            CLOSE QuestCursor
            DEALLOCATE QuestCursor
        END
        
        -- Rethrow the error
        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState)
    END CATCH
END
GO

-- Add procedure documentation
EXEC sys.sp_addextendedproperty 
    @name = N'MS_Description', 
    @value = N'Generates quest files for "Deliver Item" type quests', 
    @level0type = N'SCHEMA', @level0name = N'dbo', 
    @level1type = N'PROCEDURE', @level1name = N'_Quest_Type_Deliver_Item';

PRINT 'Stored procedure _Quest_Type_Deliver_Item created successfully.';
GO
