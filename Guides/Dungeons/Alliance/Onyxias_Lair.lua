-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Dungeons/Alliance/Onyxia's Lair", {
	faction = "Alliance",
	author = "Lodestar Generator",
	rev = "fdc0a091",
}, [[
step
  only not Hunter not Rogue not Priest not Shaman not Mage not Warlock not Druid
  collect A Dusty Tome##179547 |goto Dire Maul - Dungeon -1,-1 |tip Loot the quest item here — it starts the quest.
  accept Nostro's Compendium##7507 |goto Dire Maul - Dungeon -1,-1
step
  only Hunter completed(7632)
  talk Stoma the Ancient##14525
  accept A Proper String##7635 |goto Felwood 48.39,22.29
step
  only completed(6502)
  kill Onyxia##10184 |goto Onyxia's Lair - Dungeon -1,-1 |raid |tip Loot the quest item here — it starts the quest.
  accept Victory for the Alliance##7495 |goto Onyxia's Lair - Dungeon -1,-1
step
  only Hunter completed(7632)
  note Stoma the Ancient has asked that you bring him a Mature Black Dragon Sinew. Should you find this sinew, return it to Stoma in Felwood.
  collect Mature Black Dragon Sinew##18705 |q 7635 |goto Onyxia's Lair - Dungeon -1,-1 |raid |tip {dropsfrom}Onyxia
step
  only not Hunter not Rogue not Priest not Shaman not Mage not Warlock not Druid
  note Return Nostro's Compendium of Dragon Slaying to the Athenaeum.
  talk Lorekeeper Lydros##14368
  turnin Nostro's Compendium##7507 |goto Dire Maul - Dungeon -1,-1
step
  only Hunter completed(7632)
  talk Stoma the Ancient##14525
  turnin A Proper String##7635 |goto Felwood 48.39,22.29
step
  only completed(6502)
  note Take the Head of Onyxia to Highlord Bolvar Fordragon in Stormwind.
  talk Highlord Bolvar Fordragon##1748
  turnin Victory for the Alliance##7495 |goto Stormwind City 80.21,38.35
step
  only not Hunter not Rogue not Priest not Shaman not Mage not Warlock not Druid
  use A Dull and Flat Elven Blade##18513 |tip The previous quest gave you this item — it starts the quest.
  accept The Forging of Quel'Serrar##7508 |goto Dire Maul - Dungeon -1,-1
step
  only completed(6502)
  talk Highlord Bolvar Fordragon##1748
  accept Celebrating Good Times##7496 |goto Stormwind City 80.21,38.35
step
  only not Hunter not Rogue not Priest not Shaman not Mage not Warlock not Druid
  note Give the Dull and Flat Elven Blade to Lorekeeper Lydros.
  talk Lorekeeper Lydros##14368
  turnin The Forging of Quel'Serrar##7508 |goto Dire Maul - Dungeon -1,-1
step
  only completed(6502)
  note Seek out Major Mattingly in the Valley of Heroes.
  talk Major Mattingly##14394
  turnin Celebrating Good Times##7496 |goto Stormwind City 67.16,85.51
step
  only not Hunter not Rogue not Priest not Shaman not Mage not Warlock not Druid
  talk Lorekeeper Lydros##14368
  accept The Forging of Quel'Serrar##7509 |goto Dire Maul - Dungeon -1,-1
step
  only completed(6502)
  talk Major Mattingly##14394
  accept The Journey Has Just Begun##7497 |goto Stormwind City 67.16,85.51
step
  only not Hunter not Rogue not Priest not Shaman not Mage not Warlock not Druid
  note You must get Onyxia to breathe fire on the Unfired Ancient Blade. Once this is done, pick up the now Heated Ancient Blade. Be warned, a Heated Ancient Blade will not remain heated forever - time is of the essence.
  collect Treated Ancient Blade##18492 |q 7509 |goto Dire Maul - Dungeon -1,-1
step
  only not Hunter not Rogue not Priest not Shaman not Mage not Warlock not Druid
  talk Lorekeeper Lydros##14368
  turnin The Forging of Quel'Serrar##7509 |goto Dire Maul - Dungeon -1,-1
step
  only completed(6502)
  talk Major Mattingly##14394
  turnin The Journey Has Just Begun##7497 |goto Stormwind City 67.16,85.51
]])
