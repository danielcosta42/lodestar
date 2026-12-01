-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Dungeons/Horde/The Drowned City", {
	faction = "Horde",
	author = "Lodestar Generator",
	rev = "321c7fb1",
}, [[
step
  talk Kin'weelay##2519
  accept The Vile Reef##629 |goto Stranglethorn Vale 32.27,27.71
step
  talk Mazu'kon##264074
  accept Ancient Gurubashi Idol##96774 |goto Mulgore 32.5,20.66
step
  talk Krazek##773
  accept Shady Saltseers##95789 |goto Stranglethorn Vale 26.95,77.21
step
  talk Krazek##773
  accept The Saltseer Captain##95791 |goto Stranglethorn Vale 26.95,77.21
step
  note Bring a Tablet Shard to Kin'weelay at the Grom'gol Base Camp.
  collect Tablet Shard##4094 |q 629 |goto Stranglethorn Vale 24.82,23.03 |tip {dropsfrom}Gri'lek the Wanderer
step
  note Recover an Ancient Gurubashi Idol from the Drowned City.
  collect Ancient Gurubashi Idol##276894 |q 96774 |goto The Drowned City - Dungeon -1,-1 |elite |tip {dropsfrom}Deathless Marrow
step
  note Collect 10 Voodoo Infused Artifacts from Saltseer pirates in the Drowned City.
  collect 10 Voodoo-Infused Artifact##270333 |q 95789 |goto The Drowned City - Dungeon -1,-1 |elite |tip {dropsfrom}Saltseer Murderer, Saltseer Cultist, Saltseer Manhunter
step
  note Slay 3 Saltseer Coroners and Captain Dreadrise in the Drowned City.
  kill Captain Dreadrise##260042 |q 95791 |goto The Drowned City - Dungeon -1,-1 |elite
step
  talk Kin'weelay##2519
  turnin The Vile Reef##629 |goto Stranglethorn Vale 32.27,27.71
step
  talk Mazu'kon##264074
  turnin Ancient Gurubashi Idol##96774 |goto Mulgore 32.5,20.66
step
  talk Krazek##773
  turnin Shady Saltseers##95789 |goto Stranglethorn Vale 26.95,77.21
step
  talk Krazek##773
  turnin The Saltseer Captain##95791 |goto Stranglethorn Vale 26.95,77.21
step
  talk Kin'weelay##2519
  accept The Gurubashi Legends of Old##95748 |goto Stranglethorn Vale 32.27,27.71
step
  note Use the hide and charcoal to create a rubbing of the Third Troll Legend tablet.
  collect The Third Troll Legend##2007 |q 95748 |goto Stranglethorn Vale 22.95,12.02 |tip {dropsfrom}Fall of Gurubashi
step
  talk Kin'weelay##2519
  turnin The Gurubashi Legends of Old##95748 |goto Stranglethorn Vale 32.27,27.71
step
  talk Commander Aggro'gosh##2464
  accept Enemies in the Water##95773 |goto Stranglethorn Vale 32.17,28.9
step
  talk Kin'weelay##2519
  accept Locating the Lost City##95770 |goto Stranglethorn Vale 32.27,27.71
step
  note Gather 10 Brinescale Tridents from Brinescale Skirmishers.
  collect 10 Brinescale Trident##270305 |q 95773 |goto Stranglethorn Vale 23.41,26.55 |tip {dropsfrom}Brinescale Skirmisher
step
  note Explore the Vile Reef and find the cavern entrance.
  goto Stranglethorn Vale 22.4,27.17 |tip Find the Drowned City Entrance
step
  talk Commander Aggro'gosh##2464
  turnin Enemies in the Water##95773 |goto Stranglethorn Vale 32.17,28.9
step
  talk Kin'weelay##2519
  turnin Locating the Lost City##95770 |goto Stranglethorn Vale 32.27,27.71
step
  talk Commander Aggro'gosh##2464
  accept The Only Good Brinescale...##95776 |goto Stranglethorn Vale 32.17,28.9
step
  talk Kin'weelay##2519
  accept The Drowned City##95775 |goto Stranglethorn Vale 32.27,27.71
step
  note Slay Var'Taka in the Drowned City.
  kill Var'Taka##258924 |q 95776 |goto The Drowned City - Dungeon -1,-1 |elite
step
  note Use the hide and charcoal to create rubbings of the tablets found in the Drowned City.
  collect The First Tablet of I'lalai##270308 |q 95775 |goto The Drowned City - Dungeon -1,-1
step
  talk Commander Aggro'gosh##2464
  turnin The Only Good Brinescale...##95776 |goto Stranglethorn Vale 32.17,28.9
step
  talk Kin'weelay##2519
  turnin The Drowned City##95775 |goto Stranglethorn Vale 32.27,27.71
step
  talk Kin'weelay##2519
  accept A Tale Spun Around the Fire##96078 |goto Stranglethorn Vale 32.27,27.71
step
  note Take the tablet etchings to Master Gadrin in Sen'jin Village in Durotar.
  talk Master Gadrin##3188
  turnin A Tale Spun Around the Fire##96078 |goto Durotar 55.95,74.72
]])
