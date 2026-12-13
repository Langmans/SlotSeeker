local _, ns = ...

-- LibItemDB-1.0 (addon "ItemDB", MIT), when installed: auction prices from whichever source the
-- player switched on in it (Auctionator, Auctioneer, TradeSkillMaster, its own scan), holiday
-- drops, and where creatures stand. Its creature places come from Classic's world, so Forever's
-- own NPCs are not there. Every read goes through pcall: a failing ItemDB leaves the rest.

---@type Addon
local Addon = ns

local MIN_MINOR = 51 -- GetNpcPlaces
-- GetItemPlaces' condition on a drop that only happens during a holiday.
local EVENT = "event"
-- Callbacks after which its prices may differ: a scan ended, a price source switched on or off.
local PRICE_CALLBACKS = { "LibItemDB_ScanComplete", "LibItemDB_PriceSettingsChanged" }

-- LibItemDB when it is usable, false when it is absent, too old or not ready; nil: not asked.
---@type LibItemDB|false|nil
local itemDB
-- What it said per ID, kept: its data does not change, and every read builds fresh tables.
-- false: nothing.
---@type table<number, AddonItemDBNpc|false>
local npcs = {}
---@type table<number, number|false>
local holidays = {}

---Whether this LibItemDB is new enough and has its data loaded.
---@param lib LibItemDB
---@param minor number
---@return boolean
local function Usable(lib, minor)
    return minor >= MIN_MINOR and lib:IsReady()
end

---LibItemDB, when it is installed, new enough and has its data loaded; the log has which.
---@return LibItemDB?
local function ItemDB()
    if itemDB == nil then
        ---@type LibItemDB?, number
        local lib, minor = LibStub("LibItemDB-1.0", true)
        itemDB = false
        if lib then
            local ok, usable = pcall(Usable, lib, minor)
            if ok and usable then itemDB = lib end
        end
        if itemDB then
            Addon.Log("itemdb", "ItemDB used")
        else
            Addon.Log("itemdb", "ItemDB", lib and "too old or not ready" or "not installed")
        end
    end
    return itemDB or nil
end

---What ItemDB has for an ID; nil without ItemDB, or when its read fails.
---@generic T
---@param read fun(lib: LibItemDB, id: number): T
---@param id number
---@return T?
local function Ask(read, id)
    local lib = ItemDB()
    if not lib then return nil end
    local ok, value = pcall(read, lib, id)
    if ok then return value end
    return nil
end

---@param lib LibItemDB
---@param id number
---@return number?
local function Price(lib, id)
    return lib:GetPrice(id)
end

---@param lib LibItemDB
---@param id number
---@return LibItemDBItemPlace[]?
local function ItemPlaces(lib, id)
    return lib:GetItemPlaces(id)
end

---@param lib LibItemDB
---@param id number
---@return LibItemDBNpcPlaces?
local function NpcPlaces(lib, id)
    return lib:GetNpcPlaces(id)
end

local NONE = {}

---The list redraws when ItemDB's prices may have changed. Called from OnEnable.
function Addon:WatchItemDB()
    local lib = ItemDB()
    if not lib then return end
    for _, callback in ipairs(PRICE_CALLBACKS) do
        lib.RegisterCallback(self, callback, "ScheduleRedraw")
    end
end

---An item's price from the first price source the player switched on in ItemDB, in copper.
---@param itemID number
---@return number?
function Addon.ItemDBPrice(itemID)
    return Ask(Price, itemID) --[[@as number?]]
end

---The chance (percent) of an item's drop that only happens during a holiday; nil for none.
---@param itemID number
---@return number?
function Addon.HolidayDrop(itemID)
    local known = holidays[itemID]
    if known == nil then
        known = false
        local places = Ask(ItemPlaces, itemID) --[[@as LibItemDBItemPlace[]?]]
        for _, place in ipairs(places or NONE) do
            if place.condition == EVENT then known = place.chance or 0 end
        end
        holidays[itemID] = known
    end
    return known or nil
end

---A creature as ItemDB has it: its name (the client's language where ItemDB has it) and its spots
---({ map, x, y }, x and y from 0 to 1). A dungeon place has no spot. Nil when ItemDB has nothing.
---@param id number
---@return AddonItemDBNpc?
function Addon.ItemDBNpc(id)
    local known = npcs[id]
    if known == nil then
        local row = Ask(NpcPlaces, id) --[[@as LibItemDBNpcPlaces?]]
        known = false
        if row then
            known = { name = row.name, spots = {} }
            for _, place in ipairs(row.places) do
                for _, point in ipairs(place.uiMapID and place.points or NONE) do
                    known.spots[#known.spots + 1] = { place.uiMapID, point.x / 100, point.y / 100 }
                end
            end
        end
        npcs[id] = known
    end
    return known or nil
end
