local _, ns = ...

-- LibItemDB-1.0 (addon "ItemDB", MIT), when installed: auction prices from whichever source the
-- player switched on in it (Auctionator, Auctioneer, TradeSkillMaster, its own scan), holiday
-- drops, and where creatures stand. Its creature places come from Classic's world, so Forever's
-- own NPCs are not there.

---@type Addon
local Addon = ns

local MIN_MINOR = 51 -- GetNpcPlaces
-- GetItemPlaces' condition on a drop that only happens during a holiday.
local EVENT = "event"
-- Callbacks after which its prices may differ: a scan ended, a price source switched on or off.
local PRICE_CALLBACKS = { "LibItemDB_ScanComplete", "LibItemDB_PriceSettingsChanged" }

local NONE = {}

-- LibItemDB when it is usable, false when it is absent, too old or not ready; nil: not asked.
-- LibAskAround calls Get for every question, so the check is made once.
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

---A creature as ItemDB has it, kept: its name and its spots. A dungeon place has no spot.
---@param lib LibItemDB
---@param id number
---@return AddonItemDBNpc?
local function Npc(lib, id)
    local known = npcs[id]
    if known == nil then
        local row = lib:GetNpcPlaces(id)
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

---@type AddonAdapter
local adapter = { key = "itemdb", name = "ItemDB" }

---LibItemDB, when it is installed, new enough and has its data loaded; the log has which.
---@return LibItemDB?
function adapter.Get()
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

---The list redraws when its prices may have changed.
---@param lib LibItemDB
---@param addon Addon
function adapter.Watch(lib, addon)
    for _, callback in ipairs(PRICE_CALLBACKS) do
        lib.RegisterCallback(addon, callback, "ScheduleRedraw")
    end
end

---From the first price source the player switched on in ItemDB, in copper.
---@param lib LibItemDB
---@param itemID number
---@return number?
function adapter.AuctionPrice(lib, itemID)
    return lib:GetPrice(itemID)
end

---The chance (percent) of an item's drop that only happens during a holiday; nil for none.
---@param lib LibItemDB
---@param itemID number
---@return number?
function adapter.HolidayDrop(lib, itemID)
    local known = holidays[itemID]
    if known == nil then
        known = false
        ---@type LibItemDBItemPlace[]
        local places = lib:GetItemPlaces(itemID) or NONE
        for _, place in ipairs(places) do
            if place.condition == EVENT then known = place.chance or 0 end
        end
        holidays[itemID] = known
    end
    return known or nil
end

---In the client's language where ItemDB has it, else English.
---@param lib LibItemDB
---@param id number
---@return string?
function adapter.NpcName(lib, id)
    local npc = Npc(lib, id)
    return npc and npc.name
end

---@param lib LibItemDB
---@param id number
---@return number[][]?
function adapter.NpcSpots(lib, id)
    local npc = Npc(lib, id)
    if npc and #npc.spots > 0 then return npc.spots end
    return nil
end

Addon.adapters:Add(adapter)
