local _, ns = ...

-- QuestieDB, when installed: quest and NPC names in the client's language, quest givers and spawn
-- spots. QuestieDB (GPL) is only read at run time through its public API, LibQuestieDB, never
-- copied into the data. One with another contract is not asked.

---@type Addon
local Addon = ns

local CONTRACT = 4 -- LibQuestieDB's contract version this file is written against
-- QuestieDB's ZoneDB keeps its AreaID -> uiMapID tables as Lua text; the override goes last.
local ZONE_TABLES = { "areaIdToUiMapId", "areaIdToUiMapIdOverride" }

local NONE = {}

-- LibQuestieDB when it speaks the contract, false when it is absent or does not; nil: not asked.
-- LibAskAround calls Get for every question, so the check is made once.
---@type LibQuestieDB|false|nil
local questie
-- AreaID -> uiMapID, read from QuestieDB once.
---@type table<number, number>?
local maps

---Whether this LibQuestieDB speaks the contract.
---@param lib LibQuestieDB
---@return boolean
local function Speaks(lib)
    return lib.RequireContract(CONTRACT)
end

---The uiMapID of an AreaID, from QuestieDB's zone table; nil for none (an instance, or no table).
---@param lib LibQuestieDB
---@param area number
---@return number?
local function MapOf(lib, area)
    if not maps then
        maps = {}
        local zone = lib.Support.Get("ZoneDB")
        ---@type table<string, string|table>
        local tables = zone and zone["private"] or NONE
        for _, key in ipairs(ZONE_TABLES) do
            local source = tables[key]
            local chunk = type(source) == "string" and loadstring(source)
            if chunk then
                local loaded = chunk() --[[@as table<number, number>]]
                for area, uiMap in pairs(loaded) do
                    maps[area] = uiMap
                end
            end
        end
    end
    local uiMap = maps[area]
    if uiMap and uiMap ~= 0 then return uiMap end
    return nil
end

---@type AddonAdapter
local adapter = { key = "questie", name = "QuestieDB" }

---LibQuestieDB, when it is installed and speaks the contract.
---@return LibQuestieDB?
function adapter.Get()
    if questie == nil then
        local lib = rawget(_G, "LibQuestieDB") --[[@as LibQuestieDB?]]
        questie = false
        if lib then
            local ok, speaks = pcall(Speaks, lib)
            if ok and speaks then questie = lib end
        end
    end
    return questie or nil
end

---@param lib LibQuestieDB
---@param id number
---@return string?
function adapter.QuestName(lib, id)
    return lib.Quest.name(id)
end

---Its first NPC starter.
---@param lib LibQuestieDB
---@param id number
---@return number?
function adapter.QuestGiver(lib, id)
    local startedBy = lib.Quest.startedBy(id)
    local npcs = startedBy and startedBy[1]
    return npcs and npcs[1]
end

---@param lib LibQuestieDB
---@param id number
---@return string?
function adapter.NpcName(lib, id)
    return lib.Npc.name(id)
end

---Its spawns on the map of their zone ({ map, x, y }, x and y from 0 to 1). Spots it marks unknown
---(-1, -1) and zones without a map are left out; nil when none is left.
---@param lib LibQuestieDB
---@param id number
---@return number[][]?
function adapter.NpcSpots(lib, id)
    ---@type number[][]
    local spots = {}
    for area, spawns in pairs(lib.Npc.spawns(id) or NONE) do
        local map = MapOf(lib, area)
        for _, spot in ipairs(map and spawns or NONE) do
            if spot[1] >= 0 then spots[#spots + 1] = { map, spot[1] / 100, spot[2] / 100 } end
        end
    end
    if #spots > 0 then return spots end
    return nil
end

Addon.adapters:Add(adapter)
