-- The options: a page in Settings > AddOns and its own window, and the slash command's list.

describe("the options", function()
    it("are a page named after the addon", function()
        local c = NewClient():login()
        assert.are.same({ c.Addon.NAME }, c.pageNames)
    end)

    it("switch the tooltip line and open the list", function()
        local c = NewClient():login()
        local options = c.Addon:OptionsTable()
        local tooltip = options.args.tooltip
        assert.is_true(tooltip.get())
        tooltip.set(nil, false)
        assert.is_false(c.Addon.db.profile.tooltip)
        options.args.open.func()
        assert.is_true(c.Addon.window.frame:IsShown())
        local gold = options.args.countGold
        assert.is_true(gold.get())
        gold.set(nil, false)
        assert.is_false(c.Addon.db.profile.countGold)
        for _, key in ipairs({ "expensiveGold", "tooExpensiveGold" }) do
            local slider = options.args[key]
            assert.are.equal("range", slider.type)
            assert.are.equal(0, slider.get())
            slider.set(nil, 12)
            assert.are.equal(12, c.Addon.db.profile[key])
            assert.is_true(slider.disabled(), "greyed while gold is left out")
        end
    end)

    it("let the player choose which route addon shows the way", function()
        local c = NewClient():login()
        local GoThere = LibStub("LibGoThere-1.0")
        local route = c.Addon:OptionsTable().args.route
        assert.are.equal("auto", route.get())
        route.set({}, "pinlink")
        assert.are.equal("pinlink", c.Addon.db.profile.route)
        assert.are.equal("pinlink", GoThere:Preferred(c.Addon.NAME))
    end)

    it("open in their own window with the options or config command", function()
        local c = NewClient():login()
        c:slash("options")
        local dialog = LibStub("AceConfigDialog-3.0")
        assert.is_table(dialog.OpenFrames[c.Addon.NAME])
        dialog:Close(c.Addon.NAME)
        c:nextFrame()
        c:slash("config")
        assert.is_table(dialog.OpenFrames[c.Addon.NAME])
    end)

    it("are listed by an unknown command", function()
        local c = NewClient():login()
        c:slash("what")
        assert.is_true(c:printedContains("/seek toggle - show or hide the list"))
        assert.is_true(c:printedContains("/seek options - open the options"))
        c:slash("toggle")
        assert.is_true(c.Addon.window.frame:IsShown())
    end)
end)
