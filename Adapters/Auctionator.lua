local _, ns = ...

-- Auctionator's public API: the prices of its last scan. Asked after ItemDB, which can take its
-- prices too, from whichever source the player switched on there.

---@type Addon
local Addon = ns

Addon.adapters:Add({
    key = "auctionator",
    name = "Auctionator",
    ---@return AuctionatorApiV1?
    Get = function()
        return Auctionator and Auctionator.API and Auctionator.API.v1
    end,
    ---@param api AuctionatorApiV1
    ---@param itemID number
    ---@return number?
    AuctionPrice = function(api, itemID)
        return api.GetAuctionPriceByItemID(Addon.NAME, itemID)
    end,
} --[[@as AddonAdapter]])
