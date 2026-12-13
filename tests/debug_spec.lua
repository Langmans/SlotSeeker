-- The log for _DebugLog (Debug.lua), on a stand-in for that addon's DLAPI.

describe("the debug log", function()
    local lines
    before_each(function()
        lines = {}
        _G.DLAPI = {
            DebugLog = function(tab, format, ...)
                lines[#lines + 1] = tab .. ": " .. format:format(...)
            end,
        }
    end)
    after_each(function()
        _G.DLAPI = nil
    end)

    it("has how many upgrades a list has, when that changes", function()
        local client = NewClient():login()
        lines = {}
        local n = #client.Addon:Upgrades()
        client.Addon:Upgrades()
        assert.are.same({ ("SlotSeeker: list~%d upgrades"):format(n) }, lines)
    end)

    it("has whether ItemDB is used, and why not", function()
        NewClient():login()
        assert.are.equal("SlotSeeker: WARN~itemdb~not installed: ItemDB", lines[1])
        lines = {}
        NewClient({ itemDB = {} }):login()
        assert.are.equal("SlotSeeker: itemdb~ItemDB used", lines[1])
        lines = {}
        NewClient({ itemDB = { minor = 1 } }):login()
        assert.are.equal("SlotSeeker: WARN~itemdb~too old or not ready: ItemDB", lines[1])
    end)

    it("keeps a | from colouring the line, a ~ from ending a flag, and a % as it is", function()
        local log = NewClient():login().Addon.Log
        lines = {}
        log("skin", "a | b ~8 100%")
        assert.are.same({ "SlotSeeker: skin~a || b ≈8 100%" }, lines)
    end)
end)
