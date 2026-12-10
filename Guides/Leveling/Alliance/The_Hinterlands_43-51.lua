-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Leveling/Alliance/The Hinterlands (43-51)", {
	faction = "Alliance",
	author = "Lodestar Generator",
	next = "Leveling/Alliance/Searing Gorge (48-50)",
	rev = "7fe1e425",
}, [[
step
  talk Fraggar Thundermantle##7884
  accept Skulk Rock Clean-up##2877 |goto The Hinterlands 14.83,44.57
step
  talk Fraggar Thundermantle##7884
  accept Troll Necklace Bounty##2880 |goto The Hinterlands 14.83,44.57
step
  ding 41
step
  note {fp}Guthrum Thunderfist
  goto The Hinterlands 11.07,46.15 |tip {vendor}
step
  only completed(1448)
  talk Brohann Caskbelly##5384
  accept To The Hinterlands##1449 |goto Stormwind City 69.45,40.4
step
  only haveq(95264)
  note Bring the news to Matthias Shaw in Stormwind.
  talk Master Mathias Shaw##332
  turnin Shaw Needs To Know##95264 |goto Stormwind City 78.31,70.74 |tip {turninat}Stormwind City
step
  only completed(1448)
  note Speak with High Thane Falstad Wildhammer at Aerie Peak in the Hinterlands.
  talk Falstad Wildhammer##5635
  turnin To The Hinterlands##1449 |goto The Hinterlands 11.81,46.76
step
  only completed(1448)
  talk Falstad Wildhammer##5635
  accept Gryphon Master Talonaxe##1450 |goto The Hinterlands 11.81,46.76
step
  talk Tove Redstone##270054
  accept Treaty Obligations##86615 |goto The Hinterlands 11.84,46.7
step
  talk Gryphon Master Talonaxe##5636
  accept Witherbark Cages##2988 |goto The Hinterlands 9.75,44.47
step
  only completed(1448)
  note Speak with Gryphon Master Talonaxe inside the Aerie Peak Aviary.
  talk Gryphon Master Talonaxe##5636
  turnin Gryphon Master Talonaxe##1450 |goto The Hinterlands 9.75,44.47
step
  only completed(1448)
  talk Gryphon Master Talonaxe##5636
  accept Rhapsody Shindigger##1451 |goto The Hinterlands 9.75,44.47
step
  only level>=45
  talk Farseer Maret Firetend##270263
  accept Repurposed Totems##86616 |goto The Hinterlands 14.4,42.6
step
  only completed(1448)
  note Seek out Rhapsody Shindigger in The Hinterlands.
  talk Rhapsody Shindigger##5634
  turnin Rhapsody Shindigger##1451 |goto The Hinterlands 26.94,48.59
step
  note Check the cages at the two Witherbark villages, then return to Gryphon Master Talonaxe.
  click Third Witherbark Cage##144068 |q 2988/3 |goto The Hinterlands 31.99,57.31
  click First Witherbark Cage##144066 |q 2988/1 |goto The Hinterlands 23.28,58.81
  click Second Witherbark Cage##144067 |q 2988 |goto The Hinterlands 23.13,58.82
step
  note Bring 5 Troll Tribal Necklaces to Fraggar Thundermantle in Aerie Peak.
  collect 5 Troll Tribal Necklace##9259 |q 2880 |goto The Hinterlands 46.28,66.93 |tip {dropsfrom}Vilebranch Axe Thrower, Witherbark Scalper, Witherbark Zealot
step
  talk Fraggar Thundermantle##7884
  turnin Troll Necklace Bounty##2880 |goto The Hinterlands 14.83,44.57
step
  talk Gryphon Master Talonaxe##5636
  turnin Witherbark Cages##2988 |goto The Hinterlands 9.75,44.47
step
  only completed(3843)
  talk Agnar Beastamer##9660
  accept Food for Baby##4297 |goto The Hinterlands 14.16,43.62
step
  talk Gryphon Master Talonaxe##5636
  accept The Altar of Zul##2989 |goto The Hinterlands 9.75,44.47
step
  note Check the top of the Altar of Zul, then return to Gryphon Master Talonaxe.
  goto The Hinterlands 48.98,68.66 |tip Search the Altar of Zul
step
  only haveq(86616)
  note Bring 12 Vilebranch Totems back to Maret Firetend.
  collect 12 Vilebranch Totem##279225 |q 86616 |goto The Hinterlands 46.74,66.3
step
  only haveq(626)
  note Solve the riddle!
  click Cortello's Treasure##2556
  turnin Cortello's Riddle##626 |goto The Hinterlands 80.79,46.82
step
  only completed(3843)
  note Bring 5 Silvermane Stalker Flanks to Agnar Beastamer in Hinterlands.
  collect 5 Silvermane Stalker Flank##11472 |q 4297 |goto The Hinterlands 68,52.86 |tip {dropsfrom}Silvermane Stalker
step
  only level>=43 hasitem(8704)
  use OOX-09/HL Distress Beacon##8704 |tip It starts the quest.
  accept Find OOX-09/HL!##485
step
  only haveq(485)
  note Take the distress beacon to Oglethorpe's homing robot at the head of the river in the Hinterlands, near Skulk Rock.
  talk Homing Robot OOX-09/HL##7806
  turnin Find OOX-09/HL!##485 |goto The Hinterlands 49.35,37.66
step
  note Kill 10 Green Sludges and 10 Jade Oozes, and then report back to Fraggar Thundermantle in Aerie Peak.
  kill Green Sludge##2655 |q 2877/1 |goto The Hinterlands 47.98,42.25
  kill Jade Ooze##2656 |q 2877 |goto The Hinterlands 56.9,42.99
step
  only completed(485) level>=43
  talk Homing Robot OOX-09/HL##7806
  accept Rescue OOX-09/HL!##836 |goto The Hinterlands 49.35,37.66
step
  only haveq(836)
  note Escort OOX-09/HL to the shoreline beyond Overlook Cliff, then report to Oglethorpe Obnoticus in Booty Bay.
  goto The Hinterlands 79.14,61.36 |tip Escort OOX-09/HL to the shoreline beyond Overlook Cliff
step
  talk Fraggar Thundermantle##7884
  turnin Skulk Rock Clean-up##2877 |goto The Hinterlands 14.83,44.57
step
  only haveq(86616)
  talk Farseer Maret Firetend##270263
  turnin Repurposed Totems##86616 |goto The Hinterlands 14.4,42.6
step
  talk Gryphon Master Talonaxe##5636
  turnin The Altar of Zul##2989 |goto The Hinterlands 9.75,44.47
step
  talk Gryphon Master Talonaxe##5636
  accept Thadius Grimshade##2990 |goto The Hinterlands 9.75,44.47
step
  only completed(3843)
  talk Agnar Beastamer##9660
  turnin Food for Baby##4297 |goto The Hinterlands 14.16,43.62
step
  only completed(3843)
  talk Agnar Beastamer##9660
  accept Becoming a Parent##4298 |goto The Hinterlands 14.16,43.62
step
  only completed(3843)
  note Speak to Agnar Beastamer in the Hinterlands.
  talk Agnar Beastamer##9660
  turnin Becoming a Parent##4298 |goto The Hinterlands 14.16,43.62
step
  only completed(2993)
  talk Gryphon Master Talonaxe##5636
  accept Saving Sharpbeak##2994 |goto The Hinterlands 9.75,44.47
step
  talk Gryphon Master Talonaxe##5636
  accept Fledgling Rescue##86620 |goto The Hinterlands 9.75,44.47
step
  note Find Ambassador Redstone's missing diplomatic satchel in Wildhammer Keep.
  collect Diplomatic Satchel##279171 |q 86615 |goto The Hinterlands 13.53,42.59
step
  talk Tove Redstone##270054
  turnin Treaty Obligations##86615 |goto The Hinterlands 11.84,46.7
step
  only completed(2993)
  note Fight to the top of Jintha'Alor, kill Vile Priestess Hexx for the key to Sharpbeak's cage, and save Sharpbeak.
  click Sharpbeak's Cage##144070 |q 2994 |goto The Hinterlands 53.38,67.11
step
  note Collect 6 Lost Gryphon Eggs for Gryphon Master Talonaxe.
  collect 6 Lost Gryphon Egg##279229 |q 86620 |goto The Hinterlands 16.98,51.27
step
  only completed(2993)
  talk Gryphon Master Talonaxe##5636
  turnin Saving Sharpbeak##2994 |goto The Hinterlands 9.75,44.47
step
  talk Gryphon Master Talonaxe##5636
  turnin Fledgling Rescue##86620 |goto The Hinterlands 9.75,44.47
step
  only haveq(1364)
  talk Watcher Mahar Ba##5385
  turnin Mazen's Behest##1364 |goto Blasted Lands 67.65,19.17 |tip {turninat}Blasted Lands
step
  note Bring Sharpbeak's Feather to Thadius Grimshade in the Blasted Lands.
  talk Thadius Grimshade##8022
  turnin Thadius Grimshade##2990 |goto Blasted Lands 66.9,19.47 |tip {turninat}Blasted Lands
step
  only haveq(1425)
  note Bring the Shipment to Nethergarde to Quartermaster Lungertz in Nethergarde Keep.
  talk Quartermaster Lungertz##5393
  turnin Deliver the Shipment##1425 |goto Blasted Lands 66.52,21.39 |tip {turninat}Blasted Lands
step
  only level>=45
  talk Historian Karnik##2916
  accept Passing the Burden##3448 |goto Ironforge 77.54,11.82
step
  only haveq(3448)
  note Speak to Tymor in Ironforge.
  talk Tymor##8507
  turnin Passing the Burden##3448 |goto Ironforge 30.96,4.83 |tip {turninat}Ironforge
step
  only level>=45
  talk Tymor##8507
  accept An Easy Pickup##3450 |goto Ironforge 30.96,4.83
step
  only haveq(3450)
  note Speak to Xiggs Fuselighter in Ironforge.
  talk Xiggs Fuselighter##8517
  turnin An Easy Pickup##3450 |goto Ironforge 70.87,94.56 |tip {turninat}Ironforge
step
  only completed(3450) level>=45
  talk Xiggs Fuselighter##8517
  accept Signal for Pickup##3451 |goto Ironforge 70.87,94.56
step
  only haveq(3451)
  note Speak to Xiggs Fuselighter and get a Standard Issue Flare Gun from him in Ironforge.
  talk Xiggs Fuselighter##8517
  turnin Signal for Pickup##3451 |goto Ironforge 70.87,94.56 |tip {turninat}Ironforge
step
  only haveq(836)
  talk Oglethorpe Obnoticus##7406
  turnin Rescue OOX-09/HL!##836 |goto Stranglethorn Vale 28.36,76.35 |tip {turninat}Stranglethorn Vale
step
  note {travel}Searing Gorge
  goto Searing Gorge 39.06,38.99
]])
