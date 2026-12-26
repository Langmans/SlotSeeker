# Changelog

## Unreleased

- A list of every bag bigger than the one it would replace that you can get on WoW: Forever, with
  its easiest source (in your bags, vendor, quest, craft, auction house, drop), how far out of
  reach it is for your level, the vendor and auction house price and the price per slot gained.
- Quests and drops ranked by their level against yours: too hard ones sink lower, not out.
- The four bag slots, the reagent slot, a hunter's quiver or ammo pouch and a warlock's soul bag,
  each compared with its own baseline.
- Filter and sort the list (LibDataGrid); a row click routes to the nearest vendor or quest giver
  (LibGoThere), Shift-click links the bag. The options say through which route addon.
- A tooltip line under every bag: how many slots it gains.
- Auction house prices from Auctionator when it is installed.
- "Too expensive": a vendor or auction house price above your gold sinks below what you can buy
  now (option "Count my gold", on by default); the list follows your gold and an auction house
  scan.
- Bag icons, the bag's own tooltip over its row, names that arrive later, and ElvUI's look.
- With Questie: quest and NPC names in the client's language, and quest givers and spawn spots
  from its QuestieDB where the data has none.
- With ItemDB: auction prices from the source you picked in it (Auctionator, Auctioneer,
  TradeSkillMaster or its own scan), refreshed when its scan ends; holiday drops such as the
  Pumpkin Bag marked as such and sunk to "Too hard"; NPC names and spots where the data and
  QuestieDB have none.
- With _DebugLog installed, a tab under `/dl` with the number of upgrades and whether ItemDB is used.
