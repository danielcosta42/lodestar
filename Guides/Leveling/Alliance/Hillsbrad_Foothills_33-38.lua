-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Leveling/Alliance/Hillsbrad Foothills (33-38)", {
	faction = "Alliance",
	author = "Lodestar Generator",
	next = "Leveling/Alliance/Dustwallow Marsh (35-38)",
	rev = "d495daaf",
}, [[
step
  ding 31
step
  talk Magistrate Henry Maleb##2276
  accept Syndicate Assassins##505 |goto Hillsbrad Foothills 48.14,59.11
step
  talk Phin Odelic##2711
  accept Hints of a New Plague?##659 |goto Hillsbrad Foothills 50.35,59.05
step
  talk Emissary Jacques##247264
  accept An Alarming Request##92432 |goto Hillsbrad Foothills 48.33,60.03
step
  talk Barkeep Kelly##2366
  accept Talk of the Town##98463 |goto Hillsbrad Foothills 51.57,58.57
step
  talk Darren Malvew##2382
  accept Costly Menace##564 |goto Hillsbrad Foothills 52.42,55.96
step
  note Darren Malvew of Southshore wants you to kill 8 Mountain Lions and 10 Hulking Mountain Lions.
  kill Mountain Lion##2406 |q 564/1 |goto Hillsbrad Foothills 38.8,24.62
  kill Hulking Mountain Lion##2407 |q 564 |goto Alterac Mountains 66.75,51.11
step
  talk Darren Malvew##2382
  turnin Costly Menace##564 |goto Hillsbrad Foothills 52.42,55.96
step
  talk Marshal Redpath##2263
  accept Crushridge Bounty##500 |goto Hillsbrad Foothills 49.47,58.73
step
  kill Shadowy Assassin##2434 |goto Hillsbrad Foothills 50.06,57.91 |tip Loot the quest item here — it starts the quest.
  accept Assassin's Contract##522 |goto Hillsbrad Foothills 50.06,57.91
step
  note Bring the Assassin's Contract to Magistrate Maleb in Southshore.
  talk Magistrate Henry Maleb##2276
  turnin Assassin's Contract##522 |goto Hillsbrad Foothills 48.14,59.11
step
  talk Magistrate Henry Maleb##2276
  accept Baron's Demise##523 |goto Hillsbrad Foothills 48.14,59.11
step
  note {fp}Darla Harris
  goto Hillsbrad Foothills 49.34,52.27 |tip {vendor}
step
  note Kill 12 Syndicate Footpads and 8 Syndicate Thieves, then return to Magistrate Henry Maleb in Southshore.
  kill Syndicate Footpad##2240 |q 505/1 |goto Alterac Mountains 57.71,67.64
  kill Syndicate Thief##2241 |q 505 |goto Alterac Mountains 48.74,82.99
step
  note Gather 9 Dirty Knucklebones from Crushridge ogres in the Alterac Mountains. Bring them to Marshal Redpath in Southshore.
  collect 9 Dirty Knucklebones##2843 |q 500 |goto Alterac Mountains 49.93,42.09 |tip {dropsfrom}Crushridge Ogre, Crushridge Brute, Crushridge Mauler
step
  note Bring the Head of Baron Vardus to Magistrate Maleb in Southshore.
  collect Head of Baron Vardus##3626 |q 523 |goto Alterac Mountains 56.28,26.7 |tip {dropsfrom}Baron Vardus
step
  talk Magistrate Henry Maleb##2276
  turnin Syndicate Assassins##505 |goto Hillsbrad Foothills 48.14,59.11
step
  talk Magistrate Henry Maleb##2276
  turnin Baron's Demise##523 |goto Hillsbrad Foothills 48.14,59.11
step
  talk Marshal Redpath##2263
  turnin Crushridge Bounty##500 |goto Hillsbrad Foothills 49.47,58.73
step
  only level>=40
  talk Marshal Redpath##2263
  accept Crushridge Warmongers##504 |goto Hillsbrad Foothills 49.47,58.73
step
  note Find Quae and Kinelory near the Go'Shek Farm in the Arathi Highlands.
  talk Quae##2712
  turnin Hints of a New Plague?##659 |goto Arathi Highlands 60.18,53.85 |tip {turninat}Arathi Highlands
step
  note Report to the Image of Archmage Modera near the City of Dalaran.
  talk Image of Archmage Modera##269127
  turnin An Alarming Request##92432 |goto Silverpine Forest 68.62,45.13 |tip {turninat}Silverpine Forest
step
  note Visit Nixxrax Fillamug in the Salty Sailor Tavern in Booty Bay in Stranglethorn.
  talk Nixxrax Fillamug##2832
  turnin Talk of the Town##98463 |goto Stranglethorn Vale 27.04,77.17 |tip {turninat}Stranglethorn Vale
step
  only completed(337)
  talk Milton Sheaf##1440
  accept Southshore##538 |goto Stormwind City 77.07,30.21
step
  only completed(337)
  note Speak with Loremaster Dibbs in Southshore.
  talk Loremaster Dibbs##2277
  turnin Southshore##538 |goto Hillsbrad Foothills 50.57,57.09
step
  only completed(337)
  talk Loremaster Dibbs##2277
  accept Preserving Knowledge##540 |goto Hillsbrad Foothills 50.57,57.09
step
  only Paladin level>=35
  talk Harold Riggs##3179
  accept Aeonas's Secret Refuge##96449 |goto Wetlands 8.08,58.59
step
  only Paladin haveq(96449)
  note Use the Old Dingy at Menethil Harbor to search for Aeonas.
  goto Wetlands 9.6,62.11 |tip Ride the Old Dinghy
step
  only Paladin haveq(96449)
  talk Slain Scarlet Crusader##217957
  turnin Aeonas's Secret Refuge##96449 |goto Dun Morogh 11.45,75.71 |tip {turninat}Dun Morogh
step
  only completed(337)
  note Bring 5 Recovered Tomes and the Worn Leather Book containing The Arm of Gri'lek to Loremaster Dibbs in Southshore.
  collect 5 Recovered Tome##3658 |q 540/1 |goto Alterac Mountains 49.93,42.09 |tip {dropsfrom}Crushridge Ogre, Crushridge Brute, Crushridge Mauler
  collect Worn Leather Book##3659 |q 540 |goto Alterac Mountains 38.42,46.38 |tip {dropsfrom}Weathered Bookcase
step
  only haveq(504)
  note Slay 15 Crushridge Warmongers, then return to Marshal Redpath in Southshore.
  kill Crushridge Warmonger##2287 |q 504 |goto Alterac Mountains 36.3,53.79 |elite
step
  only completed(337)
  talk Loremaster Dibbs##2277
  turnin Preserving Knowledge##540 |goto Hillsbrad Foothills 50.57,57.09
step
  only completed(337)
  talk Loremaster Dibbs##2277
  accept Return to Milton##542 |goto Hillsbrad Foothills 50.57,57.09
step
  only haveq(504)
  talk Marshal Redpath##2263
  turnin Crushridge Warmongers##504 |goto Hillsbrad Foothills 49.47,58.73
step
  only completed(337)
  note Bring the Tomes of Alterac to Milton Sheaf in Stormwind.
  talk Milton Sheaf##1440
  turnin Return to Milton##542 |goto Stormwind City 77.07,30.21 |tip {turninat}Stormwind City
step
  note {travel}Dustwallow Marsh
  goto Dustwallow Marsh 66.46,45.15
]])
