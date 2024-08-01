# SRO Quest Generator

A SQL Server–based quest generation system for Silkroad Online private servers.

This database lets you define quests in tables and then generate all required quest script files (Lua and text) via stored procedures that use `xp_cmdshell`.

## Features

- Multiple quest types:
  - Deliver Item quests
  - Kill Monster quests
  - Gather Item from Monster quests
- Support for daily/repeatable quests
- Race-restricted quests (CH / EU)
- Job-specific quests (Trader, Hunter, Thief)
- Level restrictions and achievement limits
- Reward system (Gold, EXP, SP, Hwan level)
- Centralized error logging

## Repository Structure

```text
SRO_Quest_Generator/
├── docs/
│   ├── database_diagram.png    # Your DB diagram image (place here)
│   └── documentation.md        # Detailed DB & procedure documentation
├── scripts/
│   ├── tables/
│   │   ├── 01_ERRORLOG.sql
│   │   ├── 02_MEDIA_STRINGS.sql
│   │   ├── 03_MISSION_TYPE_DELIVER_ITEM.sql
│   │   ├── 04_MISSION_TYPE_GATHER_ITEM_FROM_MONSTER.sql
│   │   ├── 05_MISSION_TYPE_KILL_MONSTER.sql
│   │   └── 06_SETTINGS.sql
│   └── stored_procedures/
│       ├── _Quest_Type_Deliver_Item.sql
│       ├── _Quest_Type_Gather_Item_From_Monster.sql
│       └── _Quest_Type_Kill_Monster.sql
└── README.md
```

## Requirements

- Microsoft SQL Server 2016 or later
- `xp_cmdshell` enabled (for file generation)
- Access to Silkroad Online server files (to consume generated scripts)

## Setup

1. **Create the database**

   - Create or select a database to host the quest generator schema.

2. **Run table scripts**

   - Execute the scripts in `scripts/tables/` in order:
     1. `01_ERRORLOG.sql`
     2. `02_MEDIA_STRINGS.sql`
     3. `03_MISSION_TYPE_DELIVER_ITEM.sql`
     4. `04_MISSION_TYPE_GATHER_ITEM_FROM_MONSTER.sql`
     5. `05_MISSION_TYPE_KILL_MONSTER.sql`
     6. `06_SETTINGS.sql`

3. **Configure SETTINGS**

   - In the `SETTINGS` table, set at least:
     - `SERVER_TYPE` – e.g. `ISRO` or `VSRO`
     - `EXPORT_PATH` – filesystem path where quest files will be generated, e.g. `C:\QuestExports`
     - `SHARD_DATABASE` – shard DB name if required by your environment

4. **Run stored procedure scripts**
   - Execute the scripts in `scripts/stored_procedures/`:
     - `_Quest_Type_Deliver_Item.sql`
     - `_Quest_Type_Gather_Item_From_Monster.sql`
     - `_Quest_Type_Kill_Monster.sql`

## Usage

1. **Insert quest definitions**

   - Insert rows into:
     - `MISSION_TYPE_DELIVER_ITEM` for deliver quests
     - `MISSION_TYPE_GATHER_ITEM_FROM_MONSTER` for gather-from-monster quests
     - `MISSION_TYPE_KILL_MONSTER` for kill quests

2. **Insert quest text**

   - For every quest, insert corresponding strings into `MEDIA_STRINGS`:
     - Title / quest name
     - Description / mission content
     - Accept / deny / ongoing / complete / inventory full texts

3. **Generate quest files**

   - Run one or more procedures:
     - `EXEC dbo._Quest_Type_Deliver_Item;`
     - `EXEC dbo._Quest_Type_Gather_Item_From_Monster;`
     - `EXEC dbo._Quest_Type_Kill_Monster;`
   - The procedures generate Lua and text files under the directory configured in `SETTINGS.EXPORT_PATH`.

4. **Deploy to server**
   - Copy the generated files into the corresponding quest/script folders in your Silkroad server files.

## Error Handling

- All procedures log failures into the `ERRORLOG` table.
- Check this table if a procedure fails or generates incomplete output.

## Diagram

See `docs/database_diagram.png` for a visual overview of the schema.
