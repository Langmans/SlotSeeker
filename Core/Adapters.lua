local _, ns = ...

-- The addons SlotSeeker asks about a bag, a quest or an NPC, each behind an adapter in Adapters\
-- (AddonAdapter): QuestieDB, ItemDB, Auctionator, asked in that order, the first answer counting.
-- The rest of the addon asks the list, never one of them. LibAskAround-1.0 does the asking: one that
-- breaks costs only its own answer, which goes to the log once per question.

---@type Addon
local Addon = ns

Addon.adapters = LibStub("LibAskAround-1.0"):New({
    ---@param adapter LibAskAroundAdapter
    ---@param question string
    ---@param message string
    onError = function(adapter, question, message)
        Addon.Log("adapters", adapter.name .. " " .. question, message)
    end,
}) --[[@as LibAskAroundList]]

---Lets every adapter that can tell when its answers change say so with a redraw. Called from
---OnEnable.
function Addon:WatchAdapters()
    for _, adapter in ipairs(self.adapters.list) do
        self.adapters:Call(adapter, "Watch", self)
    end
end
