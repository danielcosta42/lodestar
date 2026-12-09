-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Leveling/Horde/Mount Hyjal (57-60)", {
	faction = "Horde",
	author = "Lodestar Generator",
	next = "Leveling/Horde/Silithus (55-60)",
	rev = "99f596ba",
}, [[
step
  ding 56
step
  talk Hyacinth##248367
  accept Rub Some Dirt In It##91754 |goto Mount Hyjal 54.05,84.39
step
  talk Hyacinth##248367
  accept Leaves to Ligatures##91755 |goto Mount Hyjal 54.05,84.39
step
  only level>=57
  talk Thylaen##265586
  accept Celastrus the Bitter##91923 |goto Mount Hyjal 54.83,84.56
step
  only completed(95316) not completed(91881) not haveq(91881)
  talk Curious Crow##257753
  accept The Western Post##94782 |goto Mount Hyjal 48.26,85.72
step
  talk Curious Crow##257753
  accept Notation, Notation, Notation##95317 |goto Mount Hyjal 48.26,85.72
step
  talk Curious Crow##257753
  accept A Curious Question##95320 |goto Mount Hyjal 48.26,85.72
step
  note Find the imprisoned demon.
  talk Felflick##263757
  turnin A Curious Question##95320 |goto Mount Hyjal 48.58,73.54
step
  talk Felflick##263757
  accept Taste of Ash##95318 |goto Mount Hyjal 48.58,73.54
step
  note Find 12 Fel Ash Experimentation Notes.
  collect 12 Fel Ash Experimentation Notes##274396 |q 95317 |goto Mount Hyjal 49.32,69.52 |tip {dropsfrom}Ashen Acolyte
step
  note Slay 12 Ashen Acolytes.
  kill Ashen Acolyte##260422 |q 95318 |goto Mount Hyjal 49.32,69.52
step
  talk Felflick##263757
  turnin Taste of Ash##95318 |goto Mount Hyjal 48.58,73.54
step
  talk Felflick##263757
  accept Crystalline Collection##95319 |goto Mount Hyjal 48.58,73.54
step
  talk Curious Crow##257753
  turnin Notation, Notation, Notation##95317 |goto Mount Hyjal 48.26,85.72
step
  talk Curious Crow##257753
  accept A Prolific Source##95380 |goto Mount Hyjal 48.26,85.72
step
  talk Curious Crow##257753
  accept Prickly Pinecones##96262 |goto Mount Hyjal 48.26,85.72
step
  note Gather 8 Fel-Slime Crystals and 1 Pristine Fel-Slime Crystal.
  collect 1 Pristine Fel-Slime Crystal##268990 |q 95319/2 |goto Mount Hyjal 48.07,82.64 |tip {dropsfrom}Pristine Crystallized Fel-Slime
  collect 8 Fel-Slime Crystal##274412 |q 95319 |goto Mount Hyjal 44.66,81.9 |tip {dropsfrom}Crystallized Fel-Slime
step
  note Collect 10 Prickly Pinecones under healthy trees.
  collect 10 Prickly Pinecone##273304 |q 96262 |goto Mount Hyjal 48.16,87.98
step
  talk Curious Crow##257753
  turnin Prickly Pinecones##96262 |goto Mount Hyjal 48.26,85.72
step
  note Collect 6 samples of Untainted Soil from around the foothills of Mount Hyjal.
  collect 6 Untainted Soil##247889 |q 91754 |goto Mount Hyjal 61.54,83.43
step
  only haveq(91952)
  note Find the hermit Ketharas on Mount Hyjal.
  talk Ketharas##256222
  turnin The Source of the Corruption##91952 |goto Mount Hyjal 73.34,81.88
step
  click Loose Cog##650234
  accept One Person's Trash##94479 |goto Mount Hyjal 75.27,77.39
step
  note Gather 8 Fel-Slime Ooze.
  collect 8 Fel-Slime Ooze##273008 |q 95380 |goto Mount Hyjal 71.05,77.5 |tip {dropsfrom}Noxious Slime
step
  note Search the Tainted Foothills for someone interested in the metallic piece you found.
  talk Ketharas##256222
  turnin One Person's Trash##94479 |goto Mount Hyjal 73.34,81.88
step
  note Collect 12 Verdant Leaves from Tainted Shrubbery in the foothills of Mount Hyjal.
  collect 12 Verdant Leaves##247892 |q 91755 |goto Mount Hyjal 62.8,70.02 |tip {dropsfrom}Tainted Shrubbery
step
  only haveq(91923)
  note Find and destroy Celastrus the Bitter, and return to Thylaen with its broken frond.
  kill Celastrus the Bitter##249051 |q 91923 |goto Mount Hyjal 65.82,72.8 |elite
  collect Broken Frond of Celastrus##282028 |q 91923 |goto Mount Hyjal 65.82,72.8
step
  only haveq(91923)
  talk Thylaen##265586
  turnin Celastrus the Bitter##91923 |goto Mount Hyjal 54.83,84.56
step
  talk Hyacinth##248367
  turnin Leaves to Ligatures##91755 |goto Mount Hyjal 54.05,84.39
step
  talk Hyacinth##248367
  turnin Rub Some Dirt In It##91754 |goto Mount Hyjal 54.05,84.39
step
  talk Curious Crow##257753
  turnin A Prolific Source##95380 |goto Mount Hyjal 48.26,85.72
step
  talk Felflick##263757
  turnin Crystalline Collection##95319 |goto Mount Hyjal 48.58,73.54
step
  talk Felflick##263757
  accept The Hydra's Head##95378 |goto Mount Hyjal 48.58,73.54
step
  talk Felflick##263757
  accept A Revenge So Sweet##95379 |goto Mount Hyjal 48.58,73.54
step
  note Retrieve the bones of Frezzlie Popwhiz, Tyaeha Darkoath and Dazka Shadowsleep.
  collect Bones of Tyaeha Darkoath##273291 |q 95378/1 |goto Mount Hyjal 46.4,68.98 |tip {dropsfrom}Tyaeha Darkoath
  collect Bones of Dazka Shadowsleep##273292 |q 95378/2 |goto Mount Hyjal 45.17,69.42 |tip {dropsfrom}Dazka Shadowsleep
  collect Bones of Frezzlie Popwhiz##273290 |q 95378 |goto Mount Hyjal 42.91,71.69 |tip {dropsfrom}Frezzlie Popwhiz
step
  note Slay Brashann Grimdark and search his body for his soulstone.
  kill Brashann Grimdark##260440 |q 95379 |goto Mount Hyjal 49.05,70.48
step
  talk Felflick##263757
  turnin The Hydra's Head##95378 |goto Mount Hyjal 48.58,73.54
step
  talk Felflick##263757
  turnin A Revenge So Sweet##95379 |goto Mount Hyjal 48.58,73.54
step
  talk Felflick##263757
  accept A Fitting End##96435 |goto Mount Hyjal 48.58,73.54
step
  talk Velician##278305
  accept The Dying God##96321 |goto Mount Hyjal 36.68,78.23
step
  note Throw the warlock bones onto the bone pile near the slime pools.
  goto Mount Hyjal 40.76,80.23 |tip Warlock Bones Thrown on Slime Altar
step
  click Bone Pile##652449
  turnin A Fitting End##96435 |goto Mount Hyjal 40.83,80.26
step
  only level>=58
  click Bone Pile##652449
  accept Amalgamated Marrow##96255 |goto Mount Hyjal 40.83,80.26
step
  only haveq(96255)
  note Slay the Awakened Fel Ash Slime.
  kill Awakened Fel Ash Slime##264306 |q 96255 |goto Mount Hyjal 40.71,80.36 |elite
step
  only haveq(96255)
  talk Felflick##263757
  turnin Amalgamated Marrow##96255 |goto Mount Hyjal 48.58,73.54
step
  only completed(96255)
  talk Felflick##263757
  accept A Revenge Now Bitter##96322 |goto Mount Hyjal 48.58,73.54
step
  only haveq(96322)
  note Speak to Felflick.
  goto Mount Hyjal 49.31,77.24 |tip Decide What to do with Felflick
step
  note Find someone on Mount Hyjal who may be interested in the Faintly Glowing Staff.
  talk Curious Crow##257753
  turnin The Dying God##96321 |goto Mount Hyjal 48.26,85.72
step
  only haveq(96322)
  talk Curious Crow##257753
  turnin A Revenge Now Bitter##96322 |goto Mount Hyjal 48.26,85.72
step
  talk Hyacinth##248367
  accept Bark Bite##91770 |goto Mount Hyjal 54.05,84.39
step
  talk Curious Crow##257753
  accept An Oldstone But An Old Friend##96131 |goto Mount Hyjal 48.26,85.72
step
  note Apply the poultice to Fraxinus.
  talk Fraxinus##248366 |q 91770 |goto Mount Hyjal 53.33,84.26
step
  talk Fraxinus##248366
  turnin Bark Bite##91770 |goto Mount Hyjal 53.33,84.26
step
  talk Fraxinus##248366
  accept Fine Feathered Friend##95766 |goto Mount Hyjal 53.33,84.26
step
  talk Fraxinus##248366
  accept The Dying Ancients##92959 |goto Mount Hyjal 53.33,84.26
step
  note Find the strange bird in the corrupted lands on the southwest slope.
  talk Curious Crow##257753
  turnin Fine Feathered Friend##95766 |goto Mount Hyjal 48.26,85.72
step
  note Hunt down and destroy the corrupted ancient Sunderbark, then plant a seed in his remains.
  goto Mount Hyjal 63.49,74.29 |tip Seed planted in Sunderbark's remains
step
  talk Kaylaena Springwhisper##249235
  accept Premiere Parts##92008 |goto Mount Hyjal 60.1,61.18
step
  talk Kaylaena Springwhisper##249235
  accept Kindling, Kinda##92594 |goto Mount Hyjal 60.1,61.18
step
  talk Phoebe Highfeather##260825
  accept Highfeather Helper##92147 |goto Mount Hyjal 54.48,63.91
step
  talk Phoebe Highfeather##260825
  accept Tarnished Treasures##96252 |goto Mount Hyjal 54.48,63.91
step
  talk Skylord Omnuron##254131
  accept Spear of the Skylord##91883 |goto Mount Hyjal 54.31,63.95
step
  click Corrupted Growth##651409
  accept Fetid Corruption##96296 |goto Mount Hyjal 48.54,56.33
step
  note Slay Zarrat Wormwing and return Omnuron's Spear.
  collect Omnuron's Spear##268998 |q 91883 |goto Mount Hyjal 50.63,57.66 |tip {dropsfrom}Zarrat Wormwing
step
  note Slay 18 Wormwing harpies on Mount Hyjal and bring their feathers to Phoebe Highfeather.
  collect 18 Wormwing Pinfeather##268997 |q 92147 |goto Mount Hyjal 48.47,55.66 |tip {dropsfrom}Wormwing Harpy, Wormwing Windwitch, Wormwing Ambusher
step
  note Collect 8 Tarnished Highfeather Bangles from Wormwing Harpy nests.
  collect 8 Tarnished Highfeather Bangle##273164 |q 96252 |goto Mount Hyjal 47.73,59.38
step
  note Find and remove 6 Corrupted Knots from the trees nearby.
  click Corrupted Growth##651409 |q 96296 |goto Mount Hyjal 48.54,56.33
step
  talk Lisbael Highfeather##268168
  accept Past Wing and Claw##96145 |goto Mount Hyjal 42.06,52.08
step
  talk Shalla'kal##255683
  accept Kits and Cats##93615 |goto Mount Hyjal 31.3,50.3
step
  talk Galvinquam Leafsyre##267109
  accept Sacred Refreshment##96979 |goto Mount Hyjal 32.89,54.44
step
  note Find Shalla'kal's kittens in the wilds of Mount Hyjal.
  talk Shalla'kal##255683
  turnin Kits and Cats##93615 |goto Mount Hyjal 31.3,50.3
step
  only completed(92102)
  talk Veteran of the Third War##265375
  accept Ends Meet##93567 |goto Mount Hyjal 27.5,50.9
step
  only completed(92102)
  note Allow the Veteran of the Third War to tell his story at the broken cannon in Mourning's Rest.
  talk Veteran of the Third War##265375
  turnin Ends Meet##93567 |goto Mount Hyjal 27.5,50.9
step
  talk Barkskin Matriarch##244425
  accept Barkskin Breakout##91698 |goto Mount Hyjal 31.5,58.59
step
  note Recover a Deadwood Key from a Deadwood Warden and return to the Barkskin Cage.
  collect Deadwood Key##272936 |q 91698 |goto Mount Hyjal 30.67,58.49 |tip {dropsfrom}Deadwood Warden
step
  talk Barkskin Matriarch##244425
  turnin Barkskin Breakout##91698 |goto Mount Hyjal 31.5,58.59
step
  talk Barkskin Matriarch##244425
  accept Open Season##91696 |goto Mount Hyjal 31.5,58.59
step
  note Escort the Barkskin Matriarch out of Deadwood Den and return to Barkskin Burrow.
  talk Brerufa##256978
  turnin Open Season##91696 |goto Mount Hyjal 20.56,71.73
step
  talk Eluneth##264089
  accept Eyes of the Watchers##90865 |goto Mount Hyjal 18.78,62.01
step
  talk Veteran of the Third War##255009
  accept Anywhere But Here##92100 |goto Mount Hyjal 20.36,59.31
step
  only completed(95316) not completed(91881) not haveq(91881)
  note Meet Zet'gan at the outpost.
  talk Zet'gan##244511
  turnin The Western Post##94782 |goto Mount Hyjal 13.82,54.75
step
  only not completed(95027) not haveq(95027)
  talk Zet'gan##244511
  accept Feathers in Flight##92609 |goto Mount Hyjal 13.82,54.75
step
  talk Ortak Lomgok##244512
  accept Herbs for the Bruised and Weary##96616 |goto Mount Hyjal 12.93,52.85
step
  only not completed(92449) not haveq(92449)
  talk Zet'gan##244511
  accept Blight No More##95026 |goto Mount Hyjal 13.82,54.75
step
  talk Kal'tinzan##265788
  accept Flags of Our Forebears##91794 |goto Mount Hyjal 13.77,53.06
step
  note Find the Veteran of the Third War's scabbard near Elderwild.
  click Embroidered Scabbard##654121
  turnin Anywhere But Here##92100 |goto Mount Hyjal 8.75,46.48
step
  click Embroidered Scabbard##654121
  accept Battle Recall##96550 |goto Mount Hyjal 8.75,46.48
step
  note Use the Embroidered Scabbard to speak with the war veteran and hear his story at the overlook in Elderwild.
  talk Veteran of the Third War##255038
  turnin Battle Recall##96550 |goto Mount Hyjal 8.8,46.48
step
  talk Veteran of the Third War##255038
  accept Lifted by Legacy##92101 |goto Mount Hyjal 8.8,46.48
step
  note Retrieve 8 Watcher's Eyes for Eluneth.
  collect 8 Watcher's Eye##273322 |q 90865 |goto Mount Hyjal 22.89,46 |tip {dropsfrom}Eternal Sentry
step
  only not completed(92449) not haveq(92449)
  note Eliminate 3 Forgotten Soldiers and 12 Fleshflay Raveners.
  kill Forgotten Soldier##249247 |q 95026/1 |goto Mount Hyjal 23.64,52.91
  kill Fleshflay Ravener##249228 |q 95026 |goto Mount Hyjal 23.86,55.19
step
  talk Eluneth##264089
  turnin Eyes of the Watchers##90865 |goto Mount Hyjal 18.78,62.01
step
  only not completed(92449) not haveq(92449)
  talk Zet'gan##244511
  turnin Blight No More##95026 |goto Mount Hyjal 13.82,54.75
step
  only level>=57
  talk Zet'gan##244511
  accept Final Death##92592 |goto Mount Hyjal 13.82,54.75
step
  only haveq(92592)
  note Use the Survivor's Torch on the Bone Pile, then collect the Reanimator's Amulet.
  collect Reanimator's Amulet##268573 |q 92592 |goto Mount Hyjal 26.67,54.13 |tip {dropsfrom}Scourge Reanimator
step
  click Old Wardrobe##656815
  accept Sawyer's Legacy##97001 |goto Mount Hyjal 33.29,40.96
step
  note Collect 12 Hyjal Silphium.
  collect 12 Hyjal Silphium##274979 |q 96616 |goto Mount Hyjal 34.24,44.19
step
  note Fill Galvinquam Leafsyre's drinking gourd at the waterfall ahead.
  goto Mount Hyjal 41.48,44.96 |tip Galvinquam's Drinking Gourd refilled
step
  talk Galvinquam Leafsyre##267109
  turnin Sacred Refreshment##96979 |goto Mount Hyjal 32.89,54.44
step
  talk Galvinquam Leafsyre##267109
  accept Trail Assist##96991 |goto Mount Hyjal 32.89,54.44
step
  only not completed(95027) not haveq(95027)
  note Gather 9 Hyjal Owl Feathers for Zet'gan.
  collect 9 Hyjal Owl Feather##253341 |q 92609 |goto Mount Hyjal 34.46,67.93 |tip {dropsfrom}Hyjal Owl, Tainted Hyjal Owl, Hyjal Owl Nest
step
  talk Skylord Omnuron##254131
  turnin Spear of the Skylord##91883 |goto Mount Hyjal 54.31,63.95
step
  talk Phoebe Highfeather##260825
  turnin Highfeather Helper##92147 |goto Mount Hyjal 54.48,63.91
step
  note Seek Phoebe Highfeather at the Shrine of Aviana.
  talk Phoebe Highfeather##260825
  turnin Past Wing and Claw##96145 |goto Mount Hyjal 54.48,63.91
step
  talk Phoebe Highfeather##260825
  turnin Tarnished Treasures##96252 |goto Mount Hyjal 54.48,63.91
step
  talk Phoebe Highfeather##260825
  turnin Fetid Corruption##96296 |goto Mount Hyjal 54.48,63.91
step
  note Destroy 15 Tainted Shrubbery for Kaylaena Springwhisper at the workshop in the Tainted Foothills.
  kill Tainted Shrubbery##248395 |q 92594 |goto Mount Hyjal 62.8,70.02
step
  note Take the Faintly Glowing Branch to Ketharas.
  talk Ketharas##256222
  turnin An Oldstone But An Old Friend##96131 |goto Mount Hyjal 73.34,81.88
step
  only not completed(96833) not haveq(96833)
  talk Thark Gorax##266802
  accept Farsight Guided##96830 |goto Mount Hyjal 79.94,70.69
step
  talk Kaylaena Springwhisper##249235
  turnin Kindling, Kinda##92594 |goto Mount Hyjal 60.1,61.18
step
  only haveq(92020)
  note Take Hol'anyee's Big Book of Big Lizards to a druid at the summit of Mount Hyjal.
  talk Tiala Whitemane##40833
  turnin Hol'anyee's Big Book of Big Lizards##92020 |goto Mount Hyjal 68.85,50.6
step
  note Deliver Galvinquam's Belongings to Marn Euhron in the Summit.
  talk Marn Euhorn##264795
  turnin Trail Assist##96991 |goto Mount Hyjal 68.3,46.71
step
  talk Sebelia##243815
  accept Mending Communications##93197 |goto Mount Hyjal 70.87,51.55
step
  talk Marn Euhorn##264795
  accept Cleansing Winds##92017 |goto Mount Hyjal 68.3,46.71
step
  talk Toron Rockhoof##243855
  accept Twisted Tools##92533 |goto Mount Hyjal 68.88,48.35
step
  only level>=57
  talk Tiala Whitemane##40833
  accept A Thorn in the Paw##93407 |goto Mount Hyjal 68.85,50.6
step
  talk Thisalee Crow##254915
  accept Cult Closure##93584 |goto Mount Hyjal 68.99,49.99
step
  talk Marn Euhorn##264795
  accept Power Wash##96301 |goto Mount Hyjal 68.3,46.71
step
  note Enter the Well of Eternity and observe its effects on the Venom-dripping Heart.
  collect Vacant Heart##274163 |q 96301 |goto Mount Hyjal 68.3,46.71
step
  talk Tiala Whitemane##40833
  accept Return to Jereman##99670 |goto Mount Hyjal 68.85,50.6
step
  talk Marn Euhorn##264795
  turnin Power Wash##96301 |goto Mount Hyjal 68.3,46.71
step
  only level>=57
  click Bookshelf##710894
  accept Challenger of the Gods##93521 |goto Mount Hyjal 76.93,35.44
step
  note Recover a Wicked Ritualist's Kris and a Recoiling Gnarlybark Staff from Blackthorne cultists.
  collect Recoiling Gnarlybark Staff##273828 |q 92533/2 |goto Mount Hyjal 73.01,34.16 |tip {dropsfrom}Blackthorne Adept, Blackthorne Priest
  collect Wicked Ritualist's Kris##273832 |q 92533 |goto Mount Hyjal 72.35,40.4 |tip {dropsfrom}Blackthorne Cultist, Blackthorne Outrunner
step
  only haveq(93407)
  note Find thorn seeds in the forests at the summit of Mount Hyjal and bring them back to Tiala Whitemane.
  collect Thorn Seed##263227 |q 93407 |goto Mount Hyjal 74.64,39.83 |tip {dropsfrom}Thorn Bush
step
  note Kill 10 Blackthorne Adepts and 10 Wild-branded Cultists.
  kill Blackthorne Cultist##249551 |q 93584/1 |goto Mount Hyjal 72.35,40.4
  kill Blackthorne Adept##264570 |q 93584 |goto Mount Hyjal 73.01,34.16
step
  talk Toron Rockhoof##243855
  turnin Twisted Tools##92533 |goto Mount Hyjal 68.88,48.35
step
  only haveq(93407)
  talk Tiala Whitemane##40833
  turnin A Thorn in the Paw##93407 |goto Mount Hyjal 68.85,50.6
step
  only haveq(93521)
  note Take Ve'han's Research Notes to Tiala Whitemane.
  talk Tiala Whitemane##40833
  turnin Challenger of the Gods##93521 |goto Mount Hyjal 68.85,50.6
step
  talk Thisalee Crow##254915
  turnin Cult Closure##93584 |goto Mount Hyjal 68.99,49.99
step
  only completed(93407)
  talk Tiala Whitemane##40833
  accept Summit Sentries##93127 |goto Mount Hyjal 68.85,50.6
step
  only completed(93407) level>=57
  talk Tiala Whitemane##40833
  accept A Thorny Solution##93547 |goto Mount Hyjal 68.85,50.6
step
  talk Thisalee Crow##254915
  accept Memory Mist##96303 |goto Mount Hyjal 68.99,49.99
step
  only haveq(93127)
  note Reactivate the sentinel stones north, west, and south around the Blackthorne cultists.
  talk Tiala Whitemane##40833
  turnin Summit Sentries##93127 |goto Mount Hyjal 68.85,50.6
step
  only haveq(93547)
  note Plant thorn seeds near the inn, the storage tower, and the grouping of trees at the loyalist druid camp.
  talk Tiala Whitemane##40833
  turnin A Thorny Solution##93547 |goto Mount Hyjal 68.85,50.6
step
  click Troll Remains##656786
  accept Tribal Colors##96998 |goto Mount Hyjal 61.59,41.48
step
  only haveq(91877)
  note Find Maerion Thaelemaches somewhere on Mount Hyjal.
  talk Maerion Thaelemaches##267097
  turnin Demon Hunter's Hunter##91877 |goto Mount Hyjal 63.41,26.1
step
  talk Maerion Thaelemaches##267097
  accept Maerion's Misery##97009 |goto Mount Hyjal 63.41,26.1
step
  talk Yashiro##267121
  accept Blademaster's Bonfires##96959 |goto Mount Hyjal 49.33,32.63
step
  note Collect 1 Horde Flag and 3 Scraps of Horde Heraldry for Kal'tinzan at Elderwild.
  collect 1 Horde Flag##253249 |q 91794/1 |goto Mount Hyjal 53.07,33.83
  collect 3 Scrap of Horde Heraldry##274949 |q 91794 |goto Mount Hyjal 50.86,36.41 |tip {dropsfrom}Felguard Sentinel, Doomguard, Mazzogore
step
  note Light the two bonfires in Dae'gun and return to Yashiro.
  talk Yashiro##267121
  turnin Blademaster's Bonfires##96959 |goto Mount Hyjal 49.33,32.63
step
  only level>=60
  talk Yashiro##267121
  accept Yashiro's Windwalk##96983 |goto Mount Hyjal 49.33,32.63
step
  talk Elaena Moonwhisper##263406
  accept Siphoned Ephemeral Essence##92960 |goto Mount Hyjal 43.77,32.24
step
  note Return to Jereman at the Cradle of Tranquility.
  talk Jereman##267158
  turnin Return to Jereman##99670 |goto Mount Hyjal 41.15,45.16
step
  only completed(92102)
  talk Veteran of the Third War##265375
  accept Soldier's Solace##96558 |goto Mount Hyjal 27.5,50.9
step
  only completed(92102)
  note Recover the Battle Cache buried on Mount Hyjal.
  goto Mount Hyjal 28.8,52.68 |tip Spirits put to rest
step
  only completed(92102)
  click Battle Cache##613848
  turnin Soldier's Solace##96558 |goto Mount Hyjal 29,52.8
step
  talk Kal'tinzan##265788
  turnin Flags of Our Forebears##91794 |goto Mount Hyjal 13.77,53.06
step
  only haveq(92592)
  talk Zet'gan##244511
  turnin Final Death##92592 |goto Mount Hyjal 13.82,54.75
step
  only not completed(95027) not haveq(95027)
  talk Zet'gan##244511
  turnin Feathers in Flight##92609 |goto Mount Hyjal 13.82,54.75
step
  talk Ortak Lomgok##244512
  turnin Herbs for the Bruised and Weary##96616 |goto Mount Hyjal 12.93,52.85
step
  only not completed(96833) not haveq(96833)
  note Look for signs of Horde in the northwest of Mount Hyjal.
  talk Ortak Lomgok##244512
  turnin Farsight Guided##96830 |goto Mount Hyjal 12.93,52.85
step
  note Take the War Paint Wrap to someone who may recognize it.
  talk Zet'gan##244511
  turnin Tribal Colors##96998 |goto Mount Hyjal 13.82,54.75
step
  talk Ortak Lomgok##244512
  accept A Rest Without Pain##96622 |goto Mount Hyjal 12.93,52.85
step
  talk Zet'gan##244511
  accept Wrap Return##96999 |goto Mount Hyjal 13.82,54.75
step
  only completed(95316) not completed(91688) not completed(91881) not completed(92449) not haveq(91688) not haveq(91881) not haveq(92449) completed(92592)
  talk Zet'gan##244511
  accept To the Summit of Eternity##95248 |goto Mount Hyjal 13.82,54.75
step
  only not completed(95027) not haveq(95027) level>=60
  talk Zet'gan##244511
  accept Head Scratcher##92446 |goto Mount Hyjal 13.82,54.75
step
  note Deliver the Hyjal Silphium Poultice to Enho and Maruke.
  talk Ortak Lomgok##244512
  turnin A Rest Without Pain##96622 |goto Mount Hyjal 12.93,52.85
step
  talk Brerufa##256978
  accept Balance Through Strength##93952 |goto Mount Hyjal 20.56,71.73
step
  talk Fennar Mossmane##256626
  accept Herbs of the Hollow##93828 |goto Mount Hyjal 20.16,77.99
step
  note Collect 10 Dried Hanging Herbs from around Barkskin Burrow and return them to Fennar Mossmane.
  get Herbs of the Hollow |q 93828
step
  talk Fennar Mossmane##256626
  accept Water of Hyjal##93830 |goto Mount Hyjal 20.16,77.99
step
  note Fill a waterskin provided by Fennar Mossmane at the pond outside of the Deadwood Furbolg den.
  collect Filled Hyjal Waterskin##263030 |q 93830 |goto Mount Hyjal 20.16,77.99
step
  talk Elder Pinespeaker##256650
  accept Wicked Wisdom##93833 |goto Mount Hyjal 21.77,79.37
step
  talk Dala Fairmaw##256629
  accept Burrow Beetles##93834 |goto Mount Hyjal 21.08,78.51
step
  note Gather 10 Burrow Beetle Bits for Dala Fairmaw.
  collect 10 Burrow Beetle Bits##262803 |q 93834 |goto Mount Hyjal 21.71,78.87 |tip {dropsfrom}Burrow Beetle
step
  talk Fennar Mossmane##256626
  turnin Herbs of the Hollow##93828 |goto Mount Hyjal 20.16,77.99
step
  talk Fennar Mossmane##256626
  turnin Water of Hyjal##93830 |goto Mount Hyjal 20.16,77.99
step
  talk Dala Fairmaw##256629
  turnin Burrow Beetles##93834 |goto Mount Hyjal 21.08,78.51
step
  talk Elder Mistpaw##256627
  accept Barkskin Beginnings##94504 |goto Mount Hyjal 21.77,78.98
step
  talk Elder Pinespeaker##256650
  accept Burrow Bonding##96666 |goto Mount Hyjal 21.77,79.37
step
  talk Elder Mistpaw##256627
  accept Shatter the Stonewatchers##93832 |goto Mount Hyjal 21.77,78.98
step
  note Raise your reputation with the Barkskin Burrow to Neutral.
  talk Elder Mistpaw##256627
  turnin Barkskin Beginnings##94504 |goto Mount Hyjal 21.77,78.98
step
  note Raise your reputation with the Barkskin Burrow to Friendly.
  talk Elder Pinespeaker##256650
  turnin Burrow Bonding##96666 |goto Mount Hyjal 21.77,79.37
step
  talk Elder Mistpaw##256627
  accept Deeproar Down##95107 |goto Mount Hyjal 21.77,78.98
step
  talk Elder Pinespeaker##256650
  accept Mystic Mix##95108 |goto Mount Hyjal 21.77,79.37
step
  note Kill two Deadwood Death Mystics and destroy two Deadwood Cauldrons within Deadwood Den.
  talk Elder Mistpaw##256627
  turnin Mystic Mix##95108 |goto Mount Hyjal 21.77,78.98
step
  talk Fennar Mossmane##256626
  accept Water of Hyjal##95273 |goto Mount Hyjal 20.16,77.99
step
  note Collect 5 Grand Hippogryph Feathers and 3 Oily Chimaera Hair for Marn.
  collect 5 Grand Hippogryph Feather##274287 |q 92017/1 |goto Mount Hyjal 36.48,66.77 |tip {dropsfrom}Mountain Squallclimber
step
  only completed(95316) not completed(91688) not completed(91881) not completed(92449) not haveq(91688) not haveq(91881) not haveq(92449) haveq(95248)
  note Travel to the Summit of Eternity and speak with the druids about the survivor village.
  talk Thisalee Crow##254915
  turnin To the Summit of Eternity##95248 |goto Mount Hyjal 68.99,49.99
step
  note Collect 5 Grand Hippogryph Feathers and 3 Oily Chimaera Hair for Marn.
  collect 3 Oily Chimaera Hair##274288 |q 92017 |goto Mount Hyjal 69.59,44.56 |tip {dropsfrom}Wildbreath Chimaerok
step
  talk Marn Euhorn##264795
  turnin Cleansing Winds##92017 |goto Mount Hyjal 68.3,46.71
step
  only not completed(95027) not haveq(95027) haveq(92446)
  note Take the rabbit carcass into the woods to the south, lure out Head Scratcher, defeat him, and bring his claws back to Zet'gan.
  kill Head Scratcher##251199 |q 92446 |goto Mount Hyjal 35.29,71.25 |elite
  collect Head Scratcher's Scratchers##251781 |q 92446 |goto Mount Hyjal 35.29,71.25
step
  note Bring 5 owl bodies to Elder Pinespeaker in Barkskin Burrow in Hyjal.
  collect 5 Intact Owl Body##262816 |q 93833 |goto Mount Hyjal 34.46,67.93 |tip {dropsfrom}Hyjal Owl
step
  note Defeat 9 Deadwood Den Guardians and return to Brerufa.
  kill Deadwood Den Guardian##252063 |q 93952 |goto Mount Hyjal 37.89,68.4
step
  note Kill Chieftain Deeproar and return his staff to Elder Pinespeaker in Barkskin Burrow.
  kill Chieftain Deeproar##259875 |q 95107 |goto Mount Hyjal 28.57,59.84
step
  note Empty the Barkskin Purification Tonic provided by Fennar Mossmane in the water at the bottom of Deadwood Den.
  goto Mount Hyjal 32.43,60.69 |tip Secrets of the depths discovered
step
  talk Brerufa##256978
  turnin Balance Through Strength##93952 |goto Mount Hyjal 20.56,71.73
step
  talk Brerufa##256978
  accept Of Friend and Fur##92111 |goto Mount Hyjal 20.56,71.73
step
  note Enter Barkskin Burrow and find the furbolg they call Osi.
  talk Osi Mistpaw##256646
  turnin Of Friend and Fur##92111 |goto Mount Hyjal 21.08,80.19
step
  talk Elder Pinespeaker##256650
  turnin Wicked Wisdom##93833 |goto Mount Hyjal 21.77,79.37
step
  talk Elder Pinespeaker##256650
  turnin Deeproar Down##95107 |goto Mount Hyjal 21.77,79.37
step
  talk Fennar Mossmane##256626
  turnin Water of Hyjal##95273 |goto Mount Hyjal 20.16,77.99
step
  talk Osi Mistpaw##256646
  accept Sweetpaw Jam##93831 |goto Mount Hyjal 21.08,80.19
step
  note Gather 30 Bear Berries from Hyjal and return to Osi Mistpaw.
  collect 30 Bear Berries##262818 |q 93831 |goto Mount Hyjal 30.65,73.42
step
  talk Osi Mistpaw##256646
  turnin Sweetpaw Jam##93831 |goto Mount Hyjal 21.08,80.19
step
  talk Osi Mistpaw##256646
  accept Meet the Elders##91697 |goto Mount Hyjal 21.08,80.19
step
  note Find and speak with Elder Mistpaw and Elder Pinespeaker within Barkskin Burrow.
  kill Elder Pinespeaker##256650 |q 91697/1 |goto Mount Hyjal 21.77,79.37
  kill Elder Mistpaw##256627 |q 91697 |goto Mount Hyjal 21.77,78.98
step
  talk Elder Mistpaw##256627
  turnin Meet the Elders##91697 |goto Mount Hyjal 21.77,78.98
step
  talk Suma Mossmane##260661
  accept Barkbound Blessings##93825 |goto Mount Hyjal 20.82,79.81
step
  talk Elder Mistpaw##256627
  accept Deal Dread to Deadwood##93826 |goto Mount Hyjal 21.77,78.98
step
  talk Thobon Sapclaw##256660
  accept Windswept Wards##93827 |goto Mount Hyjal 18.52,78.6
step
  note Gather 12 clumps of Moonveil Moss and return to Suma Mossmane.
  collect 12 Moonveil Moss##262802 |q 93825 |goto Mount Hyjal 32.28,68.02
step
  note Defeat 8 Deadwood Totemics and 8 Deadwood Fel-Tenders and return to Elder Pinespeaker.
  kill Deadwood Fel-Tender##252096 |q 93826/2 |goto Mount Hyjal 33.23,68.49
  kill Deadwood Totemic##252116 |q 93826 |goto Mount Hyjal 33.1,69.82
step
  talk Suma Mossmane##260661
  turnin Barkbound Blessings##93825 |goto Mount Hyjal 20.82,79.81
step
  talk Elder Pinespeaker##256650
  turnin Deal Dread to Deadwood##93826 |goto Mount Hyjal 21.77,79.37
step
  only not completed(95027) not haveq(95027) haveq(92446)
  talk Zet'gan##244511
  turnin Head Scratcher##92446 |goto Mount Hyjal 13.82,54.75
step
  note Destroy 6 Eternal Sentry gargoyles in the destroyed Alliance base in upper Hyjal and return to Elder Mistpaw.
  kill Eternal Sentry##249237 |q 93832 |goto Mount Hyjal 22.89,46
step
  note Collect 16 Enchanted Harpy Amulet and return to Thobon Sapclaw.
  collect 16 Enchanted Harpy Amulet##263028 |q 93827 |goto Mount Hyjal 48.47,55.66 |tip {dropsfrom}Wormwing Harpy, Wormwing Windwitch, Wormwing Ambusher
step
  talk Marn Euhorn##264795
  accept Rootwork##92016 |goto Mount Hyjal 68.3,46.71
step
  talk Marn Euhorn##264795
  accept Arch Absolution##96302 |goto Mount Hyjal 68.3,46.71
step
  note Retrieve 6 Ephemeral Essences for Elaena Moonwhisper.
  collect 6 Ephemeral Essence##271220 |q 92960 |goto Mount Hyjal 64.36,35.43 |tip {dropsfrom}Defiling Hound
step
  only haveq(96983)
  note Fight your way through Dae'gun with Yashiro.
  kill Doomguard Xarkul##267439 |q 96983 |goto Mount Hyjal 61.23,31.05 |elite
step
  note Bring 12 Felhound Spikes to Maerion Thaelemaches in Dae'gun.
  collect 12 Felhound Spike##276100 |q 97009 |goto Mount Hyjal 64.36,35.43 |tip {dropsfrom}Defiling Hound
step
  talk Maerion Thaelemaches##267097
  turnin Maerion's Misery##97009 |goto Mount Hyjal 63.41,26.1
step
  talk Maerion Thaelemaches##267097
  accept Blind Vengeance##97010 |goto Mount Hyjal 63.41,26.1
step
  only haveq(96983)
  talk Yashiro##267121
  turnin Yashiro's Windwalk##96983 |goto Mount Hyjal 49.33,32.63
step
  note Climb to the top of the Horde Mage Tower and throw an Explosive Runeshard to signal for Maerion Thaelemaches to launch his attack on the demons.
  goto Mount Hyjal 53.45,33.38 |tip Explosive Runeshards detonated
step
  talk Elaena Moonwhisper##263406
  turnin Siphoned Ephemeral Essence##92960 |goto Mount Hyjal 43.77,32.24
step
  only level>=60
  talk Elaena Moonwhisper##263406
  accept Drawing Down the Malevolent##96003 |goto Mount Hyjal 43.77,32.24
step
  only haveq(96003)
  note Use the Eye of Endless Influence on Bethra'zel and Mazzogore to siphon their power, then deliver the killing blow.
  use Mazzogore##252457 |q 96003/2 |goto Mount Hyjal 50.62,38.37 |tip {useit}
  use Bethra'zel the Feeble##263394 |q 96003 |goto Mount Hyjal 58.32,33.52 |tip {useit}
step
  only haveq(96003)
  talk Elaena Moonwhisper##263406
  turnin Drawing Down the Malevolent##96003 |goto Mount Hyjal 43.77,32.24
step
  only completed(96003)
  talk Elaena Moonwhisper##263406
  accept As the Crow Flies##96025 |goto Mount Hyjal 43.77,32.24
step
  talk Maerion Thaelemaches##267097
  turnin Blind Vengeance##97010 |goto Mount Hyjal 63.41,26.1
step
  note Enter the Well of Eternity and examine the roots of Nordrassil.
  goto Mount Hyjal 74.31,36.39 |tip Nordrassil's deep roots examined
step
  note Take Marn's incense and allow the smoke to ward the air around Archimonde's remains.
  goto Mount Hyjal 70.78,40.39 |tip Warding Ritual performed
step
  talk Marn Euhorn##264795
  turnin Rootwork##92016 |goto Mount Hyjal 68.3,46.71
step
  only haveq(96025)
  note Meet Elaena's friend at the summit in Hyjal.
  talk Thisalee Crow##254915
  turnin As the Crow Flies##96025 |goto Mount Hyjal 68.99,49.99
step
  talk Marn Euhorn##264795
  turnin Arch Absolution##96302 |goto Mount Hyjal 68.3,46.71
step
  talk Fraxinus##248366
  turnin The Dying Ancients##92959 |goto Mount Hyjal 53.33,84.26
step
  talk Thobon Sapclaw##256660
  turnin Windswept Wards##93827 |goto Mount Hyjal 18.52,78.6
step
  talk Elder Mistpaw##256627
  turnin Shatter the Stonewatchers##93832 |goto Mount Hyjal 21.77,78.98
step
  note Retrieve Kaylaena Springbolt's parts order from Nami in Everlook.
  talk Nami##228216
  turnin Premiere Parts##92008 |goto Winterspring 61.33,36.92 |tip {turninat}Winterspring
step
  talk Nami##228216
  accept Crate Expectations##92009 |goto Winterspring 61.33,36.92
step
  note Take mail parcels from Sebelia at the summit camp on Mount Hyjal to Innkeeper Vizzie in Everlook.
  talk Innkeeper Vizzie##11118
  turnin Mending Communications##93197 |goto Winterspring 61.36,38.83 |tip {turninat}Winterspring
step
  talk Innkeeper Vizzie##11118
  accept Unfrozen Deliveries##93406 |goto Winterspring 61.36,38.83
step
  note Find 4 pieces of Missing Mail in the hills north of Everlook and bring it back to Innkeeper Vizzie.
  collect 4 Missing Mail##258323 |q 93406 |goto Winterspring 43.59,38.51 |tip {dropsfrom}Rogue Ice Thistle, Ice Thistle Yeti, Ice Thistle Matriarch
step
  talk Innkeeper Vizzie##11118
  turnin Unfrozen Deliveries##93406 |goto Winterspring 61.36,38.83 |tip {turninat}Winterspring
step
  talk Innkeeper Vizzie##11118
  accept Top of the Post##93269 |goto Winterspring 61.36,38.83
step
  note Take mail from Everlook up to Innkeeper Sebelia on the summit of Mount Hyjal.
  talk Sebelia##243815
  turnin Top of the Post##93269 |goto Mount Hyjal 70.87,51.55
step
  note Gently transport the crate of parts and baubles to Kaylaena Springwhisper in Mount Hyjal.
  goto Mount Hyjal 60.41,62.16 |tip Shipment delivered to Mount Hyjal before it expires
step
  talk Kaylaena Springwhisper##249235
  turnin Crate Expectations##92009 |goto Mount Hyjal 60.1,61.18
step
  talk Kaylaena Springwhisper##249235
  accept Rubble Rummage##92011 |goto Mount Hyjal 60.1,61.18
step
  note Scavenge the remains of the Horde base and return 5 Frayed Wire, 5 Scrap Metal, and 5 Calcified Excrement to Kaylaena.
  collect 5 Calcified Excrement##269244 |q 92011/2 |goto Mount Hyjal 60.63,39.56
  collect Warped Metal Scrap##269246 |q 92011/3 |goto Mount Hyjal 57.56,37.93 |tip {dropsfrom}Tarnished Shield Dome, Rusting Metal Chunk
  collect 5 Frayed Wire##250775 |q 92011 |goto Mount Hyjal 53.11,34.11 |tip {dropsfrom}Tangle of Wire
step
  talk Kaylaena Springwhisper##249235
  turnin Rubble Rummage##92011 |goto Mount Hyjal 60.1,61.18
step
  talk Kaylaena Springwhisper##249235
  accept Siegecraft##92328 |goto Mount Hyjal 60.1,61.18
step
  note Turn the two gears and connect the two battery terminals on both sides of Kaylaena's Glaive Thrower.
  talk Kaylaena Springwhisper##249235
  turnin Siegecraft##92328 |goto Mount Hyjal 60.1,61.18
step
  talk Kaylaena Springwhisper##249235
  accept Drum Up Trouble##92329 |goto Mount Hyjal 60.1,61.18
step
  note Walk to the ridge south of Kaylaena's workshop and find a way to make a loud distracting commotion to draw the chimaera Ghansurok in range to be attacked.
  goto Mount Hyjal 60.31,62.95 |tip Ghansurok drawn towards the Glaive Thrower
step
  talk Kaylaena Springwhisper##249235
  turnin Drum Up Trouble##92329 |goto Mount Hyjal 60.1,61.18
step
  only completed(93407) level>=60
  talk Fayran Elthas##41861
  accept Bait the Beast##93444 |goto Mount Hyjal 68.71,46.8
step
  only haveq(93444)
  note Kill a Nightsaber Guardian, then bait out and kill Ghansurok using the Nightsaber Guardian haunch on the northern ridge of the summit.
  kill Ghansurok##264867 |q 93444 |goto Mount Hyjal 68.92,24.16 |elite
step
  only haveq(93444)
  talk Fayran Elthas##41861
  turnin Bait the Beast##93444 |goto Mount Hyjal 68.71,46.8
step
  note Take the War Paint Wrap to someone in Sen'jin Village.
  talk Tai'tasi##3187
  turnin Wrap Return##96999 |goto Durotar 56.41,73.79 |tip {turninat}Durotar
step
  note Use the Enchanted Branch to release 5 wisps around Nordrassil.
  kill Wisp##3681 |q 96303 |goto Darnassus 46.66,50.07
step
  talk Thisalee Crow##254915
  turnin Memory Mist##96303 |goto Mount Hyjal 68.99,49.99
step
  note Find the Veteran of the Third War's markings of significance on the Great Lift.
  goto Thousand Needles 31.93,24.01 |tip Tobin's spot visited
step
  click Carving##652438
  turnin Lifted by Legacy##92101 |goto Thousand Needles 31.93,24.06 |tip {turninat}Thousand Needles
step
  note Take the Sawyer Family Ledger to Abigail Sawyer in Undercity's War Quarter.
  talk Abigail Sawyer##4604
  turnin Sawyer's Legacy##97001 |goto Undercity 54.7,38.76 |tip {turninat}Undercity
step
  note {travel}Silithus
  goto Silithus 48.95,36.69
]])
