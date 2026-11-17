-- The window's look: LibDataGrid's plain skin, or ElvUI's when ElvUI is loaded (as Huntsworn's
-- BeastMap does it): its transparent panel, its font, and its Skins module for the controls.

describe("the window's look", function()
    it("is LibDataGrid's plain one without ElvUI", function()
        local c = NewClient():login():slash("")
        assert.are.equal(LibStub("LibDataGrid-1.0").SkinMixin, c.grids[1].skin)
        assert.is_nil(c.Addon.window.frame.elvTemplate)
    end)

    it("is ElvUI's with ElvUI: the panel, the title, the close button and the grid", function()
        local c = NewClient({ elvui = true }):login():slash("")
        local window = c.Addon.window
        assert.are.equal("Transparent", window.frame.elvTemplate)
        assert.are.equal("close", window.close.elvSkinned)
        assert.are.equal(12, window.title.elvFontSize)
        local skin = c.grids[1].skin
        assert.are.equal(skin, c.filterBoxes[1].skin)
        local button, box, bar, field =
            CreateFrame("Button"), CreateFrame("EditBox"), CreateFrame("Slider"), CreateFrame("Frame")
        skin:Button(button)
        skin:EditBox(box)
        skin:ScrollBar(bar)
        skin:Field(field)
        assert.are.same({ "button", "editbox", "slider", "Default" }, {
            button.elvSkinned,
            box.elvSkinned,
            bar.elvSkinned,
            field.elvTemplate,
        })
    end)
end)
