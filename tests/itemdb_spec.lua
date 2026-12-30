-- LibItemDB-1.0 (addon ItemDB), when installed: auction prices from the source the player picked in
-- it, holiday drops, and where creatures stand where neither the data nor QuestieDB has spots.
-- Read at run time; without it, or with one too old or failing, the rest stands.

---ItemDB's view of the fixture: prices, item places, creature places.
---@return table
local function itemDB()
    return {
        prices = { [ITEMS.knapsack] = 50000 },
        items = {
            [ITEMS.pouch] = { { kind = "drop", id = 10508, chance = 0.01, condition = "event" } },
            [ITEMS.knapsack] = { { kind = "drop", id = 10717, chance = 0.03 } },
        },
        npcs = {
            [NPCS.gelihast] = {
                name = "Gélihast",
                side = "",
                places = {
                    { uiMapID = MAPS.durotar, points = { { x = 50, y = 40 } } },
                    { instance = "Blackfathom Deeps" },
                },
            },
        },
    }
end

---A logged-in client, the window shown.
local function shown(opts, setup)
    local c = NewClient(opts)
    if setup then setup(c) end
    return c:login():slash("")
end

local function gridRow(c, item)
    for _, r in ipairs(c.grids[1].rows) do
        if r.item == item then return r end
    end
end

---The murloc bag as a drop only (no auction house), so its row routes to the creature.
local function dropOnly(c)
    c.Addon.data.bags[ITEMS.murloc].bop = true
    c:fire("BAG_UPDATE_DELAYED")
end

describe("ItemDB", function()
    it("prices the auction column from the source the player picked in it, before Auctionator", function()
        local c = shown({ itemDB = itemDB(), auction = { [ITEMS.knapsack] = 1, [ITEMS.pouch] = 700 } })
        assert.are.equal(50000, gridRow(c, ITEMS.knapsack).auction)
        assert.are.equal(700, gridRow(c, ITEMS.pouch).auction, "no ItemDB price: Auctionator's")
    end)

    it("redraws when it finishes a scan or the player changes its price sources", function()
        local db = itemDB()
        local c = shown({ itemDB = db })
        db.prices[ITEMS.knapsack] = 40000
        c:itemDBFire("LibItemDB_ScanComplete", "full"):advance(0.2)
        assert.are.equal(40000, gridRow(c, ITEMS.knapsack).auction)
        db.prices[ITEMS.knapsack] = 30000
        c:itemDBFire("LibItemDB_PriceSettingsChanged", "useTSM", true):advance(0.2)
        assert.are.equal(30000, gridRow(c, ITEMS.knapsack).auction)
    end)

    it("marks a holiday drop, which sinks to Too hard whatever its level", function()
        local c = shown({ itemDB = itemDB() })
        c.Addon.data.bags[ITEMS.pouch].bop = true
        c.Addon.data.bags[ITEMS.knapsack].bop = true
        c:fire("BAG_UPDATE_DELAYED")
        local pouch = gridRow(c, ITEMS.pouch)
        assert.are.equal("Holiday drop (0.01%)", pouch.where)
        assert.are.equal(c.Addon.tiers.tooHard, pouch.tier)
        assert.is_nil(pouch.level)
        assert.are.equal("World drop (level 40)", gridRow(c, ITEMS.knapsack).where, "a drop without an event")
    end)

    it("places and names creatures neither the data nor QuestieDB has spots for", function()
        local c = shown({ itemDB = itemDB() })
        dropOnly(c)
        assert.are.equal("Gélihast (level 25)", gridRow(c, ITEMS.murloc).where)
        c.grids[1]:OnRowClick(gridRow(c, ITEMS.murloc), "LeftButton")
        assert.are.same({ { MAPS.durotar, 0.5, 0.4, "Gélihast" } }, c.routes[1].points)
    end)

    it("has no spot for a creature it only knows in a dungeon, but still its name", function()
        local db = itemDB()
        db.npcs[NPCS.gelihast].places = { { instance = "Blackfathom Deeps" } }
        local c = shown({ itemDB = db })
        dropOnly(c)
        assert.are.equal("Gélihast (level 25)", gridRow(c, ITEMS.murloc).where)
        c.grids[1]:OnRowClick(gridRow(c, ITEMS.murloc), "LeftButton")
        assert.are.equal(0, #c.routes)
    end)

    it("comes after QuestieDB, for names and spots", function()
        local questie = {
            quests = {},
            npcs = { [NPCS.gelihast] = { name = "Gelihast (Questie)", spawns = { [14] = { { 20, 30 } } } } },
            maps = { [14] = MAPS.durotar },
        }
        local c = shown({ itemDB = itemDB(), questie = questie })
        dropOnly(c)
        assert.are.equal("Gelihast (Questie) (level 25)", gridRow(c, ITEMS.murloc).where)
        c.grids[1]:OnRowClick(gridRow(c, ITEMS.murloc), "LeftButton")
        assert.are.same({ { MAPS.durotar, 0.2, 0.3, "Gelihast (Questie)" } }, c.routes[1].points)
    end)

    it("keeps the data's own spots and names a creature it does not know by the data", function()
        local db = itemDB()
        db.npcs[NPCS.gelihast] = nil
        local c = shown({ itemDB = db })
        dropOnly(c)
        assert.are.equal("Gelihast (level 25)", gridRow(c, ITEMS.murloc).where)
        c.grids[1]:OnRowClick(gridRow(c, ITEMS.satchel), "LeftButton")
        assert.are.same({ { MAPS.elwynn, 0.425, 0.67, "Brog Hamfist" } }, c.routes[1].points)
    end)

    for _, case in ipairs({
        { "older than MINOR 51", { minor = 50 } },
        { "not ready", { ready = false } },
        { "failing", { broken = true } },
    }) do
        it("is left alone when " .. case[1], function()
            local db = itemDB()
            for k, v in pairs(case[2]) do
                db[k] = v
            end
            local c = shown({ itemDB = db, auction = { [ITEMS.knapsack] = 1 } })
            assert.are.equal(1, gridRow(c, ITEMS.knapsack).auction)
            dropOnly(c)
            assert.are.equal("Gelihast (level 25)", gridRow(c, ITEMS.murloc).where)
            c.grids[1]:OnRowClick(gridRow(c, ITEMS.murloc), "LeftButton")
            assert.are.equal(0, #c.routes)
        end)
    end
end)
