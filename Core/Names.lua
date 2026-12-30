local _, ns = ...

-- Names and spots of quests and NPCs: what the adapters know (Core\Adapters.lua: QuestieDB, then
-- ItemDB), else the addon's own data. Spots go the other way round: the data's own pins first.

---@type Addon
local Addon = ns
local L = Addon.L

---A quest's name: an adapter's (the client's language), else the data's.
---@param id number
---@return string
function Addon:QuestName(id)
    local quest = self.data.quests[id]
    local name = self.adapters:First("QuestName", id) --[[@as string?]]
    return name or (quest and quest.name) or L.UNKNOWN:format(id)
end

---An NPC's name: an adapter's (the client's language), else the data's.
---@param id number
---@return string
function Addon:NpcName(id)
    local npc = self.data.npcs[id]
    local name = self.adapters:First("NpcName", id) --[[@as string?]]
    return name or (npc and npc.name) or L.UNKNOWN:format(id)
end

---Who gives a quest: the data's giver, else an adapter's.
---@param id number
---@return number?
function Addon:QuestGiver(id)
    local quest = self.data.quests[id]
    if quest and quest.giver then return quest.giver end
    return self.adapters:First("QuestGiver", id) --[[@as number?]]
end

---Adds an NPC's spawn spots to a list of points ({ map, x, y, name }, x and y from 0 to 1): the
---data's pins, else an adapter's spots.
---@param points table[]
---@param id number
function Addon:AddNpcSpots(points, id)
    local name = self:NpcName(id)
    local npc = self.data.npcs[id]
    if npc and next(npc.pins) then
        for map, pins in pairs(npc.pins) do
            for i = 1, #pins, 2 do
                points[#points + 1] = { map, pins[i] / 100, pins[i + 1] / 100, name }
            end
        end
        return
    end
    local spots = self.adapters:First("NpcSpots", id) --[[@as number[][]?]]
    for _, spot in ipairs(spots or {}) do
        points[#points + 1] = { spot[1], spot[2], spot[3], name }
    end
end
