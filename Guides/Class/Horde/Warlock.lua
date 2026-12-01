-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Class/Horde/Warlock", {
	faction = "Horde",
	author = "Lodestar Generator",
	rev = "1c71f668",
}, [[
step
  talk Gornek##3143
  accept Cutting Teeth##788 |goto Durotar 42.06,68.33
step
  note Kill 10 Mottled Boars then return to Gornek at the Den.
  kill Mottled Boar##3098 |q 788 |goto Durotar 44.49,65.1
step
  talk Gornek##3143
  turnin Cutting Teeth##788 |goto Durotar 42.06,68.33
step
  only Orc Warlock
  talk Gornek##3143
  accept Tainted Parchment##3090 |goto Durotar 42.06,68.33
step
  only Orc Warlock
  note Read the Tainted Parchment and speak to Nartok inside the Den in the Valley of Trials.
  talk Nartok##3156
  turnin Tainted Parchment##3090 |goto Durotar 40.65,68.52
step
  only Troll Warlock
  talk Gornek##3143
  accept Tainted Tablet##98575 |goto Durotar 42.06,68.33
step
  only Troll Warlock
  note Read the Tainted Tablet and speak to Nartok inside the Den in the Valley of Trials.
  talk Nartok##3156
  turnin Tainted Tablet##98575 |goto Durotar 40.65,68.52
step
  talk Shadow Priest Sarvis##1569
  accept The Mindless Ones##364 |goto Tirisfal Glades 30.84,66.2
step
  note Shadow Priest Sarvis wants you to kill 8 Mindless Zombies and 8 Wretched Zombies.
  kill Mindless Zombie##1501 |q 364/1 |goto Tirisfal Glades 32.28,63.63
  kill Wretched Zombie##1502 |q 364 |goto Tirisfal Glades 32.87,63.55
step
  talk Shadow Priest Sarvis##1569
  turnin The Mindless Ones##364 |goto Tirisfal Glades 30.84,66.2
step
  only Undead Warlock
  talk Shadow Priest Sarvis##1569
  accept Tainted Scroll##3099 |goto Tirisfal Glades 30.84,66.2
step
  only Undead Warlock
  note Read the Tainted Scroll and speak to Maximillion in Deathknell.
  talk Maximillion##2126
  turnin Tainted Scroll##3099 |goto Tirisfal Glades 30.91,66.34
step
  only Undead Warlock not completed(1485) not haveq(1485)
  talk Venya Marthand##5667
  accept Piercing the Veil##1470 |goto Tirisfal Glades 30.98,66.41
step
  only Undead Warlock not completed(1485) not haveq(1485)
  note Bring Venya Marthand 3 Rattlecage Skulls.
  collect 3 Rattlecage Skull##6281 |q 1470 |goto Tirisfal Glades 32.91,61.62 |tip {dropsfrom}Rattlecage Skeleton
step
  only Undead Warlock not completed(1485) not haveq(1485)
  talk Venya Marthand##5667
  turnin Piercing the Veil##1470 |goto Tirisfal Glades 30.98,66.41
step
  only not Undead not Tauren not Skyborne Warlock not completed(1470) not haveq(1470)
  talk Ruzan##5765
  accept Vile Familiars##1485 |goto Durotar 42.59,69
step
  only not Undead not Tauren not Skyborne Warlock not completed(1470) not haveq(1470)
  note Bring 6 Vile Familiar Heads to Ruzan.
  collect 6 Vile Familiar Head##6487 |q 1485 |goto Durotar 44.24,55.26 |tip {dropsfrom}Vile Familiar
step
  only not Undead not Tauren not Skyborne Warlock not completed(1470) not haveq(1470)
  talk Ruzan##5765
  turnin Vile Familiars##1485 |goto Durotar 42.59,69
step
  only not Undead not Tauren not Skyborne Warlock
  talk Ruzan##5765
  accept Vile Familiars##1499 |goto Durotar 42.59,69
step
  only not Undead not Tauren not Skyborne Warlock
  note Speak with Zureetha Fargaze.
  talk Zureetha Fargaze##3145
  turnin Vile Familiars##1499 |goto Durotar 42.85,69.15
step
  only not Undead not Tauren not Skyborne Warlock
  talk Ophek##3294
  accept Gan'rul's Summons##1506 |goto Durotar 54.37,41.29
step
  only not Undead not Tauren not Skyborne Warlock
  note Speak with Gan'rul Bloodeye in Orgrimmar.
  talk Gan'rul Bloodeye##5875
  turnin Gan'rul's Summons##1506 |goto Orgrimmar 48.25,45.28
step
  only Orc Warlock
  talk Gan'rul Bloodeye##5875
  accept Creature of the Void##1501 |goto Orgrimmar 48.25,45.28
step
  only Orc Warlock
  note Retrieve the Tablet of Verga for Gan'rul Bloodeye in Orgrimmar.
  collect Tablet of Verga##6535 |q 1501 |goto Durotar 51.62,9.76 |tip {dropsfrom}Burning Blade Stash
step
  only Orc Warlock
  talk Gan'rul Bloodeye##5875
  turnin Creature of the Void##1501 |goto Orgrimmar 48.25,45.28
step
  only Orc Warlock
  talk Gan'rul Bloodeye##5875
  accept The Binding##1504 |goto Orgrimmar 48.25,45.28
step
  only Orc Warlock
  note Using the Glyphs of Summoning, summon and subdue a voidwalker, then return the Glyphs of Summoning to Gan'rul Bloodeye in Orgrimmar.
  use Summoned Voidwalker##5676 |q 1504 |tip {useit}
step
  only Orc Warlock
  talk Gan'rul Bloodeye##5875
  turnin The Binding##1504 |goto Orgrimmar 48.25,45.28
step
  only Undead Warlock
  talk Ageron Kargal##5724
  accept Halgar's Summons##1478 |goto Tirisfal Glades 61.62,52.68
step
  only Undead Warlock
  note Speak with Carendin Halgar in the Undercity.
  talk Carendin Halgar##5675
  turnin Halgar's Summons##1478 |goto Undercity 85.06,25.99
step
  only Undead Warlock
  talk Carendin Halgar##5675
  accept Creature of the Void##1473 |goto Undercity 85.06,25.99
step
  only Undead Warlock
  note Recover Egalin's Grimoire and bring it to Carendin Halgar in the Temple of the Damned.
  collect Egalin's Grimoire##6285 |q 1473 |goto Tirisfal Glades 51.06,67.57 |tip {dropsfrom}Perrine's Chest
step
  only Undead Warlock
  talk Carendin Halgar##5675
  turnin Creature of the Void##1473 |goto Undercity 85.06,25.99
step
  only Undead Warlock
  talk Carendin Halgar##5675
  accept The Binding##1471 |goto Undercity 85.06,25.99
step
  only Undead Warlock
  note Using the Runes of Summoning, summon and subdue a voidwalker, then return the Runes of Summoning to Carendin Halgar in the Magic Quarter of the Undercity.
  use Summoned Voidwalker##5676 |q 1471 |tip {useit}
step
  only Undead Warlock
  talk Carendin Halgar##5675
  turnin The Binding##1471 |goto Undercity 85.06,25.99
step
  only Warlock
  talk Doan Karhan##6247
  accept The Orb of Soran'ruk##1740 |goto The Barrens 49.31,57.21
step
  only Warlock
  note Find 3 Soran'ruk Fragments and 1 Large Soran'ruk Fragment and return them to Doan Karhan in the Barrens.
  collect 3 Soran'ruk Fragment##6914 |q 1740 |goto Blackfathom Deeps - Dungeon -1,-1 |elite |tip {dropsfrom}Twilight Acolyte
step
  only Warlock
  talk Doan Karhan##6247
  turnin The Orb of Soran'ruk##1740 |goto The Barrens 49.31,57.21
step
  only Warlock
  talk Gan'rul Bloodeye##5875
  accept Seeking Strahad##2996 |goto Orgrimmar 48.25,45.28
step
  only Warlock
  note Speak to Strahad Farsan in Ratchet.
  talk Strahad Farsan##6251
  turnin Seeking Strahad##2996 |goto The Barrens 62.63,35.5
step
  only Warlock
  talk Strahad Farsan##6251
  accept Tome of the Cabal##1801 |goto The Barrens 62.63,35.5
step
  only Warlock
  note Speak with Jorah Annison in the Undercity.
  talk Jorah Annison##6293
  turnin Tome of the Cabal##1801 |goto Undercity 75.92,37.89
step
  only Warlock
  talk Jorah Annison##6293
  accept Tome of the Cabal##1803 |goto Undercity 75.92,37.89
step
  only Warlock
  note Retrieve the Moldy Tome and Tattered Manuscript for Jorah Annison in the Undercity.
  collect Moldy Tome##6931 |q 1803/1 |goto Hillsbrad Foothills 27.78,72.79 |tip {dropsfrom}Tome of the Cabal
  collect Tattered Manuscript##6997 |q 1803 |goto Thousand Needles 43.44,32.69 |tip {dropsfrom}Damaged Chest
step
  only Warlock
  talk Jorah Annison##6293
  turnin Tome of the Cabal##1803 |goto Undercity 75.92,37.89
step
  only Warlock
  talk Jorah Annison##6293
  accept Tome of the Cabal##1805 |goto Undercity 75.92,37.89
step
  only Warlock
  note Bring the Reconstructed Tome and 3 Rods of Channeling to Strahad Farsan in Ratchet.
  collect 3 Rod of Channeling##6930 |q 1805 |goto Wetlands 53.7,54.36 |tip {dropsfrom}Dragonmaw Shadowwarder, Dragonmaw Bonewarder
step
  only Warlock
  talk Strahad Farsan##6251
  turnin Tome of the Cabal##1805 |goto The Barrens 62.63,35.5
step
  only Warlock
  talk Strahad Farsan##6251
  accept The Binding##1795 |goto The Barrens 62.63,35.5
step
  only Warlock
  note Using the Tome of the Cabal, summon and subdue a felhunter, then return the Tome of the Cabal to Strahad Farsan in Ratchet.
  use Summoned Felhunter##6268 |q 1795 |goto The Barrens 62.6,35.31 |tip {useit}
step
  only Warlock
  talk Strahad Farsan##6251
  turnin The Binding##1795 |goto The Barrens 62.63,35.5
step
  only Warlock
  talk Carendin Halgar##5675
  accept Seeking Strahad##3001 |goto Undercity 85.06,25.99
step
  only Warlock
  note Find Strahad Farsan in Ratchet.
  talk Strahad Farsan##6251
  turnin Seeking Strahad##3001 |goto The Barrens 62.63,35.5
step
  only not Undead not Tauren Warlock not completed(4736) not completed(4738) not completed(4739) not haveq(4736) not haveq(4738) not haveq(4739)
  talk Zevrost##3326
  accept In Search of Menara Voidrender##4737 |goto Orgrimmar 48.47,45.43
step
  only not Undead not Tauren Warlock not completed(4736) not completed(4738) not completed(4739) not haveq(4736) not haveq(4738) not haveq(4739)
  note Speak to Menara Voidrender in the Barrens.
  talk Menara Voidrender##6266
  turnin In Search of Menara Voidrender##4737 |goto The Barrens 62.51,35.45
step
  only Undead Warlock not completed(4736) not completed(4737) not completed(4738) not haveq(4736) not haveq(4737) not haveq(4738)
  talk Kaal Soulreaper##4563
  accept In Search of Menara Voidrender##4739 |goto Undercity 86.21,15.93
step
  only Undead Warlock not completed(4736) not completed(4737) not completed(4738) not haveq(4736) not haveq(4737) not haveq(4738)
  note Speak to Menara Voidrender in the Barrens.
  talk Menara Voidrender##6266
  turnin In Search of Menara Voidrender##4739 |goto The Barrens 62.51,35.45
step
  only Warlock
  talk Menara Voidrender##6266
  accept Components for the Enchanted Gold Bloodrobe##1796 |goto The Barrens 62.51,35.45
step
  only Warlock
  note Bring Robes of the Arcana to Menara Voidrender in the Barrens.
  collect Robes of Arcana##5770 |q 1796 |goto The Barrens 62.51,35.45 |tip Crafted or bought.
step
  only Warlock
  talk Menara Voidrender##6266
  turnin Components for the Enchanted Gold Bloodrobe##1796 |goto The Barrens 62.51,35.45
step
  only Warlock
  talk Menara Voidrender##6266
  accept Components for the Enchanted Gold Bloodrobe##4781 |goto The Barrens 62.51,35.45
step
  only Warlock
  note Bring a Gold Bar to Xizk Goodstitch in Stranglethorn Vale.
  collect Gold Bar##3577 |q 4781 |goto Redridge Mountains 15.87,36.18 |tip {dropsfrom}Battered Chest
step
  only Warlock
  talk Xizk Goodstitch##2670
  turnin Components for the Enchanted Gold Bloodrobe##4781 |goto Stranglethorn Vale 28.71,76.89
step
  only Warlock
  talk Xizk Goodstitch##2670
  accept Components for the Enchanted Gold Bloodrobe##4782 |goto Stranglethorn Vale 28.71,76.89
step
  only Warlock
  note Return to Menara Voidrender in the Barrens.
  talk Menara Voidrender##6266
  turnin Components for the Enchanted Gold Bloodrobe##4782 |goto The Barrens 62.51,35.45
step
  only not Undead not Tauren Warlock not completed(4965) not completed(4968) not completed(4969) not haveq(4965) not haveq(4968) not haveq(4969)
  talk Zevrost##3326
  accept Knowledge of the Orb of Orahil##4967 |goto Orgrimmar 48.47,45.43
step
  only not Undead not Tauren Warlock not completed(4965) not completed(4968) not completed(4969) not haveq(4965) not haveq(4968) not haveq(4969)
  note Speak to Menara Voidrender in the Barrens.
  talk Menara Voidrender##6266
  turnin Knowledge of the Orb of Orahil##4967 |goto The Barrens 62.51,35.45
step
  only Warlock
  talk Menara Voidrender##6266
  accept Components for the Enchanted Gold Bloodrobe##4783 |goto The Barrens 62.51,35.45
step
  only Warlock
  note Bring 10 Vials of Hatefury Blood and 1 Lesser Infernal Stone to Menara Voidrender in the Barrens.
  collect 10 Vial of Hatefury Blood##6989 |q 4783/1 |goto Desolace 73.55,19.11 |tip {dropsfrom}Hatefury Rogue, Hatefury Trickster, Hatefury Felsworn
  collect 1 Lesser Infernal Stone##6990 |q 4783 |goto Desolace 51.45,75.61 |tip {dropsfrom}Lesser Infernal, Demon Portal Guardian
step
  only Warlock
  talk Menara Voidrender##6266
  turnin Components for the Enchanted Gold Bloodrobe##4783 |goto The Barrens 62.51,35.45
step
  only Warlock
  talk Xizk Goodstitch##2670
  accept Fine Gold Thread##4785 |goto Stranglethorn Vale 28.71,76.89
step
  only Warlock
  talk Xizk Goodstitch##2670
  turnin Fine Gold Thread##4785 |goto Stranglethorn Vale 28.71,76.89
step
  only Warlock
  talk Menara Voidrender##6266
  accept Components for the Enchanted Gold Bloodrobe##4784 |goto The Barrens 62.51,35.45
step
  only Warlock
  note Bring some Fine Gold Thread, 2 Smoldering Coals, and a Soul Shard to Menara Voidrender in the Barrens.
  collect Fine Gold Thread##12293 |q 4784/1 |goto Stranglethorn Vale 28.71,76.89 |tip {dropsfrom}Xizk Goodstitch
  collect 2 Smoldering Coal##6991 |q 4784/2 |goto Arathi Highlands 25.81,30.65 |tip {dropsfrom}Burning Exile
  collect Soul Shard##6265 |q 4784 |tip Crafted or bought.
step
  only Warlock
  talk Menara Voidrender##6266
  turnin Components for the Enchanted Gold Bloodrobe##4784 |goto The Barrens 62.51,35.45
step
  only Warlock
  talk Menara Voidrender##6266
  accept The Completed Robe##4786 |goto The Barrens 62.51,35.45
step
  only Warlock
  note Wait for Menara Voidrender to complete your robe and then speak to her again.
  talk Menara Voidrender##6266 |q 4786 |goto The Barrens 62.51,35.45
step
  only Warlock
  talk Menara Voidrender##6266
  turnin The Completed Robe##4786 |goto The Barrens 62.51,35.45
step
  only Undead Warlock not completed(4965) not completed(4967) not completed(4968) not haveq(4965) not haveq(4967) not haveq(4968)
  talk Kaal Soulreaper##4563
  accept Knowledge of the Orb of Orahil##4969 |goto Undercity 86.21,15.93
step
  only Undead Warlock not completed(4965) not completed(4967) not completed(4968) not haveq(4965) not haveq(4967) not haveq(4968)
  note Speak to Menara Voidrender in the Barrens.
  talk Menara Voidrender##6266
  turnin Knowledge of the Orb of Orahil##4969 |goto The Barrens 62.51,35.45
step
  only Warlock not completed(4963) not haveq(4963)
  talk Acolyte Wytula##6254
  accept Shard of a Felhound##4962 |goto The Barrens 62.64,35.3
step
  only Warlock not completed(4963) not haveq(4963)
  note Take the Felhas Ruby and use it on one of the Felhounds found in Desolace. After successful, bring the Felhas Ruby and the Imprisoned Felhound Spirit back to Menara Voidrender in the Barrens.
  collect Imprisoned Felhound Spirit##12648 |q 4962 |goto Desolace 52.91,68.14 |tip {dropsfrom}Mana Eater
step
  only Warlock not completed(4963) not haveq(4963)
  talk Menara Voidrender##6266
  turnin Shard of a Felhound##4962 |goto The Barrens 62.51,35.45
step
  only Warlock
  talk Menara Voidrender##6266
  accept Fragments of the Orb of Orahil##1799 |goto The Barrens 62.51,35.45
step
  only Warlock
  note Speak to Menara's acolytes inside the tower above Ratchet and choose one of their paths to follow.
  collect Infernal Orb##7291 |q 1799 |goto Desolace 80.47,77.84 |tip {dropsfrom}Burning Blade Summoner
step
  only Warlock
  talk Tabetha##6546
  turnin Fragments of the Orb of Orahil##1799 |goto Dustwallow Marsh 46.06,57.09
step
  only Warlock not completed(4963) not haveq(4963)
  talk Tabetha##6546
  accept Cleansing of the Orb of Orahil##4961 |goto Dustwallow Marsh 46.06,57.09
step
  only Warlock not completed(4963) not haveq(4963)
  note Kill the Demon of the Orb, then speak with Tabetha.
  kill Demon of the Orb##6549 |q 4961 |goto Dustwallow Marsh 45.79,56.97 |elite
step
  only Warlock not completed(4963) not haveq(4963)
  talk Tabetha##6546
  turnin Cleansing of the Orb of Orahil##4961 |goto Dustwallow Marsh 46.06,57.09
step
  only Warlock not completed(4963) not haveq(4963)
  talk Tabetha##6546
  accept Returning the Cleansed Orb##4976 |goto Dustwallow Marsh 46.06,57.09
step
  only Warlock not completed(4963) not haveq(4963)
  note Return the Cleansed Infernal Orb to Menara Voidrender in the Barrens.
  talk Menara Voidrender##6266
  turnin Returning the Cleansed Orb##4976 |goto The Barrens 62.51,35.45
step
  only not Undead not Tauren Warlock not completed(4487) not completed(4488) not completed(4489) not haveq(4487) not haveq(4488) not haveq(4489)
  talk Zevrost##3326
  accept Summon Felsteed##3631 |goto Orgrimmar 48.47,45.43
step
  only not Undead not Tauren Warlock not completed(4487) not completed(4488) not completed(4489) not haveq(4487) not haveq(4488) not haveq(4489)
  note Speak to Strahad Farsan in the Barrens.
  talk Strahad Farsan##6251
  turnin Summon Felsteed##3631 |goto The Barrens 62.63,35.5
step
  only Undead Warlock not completed(3631) not completed(4487) not completed(4488) not haveq(3631) not haveq(4487) not haveq(4488)
  talk Kaal Soulreaper##4563
  accept Summon Felsteed##4489 |goto Undercity 86.21,15.93
step
  only Undead Warlock not completed(3631) not completed(4487) not completed(4488) not haveq(3631) not haveq(4487) not haveq(4488)
  note Speak to Strahad Farsan in Ratchet.
  talk Strahad Farsan##6251
  turnin Summon Felsteed##4489 |goto The Barrens 62.63,35.5
step
  only Warlock
  talk Strahad Farsan##6251
  accept Summon Felsteed##4490 |goto The Barrens 62.63,35.5
step
  only Warlock
  note Speak to Strahad Farsan in Ratchet to learn the ability to summon a Felsteed.
  talk Strahad Farsan##6251
  turnin Summon Felsteed##4490 |goto The Barrens 62.63,35.5
step
  only Warlock
  talk Niby the Almighty##14469
  accept What Niby Commands##7601 |goto Felwood 41.38,44.85
step
  only Warlock
  note Speak with Impsy in Felwood.
  talk Impsy##14470
  turnin What Niby Commands##7601 |goto Felwood 41.36,45.02
step
  only Warlock not completed(8420) not haveq(8420)
  talk Zevrost##3326
  accept An Imp's Request##8419 |goto Orgrimmar 48.47,45.43
step
  only Warlock not completed(8420) not haveq(8420)
  note Bring a piece of felcloth to Impsy in Felwood.
  collect Felcloth##14256 |q 8419 |goto Azshara 61.79,23.59 |tip {dropsfrom}Legashi Satyr, Legashi Rogue, Legashi Hellcaller
step
  only Warlock not completed(8420) not haveq(8420)
  talk Impsy##14470
  turnin An Imp's Request##8419 |goto Felwood 41.36,45.02
step
  only Warlock
  talk Impsy##14470
  accept The Wrong Stuff##8421 |goto Felwood 41.36,45.02
step
  only Warlock
  note Bring 10 Rotting Wood and 4 Bloodvenom Essence to Impsy in Felwood.
  collect 10 Rotting Wood##20613 |q 8421/1 |goto Felwood 46.58,23.75 |tip {dropsfrom}Irontree Wanderer, Irontree Stomper, Withered Protector
  collect 4 Bloodvenom Essence##20614 |q 8421 |goto Felwood 41.4,50.23 |tip {dropsfrom}Tainted Ooze
step
  only Warlock
  talk Impsy##14470
  turnin The Wrong Stuff##8421 |goto Felwood 41.36,45.02
step
  only Warlock
  talk Impsy##14470
  accept Trolls of a Feather##8422 |goto Felwood 41.36,45.02
step
  only Warlock
  note Bring a total of 6 Voodoo Feathers from the trolls in sunken temple.
  collect Amber Voodoo Feather##20606 |q 8422 |goto The Temple of Atal'Hakkar - Dungeon -1,-1 |elite |tip {dropsfrom}Gasher, Zul'Lor
step
  only Warlock
  talk Impsy##14470
  turnin Trolls of a Feather##8422 |goto Felwood 41.36,45.02
step
  only Warlock
  talk Impsy##14470
  accept Flawless Fel Essence##7602 |goto Felwood 41.36,45.02
step
  only Warlock
  note Impsy in Felwood has asked that you bring him three Flawless Fel Essences originating from three distinct locations.
  collect Flawless Fel Essence (Azshara)##18624 |q 7602/1 |goto Azshara 61.79,23.59 |tip {dropsfrom}Legashi Satyr, Legashi Rogue, Legashi Hellcaller
  collect Flawless Fel Essence (Jaedenar)##18622 |q 7602/2 |goto Felwood 38.6,50.88 |tip {dropsfrom}Jaedenar Legionnaire
  collect Flawless Fel Essence (Dark Portal)##18623 |q 7602 |goto Blasted Lands 57.73,50.62 |tip {dropsfrom}Felguard Sentry
step
  only Warlock
  talk Impsy##14470
  turnin Flawless Fel Essence##7602 |goto Felwood 41.36,45.02
step
  only Warlock
  talk Impsy##14470
  accept Kroshius' Infernal Core##7603 |goto Felwood 41.36,45.02
step
  only Warlock
  note Search Shatter Scar Vale in Felwood for the remains of Kroshius. When you locate the remains, use the Fel Fire near them and await Kroshius' return. When the infernal has awoken, slay him and take from his corpse Kroshius' Infernal Core.
  kill Kroshius##14467 |q 7603 |goto Felwood 45.7,34.76 |elite
step
  only Warlock
  talk Niby the Almighty##14469
  turnin Kroshius' Infernal Core##7603 |goto Felwood 41.38,44.85
step
  only Warlock
  collect A Dusty Tome##179547 |goto Dire Maul - Dungeon -1,-1 |tip Loot the quest item here — it starts the quest.
  accept Harnessing Shadows##7502 |goto Dire Maul - Dungeon -1,-1
step
  only Warlock
  note Return the book to its rightful owners.
  talk Lorekeeper Mykos##14382
  turnin Harnessing Shadows##7502 |goto Dire Maul - Dungeon -1,-1
step
  only Warlock
  talk Mokvar##16012
  accept An Earnest Proposition##8919 |goto Orgrimmar 34.95,38.29
step
  only Warlock
  note Acquire 15 Silithus Venom Samples and 20 gold and bring them along with a set of Dreadmist Bracers to Mokvar in Orgrimmar.
  collect 15 Silithus Venom Sample##22381 |q 8919 |goto Silithus 59.92,28.13 |tip {dropsfrom}Stonelash Scorpid, Stonelash Pincer, Stonelash Flayer
step
  only Warlock
  talk Mokvar##16012
  turnin An Earnest Proposition##8919 |goto Orgrimmar 34.95,38.29
step
  talk Mokvar##16012
  accept A Supernatural Device##8923 |goto Orgrimmar 34.95,38.29
step
  note Take the Sealed Venom Container to Mux Manascrambler in Gadgetzan.
  talk Mux Manascrambler##16014
  turnin A Supernatural Device##8923 |goto Tanaris 52.47,27.23
step
  talk Mux Manascrambler##16014
  accept The Ectoplasmic Distiller##8921 |goto Tanaris 52.47,27.23
step
  note Return to Mux Manascrambler in Gadgetzan with 1 Delicate Arcanite Converter, 4 Greater Eternal Essence, 10 Stonescale Oil, 25 Volcanic Ash and 40 gold.
  collect 1 Delicate Arcanite Converter##16006 |q 8921/1 |tip Crafted or bought.
  collect 4 Greater Eternal Essence##16203 |q 8921/2 |tip Crafted or bought.
  collect 10 Stonescale Oil##13423 |q 8921/3 |tip Crafted or bought.
  collect 25 Volcanic Ash##22338 |q 8921 |goto Burning Steppes 60.12,40.36
step
  talk Mux Manascrambler##16014
  turnin The Ectoplasmic Distiller##8921 |goto Tanaris 52.47,27.23
step
  talk Mux Manascrambler##16014
  accept Hunting for Ectoplasm##8924 |goto Tanaris 52.47,27.23
step
  note Use the Ectoplasmic Distiller near incorporeal undead to collect 12 Scorched Ectoplasms in Silithus, 12 Frozen Ectoplasms in Winterspring and 12 Stable Ectoplasms in the Eastern Plaguelands. Bring them along with the Ectoplasmic Distiller back to Mux Manascrambler in Gadgetzan.
  collect 12 Scorched Ectoplasm##21937 |q 8924/1 |goto Silithus 62.65,52.84 |tip {dropsfrom}Tortured Druid, Tortured Sentinel
  collect 12 Frozen Ectoplasm##21936 |q 8924/2 |goto Winterspring 53.58,43.48 |tip {dropsfrom}Suffering Highborne, Anguished Highborne
  collect 12 Stable Ectoplasm##21935 |q 8924 |goto Eastern Plaguelands 52.9,55.8 |tip {dropsfrom}Unseen Servant, Eyeless Watcher, Torn Screamer
step
  talk Mux Manascrambler##16014
  turnin Hunting for Ectoplasm##8924 |goto Tanaris 52.47,27.23
step
  talk Mux Manascrambler##16014
  accept A Portable Power Source##8925 |goto Tanaris 52.47,27.23
step
  note Find Magma Lord Bokk in the Burning Steppes, obtain his Magma Core and bring it to Mux Manascrambler in Gadgetzan.
  collect Magma Core##21938 |q 8925 |goto Burning Steppes 35.39,57.76 |tip {dropsfrom}Magma Lord Bokk
step
  talk Mux Manascrambler##16014
  turnin A Portable Power Source##8925 |goto Tanaris 52.47,27.23
step
  talk Mux Manascrambler##16014
  accept A Shifty Merchant##8928 |goto Tanaris 52.47,27.23
step
  note Search for an imp inside a cave at the entrance of Darkwhisper Gorge in southern Winterspring, purchase a Fel Elemental Rod and return to Mux Manascrambler in Gadgetzan.
  talk Vi'el##16015
  buy Fel Elemental Rod##21939 |q 8928 |goto Winterspring 58.87,78.39
step
  talk Mux Manascrambler##16014
  turnin A Shifty Merchant##8928 |goto Tanaris 52.47,27.23
step
  talk Mux Manascrambler##16014
  accept Return to Mokvar##8978 |goto Tanaris 52.47,27.23
step
  note Return to Mokvar in Orgrimmar with the Extra-Dimensional Ghost Revealer.
  talk Mokvar##16012
  turnin Return to Mokvar##8978 |goto Orgrimmar 34.95,38.29
step
  only Warlock
  talk Mokvar##16012
  accept Just Compensation##8943 |goto Orgrimmar 34.95,38.29
step
  only Warlock
  note Bring a Dreadmist Belt and a set of Dreadmist Wraps to Mokvar in Orgrimmar.
  collect Dreadmist Belt##16702 |q 8943 |goto Stratholme - Dungeon -1,-1 |elite |tip {dropsfrom}Thuzadin Shadowcaster, Thuzadin Necromancer, Crimson Conjuror
step
  only Warlock
  talk Mokvar##16012
  turnin Just Compensation##8943 |goto Orgrimmar 34.95,38.29
step
  talk Mokvar##16012
  accept In Search of Anthion##8930 |goto Orgrimmar 34.95,38.29
step
  note Use the Extra-Dimensional Ghost Revealer at the entrance to Stratholme and speak with the ghost of Anthion Harmon.
  talk Anthion Harmon##16016
  turnin In Search of Anthion##8930 |goto Eastern Plaguelands 26.11,11.3
step
  talk Anthion Harmon##16016
  accept Dead Man's Plea##8945 |goto Eastern Plaguelands 26.11,11.3
step
  note Go into Stratholme and rescue Ysida Harmon from Baron Rivendare.
  talk Ysida Harmon##16031 |q 8945 |goto Stratholme - Dungeon -1,-1
step
  talk Ysida Harmon##16031
  turnin Dead Man's Plea##8945 |goto Stratholme - Dungeon -1,-1
step
  talk Ysida Harmon##16031
  accept Proof of Life##8946 |goto Stratholme - Dungeon -1,-1
step
  note Bring Ysida's Locket to Anthion Harmon in Eastern Plaguelands.
  talk Anthion Harmon##16016
  turnin Proof of Life##8946 |goto Eastern Plaguelands 26.11,11.3
step
  talk Anthion Harmon##16016
  accept Anthion's Strange Request##8947 |goto Eastern Plaguelands 26.11,11.3
step
  note Bring 3 Dark Iron Bars, 20 Enchanted Leather, 3 Mooncloth and 4 Cured Rugged Hides to Anthion Harmon in the Eastern Plaguelands.
  collect 3 Dark Iron Bar##11371 |q 8947/1 |tip Crafted or bought.
  talk Lhara##14846
  collect 20 Enchanted Leather##12810 |q 8947/2 |goto Elwynn Forest 41.2,69.9
  collect 3 Mooncloth##14342 |q 8947/3 |tip Crafted or bought.
  collect 4 Cured Rugged Hide##15407 |q 8947 |tip Crafted or bought.
step
  talk Anthion Harmon##16016
  turnin Anthion's Strange Request##8947 |goto Eastern Plaguelands 26.11,11.3
step
  talk Anthion Harmon##16016
  accept Anthion's Old Friend##8948 |goto Eastern Plaguelands 26.11,11.3
step
  note Take the incomplete Banner of Provocation to Falrin Treeshaper at the library in Dire Maul.
  talk Falrin Treeshaper##16032
  turnin Anthion's Old Friend##8948 |goto Dire Maul - Dungeon -1,-1
step
  talk Falrin Treeshaper##16032
  accept Falrin's Vendetta##8949 |goto Dire Maul - Dungeon -1,-1
step
  note Collect 25 Ogre Warbeads from Ogres inside Dire Maul or Blackrock Spire and return to Falrin Treeshaper inside the Athenaeum in Dire Maul.
  collect 25 Ogre Warbeads##21982 |q 8949 |goto Feralas 59.7,42.73 |tip {dropsfrom}Gordok Enforcer, Gordok Mauler, Gordok Ogre-Mage
step
  talk Falrin Treeshaper##16032
  turnin Falrin's Vendetta##8949 |goto Dire Maul - Dungeon -1,-1
step
  talk Falrin Treeshaper##16032
  accept The Instigator's Enchantment##8950 |goto Dire Maul - Dungeon -1,-1
step
  note Bring the following to Falrin Treeshaper inside Dire Maul: 1 Jeering Spectre's Essence, 4 Dark Runes and 8 Large Brilliant Shards.
  collect 1 Jeering Spectre's Essence##22224 |q 8950/1 |goto Dire Maul - Dungeon -1,-1 |elite |tip {dropsfrom}Eldreth Sorcerer, Eldreth Apparition, Eldreth Spirit
  collect 4 Dark Rune##20520 |q 8950/2 |goto Scholomance - Dungeon -1,-1 |elite |tip {dropsfrom}Scholomance Necromancer, Lady Illucia Barov, Instructor Malicia
  collect 8 Large Brilliant Shard##14344 |q 8950 |tip Crafted or bought.
step
  talk Falrin Treeshaper##16032
  turnin The Instigator's Enchantment##8950 |goto Dire Maul - Dungeon -1,-1
step
  talk Falrin Treeshaper##16032
  accept The Challenge##9015 |goto Dire Maul - Dungeon -1,-1
step
  note Travel to the Ring of the Law in Blackrock Depths and place the Banner of Provocation in its center as you are sentenced by High Justice Grimstone. Slay Theldren and his gladiators and return to Anthion Harmon in the Eastern Plaguelands with the first piece of Lord Valthalak's amulet.
  kill Theldren##16059 |q 9015 |goto Blackrock Depths - Dungeon -1,-1 |elite
step
  talk Anthion Harmon##16016
  turnin The Challenge##9015 |goto Eastern Plaguelands 26.11,11.3
step
  only Warlock
  talk Anthion Harmon##16016
  accept Anthion's Parting Words##9021 |goto Eastern Plaguelands 26.11,11.3
step
  only Warlock
  note Return to Mokvar in Orgimmar with a set of Dreadmist Sandals, Dreadmist Leggings and Dreadmist Mantle.
  collect Dreadmist Sandals##16704 |q 9021 |goto Stratholme - Dungeon -1,-1 |elite |tip {dropsfrom}Baroness Anastari
step
  only Warlock
  talk Mokvar##16012
  turnin Anthion's Parting Words##9021 |goto Orgrimmar 34.95,38.29
step
  talk Mokvar##16012
  accept Bodley's Unfortunate Fate##9032 |goto Orgrimmar 34.95,38.29
step
  note Travel to Blackrock Mountain and use the Extra-Dimensional Ghost Revealer to find Bodley near Blackrock Spire.
  talk Bodley##16033
  turnin Bodley's Unfortunate Fate##9032 |goto Eastern Kingdoms - the continent map 48.9,63.93
step
  talk Bodley##16033
  accept Three Kings of Flame##8961 |goto Eastern Kingdoms - the continent map 48.9,63.93
step
  note Gather the Incendicite of Incendius, the Ember of Emberseer and the Cinder of Cynders, along with a Hallowed Brazier, and return them to Bodley inside Blackrock Mountain.
  collect Incendicite of Incendius##21987 |q 8961/1 |goto Blackrock Depths - Dungeon -1,-1 |elite |tip {dropsfrom}Lord Incendius
  collect Ember of Emberseer##21988 |q 8961/2 |goto Blackrock Spire - Dungeon -1,-1 |raid |tip {dropsfrom}Pyroguard Emberseer
  kill The Duke of Cynders##15206 |q 8961/3 |goto Silithus 24.7,32.65 |elite
  collect Cinder of Cynders##21989 |q 8961/3 |goto Silithus 24.7,32.65
  talk Argent Quartermaster Hasana##10856
  buy Hallowed Brazier##22014 |q 8961 |goto Tirisfal Glades 83.26,68.14
step
  talk Bodley##16033
  turnin Three Kings of Flame##8961 |goto Eastern Kingdoms - the continent map 48.9,63.93
step
  only not completed(8963) not completed(8964) not completed(8965) not haveq(8963) not haveq(8964) not haveq(8965)
  talk Bodley##16033
  accept Components of Importance##8962 |goto Eastern Kingdoms - the continent map 48.9,63.93
step
  only not completed(8963) not completed(8964) not completed(8965) not haveq(8963) not haveq(8964) not haveq(8965)
  note Acquire Druidical Remains and return them to Bodley inside Blackrock Mountain.
  kill Hive'Regal Ambusher##11730 |q 8962 |goto Silithus 58.08,86.89 |elite
  collect Druidical Remains##22226 |q 8962 |goto Silithus 58.08,86.89
step
  only not completed(8963) not completed(8964) not completed(8965) not haveq(8963) not haveq(8964) not haveq(8965)
  talk Bodley##16033
  turnin Components of Importance##8962 |goto Eastern Kingdoms - the continent map 48.9,63.93
step
  only not completed(8967) not completed(8968) not completed(8969) not haveq(8967) not haveq(8968) not haveq(8969)
  talk Bodley##16033
  accept The Left Piece of Lord Valthalak's Amulet##8966 |goto Eastern Kingdoms - the continent map 48.9,63.93
step
  only not completed(8967) not completed(8968) not completed(8969) not haveq(8967) not haveq(8968) not haveq(8969)
  note Use the Brazier of Beckoning to summon forth the spirit of Mor Grayhoof and slay him. Return to Bodley inside Blackrock Mountain with the Left Piece of Lord Valthalak's Amulet and the Brazier of Beckoning.
  kill Mor Grayhoof##16080 |q 8966 |goto Blackrock Spire - Dungeon -1,-1 |elite
step
  only not completed(8967) not completed(8968) not completed(8969) not haveq(8967) not haveq(8968) not haveq(8969)
  talk Bodley##16033
  turnin The Left Piece of Lord Valthalak's Amulet##8966 |goto Eastern Kingdoms - the continent map 48.9,63.93
step
  talk Bodley##16033
  accept I See Alcaz Island In Your Future...##8970 |goto Eastern Kingdoms - the continent map 48.9,63.93
step
  note Gather 20 Bloodkelp from the Strashaz naga and then return to Bodley inside Blackrock Mountain.
  collect 20 Bloodkelp##22094 |q 8970 |goto Dustwallow Marsh 76.94,19.81 |tip {dropsfrom}Basket of Bloodkelp, Strashaz Warrior, Strashaz Serpent Guard
step
  talk Bodley##16033
  turnin I See Alcaz Island In Your Future...##8970 |goto Eastern Kingdoms - the continent map 48.9,63.93
step
  only not completed(8986) not completed(8987) not completed(8988) not haveq(8986) not haveq(8987) not haveq(8988)
  talk Bodley##16033
  accept More Components of Importance##8985 |goto Eastern Kingdoms - the continent map 48.9,63.93
step
  only not completed(8986) not completed(8987) not completed(8988) not haveq(8986) not haveq(8987) not haveq(8988)
  note Acquire a Starbreeze Village Relic and return it to Bodley inside Blackrock Mountain.
  kill Frostmaul Giant##7428 |q 8985 |goto Winterspring 62.56,69.55 |elite
  collect Starbreeze Village Relic##22227 |q 8985 |goto Winterspring 62.56,69.55
step
  only not completed(8986) not completed(8987) not completed(8988) not haveq(8986) not haveq(8987) not haveq(8988)
  talk Bodley##16033
  turnin More Components of Importance##8985 |goto Eastern Kingdoms - the continent map 48.9,63.93
step
  only not completed(8990) not completed(8991) not completed(8992) not haveq(8990) not haveq(8991) not haveq(8992)
  talk Bodley##16033
  accept The Right Piece of Lord Valthalak's Amulet##8989 |goto Eastern Kingdoms - the continent map 48.9,63.93
step
  only not completed(8990) not completed(8991) not completed(8992) not haveq(8990) not haveq(8991) not haveq(8992)
  note Use the Brazier of Beckoning to summon forth the spirit of Mor Grayhoof and slay him. Return to Bodley inside Blackrock Mountain with the recombined Lord Valthalak's Amulet and the Brazier of Beckoning.
  kill Mor Grayhoof##16080 |q 8989 |goto Blackrock Spire - Dungeon -1,-1 |elite
step
  only not completed(8990) not completed(8991) not completed(8992) not haveq(8990) not haveq(8991) not haveq(8992)
  talk Bodley##16033
  turnin The Right Piece of Lord Valthalak's Amulet##8989 |goto Eastern Kingdoms - the continent map 48.9,63.93
step
  talk Bodley##16033
  accept Final Preparations##8994 |goto Eastern Kingdoms - the continent map 48.9,63.93
step
  note Gather 40 Blackrock Bracers and acquire a Flask of Supreme Power. Return them to Bodley inside Blackrock Mountain.
  collect 40 Blackrock Bracer##22138 |q 8994/1 |goto Blackrock Spire - Dungeon -1,-1 |elite |tip {dropsfrom}Blackhand Incarcerator, Scarshield Acolyte, Scarshield Legionnaire
  collect Flask of Supreme Power##13512 |q 8994 |tip Crafted or bought.
step
  talk Bodley##16033
  turnin Final Preparations##8994 |goto Eastern Kingdoms - the continent map 48.9,63.93
step
  talk Bodley##16033
  accept Mea Culpa, Lord Valthalak##8995 |goto Eastern Kingdoms - the continent map 48.9,63.93
step
  note Use the Brazier of Beckoning to summon Lord Valthalak. Dispatch him, and use Lord Valthalak's Amulet on the corpse. Then, return Lord Valthalak's Amulet to the Spirit of Lord Valthalak.
  use Lord Valthalak##16042 |q 8995 |goto Blackrock Spire - Dungeon -1,-1 |raid |tip {useit}
step
  talk Spirit of Lord Valthalak##16073
  turnin Mea Culpa, Lord Valthalak##8995 |goto Blackrock Spire - Dungeon -1,-1
step
  talk Spirit of Lord Valthalak##16073
  accept Return to Bodley##8996 |goto Blackrock Spire - Dungeon -1,-1
step
  note Return to Bodley inside Blackrock Mountain and give him the Brazier of Beckoning.
  collect Brazier of Beckoning##22056 |q 8996 |goto Blackrock Spire - Dungeon -1,-1
step
  talk Bodley##16033
  turnin Return to Bodley##8996 |goto Eastern Kingdoms - the continent map 48.9,63.93
step
  talk Bodley##16033
  accept Back to the Beginning##8998 |goto Eastern Kingdoms - the continent map 48.9,63.93
step
  note Speak with Mokvar at Grommash Hold in Orgrimmar's Valley of Wisdom.
  talk Mokvar##16012
  turnin Back to the Beginning##8998 |goto Orgrimmar 34.95,38.29
step
  only Warlock
  talk Mokvar##16012
  accept Saving the Best for Last##9012 |goto Orgrimmar 34.95,38.29
step
  only Warlock
  note Give Mokvar your Dreadmist Mask and Dreadmist Robe.
  collect Dreadmist Mask##16698 |q 9012 |goto Scholomance - Dungeon -1,-1 |elite |tip {dropsfrom}Darkmaster Gandling
step
  only Warlock
  talk Mokvar##16012
  turnin Saving the Best for Last##9012 |goto Orgrimmar 34.95,38.29
step
  only Warlock
  talk Daio the Decrepit##14463
  accept The Prison's Bindings##7581 |goto Blasted Lands 34.13,50.14
step
  only Warlock
  note Travel to Dire Maul in Feralas and recover 15 Satyr Blood from the Wildspawn Satyr that inhabit the Warpwood Quarter. Return to Daio in the Tainted Scar when this is done.
  collect 15 Satyr Blood##18603 |q 7581 |goto Dire Maul - Dungeon -1,-1 |elite |tip {dropsfrom}Wildspawn Satyr, Wildspawn Rogue, Wildspawn Trickster
step
  only Warlock
  talk Daio the Decrepit##14463
  turnin The Prison's Bindings##7581 |goto Blasted Lands 34.13,50.14
step
  only Warlock
  talk Daio the Decrepit##14463
  accept The Prison's Casing##7582 |goto Blasted Lands 34.13,50.14
step
  only Warlock
  note Travel to Darkwhisper Gorge in Winterspring and recover 5 Tears of the Hederine from the Hederine demons that occupy the gorge. Return to Daio in the Tainted Scar when you have completed this task.
  kill Hederine Initiate##7461 |q 7582 |goto Winterspring 59.06,83.85 |elite
  collect 5 Tears of the Hederine##18604 |q 7582 |goto Winterspring 59.06,83.85
step
  only Warlock
  talk Daio the Decrepit##14463
  turnin The Prison's Casing##7582 |goto Blasted Lands 34.13,50.14
step
  only Warlock
  talk Daio the Decrepit##14463
  accept Suppression##7583 |goto Blasted Lands 34.13,50.14
step
  only Warlock
  note Venture forth into the Tainted Scar and locate a Doomguard Commander.
  collect Imprisoned Doomguard##18605 |q 7583 |goto Blasted Lands 42.87,74.12
step
  only Warlock
  talk Daio the Decrepit##14463
  turnin Suppression##7583 |goto Blasted Lands 34.13,50.14
step
  only Warlock
  talk Gorzeeki Wildeyes##14437
  accept Lord Banehollow##7623 |goto Burning Steppes 12.44,31.63
step
  only Warlock
  note Purchase Shadowy Potions from Gorzeeki in the Burning Steppes.
  talk Lord Banehollow##9516
  turnin Lord Banehollow##7623 |goto Felwood 35.93,44.42
step
  only Warlock
  talk Lord Banehollow##9516
  accept Ulathek the Traitor##7624 |goto Felwood 35.93,44.42
step
  only Warlock
  note Confront Ulathek, then bring The Traitor's Heart to Lord Banehollow in Jaedenar.
  collect The Traitor's Heart##18719 |q 7624 |goto Felwood 40.76,48.42 |tip {dropsfrom}Ulathek
step
  only Warlock
  talk Lord Banehollow##9516
  turnin Ulathek the Traitor##7624 |goto Felwood 35.93,44.42
step
  only Warlock
  talk Lord Banehollow##9516
  accept Xorothian Stardust##7625 |goto Felwood 35.93,44.42
step
  only Warlock
  note Purchase Xorothian Stardust from Ur'dan. Bring it to Gorzeeki Wildeyes in the Burning Steppes.
  talk Ur'dan##14522
  buy Xorothian Stardust##18687 |q 7625 |goto Felwood 36.18,44.46
step
  only Warlock
  talk Gorzeeki Wildeyes##14437
  turnin Xorothian Stardust##7625 |goto Burning Steppes 12.44,31.63
step
  only Warlock
  talk Gorzeeki Wildeyes##14437
  accept Imp Delivery##7629 |goto Burning Steppes 12.44,31.63
step
  only Warlock
  note Bring the Imp in a Jar to the alchemy lab in the Scholomance. After the parchment is created, return the jar to Gorzeeki Wildeyes.
  talk J'eevee##14500 |q 7629 |goto Scholomance - Dungeon -1,-1
step
  only Warlock
  talk Gorzeeki Wildeyes##14437
  turnin Imp Delivery##7629 |goto Burning Steppes 12.44,31.63
step
  only Warlock
  talk Kurgul##5815
  accept Mor'zul Bloodbringer##7562 |goto Orgrimmar 47.52,46.72
step
  only Warlock
  note Speak with Mor'zul Bloodbringer in the Burning Steppes.
  talk Mor'zul Bloodbringer##14436
  turnin Mor'zul Bloodbringer##7562 |goto Burning Steppes 12.69,31.64
step
  only Warlock
  talk Mor'zul Bloodbringer##14436
  accept Rage of Blood##7563 |goto Burning Steppes 12.69,31.64
step
  only Warlock
  note Bring 30 bottles of Raging Beast's Blood to Mor'zul Bloodbringer in the Burning Steppes.
  collect 30 Raging Beast's Blood##18590 |q 7563 |goto Winterspring 44.76,38.29 |tip {dropsfrom}Ragged Owlbeast, Raging Owlbeast, Crazed Owlbeast
step
  only Warlock
  talk Mor'zul Bloodbringer##14436
  turnin Rage of Blood##7563 |goto Burning Steppes 12.69,31.64
step
  only Warlock
  talk Mor'zul Bloodbringer##14436
  accept Wildeyes##7564 |goto Burning Steppes 12.69,31.64
step
  only Warlock
  note Bring the Case of Blood to Gorzeeki Wildeyes in the Burning Steppes.
  talk Gorzeeki Wildeyes##14437
  turnin Wildeyes##7564 |goto Burning Steppes 12.44,31.63
step
  only Warlock
  talk Mor'zul Bloodbringer##14436
  accept Bell of Dethmoora##7626 |goto Burning Steppes 12.69,31.64
step
  only Warlock
  note Bring 10 Elixirs of Shadow Power to Gorzeeki Wildeyes in the Burning Steppes.
  collect 10 Elixir of Shadow Power##9264 |q 7626 |goto Burning Steppes 12.69,31.64 |tip Crafted or bought.
step
  only Warlock
  talk Gorzeeki Wildeyes##14437
  turnin Bell of Dethmoora##7626 |goto Burning Steppes 12.44,31.63
step
  only Warlock
  talk Mor'zul Bloodbringer##14436
  accept Wheel of the Black March##7627 |goto Burning Steppes 12.69,31.64
step
  only Warlock
  note Bring 6 Large Brilliant Shards and 25 Dark Iron Ore to Gorzeeki in the Burning Steppes.
  collect 6 Large Brilliant Shard##14344 |q 7627/1 |tip Crafted or bought.
  collect 25 Dark Iron Ore##11370 |q 7627 |goto Burning Steppes 64.33,43.33 |tip {dropsfrom}Dark Iron Deposit
step
  only Warlock
  talk Gorzeeki Wildeyes##14437
  turnin Wheel of the Black March##7627 |goto Burning Steppes 12.44,31.63
step
  only Warlock
  talk Mor'zul Bloodbringer##14436
  accept Doomsday Candle##7628 |goto Burning Steppes 12.69,31.64
step
  only Warlock
  note Bring 35 Black Dragonscales to Gorzeeki Wildeyes in the Burning Steppes.
  collect 35 Black Dragonscale##15416 |q 7628 |goto Burning Steppes 91.67,35.54 |tip {dropsfrom}Black Broodling, Black Dragonspawn, Black Wyrmkin
step
  only Warlock
  talk Gorzeeki Wildeyes##14437
  turnin Doomsday Candle##7628 |goto Burning Steppes 12.44,31.63
step
  only Warlock
  talk Gorzeeki Wildeyes##14437
  accept Arcanite##7630 |goto Burning Steppes 12.44,31.63
step
  only Warlock
  note Bring 3 Arcanite Bar to Gorzeeki in the Burning Steppes.
  collect 3 Arcanite Bar##12360 |q 7630 |goto Burning Steppes 12.44,31.63 |tip Crafted or bought.
step
  only Warlock
  talk Gorzeeki Wildeyes##14437
  turnin Arcanite##7630 |goto Burning Steppes 12.44,31.63
step
  only Warlock
  talk Mor'zul Bloodbringer##14436
  accept Dreadsteed of Xoroth##7631 |goto Burning Steppes 12.69,31.64
step
  only Warlock
  note Read Mor'zul's Instructions. Summon a Xorothian Dreadsteed, defeat it, then bind its spirit to you.
  kill Xorothian Dreadsteed##14502 |q 7631 |goto Dire Maul - Dungeon -1,-1 |elite
step
  only Warlock
  talk Dreadsteed Spirit##14504
  turnin Dreadsteed of Xoroth##7631 |goto Dire Maul - Dungeon -1,-1
step
  only not Undead not Tauren Warlock not completed(1472) not haveq(1472)
  talk Gan'rul Bloodeye##5875
  accept Devourer of Souls##1507 |goto Orgrimmar 48.25,45.28
step
  only not Undead not Tauren Warlock not completed(1472) not haveq(1472)
  note Speak with Cazul in the Cleft of Shadow.
  talk Cazul##5909
  turnin Devourer of Souls##1507 |goto Orgrimmar 47.06,46.43
step
  only Warlock not completed(1472) not haveq(1472)
  talk Cazul##5909
  accept Blind Cazul##1508 |goto Orgrimmar 47.06,46.43
step
  only Warlock not completed(1472) not haveq(1472)
  note Speak with Zankaja in Orgrimmar.
  talk Zankaja##5910
  turnin Blind Cazul##1508 |goto Orgrimmar 37.04,59.45
step
  only Warlock not completed(1472) not haveq(1472)
  talk Zankaja##5910
  accept News of Dogran##1509 |goto Orgrimmar 37.04,59.45
step
  only Warlock not completed(1472) not haveq(1472)
  note Speak with Gazrog at the Crossroads.
  talk Gazrog##3464
  turnin News of Dogran##1509 |goto The Barrens 51.93,30.32
step
  only Warlock not completed(1472) not haveq(1472)
  talk Gazrog##3464
  accept News of Dogran##1510 |goto The Barrens 51.93,30.32
step
  only Warlock not completed(1472) not haveq(1472)
  note Speak with Ken'zigla at the Malaka'jin.
  talk Ken'zigla##4197
  turnin News of Dogran##1510 |goto Stonetalon Mountains 73.25,95.13
step
  only Warlock not completed(1472) not haveq(1472)
  talk Ken'zigla##4197
  accept Ken'zigla's Draught##1511 |goto Stonetalon Mountains 73.25,95.13
step
  only Warlock not completed(1472) not haveq(1472)
  note Bring Ken'zigla's Draught to Grunt Logmar at Camp Taurajo.
  talk Grunt Logmar##5911
  turnin Ken'zigla's Draught##1511 |goto The Barrens 44.62,59.27
step
  only Warlock not completed(1472) not haveq(1472)
  talk Grunt Logmar##5911
  accept Dogran's Captivity##1515 |goto The Barrens 44.62,59.27
step
  only Warlock not completed(1472) not haveq(1472)
  note Bring Ken'zigla's Draught to Dogran in the Barrens.
  talk Grunt Dogran##5908
  turnin Dogran's Captivity##1515 |goto The Barrens 43.3,47.89
step
  only Warlock not completed(1472) not haveq(1472)
  talk Grunt Dogran##5908
  accept Love's Gift##1512 |goto The Barrens 43.3,47.89
step
  only Warlock not completed(1472) not haveq(1472)
  note Bring the Dirt-caked Pendant to Gan'rul Bloodeye in Orgrimmar.
  talk Gan'rul Bloodeye##5875
  turnin Love's Gift##1512 |goto Orgrimmar 48.25,45.28
step
  only Warlock not completed(1472) not haveq(1472)
  talk Gan'rul Bloodeye##5875
  accept The Binding##1513 |goto Orgrimmar 48.25,45.28
step
  only Warlock not completed(1472) not haveq(1472)
  note Using Dogran's Pendant, summon and subdue a succubus, then return Dogran's Pendant to Gan'rul Bloodeye in Orgrimmar.
  use Summoned Succubus##5677 |q 1513 |tip {useit}
step
  only Warlock not completed(1472) not haveq(1472)
  talk Gan'rul Bloodeye##5875
  turnin The Binding##1513 |goto Orgrimmar 48.25,45.28
step
  only Warlock not completed(1472) not haveq(1472)
  talk Cazul##5909
  accept Love Hurts##65601 |goto Orgrimmar 47.06,46.43
step
  only Warlock not completed(1472) not haveq(1472)
  note Speak with Magar in Orgrimmar.
  talk Magar##3363
  turnin Love Hurts##65601 |goto Orgrimmar 63.65,49.93
step
  only Warlock not completed(1472) not haveq(1472)
  talk Magar##3363
  accept Wish You Were Here##65610 |goto Orgrimmar 63.65,49.93
step
  only Warlock not completed(1472) not haveq(1472)
  note Investigate Fallen Sky Lake in Ashenvale and report your findings to Gan'rul Bloodeye in Orgrimmar.
  collect Withered Scarf##190232 |q 65610 |goto Ashenvale 65.56,65.53 |tip {dropsfrom}Shadethicket Stone Mover, Shadethicket Bark Ripper, Shadethicket Oracle
step
  only Warlock not completed(1472) not haveq(1472)
  talk Gan'rul Bloodeye##5875
  turnin Wish You Were Here##65610 |goto Orgrimmar 48.25,45.28
step
  only Warlock not completed(1472) not haveq(1472)
  talk Gan'rul Bloodeye##5875
  accept The Binding##65604 |goto Orgrimmar 48.25,45.28
step
  only Warlock not completed(1472) not haveq(1472)
  note Using the Withered Scarf, summon and subdue an incubus, then return the Withered Scarf to Gan'rul Bloodeye in Orgrimmar.
  use Summoned Incubus##185335 |q 65604 |goto Undercity 86.38,26.64 |tip {useit}
step
  only Warlock not completed(1472) not haveq(1472)
  talk Gan'rul Bloodeye##5875
  turnin The Binding##65604 |goto Orgrimmar 48.25,45.28
step
  only Undead Warlock not completed(1507) not haveq(1507)
  talk Carendin Halgar##5675
  accept Devourer of Souls##1472 |goto Undercity 85.06,25.99
step
  only Undead Warlock not completed(1507) not haveq(1507)
  note Speak with Godrick Farsan in the Temple of the Damned.
  talk Godrick Farsan##5693
  turnin Devourer of Souls##1472 |goto Undercity 84.81,14.83
step
  only Warlock not completed(1507) not haveq(1507)
  talk Godrick Farsan##5693
  accept Hearts of the Pure##1476 |goto Undercity 84.81,14.83
step
  only Warlock not completed(1507) not haveq(1507)
  note Bring the hearts of Dalin Forgewright and Comar Villard to Carendin Halgar in the Temple of the Damned.
  collect Dalin's Heart##6312 |q 1476/1 |goto Silverpine Forest 47.6,85.65 |tip {dropsfrom}Dalin Forgewright
  collect Comar's Heart##6313 |q 1476 |tip {dropsfrom}Comar Villard
step
  only Warlock not completed(1507) not haveq(1507)
  talk Carendin Halgar##5675
  turnin Hearts of the Pure##1476 |goto Undercity 85.06,25.99
step
  only Warlock not completed(1507) not haveq(1507)
  talk Carendin Halgar##5675
  accept The Binding##1474 |goto Undercity 85.06,25.99
step
  only Warlock not completed(1507) not haveq(1507)
  note Using the Pure Hearts, summon and subdue a succubus, then return the Pure Hearts to Carendin Halgar in the Magic Quarter of the Undercity.
  use Summoned Succubus##5677 |q 1474 |tip {useit}
step
  only Warlock not completed(1507) not haveq(1507)
  talk Carendin Halgar##5675
  turnin The Binding##1474 |goto Undercity 85.06,25.99
step
  only Warlock not completed(1507) not haveq(1507)
  talk Godrick Farsan##5693
  accept Hearts of the Lovers##65593 |goto Undercity 84.81,14.83
step
  only Warlock not completed(1507) not haveq(1507)
  note Bring the hearts of Avelina Lilly and Isaac Pearson to Carendin Halgar in the Temple of the Damned.
  collect Avelina's Heart##190179 |q 65593/1 |goto Silverpine Forest 62.89,65.18 |tip {dropsfrom}Avelina Lilly
  collect Isaac's Heart##190180 |q 65593 |goto The Barrens 62.29,38.36 |tip {dropsfrom}Isaac Pearson
step
  only Warlock not completed(1507) not haveq(1507)
  talk Carendin Halgar##5675
  turnin Hearts of the Lovers##65593 |goto Undercity 85.06,25.99
step
  only Warlock not completed(1507) not haveq(1507)
  talk Carendin Halgar##5675
  accept The Binding##65597 |goto Undercity 85.06,25.99
step
  only Warlock not completed(1507) not haveq(1507)
  note Using the Lovers' Hearts, summon and subdue an incubus, then return the Lovers' Hearts to Carendin Halgar in the Magic Quarter of the Undercity.
  use Summoned Incubus##185335 |q 65597 |goto Undercity 86.38,26.64 |tip {useit}
step
  only Warlock not completed(1507) not haveq(1507)
  talk Carendin Halgar##5675
  turnin The Binding##65597 |goto Undercity 85.06,25.99
]])
