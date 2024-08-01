# Database Documentation

This document describes the tables and stored procedures used by the **SRO Quest Generator**.

> For a visual overview of the schema, see `database_diagram.png` in this folder.

---

## Tables

### `ERRORLOG`

Stores error information raised by the quest generation stored procedures.

- **Purpose**
  - Centralized logging for troubleshooting failed quest generation runs.
- **Key Columns** (see table script for full list)
  - `Id` – identity primary key
  - `QuestCodeName` – quest identifier related to the error (if available)
  - `ERROR_NUMBER`, `ERROR_SEVERITY`, `ERROR_STATE` – SQL Server error metadata
  - `ERROR_PROCEDURE`, `ERROR_LINE` – where the error occurred
  - `ERROR_MESSAGE` – human readable error text
  - `ERROR_TIME` – timestamp of the error

---

### `MEDIA_STRINGS`

Holds all textual content for quests: titles, descriptions, dialog lines, etc.

- **Purpose**
  - Decouple quest logic from user-facing text.
- **Typical Columns**
  - `QuestCodeName` – links to mission tables
  - `QuestName` – display name of the quest
  - `MissionContentString` – main description
  - `MissionAcceptString`, `MissionDenyString`, `MissionOngoingString`, `MissionCompleteString`
  - `MissionDeliverString`, `InventoryFullString`

The stored procedures read from this table to populate Lua and text quest files.

---

### `MISSION_TYPE_DELIVER_ITEM`

Defines **"Deliver Item"** type quests.

- **Examples of Data Fields**

  - `QuestCodeName`, `NpcCodeName`
  - Level bounds: `MinLevel`, `MaxLevel`
  - Reward fields: `Gold`, `Exp`, `SP`, `HwanLevel`
  - Faction/job flags: `IsDaily`, `IsTrader`, `IsHunter`, `IsThief`, `IsCH`, `IsEU`
  - Delivery item definitions (item code names, counts, inventory slot)

- **Used By**
  - `dbo._Quest_Type_Deliver_Item`

---

### `MISSION_TYPE_GATHER_ITEM_FROM_MONSTER`

Defines **"Gather Item from Monster"** quests.

- **Examples of Data Fields**

  - `QuestCodeName`, `NpcCodeName`
  - `ItemDataCount` – how many different items must be collected
  - `ItemCodeName1..4`, `ItemCount1..4` – items and quantities
  - `MobDataCount` – how many monster types are involved
  - `MobCodeName1..5`, `MobDropRatio1..5` – which monsters drop the items and at what ratio
  - Reward and restriction fields similar to the deliver/kill tables

- **Used By**
  - `dbo._Quest_Type_Gather_Item_From_Monster`

---

### `MISSION_TYPE_KILL_MONSTER`

Defines **"Kill Monster"** quests.

- **Examples of Data Fields**

  - `QuestCodeName`, `NpcCodeName`
  - `MobDataCount` – number of different monster types
  - `MobCodeName1..3`, `MobKillCount1..3` – monsters and kill counts
  - Reward and restriction fields (`Gold`, `Exp`, `SP`, `HwanLevel`, flags, etc.)

- **Used By**
  - `dbo._Quest_Type_Kill_Monster`

---

### `SETTINGS`

Stores configuration values for the quest generation system.

- **Core Keys**
  - `SERVER_TYPE` – e.g. `ISRO`, `VSRO` (affects output text format)
  - `EXPORT_PATH` – base directory where the procedures write files
  - `SHARD_DATABASE` – shard DB name if used by scripts

The stored procedures read from this table at runtime, so you can adapt the generator to different environments without editing the procedure code.

---

## Stored Procedures

### `dbo._Quest_Type_Deliver_Item`

Generates quest files for **Deliver Item** quests.

- Reads from:
  - `MISSION_TYPE_DELIVER_ITEM`
  - `MEDIA_STRINGS`
  - `SETTINGS`
- Writes (via `xp_cmdshell`):
  - Lua quest script per quest (`@SN_<QuestCodeName>.lua`)
  - Text files for quest content, quest strings, NPC names, and other strings
  - `@QuestList.lua` to register all generated quests
- Logs errors to `ERRORLOG`.

Usage example:

```sql
EXEC dbo._Quest_Type_Deliver_Item;
```

---

### `dbo._Quest_Type_Kill_Monster`

Generates quest files for **Kill Monster** quests.

- Reads from:
  - `MISSION_TYPE_KILL_MONSTER`
  - `MEDIA_STRINGS`
  - `SETTINGS`
- Responsibilities:
  - Build Lua quest functions with kill objectives
  - Generate quest content and display strings
  - Respect race/job/daily flags and level limits
- Output structure mirrors the deliver-quest procedure.

Usage example:

```sql
EXEC dbo._Quest_Type_Kill_Monster;
```

---

### `dbo._Quest_Type_Gather_Item_From_Monster`

Generates quest files for **Gather Item from Monster** quests.

- Reads from:
  - `MISSION_TYPE_GATHER_ITEM_FROM_MONSTER`
  - `MEDIA_STRINGS`
  - `SETTINGS`
- Responsibilities:
  - Define mission data for collecting items
  - Optionally relate items to dropping monsters and ratios
  - Generate quest texts and menu strings

Usage example:

```sql
EXEC dbo._Quest_Type_Gather_Item_From_Monster;
```

---

## Typical Workflow

1. Insert quest definitions into one of the `MISSION_TYPE_*` tables.
2. Insert the corresponding text rows into `MEDIA_STRINGS`.
3. Ensure `SETTINGS` is correctly configured.
4. Run the matching stored procedure.
5. Copy the generated files from `EXPORT_PATH` into the Silkroad server.

If something fails, inspect the `ERRORLOG` table for details.
