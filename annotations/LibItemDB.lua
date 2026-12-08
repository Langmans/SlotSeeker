---@meta
-- LibItemDB-1.0 (addon "ItemDB"), as far as Core\ItemDB.lua calls it.

---@class LibItemDB
---@field IsReady fun(self: LibItemDB): boolean
---@field GetPrice fun(self: LibItemDB, itemID: number, statistic?: string): number? copper from the first price source switched on in it
---@field GetItemPlaces fun(self: LibItemDB, itemID: number): LibItemDBItemPlace[]?
---@field GetNpcPlaces fun(self: LibItemDB, npcID: number): LibItemDBNpcPlaces? MINOR 51 and later
---@field RegisterCallback fun(target: table, event: string, method: string) CallbackHandler-1.0

---Where an item comes from: a drop, vendor, object or quest.
---@class LibItemDBItemPlace
---@field kind string "drop", "vendor", "object" or "quest"
---@field id number the creature's or object's ID
---@field chance? number percent
---@field condition? string "event" for a holiday drop; "Alliance", "Horde", "skill", "questDone", ...

---Where a creature stands.
---@class LibItemDBNpcPlaces
---@field name? string the client's language where ItemDB has it, else English
---@field side? string "A", "H", "AH" or ""
---@field places LibItemDBNpcPlace[]

---One zone (uiMapID with up to three points, 0 to 100) or a dungeon (instance).
---@class LibItemDBNpcPlace
---@field uiMapID? number
---@field points? { x: number, y: number }[]
---@field instance? string
