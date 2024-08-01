-- =============================================
-- Stored Procedure: _Quest_Type_Kill_Monster
-- Description: Generates quest files for "Kill Monster" type quests
-- =============================================
IF OBJECT_ID('dbo._Quest_Type_Kill_Monster', 'P') IS NOT NULL
    DROP PROCEDURE dbo._Quest_Type_Kill_Monster;
GO

CREATE PROCEDURE [dbo].[_Quest_Type_Kill_Monster]
AS
BEGIN
    SET NOCOUNT ON;

    BEGIN TRY
        DECLARE @QuestCodeName VARCHAR(128), @QuestLevel TINYINT, @NpcCodeName VARCHAR(128),
                @IsDaily BIT, @IsThief BIT, @IsHunter BIT, @IsTrader BIT, @IsCH BIT, @IsEU BIT,
                @MinLvl TINYINT, @MaxLvl TINYINT,
                @MobDataCount INT,
                @MobCodeName1 VARCHAR(128), @MobKillCount1 INT,
                @MobCodeName2 VARCHAR(128), @MobKillCount2 INT,
                @MobCodeName3 VARCHAR(128), @MobKillCount3 INT,
                @Gold INT, @Exp INT, @SP INT, @HwanLevel TINYINT,
                @InventorySlot TINYINT,
                @QuestName VARCHAR(128),
                @MissionContentString VARCHAR(MAX),
                @MissionAcceptString VARCHAR(MAX),
                @MissionDenyString VARCHAR(MAX),
                @MissionOngoingString VARCHAR(MAX),
                @MissionCompleteString VARCHAR(MAX),
                @MissionDeliverString VARCHAR(MAX),
                @InventoryFullString VARCHAR(MAX);

        DECLARE @Command VARCHAR(8000),
                @Directory VARCHAR(1000) = (SELECT [Value] FROM SETTINGS WHERE CodeName128 = 'EXPORT_PATH') + '\\Quest_Type_Kill_Monster',
                @ShardDatabase VARCHAR(129) = (SELECT [Value] FROM SETTINGS WHERE CodeName128 = 'SHARD_DATABASE'),
                @ServerType VARCHAR(15) = (SELECT [Value] FROM SETTINGS WHERE CodeName128 = 'SERVER_TYPE');

        -- Create output directory if it doesn't exist
        SET @Command = 'IF NOT EXIST "' + @Directory + '" MKDIR "' + @Directory + '"';
        EXEC xp_cmdshell @Command, NO_OUTPUT;

        -- Initialize output files
        SET @Command = 'echo // Generated on ' + CONVERT(VARCHAR, GETDATE(), 120) + ' > ' + @Directory + '\\@QuestList.lua' +
                       ' & echo function QUEST_LIST() >> ' + @Directory + '\\@QuestList.lua' +
                       ' & echo  TYPE_ID = 1 >> ' + @Directory + '\\@QuestList.lua' +
                       ' & echo // Quest Content Data > ' + @Directory + '\\questcontentdata.txt' +
                       ' & echo // Quest Strings > ' + @Directory + '\\textquest_queststring.txt' +
                       ' & echo // Speech & Names > ' + @Directory + '\\textquest_speech&name.txt' +
                       ' & echo // Other Strings > ' + @Directory + '\\textquest_otherstring.txt' +
                       ' & echo // Quest Data > ' + @Directory + '\\questdata.txt';
        EXEC xp_cmdshell @Command, NO_OUTPUT;

        -- Cursor to iterate through all kill monster quests
        DECLARE QuestCursor CURSOR FOR
        SELECT M.QuestCodeName,
               M.MaxLevel,
               M.NpcCodeName,
               M.MobDataCount,
               M.MobCodeName1, M.MobKillCount1,
               M.MobCodeName2, M.MobKillCount2,
               M.MobCodeName3, M.MobKillCount3,
               M.Gold, M.Exp, M.SP, M.HwanLevel,
               M.InventorySlot,
               M.MinLevel, M.MaxLevel,
               M.IsDaily, M.IsTrader, M.IsHunter, M.IsThief,
               M.IsCH, M.IsEU,
               S.QuestName,
               S.MissionContentString,
               S.MissionAcceptString,
               S.MissionDenyString,
               S.MissionOngoingString,
               S.MissionCompleteString,
               S.MissionDeliverString,
               S.InventoryFullString
        FROM MISSION_TYPE_KILL_MONSTER M
        INNER JOIN MEDIA_STRINGS S ON M.QuestCodeName = S.QuestCodeName;

        OPEN QuestCursor;
        FETCH NEXT FROM QuestCursor INTO
            @QuestCodeName, @QuestLevel, @NpcCodeName, @MobDataCount,
            @MobCodeName1, @MobKillCount1,
            @MobCodeName2, @MobKillCount2,
            @MobCodeName3, @MobKillCount3,
            @Gold, @Exp, @SP, @HwanLevel,
            @InventorySlot,
            @MinLvl, @MaxLvl,
            @IsDaily, @IsTrader, @IsHunter, @IsThief,
            @IsCH, @IsEU,
            @QuestName,
            @MissionContentString,
            @MissionAcceptString,
            @MissionDenyString,
            @MissionOngoingString,
            @MissionCompleteString,
            @MissionDeliverString,
            @InventoryFullString;

        WHILE @@FETCH_STATUS = 0
        BEGIN
            -- Start Lua quest function
            SET @Command = 'echo function ' + @QuestCodeName + '() > ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua' +
                           ' & echo    QUESTID = LuaGetQuestID("' + @QuestCodeName + '") >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua' +
                           ' & echo    LuaSetStartCodition(2, QSC_QUEST, QSC_LEVEL, ' + CAST(@MinLvl AS VARCHAR(10)) + ', ' + CAST(@MaxLvl AS VARCHAR(10)) + ') >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua';

            -- Race conditions
            IF @IsCH = 1
                SET @Command = @Command + ' & echo    LuaSetRaceStartCodition(QSC_RACE, COUNTRY_CHINA) >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua';
            ELSE IF @IsEU = 1
                SET @Command = @Command + ' & echo    LuaSetRaceStartCodition(QSC_RACE, COUNTRY_EUROPE) >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua';

            -- Job conditions
            IF @IsThief = 1
                SET @Command = @Command + ' & echo    LuaSetJobTypeStartCondition(1, OBJ_JOBSTATE_ROBBER, 1) >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua';
            IF @IsHunter = 1
                SET @Command = @Command + ' & echo    LuaSetJobTypeStartCondition(1, OBJ_JOBSTATE_HUNTER, 1) >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua';
            IF @IsTrader = 1
                SET @Command = @Command + ' & echo    LuaSetJobTypeStartCondition(1, OBJ_JOBSTATE_TRADER, 1) >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua';

            -- Daily quest settings
            IF @IsDaily = 1
                SET @Command = @Command + ' & echo    LuaSetDivideType(5) >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua' +
                                           ' & echo    LuaSetRealTime() >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua';

            -- NPC and mission setup
            SET @Command = @Command +
                           ' & echo    QM_CONVERSATION = 1 >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua' +
                           ' & echo    LuaSetStartMethod(QM_CONVERSATION, 1, "' + @NpcCodeName + '") >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua' +
                           ' & echo    LuaInsertMissionOrCompleteNpc("' + @NpcCodeName + '") >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua' +
                           ' & echo    LuaQuestInsertNpc(1, "' + @NpcCodeName + '") >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua' +
                           ' & echo    LuaSetAchievementLimit(1) >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua' +
                           ' & echo    LuaSetMissionDataSize(QUESTID, ' + CAST(@MobDataCount AS VARCHAR(10)) + ') >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua';

            -- Monster kill objectives
            DECLARE @i INT = 1;
            WHILE @i <= @MobDataCount
            BEGIN
                DECLARE @MobCodeName VARCHAR(128), @MobKillCount INT;

                IF @i = 1 BEGIN SET @MobCodeName = @MobCodeName1; SET @MobKillCount = @MobKillCount1; END;
                IF @i = 2 BEGIN SET @MobCodeName = @MobCodeName2; SET @MobKillCount = @MobKillCount2; END;
                IF @i = 3 BEGIN SET @MobCodeName = @MobCodeName3; SET @MobKillCount = @MobKillCount3; END;

                IF @MobCodeName IS NOT NULL AND @MobKillCount IS NOT NULL AND @MobKillCount > 0
                BEGIN
                    SET @Command = @Command +
                        ' & echo    LuaSetMissionData_EX(QUESTID, ' + CAST(@i - 1 AS VARCHAR(10)) + ', MISSION_TYPE_KILL_MONSTER, "SN_CON_' + @QuestCodeName + '_' + CAST(@i AS VARCHAR(10)) + '", 1, "' + @MobCodeName + '", 0, ' + CAST(@MobKillCount AS VARCHAR(10)) + ', 0, 1) >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua';

                    -- Speech & name string for each objective
                    IF @ServerType = 'ISRO'
                        SET @Command = @Command +
                            ' & echo 1    (INSERT_ID_HERE)    SN_CON_' + @QuestCodeName + '_' + CAST(@i AS VARCHAR(10)) + '    0    0    0    0    0    0    Kill ' + CAST(@MobKillCount AS VARCHAR(10)) + ' ' + @MobCodeName + '    0    0    0    0    0    0    0 >> ' + @Directory + '\\textquest_speech&name.txt';
                    ELSE
                        SET @Command = @Command +
                            ' & echo 1    SN_CON_' + @QuestCodeName + '_' + CAST(@i AS VARCHAR(10)) + '                Kill ' + CAST(@MobKillCount AS VARCHAR(10)) + ' ' + @MobCodeName + '                                        >> ' + @Directory + '\\textquest_speech&name.txt';
                END;

                SET @i = @i + 1;
            END;

            -- Dialog and rewards
            SET @Command = @Command +
                           ' & echo    InsertQuestMenuStringList("' + @NpcCodeName + '", 8, "BASIC_MENUSTRING_GREETING", "SN_' + @NpcCodeName + '_QS", "BASIC_MENUSTRING_REQUEST_ACCEPT_QUEST", "SN_TALK_' + @QuestCodeName + '_01", "BASIC_MENUSTRING_AT_ACCEPT", "SN_TALK_' + @QuestCodeName + '_02", "BASIC_MENUSTRING_AT_DENY", "SN_TALK_' + @QuestCodeName + '_03", "BASIC_MENUSTRING_NOT_ACHIEVED", "SN_TALK_' + @QuestCodeName + '_04", "BASIC_MENUSTRING_INVENTORY_FULL", "SN_TALK_' + @QuestCodeName + '_05", "BASIC_MENUSTRING_ACHIEVED", "SN_TALK_' + @QuestCodeName + '_06", "BASIC_MENUSTRING_ACHIEVED_NOW", "SN_TALK_' + @QuestCodeName + '_07") >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua' +
                           ' & echo    LuaSetMissionCompleteNum(0) >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua' +
                           ' & echo    PAY_ITEM_METHOD_EXACT = 1 >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua' +
                           ' & echo    LuaSetAchievedItem(0, ' + CAST(@Exp AS VARCHAR(10)) + ', 0, ' + CAST(@Gold AS VARCHAR(10)) + ', 0, 0) >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua';

            IF @SP > 0
                SET @Command = @Command + ' & echo    LuaSetAchievedSkillPont(' + CAST(@SP AS VARCHAR(10)) + ') >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua';
            ELSE IF @HwanLevel > 0
                SET @Command = @Command + ' & echo    LuaSetHwanLevel(' + CAST(@HwanLevel AS VARCHAR(10)) + ') >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua';

            SET @Command = @Command + ' & echo end >> ' + @Directory + '\\@SN_' + @QuestCodeName + '.lua';

            -- Execute Lua generation
            EXEC xp_cmdshell @Command, NO_OUTPUT;

            -- Quest content data
            IF @ServerType = 'ISRO'
                SET @Command = 'echo ' + @QuestCodeName + '    DESC    3    xxx    1    SN_CON_' + @QuestCodeName + '    xxx    xxx    xxx    xxx    xxx    xxx    xxx    0    ' + CAST(@QuestLevel AS NVARCHAR(10)) + '    xxx    0    ' + @NpcCodeName + '    ' + @NpcCodeName + ' >> ' + @Directory + '\\questcontentdata.txt';
            ELSE
                SET @Command = 'echo ' + @QuestCodeName + '    0    0    xxx    1    SN_CON_' + @QuestCodeName + '    xxx    xxx    xxx    xxx    xxx    xxx    xxx    0    xxx    xxx    0 >> ' + @Directory + '\\questcontentdata.txt';

            EXEC xp_cmdshell @Command, NO_OUTPUT;

            -- Quest strings
            DECLARE @QuestStrings TABLE (ID INT IDENTITY(1,1), StringType VARCHAR(10), StringValue VARCHAR(MAX));
            INSERT INTO @QuestStrings (StringType, StringValue)
            VALUES
                ('01', @MissionContentString),
                ('02', @MissionAcceptString),
                ('03', @MissionDenyString),
                ('04', @MissionOngoingString),
                ('05', @InventoryFullString),
                ('06', @MissionDeliverString),
                ('07', @MissionCompleteString);

            DECLARE @j INT = 1, @StringType VARCHAR(10), @StringValue VARCHAR(MAX);
            WHILE @j <= 7
            BEGIN
                SELECT @StringType = StringType, @StringValue = StringValue
                FROM @QuestStrings WHERE ID = @j;

                IF @ServerType = 'ISRO'
                    SET @Command = 'echo 1    (INSERT_ID_HERE)    SN_TALK_' + @QuestCodeName + '_' + @StringType + '    0    0    0    0    0    0    ' + @StringValue + '    0    0    0    0    0    0    0 >> ' + @Directory + '\\textquest_queststring.txt';
                ELSE
                    SET @Command = 'echo 1    SN_TALK_' + @QuestCodeName + '_' + @StringType + '                ' + @StringValue + '                                        >> ' + @Directory + '\\textquest_queststring.txt';

                EXEC xp_cmdshell @Command, NO_OUTPUT;
                SET @j = @j + 1;
            END;

            -- Quest name and meta strings
            IF @ServerType = 'ISRO'
                SET @Command =
                    'echo 1    (INSERT_ID_HERE)    SN_' + @QuestCodeName + '    0    0    0    0    0    0    ' + @QuestName + '    0    0    0    0    0    0    0 >> ' + @Directory + '\\textquest_speech&name.txt' +
                    ' & echo 1    (INSERT_ID_HERE)    SN_PAY_' + @QuestCodeName + '    0    0    0    0    0    0    ' + @QuestName + '    0    0    0    0    0    0    0 >> ' + @Directory + '\\textquest_speech&name.txt' +
                    ' & echo 1    (INSERT_ID_HERE)    SN_NN_' + @QuestCodeName + '    0    0    0    0    0    0    YOU_NPC_NAME_HERE    0    0    0    0    0    0    0 >> ' + @Directory + '\\textquest_otherstring.txt' +
                    ' & echo 1    (INSERT_ID_HERE)    SN_NC_' + @QuestCodeName + '    0    0    0    0    0    0    ' + CASE WHEN @IsDaily = 1 THEN 'Daily Quest' ELSE 'Available Once' END + '    0    0    0    0    0    0    0 >> ' + @Directory + '\\textquest_otherstring.txt' +
                    ' & echo 1    (INSERT_ID_HERE)    SN_PAYCON_' + @QuestCodeName + '    0    0    0    0    0    0    ^<sml2^>^<strong^>^<font color="255,226,74,0"^>◈ Task^</font^>^</strong^>^<br^>WRITE_MISSION_HERE^<br^>^<br^>^<strong^>^<font color="255,226,74,0"^>◈ Rewards^</font^>^</strong^>^<br^>WRITE_REWARD_HERE^<br^>^<br^>^<strong^>^<font color="255,226,74,0"^>◈ Format^</font^>^</strong^>^<br^>' + CASE WHEN @IsDaily = 1 THEN 'Once Per Day' ELSE 'Available Once' END + '^<br^>^<br^>^<strong^>^<font color="255,226,74,0"^>◈ NPC^</font^>^</strong^>^<br^>WRITE_NPC_NAME_HERE^<br^>^<br^>^<strong^>^<font color="255,226,74,0"^>◈ Monsters^</font^>^</strong^>^<br^>WRITE_MONSTER_NAME_HERE.^<br^>^<br^>^<font color="255,44,15,1"^>^<strong^>◈ Scenario^</strong^>^<br^>Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur.^</font^>^</sml2^>    0    0    0    0    0    0    0 >> ' + @Directory + '\\textquest_otherstring.txt';
            ELSE
                SET @Command =
                    'echo 1    SN_' + @QuestCodeName + '                                ' + @QuestName + '                                        >> ' + @Directory + '\\textquest_speech&name.txt' +
                    ' & echo 1    SN_PAY_' + @QuestCodeName + '                                ' + @QuestName + '                                        >> ' + @Directory + '\\textquest_speech&name.txt' +
                    ' & echo 1    SN_NN_' + @QuestCodeName + '                                YOU_NPC_NAME_HERE                                >> ' + @Directory + '\\textquest_otherstring.txt' +
                    ' & echo 1    SN_NC_' + @QuestCodeName + '                                ' + CASE WHEN @IsDaily = 1 THEN 'Daily Quest' ELSE 'Available Once' END + '                                >> ' + @Directory + '\\textquest_otherstring.txt' +
                    ' & echo 1    SN_PAYCON_' + @QuestCodeName + '                                ^<sml2^>^<strong^>^<font color="255,226,74,0"^>◈ Task^</font^>^</strong^>^<br^>WRITE_MISSION_HERE^<br^>^<br^>^<strong^>^<font color="255,226,74,0"^>◈ Rewards^</font^>^</strong^>^<br^>WRITE_REWARD_HERE^<br^>^<br^>^<strong^>^<font color="255,226,74,0"^>◈ Format^</font^>^</strong^>^<br^>' + CASE WHEN @IsDaily = 1 THEN 'Once Per Day' ELSE 'Available Once' END + '^<br^>^<br^>^<strong^>^<font color="255,226,74,0"^>◈ NPC^</font^>^</strong^>^<br^>WRITE_NPC_NAME_HERE^<br^>^<br^>^<strong^>^<font color="255,226,74,0"^>◈ Monsters^</font^>^</strong^>^<br^>WRITE_MONSTER_NAME_HERE.^<br^>^<br^>^<font color="255,44,15,1"^>^<strong^>◈ Scenario^</strong^>^<br^>Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur.^</font^>^</sml2^>                                >> ' + @Directory + '\\textquest_otherstring.txt';

            EXEC xp_cmdshell @Command, NO_OUTPUT;

            -- Register in quest list
            SET @Command = 'echo  LuaInsertQuest(TYPE_ID, "SN_' + @QuestCodeName + '.lua", "' + @QuestCodeName + '") >> ' + @Directory + '\\@QuestList.lua';
            EXEC xp_cmdshell @Command, NO_OUTPUT;

            FETCH NEXT FROM QuestCursor INTO
                @QuestCodeName, @QuestLevel, @NpcCodeName, @MobDataCount,
                @MobCodeName1, @MobKillCount1,
                @MobCodeName2, @MobKillCount2,
                @MobCodeName3, @MobKillCount3,
                @Gold, @Exp, @SP, @HwanLevel,
                @InventorySlot,
                @MinLvl, @MaxLvl,
                @IsDaily, @IsTrader, @IsHunter, @IsThief,
                @IsCH, @IsEU,
                @QuestName,
                @MissionContentString,
                @MissionAcceptString,
                @MissionDenyString,
                @MissionOngoingString,
                @MissionCompleteString,
                @MissionDeliverString,
                @InventoryFullString;
        END;

        CLOSE QuestCursor;
        DEALLOCATE QuestCursor;

        -- Finalize quest list
        SET @Command = 'echo end >> ' + @Directory + '\\@QuestList.lua';
        EXEC xp_cmdshell @Command, NO_OUTPUT;

        PRINT 'Successfully generated Kill Monster quest files in: ' + @Directory;
    END TRY
    BEGIN CATCH
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        DECLARE @ErrorSeverity INT = ERROR_SEVERITY();
        DECLARE @ErrorState INT = ERROR_STATE();

        INSERT INTO ERRORLOG (QuestCodeName, ERROR_NUMBER, ERROR_SEVERITY, ERROR_STATE,
                              ERROR_PROCEDURE, ERROR_LINE, ERROR_MESSAGE, ERROR_TIME)
        VALUES (ISNULL(@QuestCodeName, 'N/A'), ERROR_NUMBER(), ERROR_SEVERITY(), ERROR_STATE(),
                ERROR_PROCEDURE(), ERROR_LINE(), ERROR_MESSAGE(), GETDATE());

        IF CURSOR_STATUS('global', 'QuestCursor') >= 0
        BEGIN
            CLOSE QuestCursor;
            DEALLOCATE QuestCursor;
        END;

        RAISERROR (@ErrorMessage, @ErrorSeverity, @ErrorState);
    END CATCH;
END;
GO

EXEC sys.sp_addextendedproperty 
    @name = N'MS_Description', 
    @value = N'Generates quest files for "Kill Monster" type quests', 
    @level0type = N'SCHEMA', @level0name = N'dbo', 
    @level1type = N'PROCEDURE', @level1name = N'_Quest_Type_Kill_Monster';
GO

PRINT 'Stored procedure _Quest_Type_Kill_Monster created successfully.';
GO
