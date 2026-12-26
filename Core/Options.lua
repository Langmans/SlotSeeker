local _, ns = ...

-- The options: one AceConfig page, in Settings > AddOns and in its own window (/seek options).

---@type Addon
local Addon = ns
local L = Addon.L

local MAX_GOLD = 1000 -- the sliders' top, in gold

---A gold limit slider over a profile field, greyed while gold is left out; the list follows it.
---@param self Addon
---@param key "expensiveGold"|"tooExpensiveGold"
---@param name string
---@param desc string
---@param order number
---@return table
local function GoldSlider(self, key, name, desc, order)
    local profile = self.db.profile
    return {
        type = "range",
        name = name,
        desc = desc,
        order = order,
        min = 0,
        softMax = 100,
        max = MAX_GOLD,
        step = 1,
        width = "double",
        disabled = function()
            return not profile.countGold
        end,
        ---@return number
        get = function()
            return profile[key] --[[@as number]]
        end,
        ---@param _ table AceConfig's info
        ---@param value number
        set = function(_, value)
            profile[key] = value
            self:UpdateWindow()
        end,
    }
end

---The options table, asked for each time the page draws.
---@return table
function Addon:OptionsTable()
    local profile = self.db.profile
    local GoThere = LibStub("LibGoThere-1.0") --[[@as LibGoThere]]
    local route = GoThere:Option(self.NAME, function(id)
        profile.route = id
    end)
    route.order, route.width = 5, "double"
    local options = {
        type = "group",
        name = self.NAME,
        args = {
            tooltip = {
                type = "toggle",
                name = L.OPTION_TOOLTIP,
                desc = L.OPTION_TOOLTIP_DESC,
                width = "full",
                order = 1,
                get = function()
                    return profile.tooltip
                end,
                ---@param _ table AceConfig's info
                ---@param value boolean
                set = function(_, value)
                    profile.tooltip = value
                end,
            },
            countGold = {
                type = "toggle",
                name = L.OPTION_GOLD,
                desc = L.OPTION_GOLD_DESC,
                width = "full",
                order = 2,
                get = function()
                    return profile.countGold
                end,
                ---@param _ table AceConfig's info
                ---@param value boolean
                set = function(_, value)
                    profile.countGold = value
                    self:UpdateWindow()
                end,
            },
            expensiveGold = GoldSlider(self, "expensiveGold", L.OPTION_EXPENSIVE, L.OPTION_EXPENSIVE_DESC, 3),
            tooExpensiveGold = GoldSlider(
                self,
                "tooExpensiveGold",
                L.OPTION_TOO_EXPENSIVE,
                L.OPTION_TOO_EXPENSIVE_DESC,
                4
            ),
            route = route,
            open = {
                type = "execute",
                name = L.OPTION_OPEN,
                order = 6,
                func = function()
                    self:ShowWindow()
                end,
            },
        },
    }
    if self.DevOptions then options.args.dev = self:DevOptions() end
    return options
end

function Addon:SetupOptions()
    LibStub("AceConfig-3.0"):RegisterOptionsTable(self.NAME, function()
        return self:OptionsTable()
    end)
    local dialog = LibStub("AceConfigDialog-3.0")
    dialog:SetDefaultSize(self.NAME, 480, 280)
    dialog:AddToBlizOptions(self.NAME, self.NAME)
end

---Opens the options in their own window.
function Addon:OpenOptions()
    LibStub("AceConfigDialog-3.0"):Open(self.NAME)
end
