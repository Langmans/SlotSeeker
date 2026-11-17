local _, ns = ...

-- The window's look, as a LibDataGrid skin, so one skin styles the window itself (its panel, title
-- and close button) and the filter box and grid in it. LibDataGrid's plain one, or ElvUI's when
-- ElvUI is loaded, as Huntsworn's BeastMap does it: ElvUI's Toolkit on the frames (SetTemplate,
-- FontTemplate) and its Skins module for the controls. ElvUI is in the OptionalDeps, so its
-- Toolkit has run by the time the window is made.

---@type Addon
local Addon = ns
local DG = LibStub("LibDataGrid-1.0") --[[@as LibDataGrid]]

local FONT_SIZE = 12

---ElvUI's skin over LibDataGrid's plain one.
---@param E ElvUIEngine
---@return LibDataGridSkinMixin
local function ElvUISkin(E)
    local S = E:GetModule("Skins")
    ---@type LibDataGridSkinMixin
    local skin = CreateFromMixins(DG.SkinMixin)
    ---@param frame Frame
    function skin:Backdrop(frame)
        (frame --[[@as ElvUIFrame]]):SetTemplate("Transparent")
    end
    ---@param frame Frame
    function skin:Field(frame)
        (frame --[[@as ElvUIFrame]]):SetTemplate("Default")
    end
    ---@param text FontString
    function skin:Font(text)
        (text --[[@as ElvUIFontString]]):FontTemplate(nil, FONT_SIZE)
    end
    -- A control ElvUI's Skins module has no handler for keeps LibDataGrid's plain look.
    ---@param button Button
    function skin:Button(button)
        if S and S.HandleButton then S:HandleButton(button) end
    end
    ---@param box EditBox
    function skin:EditBox(box)
        if S and S.HandleEditBox then S:HandleEditBox(box) end
    end
    ---@param bar Slider
    function skin:ScrollBar(bar)
        if S and S.HandleSliderFrame then S:HandleSliderFrame(bar) end
    end
    ---@param button Button
    function skin:CloseButton(button)
        if S and S.HandleCloseButton then S:HandleCloseButton(button) end
    end
    return skin
end

---The window's skin: ElvUI's when it is loaded, else LibDataGrid's plain one.
---@return LibDataGridSkinMixin
function Addon:Skin()
    local elvui = rawget(_G, "ElvUI") --[[@as ElvUIEngine[]? ]]
    if type(elvui) == "table" then return ElvUISkin(elvui[1]) end
    return DG.SkinMixin
end
