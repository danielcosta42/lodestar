-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Leveling/Horde/Tanaris (50-54)", {
	faction = "Horde",
	author = "Lodestar Generator",
	next = "Leveling/Horde/Un'Goro Crater (51-55)",
	rev = "b60984b5",
}, [[
step
  ding 49
step
  talk Tran'rek##7876
  accept Super Sticky##4504 |goto Tanaris 51.57,26.76
step
  talk Tran'rek##7876
  accept Thistleshrub Valley##3362 |goto Tanaris 51.57,26.76
step
  talk Tooga##5955
  accept Tooga's Quest##1560 |goto Tanaris 30,70
step
  talk Tooga##5955
  accept Oasis##97540 |goto Tanaris 30,70
step
  note Tran'rek in Gadgetzan wants you to kill 8 Gnarled Thistleshrubs and 8 Thistleshrub Rootshapers.
  kill Gnarled Thistleshrub##5490 |q 3362/1 |goto Tanaris 29.65,66.4
  kill Thistleshrub Rootshaper##5485 |q 3362 |goto Tanaris 29.69,66.35
step
  note Show the newly quenched Tooga the way back to his wife, Torta.
  talk Tooga##5955
  turnin Oasis##97540 |goto Tanaris 30,70
step
  only haveq(2966)
  note Bring the miniature platinum discs to the gates of Uldum in Tanaris and look for clues as to the connection between the two.
  click Uldum Pedestal##142343
  turnin Seeing What Happens##2966 |goto Tanaris 37.63,81.4
step
  only completed(2946,2966)
  talk Stone Watcher of Norgannon##7918
  accept The Stone Watcher##2954 |goto Tanaris 37.6,81.4
step
  only completed(2946,2966)
  note Learn the purpose of the Stone Watcher of Norgannon, and then interact with the Uldum Pedestal in the Tanaris desert.
  talk Stone Watcher of Norgannon##7918 |q 2954 |goto Tanaris 37.6,81.4
step
  only completed(2946,2966)
  click Uldum Pedestal##142343
  turnin The Stone Watcher##2954 |goto Tanaris 37.63,81.4
step
  only completed(2946,2966)
  click Uldum Pedestal##142343
  accept Return to Thunder Bluff##2967 |goto Tanaris 37.63,81.4
step
  only haveq(3380)
  note Find Marvon Rivetseeker in Tanaris.
  talk Marvon Rivetseeker##7771
  turnin The Sunken Temple##3380 |goto Tanaris 52.71,45.92
step
  only completed(3380,3445)
  talk Marvon Rivetseeker##7771
  accept The Stone Circle##3444 |goto Tanaris 52.71,45.92
step
  talk Tran'rek##7876
  turnin Thistleshrub Valley##3362 |goto Tanaris 51.57,26.76
step
  note {fp}Bulkrek Ragefist
  goto Tanaris 51.6,25.44 |tip {vendor}
step
  note Show Tooga the way back to his wife, Torta.
  talk Torta##6015 |q 1560 |goto Tanaris 66.58,25.67
step
  talk Torta##6015
  turnin Tooga's Quest##1560 |goto Tanaris 66.58,25.67
step
  click Egg-O-Matic##142071
  accept The Super Egg-O-Matic##2741 |goto Tanaris 52.39,26.97
step
  only haveq(81)
  note Deliver the barrel to Dran Droffers in Orgrimmar.
  talk Dran Droffers##6986
  turnin Ripple Delivery##81 |goto Orgrimmar 59.49,36.57 |tip {turninat}Orgrimmar
step
  only completed(32,7732) level>=50
  talk Zilzibin Drumlore##7010
  accept March of the Silithid##4494 |goto Orgrimmar 56.26,46.68
step
  only not completed(1000) not completed(1004) not haveq(1000) not haveq(1004) level>=54
  talk Warcaller Gorlach##10880
  accept The New Frontier##1018 |goto Orgrimmar 37.68,75.16
step
  only completed(32,7732) haveq(4494)
  note Speak to Alchemist Pestlezugg in Gadgetzan.
  talk Alchemist Pestlezugg##5594
  turnin March of the Silithid##4494 |goto Tanaris 50.89,26.96
step
  only completed(32,7732) completed(4494) level>=50
  talk Alchemist Pestlezugg##5594
  accept Bungle in the Jungle##4496 |goto Tanaris 50.89,26.96
step
  note Collect 12 samples of Super Sticky Tar for Tran'rek in Gadgetzan.
  collect 12 Super Sticky Tar##11834 |q 4504 |goto Un'Goro Crater 58.98,31.38 |tip {dropsfrom}Tar Beast, Tar Lurker, Tar Lord
step
  only completed(32,7732) haveq(4496)
  note Bring a Gorishi Scent Gland and 5 Un'Goro Soil samples to Alchemist Pestlezugg in Gadgetzan.
  collect 5 Un'Goro Soil##11018 |q 4496/2 |goto Un'Goro Crater 47,52.9 |tip {dropsfrom}Un'Goro Dirt Pile
  collect Gorishi Scent Gland##11837 |q 4496 |goto Un'Goro Crater 50.14,75.97 |tip {dropsfrom}Gorishi Wasp, Gorishi Worker, Gorishi Reaver
step
  talk Tran'rek##7876
  turnin Super Sticky##4504 |goto Tanaris 51.57,26.76
step
  only completed(32,7732) haveq(4496)
  talk Alchemist Pestlezugg##5594
  turnin Bungle in the Jungle##4496 |goto Tanaris 50.89,26.96
step
  only completed(32,7732) completed(4496) level>=50
  talk Alchemist Pestlezugg##5594
  accept Pawn Captures Queen##4507 |goto Tanaris 50.89,26.96
step
  only not completed(1000) not completed(1004) not haveq(1000) not haveq(1004) haveq(1018)
  note Speak with Arch Druid Hamuul Runetotem on the Elder Rise of Thunder Bluff about the Cenarion Circle's call to explore the frontiers of Kalimdor.
  talk Arch Druid Hamuul Runetotem##5769
  turnin The New Frontier##1018 |goto Thunder Bluff 78.62,28.56 |tip {turninat}Thunder Bluff
step
  only completed(2946,2966)
  note Speak with Nara Wildmane in Thunder Bluff.
  talk Nara Wildmane##5770
  turnin Return to Thunder Bluff##2967 |goto Thunder Bluff 75.65,31.61 |tip {turninat}Thunder Bluff
step
  only completed(2946,2966)
  talk Nara Wildmane##5770
  accept A Future Task##2968 |goto Thunder Bluff 75.65,31.61
step
  only completed(2946,2966)
  note Speak with Sage Truthseeker in Thunder Bluff.
  talk Sage Truthseeker##3978
  turnin A Future Task##2968 |goto Thunder Bluff 34.4,46.87 |tip {turninat}Thunder Bluff
step
  collect Hippogryph Egg##8564 |q 2741 |goto Feralas 56.65,75.89
step
  click Egg-O-Matic##142071
  turnin The Super Egg-O-Matic##2741 |goto Tanaris 52.39,26.97
step
  only completed(3380,3445)
  note Retrieve the Stone Circle from Marvon Rivetseeker's workshop in Ratchet.
  collect Stone Circle##10556 |q 3444 |goto The Barrens 62.5,38.54 |tip {dropsfrom}Marvon's Chest
step
  only completed(3380,3445)
  talk Marvon Rivetseeker##7771
  turnin The Stone Circle##3444 |goto Tanaris 52.71,45.92
step
  only completed(32,7732) haveq(4507)
  note Defeat the Gorishi Hive Queen once she is summoned.
  collect Gorishi Queen Brain##11835 |q 4507 |goto Un'Goro Crater 43.85,81.39 |tip {dropsfrom}Gorishi Hive Queen
step
  only completed(32,7732) haveq(4507)
  talk Alchemist Pestlezugg##5594
  turnin Pawn Captures Queen##4507 |goto Tanaris 50.89,26.96
step
  only completed(32,7732) completed(4507) level>=50
  talk Alchemist Pestlezugg##5594
  accept Calm Before the Storm##4509 |goto Tanaris 50.89,26.96
step
  only completed(32,7732) haveq(4509)
  note Bring Pestlezugg's Un'Goro Report to Zilzibin Drumlore in Orgrimmar.
  talk Zilzibin Drumlore##7010
  turnin Calm Before the Storm##4509 |goto Orgrimmar 56.26,46.68 |tip {turninat}Orgrimmar
step
  only completed(32,7732) completed(4509) level>=50
  talk Zilzibin Drumlore##7010
  accept Calm Before the Storm##4511 |goto Orgrimmar 56.26,46.68
step
  only completed(32,7732) haveq(4511)
  note Bring the Bank Voucher to Karus in the bank of Orgrimmar.
  talk Karus##3309
  turnin Calm Before the Storm##4511 |goto Orgrimmar 49.58,69.12 |tip {turninat}Orgrimmar
step
  note {travel}Thunder Bluff
  goto Thunder Bluff 78.62,28.56
]])
