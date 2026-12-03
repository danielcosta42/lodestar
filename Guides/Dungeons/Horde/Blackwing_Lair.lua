-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Dungeons/Horde/Blackwing Lair", {
	faction = "Horde",
	author = "Lodestar Generator",
	rev = "de7eecdd",
}, [[
step
  kill Nefarian##11583 |goto Blackwing Lair - Dungeon -1,-1 |raid |tip Loot the quest item here — it starts the quest.
  accept The Lord of Blackrock##7783 |goto Blackwing Lair - Dungeon -1,-1
step
  note Return the Head of Nefarian to Thrall in Orgrimmar.
  talk Thrall##4949
  turnin The Lord of Blackrock##7783 |goto Orgrimmar 31.73,37.82
step
  talk Thrall##4949
  accept The Lord of Blackrock##7784 |goto Orgrimmar 31.73,37.82
step
  note Speak with High Overlord Saurfang in Orgrimmar. He stands waiting for you in the Valley of Strength.
  talk High Overlord Saurfang##14720
  turnin The Lord of Blackrock##7784 |goto Orgrimmar 50.95,75.7
]])
