-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Leveling/Horde/Desolace (33-40)", {
	faction = "Horde",
	author = "Lodestar Generator",
	next = "Leveling/Horde/Dustwallow Marsh (35-44)",
	rev = "c66f82aa",
}, [[
step
  ding 32
step
  only completed(1431)
  talk Keldran##5640
  accept Alliance Relations##1432 |goto Orgrimmar 22.56,52.63
step
  only haveq(1362)
  note Speak with Felgur Twocuts at Ghost Walker Post in Desolace.
  talk Felgur Twocuts##5395
  turnin The Kolkar of Desolace##1362 |goto Desolace 56.19,59.57
step
  only completed(1431)
  note Speak to Takata Steelblade in Desolace.
  talk Takata Steelblade##5641
  turnin Alliance Relations##1432 |goto Desolace 52.57,54.39
step
  only haveq(5361)
  note Deliver Cliffwatcher Longhorn Report to Nataka Longhorn at Ghost Walker Post in Desolace.
  talk Nataka Longhorn##11259
  turnin Family Tree##5361 |goto Desolace 55.41,55.81
step
  talk Gurda Wildmane##5412
  accept Magram Alliance##1367 |goto Desolace 56.29,59.68
step
  talk Gurda Wildmane##5412
  accept Gelkis Alliance##1368 |goto Desolace 56.29,59.68
step
  only completed(1431)
  talk Takata Steelblade##5641
  accept Alliance Relations##1433 |goto Desolace 52.57,54.39
step
  only completed(1431)
  talk Takata Steelblade##5641
  accept Befouled by Satyr##1434 |goto Desolace 52.57,54.39
step
  talk Felgur Twocuts##5395
  accept Khan Dez'hepah##1365 |goto Desolace 56.19,59.57
step
  only completed(1431)
  note Speak to Maurin Bonesplitter in Desolace.
  talk Maurin Bonesplitter##4498
  turnin Alliance Relations##1433 |goto Desolace 52.25,53.44
step
  only completed(1431)
  talk Maurin Bonesplitter##4498
  accept The Burning of Spirits##1435 |goto Desolace 52.25,53.44
step
  talk Smeed Scrabblescrew##11596
  accept Kodo Roundup##5561 |goto Desolace 60.86,61.86
step
  note Bring five Tamed Kodos and the Kodo Kombobulator back to Smeed Scrabblescrew at Scrabblescrew's Camp.
  talk Smeed Scrabblescrew##11596
  turnin Kodo Roundup##5561 |goto Desolace 60.86,61.86
step
  note Gain a Friendly reputation with the Magram, then speak with Warug.
  talk Warug##5398
  turnin Magram Alliance##1367 |goto Desolace 74.97,68.16
step
  talk Warug##5398
  accept Broken Tears##1369 |goto Desolace 74.97,68.16
step
  note Bring Khan Dez'hepah's Head to Felgur Twocuts in Desolace.
  collect Khan Dez'hepah's Head##6066 |q 1365 |goto Desolace 74.4,44.8 |tip {dropsfrom}Khan Dez'hepah
step
  talk Cork Gizelton##11625
  accept Bodyguard for Hire##5821 |goto Desolace 66.54,37.51
step
  note Escort the Gizelton Caravan past the Kolkar Centaur village. Talk with Smeed at Scrabblescrew's Camp for your reward.
  goto Desolace 67.17,56.62 |tip Escort Gizelton Caravan past Kolkar Centaur Village
step
  only completed(1431)
  note Return the Burning Gem and 15 Infused Burning Gems to Maurin Bonesplitter in Desolace.
  collect 15 Infused Burning Gem##6435 |q 1435 |goto Desolace 55.95,27.4 |tip {dropsfrom}Burning Blade Augur, Burning Blade Reaver, Burning Blade Adept
step
  only not Undead
  talk Smeed Scrabblescrew##11596
  turnin Bodyguard for Hire##5821 |goto Desolace 60.86,61.86
step
  only not Undead
  talk Felgur Twocuts##5395
  turnin Khan Dez'hepah##1365 |goto Desolace 56.19,59.57
step
  talk Azore Aldamort##11863
  accept Sceptre of Light##5741 |goto Desolace 38.88,27.16
step
  note Get the Sceptre of Light and then return it to Azore Aldamort at the tower in Ethel Rethor.
  collect Sceptre of Light##15750 |q 5741 |goto Desolace 55.17,30.15 |tip {dropsfrom}Burning Blade Seer
step
  only hasitem(20310)
  use Flayed Demon Skin##20310 |tip It starts the quest.
  accept The Corrupter##1480
step
  talk Azore Aldamort##11863
  turnin Sceptre of Light##5741 |goto Desolace 38.88,27.16
step
  talk Felgur Twocuts##5395
  turnin Khan Dez'hepah##1365 |goto Desolace 56.19,59.57
step
  only completed(1431)
  talk Maurin Bonesplitter##4498
  turnin The Burning of Spirits##1435 |goto Desolace 52.25,53.44
step
  only haveq(1480)
  note Bring the Flayed Demon Skin to Maurin Bonesplitter in Desolace.
  talk Maurin Bonesplitter##4498
  turnin The Corrupter##1480 |goto Desolace 52.25,53.44
step
  talk Felgur Twocuts##5395
  accept Centaur Bounty##1366 |goto Desolace 56.19,59.57
step
  only completed(1480)
  talk Maurin Bonesplitter##4498
  accept The Corrupter##1481 |goto Desolace 52.25,53.44
step
  talk Smeed Scrabblescrew##11596
  turnin Bodyguard for Hire##5821 |goto Desolace 60.86,61.86
step
  note Gain a Friendly reputation with the Gelkis, then speak with Uthek the Wise.
  talk Uthek the Wise##5397
  turnin Gelkis Alliance##1368 |goto Desolace 36.22,79.25
step
  talk Uthek the Wise##5397
  accept Stealing Supplies##1370 |goto Desolace 36.22,79.25
step
  note Maintain your reputation with the Magram, and bring 3 Broken Tears to Warug in the Magram Village.
  collect 3 Broken Tears##6083 |q 1369 |goto Desolace 39.65,93.3 |tip {dropsfrom}Tear of Theradras
step
  note {fp}Thalon
  goto Desolace 21.6,74.13 |tip {vendor}
step
  talk Aka'rai##268705
  accept Hate the Hatefury##97265 |goto Desolace 25.32,67.05
step
  talk Mai'Lahii##12031
  accept Clam Bait##6142 |goto Desolace 22.64,71.97
step
  only level>=32
  talk Drulzegar Skraghook##12340
  accept Other Fish to Fry##6143 |goto Desolace 23.32,72.87
step
  click Rackmore's Log##177787
  accept Claim Rackmore's Treasure!##6161 |goto Desolace 36.07,30.41
step
  note Find 10 pieces of Soft-shelled Clam Meat and bring it back to Mai'Lahii at Shadowprey Village.
  collect 10 Soft-shelled Clam Meat##15924 |q 6142 |goto Desolace 34.48,29.06 |tip {dropsfrom}Enraged Reef Crawler, Giant Softshell Clam
step
  only haveq(6143)
  note Slay 7 Slitherblade Myrmidon, 7 Slitherblade Naga, and 5 Slitherblade Sorceresses, and then talk to Drulzegar at Shadowprey in Desolace.
  kill Slitherblade Sorceress##4712 |q 6143/3 |goto Desolace 32.94,23.32
  kill Slitherblade Naga##4711 |q 6143/2 |goto Desolace 36.25,23.14
  kill Slitherblade Myrmidon##4714 |q 6143 |goto Desolace 32.74,14.68
step
  only completed(1431)
  note Slay 7 Hatefury Rogues, 7 Hatefury Felsworn, 7 Hatefury Betrayers, and 7 Hatefury Hellcallers, and return to Takata Steelblade in Desolace.
  kill Hatefury Rogue##4670 |q 1434/1 |goto Desolace 73.55,19.11
  kill Hatefury Felsworn##4672 |q 1434/2 |goto Desolace 74.73,19.86
  kill Hatefury Hellcaller##4675 |q 1434/4 |goto Desolace 76.02,19.85
  kill Hatefury Betrayer##4673 |q 1434 |goto Desolace 77.63,17.94
step
  only haveq(1481)
  note Bring a Shadowstalker Scalp to Maurin Bonesplitter in Desolace.
  collect Shadowstalker Scalp##6441 |q 1481 |goto Desolace 75.33,21.26 |tip {dropsfrom}Hatefury Shadowstalker
step
  note Defeat a variety of Hatefury satyr at Sargeron in Desolace and then return to Aka'rai in Shadowprey Village.
  kill Hatefury Shadowstalker##4674 |q 97265/3 |goto Desolace 75.33,21.26
  kill Hatefury Felsworn##4672 |q 97265/4 |goto Desolace 74.73,19.86
  kill Hatefury Hellcaller##4675 |q 97265/2 |goto Desolace 76.02,19.85
  kill Hatefury Trickster##4671 |q 97265/1 |goto Desolace 77.34,20.35
  kill Hatefury Rogue##4670 |q 97265 |goto Desolace 73.55,19.11
step
  note Bring 15 Centaur Ears to Felgur Twocuts in Desolace.
  collect 15 Centaur Ear##6067 |q 1366 |goto Desolace 69.35,46.87 |tip {dropsfrom}Kolkar Centaur, Kolkar Scout, Kolkar Mauler
step
  talk Warug##5398
  turnin Broken Tears##1369 |goto Desolace 74.97,68.16
step
  only completed(1371)
  talk Warug##5398
  accept Khan Shaka##1375 |goto Desolace 74.97,68.16
step
  note Bring 6 bags of Crudely Dried Meat to Uthek the Wise in the Gelkis Village.
  collect 6 Crudely Dried Meat##6069 |q 1370 |goto Desolace 72.43,78.51 |tip {dropsfrom}Sack of Meat
step
  talk Felgur Twocuts##5395
  turnin Centaur Bounty##1366 |goto Desolace 56.19,59.57
step
  only completed(1431)
  talk Takata Steelblade##5641
  turnin Befouled by Satyr##1434 |goto Desolace 52.57,54.39
step
  only haveq(1481)
  talk Maurin Bonesplitter##4498
  turnin The Corrupter##1481 |goto Desolace 52.25,53.44
step
  only completed(1431)
  talk Takata Steelblade##5641
  accept Alliance Relations##1436 |goto Desolace 52.57,54.39
step
  only completed(1481)
  talk Maurin Bonesplitter##4498
  accept The Corrupter##1482 |goto Desolace 52.25,53.44
step
  talk Nataka Longhorn##11259
  accept Catch of the Day##5386 |goto Desolace 55.41,55.81
step
  talk Uthek the Wise##5397
  turnin Stealing Supplies##1370 |goto Desolace 36.22,79.25
step
  talk Mai'Lahii##12031
  turnin Clam Bait##6142 |goto Desolace 22.64,71.97
step
  only haveq(6143)
  talk Drulzegar Skraghook##12340
  turnin Other Fish to Fry##6143 |goto Desolace 23.32,72.87
step
  talk Aka'rai##268705
  turnin Hate the Hatefury##97265 |goto Desolace 25.32,67.05
step
  talk Taiga Wisemane##11624
  accept Hand of Iruxos##5381 |goto Desolace 25.82,68.21
step
  note Talk to Jinar'Zillen at Shadowprey Village, and then bring Nataka Longhorn 2 Bloodbelly fish.
  collect 2 Bloodbelly Fish##13546 |q 5386 |goto Desolace 22.45,73.12 |tip {dropsfrom}Jinar'Zillen
step
  note Find Rackmore's Silver Key. Find Rackmore's Golden Key. Find and open Rackmore's Chest.
  collect Rackmore's Silver Key##15878 |q 6161/1 |goto Desolace 24.7,78.72 |tip {dropsfrom}Drysnap Crawler, Drysnap Pincer
  collect Rackmore's Golden Key##15881 |q 6161 |goto Desolace 36.25,23.14 |tip {dropsfrom}Slitherblade Naga, Slitherblade Sorceress, Slitherblade Warrior
step
  talk Rigger Gizelton##11626
  accept Gizelton Caravan##5943 |goto Desolace 45.4,75.29
step
  note Escort the Gizelton Caravan through Mannoroc Coven. Talk with Smeed at Scrabblescrew's Camp for your reward.
  goto Desolace 55.69,67.79 |tip Escort Gizelton Caravan past Mannoroc Coven
step
  talk Smeed Scrabblescrew##11596
  turnin Gizelton Caravan##5943 |goto Desolace 60.86,61.86
step
  talk Nataka Longhorn##11259
  turnin Catch of the Day##5386 |goto Desolace 55.41,55.81
step
  note Retrieve the Demon Box from Thunder Axe Fortress, and return it, along with the Demon Pick to Taiga Wisemane in Shadowprey Village.
  collect Demon Box##13542 |q 5381 |goto Desolace 55,26.6 |tip {dropsfrom}Demon Spirit
step
  talk Azore Aldamort##11863
  accept Book of the Ancients##6027 |goto Desolace 38.88,27.16
step
  only haveq(1482)
  note Bring an Oracle Crystal to Maurin Bonesplitter in Desolace.
  collect Oracle Crystal##6442 |q 1482 |goto Desolace 33.89,10.15 |tip {dropsfrom}Slitherblade Oracle
step
  click Rackmore's Chest##177786
  turnin Claim Rackmore's Treasure!##6161 |goto Desolace 30,8.71
step
  note Get the Book of the Ancients and return it to Azore Aldamort at the tower in Ethel Rethor.
  collect Book of the Ancients##15803 |q 6027 |goto Desolace 28.24,6.67 |tip {dropsfrom}Lord Kragaru
step
  talk Azore Aldamort##11863
  turnin Book of the Ancients##6027 |goto Desolace 38.88,27.16
step
  talk Taiga Wisemane##11624
  turnin Hand of Iruxos##5381 |goto Desolace 25.82,68.21
step
  talk Taiga Wisemane##11624
  accept Portals of the Legion##5581 |goto Desolace 25.82,68.21
step
  only haveq(1482)
  talk Maurin Bonesplitter##4498
  turnin The Corrupter##1482 |goto Desolace 52.25,53.44
step
  only completed(1482)
  talk Maurin Bonesplitter##4498
  accept The Corrupter##1484 |goto Desolace 52.25,53.44
step
  only haveq(1484)
  note Speak to Takata Steelblade in Desolace.
  talk Takata Steelblade##5641
  turnin The Corrupter##1484 |goto Desolace 52.57,54.39
step
  only level>=34
  talk Hornizz Brimbuzzle##6019
  accept Ghost-o-plasm Round Up##6134 |goto Desolace 47.83,61.83
step
  note Banish 6 Portals at Mannoroc Coven and return to Taiga Wisemane at Shadowprey Village.
  kill Demon Portal Guardian##11937 |q 5581 |goto Desolace 52.6,77.4
step
  only haveq(6134)
  note Bring 8 Ghost-o-plasms and the Crate of Ghost Magnets to Hornizz Brimbuzzle in Desolace.
  collect 8 Ghost-o-plasm##15849 |q 6134 |goto Desolace 64.18,91.63 |tip {dropsfrom}Magrami Spectre
step
  only completed(1371)
  note Maintain your reputation with the Magram, and bring the Head of Khan Shaka to Warug in the Magram Village in Desolace.
  collect Khan Shaka's Head##6073 |q 1375 |goto Desolace 40.49,95.49 |tip {dropsfrom}Khan Shaka
step
  talk Taiga Wisemane##11624
  turnin Portals of the Legion##5581 |goto Desolace 25.82,68.21
step
  only level>=34
  talk Melizza Brimbuzzle##12277
  accept Get Me Out of Here!##6132 |goto Desolace 33.95,53.5
step
  only haveq(6132)
  note Escort Melizza Brimbuzzle, then speak with Hornizz Brimbuzzle at the Kodo Graveyard in Desolace.
  goto Desolace 40.15,61.58 |tip Melizza Brimbuzzle escorted to safety
step
  only haveq(6134)
  talk Hornizz Brimbuzzle##6019
  turnin Ghost-o-plasm Round Up##6134 |goto Desolace 47.83,61.83
step
  only haveq(6132)
  talk Hornizz Brimbuzzle##6019
  turnin Get Me Out of Here!##6132 |goto Desolace 47.83,61.83
step
  talk Bibbly F'utzbuckle##11438
  accept Bone Collector##5501 |goto Desolace 62.33,38.99
step
  note Bring 10 Kodo Bones from the Kodo Graveyard to Bibbly F'utzbuckle at Kormek's Hut.
  collect 10 Kodo Bone##13703 |q 5501 |goto Desolace 53.26,61.24 |tip {dropsfrom}Kodo Bones
step
  talk Bibbly F'utzbuckle##11438
  turnin Bone Collector##5501 |goto Desolace 62.33,38.99
step
  only completed(1371)
  talk Warug##5398
  turnin Khan Shaka##1375 |goto Desolace 74.97,68.16
step
  only completed(93464)
  talk Azore Aldamort##11863
  accept Notes on Draenethyst##93465 |goto Desolace 38.88,27.16
step
  only completed(1484) level>=40
  talk Takata Steelblade##5641
  accept The Corrupter##1488 |goto Desolace 52.57,54.39
step
  only not completed(93224) not haveq(93224)
  talk Gurda Wildmane##5412
  accept Carved Centaur Totems##93225 |goto Desolace 56.29,59.68
step
  only not completed(93224) not haveq(93224)
  note Acquire 5 Carved Centaur Totems by slaying centaur of any clan throughout Desolace, then return them to Gurda Wildmane at Ghost Walker Post.
  collect 5 Carved Centaur Totem##254432 |q 93225 |goto Desolace 69.35,46.87 |tip {dropsfrom}Kolkar Centaur, Kolkar Scout, Kolkar Mauler
step
  only not completed(93224) not haveq(93224)
  talk Gurda Wildmane##5412
  turnin Carved Centaur Totems##93225 |goto Desolace 56.29,59.68
step
  only haveq(1488)
  note Slay Lord Azrethoc and Jugkar Grim'rod and return to Takata Steelblade in Desolace.
  kill Lord Azrethoc##5760 |q 1488/1 |goto Desolace 56.95,75.74 |elite
  kill Jugkar Grim'rod##5771 |q 1488 |goto Desolace 55.91,77.76
step
  only haveq(1488)
  talk Takata Steelblade##5641
  turnin The Corrupter##1488 |goto Desolace 52.57,54.39
step
  only completed(92847) level>=35
  talk Orgrul##253136
  accept Proof of Concept##92873 |goto Desolace 65.4,84.23
step
  only completed(92847) haveq(92873)
  note Maintain your reputation with the Magram Clan, then bring 426 Well Cursed Bones from a successful ritual back to Orgrul.
  collect 426 Well Cursed Bone##254842 |q 92873 |goto Desolace 68.08,83.74 |tip {dropsfrom}Nascent Undead Ravager
step
  only completed(92847) haveq(92873)
  talk Orgrul##253136
  turnin Proof of Concept##92873 |goto Desolace 65.4,84.23
step
  only completed(93464)
  note Take Gimashi's notes on Draenethyst, and bring them back to Azore Aldamort.
  collect Gimashi's Findings##258774 |q 93465 |goto Desolace 80.14,76.36 |tip {dropsfrom}Gimashi
step
  only completed(93464)
  talk Azore Aldamort##11863
  turnin Notes on Draenethyst##93465 |goto Desolace 38.88,27.16
step
  only completed(92847) completed(92873) level>=35
  talk Orgrul##253136
  accept No Mercy for the Weak##92893 |goto Desolace 65.4,84.23
step
  only completed(1431)
  note Speak to Keldran in Orgrimmar.
  talk Keldran##5640
  turnin Alliance Relations##1436 |goto Orgrimmar 22.56,52.63 |tip {turninat}Orgrimmar
step
  only Warlock not completed(4965) not completed(4968) not completed(4969) not haveq(4965) not haveq(4968) not haveq(4969) level>=35
  talk Zevrost##3326
  accept Knowledge of the Orb of Orahil##4967 |goto Orgrimmar 48.47,45.43
step
  only Warlock not completed(4965) not completed(4968) not completed(4969) not haveq(4965) not haveq(4968) not haveq(4969) haveq(4967)
  note Speak to Menara Voidrender in the Barrens.
  talk Menara Voidrender##6266
  turnin Knowledge of the Orb of Orahil##4967 |goto The Barrens 62.51,35.45 |tip {turninat}The Barrens
step
  only Warlock level>=35
  talk Menara Voidrender##6266
  accept Fragments of the Orb of Orahil##1799 |goto The Barrens 62.51,35.45
step
  only Warlock not completed(4963) not haveq(4963) level>=35
  talk Acolyte Wytula##6254
  accept Shard of a Felhound##4962 |goto The Barrens 62.64,35.3
step
  only Warlock not completed(4963) not haveq(4963) haveq(4962)
  note Take the Felhas Ruby and use it on one of the Felhounds found in Desolace. After successful, bring the Felhas Ruby and the Imprisoned Felhound Spirit back to Menara Voidrender in the Barrens.
  collect Imprisoned Felhound Spirit##12648 |q 4962 |goto Desolace 52.91,68.14 |tip {dropsfrom}Mana Eater
step
  only Warlock haveq(1799)
  note Speak to Menara's acolytes inside the tower above Ratchet and choose one of their paths to follow.
  collect Infernal Orb##7291 |q 1799 |goto Desolace 80.47,77.84 |tip {dropsfrom}Burning Blade Summoner
step
  only Warlock not completed(4963) not haveq(4963) haveq(4962)
  talk Menara Voidrender##6266
  turnin Shard of a Felhound##4962 |goto The Barrens 62.51,35.45 |tip {turninat}The Barrens
step
  only completed(92847) haveq(92893)
  note Maintain your reputation with the Magram Clan, and slay 5 Gelkis Captives scattered around the Valley of Bones. Return to Orgrul after the task is complete.
  kill Gelkis Captive##253431 |q 92893 |goto Shen'dralas 50.55,27.15
step
  only completed(93122) level>=35
  talk Nerlokh##253177
  accept Khan Jehn##93128 |goto Shen'dralas 20.93,22.68
step
  only completed(93546) level>=35
  talk Vindael##254717
  accept Tempered Expectations##96060 |goto Shen'dralas 42,79.02
step
  only completed(93546) haveq(96060)
  note Use the Phantasmal Blade to execute 8 wildlife in Shen'dralas, then return to Vindael at the temple.
  get Tempered Expectations |q 96060
step
  only completed(93546) haveq(96060)
  talk Vindael##254717
  turnin Tempered Expectations##96060 |goto Shen'dralas 42,79.02 |tip {turninat}Shen'dralas
step
  only completed(92847) haveq(92893)
  talk Orgrul##253136
  turnin No Mercy for the Weak##92893 |goto Desolace 65.4,84.23
step
  only completed(93122) haveq(93128)
  note Maintain your reputation with the Gelkis, and slay Khan Jhen at Magram Village. Once you have succeeded, report to Uthek the Wise in Gelkis Village in Desolace.
  kill Khan Jehn##5601 |q 93128 |goto Desolace 65.95,80.41
step
  only completed(93122) haveq(93128)
  talk Uthek the Wise##5397
  turnin Khan Jehn##93128 |goto Desolace 36.22,79.25
step
  only Tauren not completed(95511) not completed(96989) not completed(96994) not completed(96996) not completed(96997) not completed(97017) not completed(97045) not completed(97046) not completed(97171) not completed(97446) not completed(98166) not completed(99326) not haveq(95511) not haveq(96989) not haveq(96994) not haveq(96996) not haveq(96997) not haveq(97017) not haveq(97045) not haveq(97046) not haveq(97171) not haveq(97446) not haveq(98166) not haveq(99326) level>=40
  talk Harb Clawhoof##3685
  accept Your First Riding Kodo##96982 |goto Mulgore 46.65,62.08
step
  only not completed(97018) not completed(97074) not completed(97170) not completed(97188) not completed(97194) not completed(97200) not completed(97203) not completed(97205) not haveq(97018) not haveq(97074) not haveq(97170) not haveq(97188) not haveq(97194) not haveq(97200) not haveq(97203) not haveq(97205) level>=40
  talk Kar Stormsinger##3690
  accept Learning to Ride##97204 |goto Mulgore 46.79,61.97
step
  only not completed(97018) not completed(97074) not completed(97170) not completed(97188) not completed(97194) not completed(97200) not completed(97203) not completed(97205) not haveq(97018) not haveq(97074) not haveq(97170) not haveq(97188) not haveq(97194) not haveq(97200) not haveq(97203) not haveq(97205) haveq(97204)
  note Learn the Apprentice Riding skill from Kar Stormsinger.
  talk Kar Stormsinger##3690 |q 97204 |goto Mulgore 46.79,61.97
step
  only Tauren not completed(95511) not completed(96989) not completed(96994) not completed(96996) not completed(96997) not completed(97017) not completed(97045) not completed(97046) not completed(97171) not completed(97446) not completed(98166) not completed(99326) not haveq(95511) not haveq(96989) not haveq(96994) not haveq(96996) not haveq(96997) not haveq(97017) not haveq(97045) not haveq(97046) not haveq(97171) not haveq(97446) not haveq(98166) not haveq(99326) haveq(96982)
  note Inspect the riding kodos to choose your first mount.
  talk Grey Riding Kodo##267226 |q 96982/1 |goto Mulgore 46.86,61.99
  talk Brown Riding Kodo##267227 |q 96982/2 |goto Mulgore 46.81,62
  talk White Riding Kodo##267216 |q 96982 |goto Mulgore 46.9,61.98
step
  only Tauren not completed(95511) not completed(96989) not completed(96994) not completed(96996) not completed(96997) not completed(97017) not completed(97045) not completed(97046) not completed(97171) not completed(97446) not completed(98166) not completed(99326) not haveq(95511) not haveq(96989) not haveq(96994) not haveq(96996) not haveq(96997) not haveq(97017) not haveq(97045) not haveq(97046) not haveq(97171) not haveq(97446) not haveq(98166) not haveq(99326) haveq(96982)
  talk Harb Clawhoof##3685
  turnin Your First Riding Kodo##96982 |goto Mulgore 46.65,62.08 |tip {turninat}Mulgore
step
  only not completed(97018) not completed(97074) not completed(97170) not completed(97188) not completed(97194) not completed(97200) not completed(97203) not completed(97205) not haveq(97018) not haveq(97074) not haveq(97170) not haveq(97188) not haveq(97194) not haveq(97200) not haveq(97203) not haveq(97205) haveq(97204)
  talk Harb Clawhoof##3685
  turnin Learning to Ride##97204 |goto Mulgore 46.65,62.08 |tip {turninat}Mulgore
step
  only Warlock haveq(1799)
  talk Tabetha##6546
  turnin Fragments of the Orb of Orahil##1799 |goto Dustwallow Marsh 46.06,57.09 |tip {turninat}Dustwallow Marsh
step
  note {travel}Dustwallow Marsh
  goto Dustwallow Marsh 35.21,30.66
]])
