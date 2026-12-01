-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Dungeons/Horde/Krol'dok Stronghold", {
	faction = "Horde",
	author = "Lodestar Generator",
	rev = "47b5c002",
}, [[
step
  talk Krom'rosh##256418
  accept A Message in Blood##93786 |goto Riverglades 59.39,45.63
step
  talk Krom'rosh##256418
  accept Food for the Taking##93787 |goto Riverglades 59.39,45.63
step
  kill Tunk##259256 |goto Krol'dok Stronghold - Dungeon -1,-1 |elite |tip Loot the quest item here — it starts the quest.
  accept Krol'dok Moulding##94973 |goto Krol'dok Stronghold - Dungeon -1,-1
step
  note Slay 12 Meadowsbrook Farmhands, then return to Krom'rosh with news of your success.
  kill Meadowsbrook Farmhand##256383 |q 93786 |goto Riverglades 45.55,81.32
step
  note Steal 6 Feed Satchels from the Alliance farm in Meadowsbrook then return to Krom'rosh.
  collect 6 Feed Satchel##262640 |q 93787 |goto Riverglades 46.25,82.15
step
  talk Krom'rosh##256418
  turnin A Message in Blood##93786 |goto Riverglades 59.39,45.63
step
  talk Krom'rosh##256418
  turnin Food for the Taking##93787 |goto Riverglades 59.39,45.63
step
  note Find someone in Rog'mar who may know about the mould.
  talk Kreza Darkthorn##256657
  turnin Krol'dok Moulding##94973 |goto Riverglades 59.92,45.97
step
  talk Krom'rosh##256418
  accept Show Them How It's Done##94483 |goto Riverglades 59.39,45.63
step
  talk Kreza Darkthorn##256657
  accept Key Ingredients##94974 |goto Riverglades 59.92,45.97
step
  note Slay 8 Farholde Priests and 12 Farholde Scouts south of the river.
  kill Farholde Priest##270667 |q 94483/1 |goto Riverglades 47.8,66.53
  kill Farholde Scout##257926 |q 94483 |goto Riverglades 48.22,67.24
step
  note Bring 4 Thick Leather and 12 Iron Bar to Kreza Darkthorn.
  talk Lhara##14846
  collect 4 Thick Leather##4304 |q 94974/1 |goto Elwynn Forest 41.2,69.9
  collect 12 Iron Bar##3575 |q 94974 |tip Crafted or bought.
step
  talk Krom'rosh##256418
  turnin Show Them How It's Done##94483 |goto Riverglades 59.39,45.63
step
  talk Kreza Darkthorn##256657
  turnin Key Ingredients##94974 |goto Riverglades 59.92,45.97
step
  talk Tran'gul##256710
  accept Encroaching Twilight##94672 |goto Riverglades 59.51,43.96
step
  talk Tran'gul##256710
  accept Twilight Missives##94680 |goto Riverglades 59.51,43.96
step
  note Defeat 8 Twilight Raiders and 8 Twilight Neophytes within Sunnyglade for Tran'gul in Rog'mar.
  kill Twilight Raider##256952 |q 94672/1 |goto Riverglades 49.21,48.78
  kill Twilight Neophyte##256798 |q 94672/3 |goto Riverglades 47.83,47.48
  kill Twilight Shadowmancer##254560 |q 94672 |goto Riverglades 46.75,47.66
step
  note Retrieve 3 Twilight Missives from Twilight Shadowmancers in Sunnyglade for Tran'gul in Rog'mar.
  collect 3 Twilight Missive##265745 |q 94680 |goto Riverglades 46.75,47.66 |tip {dropsfrom}Twilight Shadowmancer
step
  talk Tran'gul##256710
  turnin Encroaching Twilight##94672 |goto Riverglades 59.51,43.96
step
  talk Tran'gul##256710
  turnin Twilight Missives##94680 |goto Riverglades 59.51,43.96
step
  talk Tran'gul##256710
  accept Digging for Answers##94727 |goto Riverglades 59.51,43.96
step
  note Convince a Twilight's Hammer miner in Sunnyglade to divulge their secrets.
  talk Clubtoe##260931 |q 94727 |goto Riverglades 49.95,46.99
step
  talk Clubtoe##260931
  turnin Digging for Answers##94727 |goto Riverglades 49.95,46.99
step
  talk Clubtoe##260931
  accept The Purple Ones##95417 |goto Riverglades 49.95,46.99
step
  talk Clubtoe##260931
  accept Sickening Lights##95602 |goto Riverglades 49.95,46.99
step
  note Destroy 5 Twilight Ritual Circles found throughout the caves underneath Sunnyglade.
  kill Twilight Ritual Circle##262006 |q 95602 |goto Riverglades 48.17,49.94
step
  note Find missing ogres in the caves beneath Sunnyglade for Clubtoe.
  talk Twilight Brute##261208
  turnin The Purple Ones##95417 |goto Riverglades 47.19,49.2
step
  talk Clubtoe##260931
  turnin Sickening Lights##95602 |goto Riverglades 49.95,46.99
step
  talk Twilight Brute##261208
  accept The Purple Ones##95601 |goto Riverglades 47.19,49.2
step
  note Kill 5 Empowered Brutes and 10 Twilight Ritualists then return to Clubtoe in Sunnyglade.
  kill Twilight Ritualist##262169 |q 95601/2 |goto Riverglades 48.19,49.48
  kill Empowered Brute##261711 |q 95601 |goto Riverglades 48.39,49.9
step
  talk Clubtoe##260931
  turnin The Purple Ones##95601 |goto Riverglades 49.95,46.99
step
  talk Clubtoe##260931
  accept Twilight No More!##95427 |goto Riverglades 49.95,46.99
step
  note Kill Chogg'Zac in the Sunnyglade cave and collect their heads for Clubtoe.
  kill Chogg'Zac##256899 |q 95427 |goto Riverglades 44.85,51.2 |elite
  collect Chogg's Head##265750 |q 95427 |goto Riverglades 44.85,51.2
step
  talk Clubtoe##260931
  turnin Twilight No More!##95427 |goto Riverglades 49.95,46.99
step
  talk Clubtoe##260931
  accept Spread the Word##95418 |goto Riverglades 49.95,46.99
step
  note Deliver the head of Chogg to Tran'gul in Rog'mar.
  talk Tran'gul##256710
  turnin Spread the Word##95418 |goto Riverglades 59.51,43.96
step
  talk Tran'gul##256710
  accept Land of Giants##95420 |goto Riverglades 59.51,43.96
step
  note Deliver Chogg's head to the ogre city to the north.
  talk Clugfist##255829
  turnin Land of Giants##95420 |goto Riverglades 64.5,14.69
step
  talk Clugfist##255829
  accept Might Makes Right##95424 |goto Riverglades 64.5,14.69
step
  talk Clugfist##255829
  accept Unworthy Champion##95425 |goto Riverglades 64.5,14.69
step
  note Kill 7 Twilight Maulers and 7 Twilight Firecallers for Clugfist in Bolder'ok.
  kill Twilight Firecaller##261497 |q 95424/2 |goto Riverglades 76.12,27.65
  kill Twilight Mauler##260968 |q 95424 |goto Riverglades 76.11,28.61
step
  note Collect Skullthumper from Klunk for Clugfist in Bolder'ok.
  collect Skullbasher##269257 |q 95425 |goto Riverglades 73.86,26.67 |tip {dropsfrom}Klunk
step
  talk Clugfist##255829
  turnin Might Makes Right##95424 |goto Riverglades 64.5,14.69
step
  talk Clugfist##255829
  turnin Unworthy Champion##95425 |goto Riverglades 64.5,14.69
step
  talk Clugfist##255829
  accept Clugfist's Decree##95428 |goto Riverglades 64.5,14.69
step
  note Report to Krom'rosh in Rog'mar.
  talk Krom'rosh##256418
  turnin Clugfist's Decree##95428 |goto Riverglades 59.39,45.63
step
  talk Krom'rosh##256418
  accept The Wayward Warrior##94744 |goto Riverglades 59.39,45.63
step
  note Find Da'grosh in the hills west of Rog'mar.
  talk Da'grosh##258570
  turnin The Wayward Warrior##94744 |goto Riverglades 33.47,37.93
step
  talk Da'grosh##258570
  accept Carving a Path##94745 |goto Riverglades 33.47,37.93
step
  talk Da'grosh##258570
  accept Break Their Chains##94748 |goto Riverglades 33.47,37.93
step
  note Defeat 8 Twilight Fanatics, 8 Twilight Corrupters, and 8 Twilight Champions within the Twilight's Shroud for Da'grosh.
  kill Twilight Fanatic##256795 |q 94745/1 |goto Riverglades 29.4,42.73
  kill Twilight Champion##256799 |q 94745/3 |goto Riverglades 28.76,43.33
  kill Twilight Corrupter##256797 |q 94745 |goto Riverglades 28.33,42.55
step
  note Rescue 5 Rog'mar Scouts within the Twilight's Shroud for Da'grosh.
  talk Rog'mar Scout##257450 |q 94748 |goto Riverglades 27.46,42.88
step
  talk Da'grosh##258570
  turnin Carving a Path##94745 |goto Riverglades 33.47,37.93
step
  talk Da'grosh##258570
  turnin Break Their Chains##94748 |goto Riverglades 33.47,37.93
step
  talk Da'grosh##258570
  accept Bring Me His Head##94768 |goto Riverglades 33.47,37.93
step
  note Defeat Overlord Kilgar within the Twilight's Shroud and bring his head to Da'grosh.
  kill Overlord Kilgar##256881 |q 94768 |goto Riverglades 25.95,44.24 |elite
  collect Kilgar's Head##265837 |q 94768 |goto Riverglades 25.95,44.24
step
  talk Da'grosh##258570
  turnin Bring Me His Head##94768 |goto Riverglades 33.47,37.93
step
  talk Da'grosh##258570
  accept A Token of Vengeance##94975 |goto Riverglades 33.47,37.93
step
  talk Da'grosh##258570
  accept It Is Time, Brother...##95278 |goto Riverglades 33.47,37.93
step
  note Collect 15 Cultist Ears from the Twilight's Hammer in Krol'dok Stronghold.
  collect 15 Cultist Ear##267091 |q 94975 |goto Krol'dok Stronghold - Dungeon -1,-1 |elite |tip {dropsfrom}Twilight Grunt, Twilight Warlock, Twilight Outrider
step
  talk Da'grosh##258570
  turnin A Token of Vengeance##94975 |goto Riverglades 33.47,37.93
step
  note Deliver the missive to Krom'rosh at Rog'mar.
  talk Krom'rosh##256418
  turnin It Is Time, Brother...##95278 |goto Riverglades 59.39,45.63
step
  talk Tran'gul##256710
  accept Tome of Twilight##94972 |goto Riverglades 59.51,43.96
step
  talk Krom'rosh##256418
  accept Eye of Mugg##94968 |goto Riverglades 59.39,45.63
step
  note Recover the Tome of Twilight from Krol'dok Stronghold.
  collect Tome of Twilight##267104 |q 94972 |goto Krol'dok Stronghold - Dungeon -1,-1 |elite |tip {dropsfrom}Nar'gurk
step
  note Infiltrate Krol'dok Stronghold and return to Krom'rosh with proof of their leader's demise.
  collect Eye of Mugg##267086 |q 94968 |goto Krol'dok Stronghold - Dungeon -1,-1 |elite |tip {dropsfrom}Overlord Mugg
step
  talk Tran'gul##256710
  turnin Tome of Twilight##94972 |goto Riverglades 59.51,43.96
step
  talk Krom'rosh##256418
  turnin Eye of Mugg##94968 |goto Riverglades 59.39,45.63
]])
