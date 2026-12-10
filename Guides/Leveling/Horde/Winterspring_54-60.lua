-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Leveling/Horde/Winterspring (54-60)", {
	faction = "Horde",
	author = "Lodestar Generator",
	next = "Leveling/Horde/Mount Hyjal (57-60)",
	rev = "e9fe3012",
}, [[
step
  ding 53
step
  only completed(3908)
  talk Donova Snowden##9298
  accept The Videre Elixir##3909 |goto Winterspring 31.27,45.16
step
  note {fp}Yugrek
  goto Winterspring 60.47,36.3 |tip {vendor}
step
  only completed(4808)
  talk Felnok Steelspring##10468
  accept Chillwind Horns##4809 |goto Winterspring 61.63,38.61
step
  talk Harlo Wigglesworth##11755
  accept A Strange One##6605 |goto Winterspring 61.12,38.43
step
  only completed(4808)
  note Bring 8 Uncracked Chillwind Horns to Felnok Steelspring.
  collect 8 Uncracked Chillwind Horn##12444 |q 4809 |goto Winterspring 44.88,42.22 |tip {dropsfrom}Fledgling Chillwind, Chillwind Chimaera, Chillwind Ravager
step
  only completed(4808)
  talk Felnok Steelspring##10468
  turnin Chillwind Horns##4809 |goto Winterspring 61.63,38.61
step
  talk Umi Rumplesnicker##10305
  accept Are We There, Yeti?##3783 |goto Winterspring 60.88,37.62
step
  only level>=56
  talk Storm Shadowhoof##10303
  accept Ursius of the Shardtooth##5054 |goto Winterspring 61.93,38.38
step
  talk Meggi Peppinrocker##11754
  accept Trouble in Winterspring!##6603 |goto Winterspring 60.66,38.17
step
  only hasitem(12771)
  use Empty Firewater Flask##12771 |tip It starts the quest.
  accept Winterfall Firewater##5083
step
  only haveq(5054)
  note Storm Shadowhoof at Everlook in Winterspring wants you to kill Ursius.
  kill Ursius##10806 |q 5054 |goto Winterspring 60.92,32.9 |elite
step
  only haveq(5054)
  talk Storm Shadowhoof##10303
  turnin Ursius of the Shardtooth##5054 |goto Winterspring 61.93,38.38
step
  note Collect 10 Thick Yeti Furs for Umi Rumplesnicker in Everlook.
  collect 10 Thick Yeti Fur##12366 |q 3783 |goto Winterspring 43.59,38.51 |tip {dropsfrom}Rogue Ice Thistle, Ice Thistle Yeti
step
  only haveq(5083)
  note Bring the Empty Firewater Flask to Donova Snowden in Winterspring.
  talk Donova Snowden##9298
  turnin Winterfall Firewater##5083 |goto Winterspring 31.27,45.16
step
  note Find Donova Snowden near the hot springs in Winterspring.
  talk Donova Snowden##9298
  turnin Trouble in Winterspring!##6603 |goto Winterspring 31.27,45.16
step
  only completed(980)
  talk Donova Snowden##9298
  accept Strange Sources##4842 |goto Winterspring 31.27,45.16
step
  talk Donova Snowden##9298
  accept Threat of the Winterfall##5082 |goto Winterspring 31.27,45.16
step
  only completed(5083)
  talk Donova Snowden##9298
  accept Falling to Corruption##5084 |goto Winterspring 31.27,45.16
step
  note Donova Snowden in Winterspring wants you to kill 8 Winterfall Pathfinders, 8 Winterfall Den Watchers, and 8 Winterfall Totemics.
  kill Winterfall Totemic##7441 |q 5082/3 |goto Winterspring 39.75,42.66
  kill Winterfall Pathfinder##7442 |q 5082/1 |goto Winterspring 34.72,36.96
step
  talk Umi Rumplesnicker##10305
  turnin Are We There, Yeti?##3783 |goto Winterspring 60.88,37.62
step
  talk Umi Rumplesnicker##10305
  accept Are We There, Yeti?##977 |goto Winterspring 60.88,37.62
step
  note Donova Snowden in Winterspring wants you to kill 8 Winterfall Pathfinders, 8 Winterfall Den Watchers, and 8 Winterfall Totemics.
  kill Winterfall Den Watcher##7440 |q 5082 |goto Winterspring 66.54,35.92
step
  talk Donova Snowden##9298
  turnin Threat of the Winterfall##5082 |goto Winterspring 31.27,45.16
step
  only completed(980)
  note Follow Donova Snowden's instructions, then report back.
  goto Winterspring 59.82,74.25 |tip Discover Darkwhisper Gorge
step
  only completed(980)
  talk Donova Snowden##9298
  turnin Strange Sources##4842 |goto Winterspring 31.27,45.16
step
  talk Salfa##11556
  accept Winterfall Activity##8464 |goto Winterspring 27.73,34.5
step
  only completed(5054) level>=58
  talk Storm Shadowhoof##10303
  accept Brumeran of the Chillwind##5055 |goto Winterspring 61.93,38.38
step
  only haveq(5055)
  note Storm Shadowhoof at Everlook in Winterspring wants you to kill Brumeran.
  kill Brumeran##10807 |q 5055 |goto Winterspring 62.54,57.9 |elite
step
  note Collect 2 Pristine Yeti Horns for Umi Rumplesnicker in Everlook.
  collect 2 Pristine Yeti Horn##12367 |q 977 |goto Winterspring 70.01,41.24 |tip {dropsfrom}Ice Thistle Matriarch, Ice Thistle Patriarch
step
  note Salfa wants you to kill 8 Winterfall Shaman, 8 Winterfall Den Watchers, and 8 Winterfall Ursa. Salfa is located just outside the entrance to Timbermaw Hold in Winterspring.
  kill Winterfall Shaman##7439 |q 8464/1 |goto Winterspring 67.86,38.06
  kill Winterfall Ursa##7438 |q 8464/3 |goto Winterspring 66.66,37.07
  kill Winterfall Den Watcher##7440 |q 8464 |goto Winterspring 66.54,35.92
step
  only hasitem(20742)
  use Winterfall Ritual Totem##20742 |tip It starts the quest.
  accept Winterfall Ritual Totem##8471
step
  talk Umi Rumplesnicker##10305
  turnin Are We There, Yeti?##977 |goto Winterspring 60.88,37.62
step
  only haveq(5055)
  talk Storm Shadowhoof##10303
  turnin Brumeran of the Chillwind##5055 |goto Winterspring 61.93,38.38
step
  only level>=55
  talk Sar Browneye##11718
  accept Shardtooth Pulling##97264 |goto Winterspring 58.3,12.79
step
  only level>=55
  talk Rilan Howard##11751
  accept Two-Headed Ravagers##97403 |goto Winterspring 58.26,12.87
step
  only completed(4741) hasitem(12558)
  use Blue-feathered Necklace##12558 |tip It starts the quest.
  accept Guarding Secrets##4882
step
  only haveq(97264)
  note Remove 12 Elder Shardtooth from nearby areas, then return to Sarna Brownhorn.
  kill Elder Shardtooth##7445 |q 97264 |goto Winterspring 59.8,20.33
step
  only haveq(97403)
  note Kill 15 Chillwind Ravagers and return to Rilan Howard in northern Winterspring.
  kill Chillwind Ravager##7449 |q 97403 |goto Winterspring 58.58,21.52
step
  only haveq(97264)
  talk Sar Browneye##11718
  turnin Shardtooth Pulling##97264 |goto Winterspring 58.3,12.79
step
  only haveq(97403)
  talk Rilan Howard##11751
  turnin Two-Headed Ravagers##97403 |goto Winterspring 58.26,12.87
step
  only completed(97264) level>=55
  talk Sar Browneye##11718
  accept Too Bad to Bear##97404 |goto Winterspring 58.3,12.79
step
  only haveq(97404)
  note Kill the old shardtooth matriarchs, Kuroma and Kamuro, and return their heads to Sarna Brownhorn.
  collect Kuroma's Head##278097 |q 97404/1 |goto Winterspring 59.22,11.67 |tip {dropsfrom}Kuroma
  collect Kamuro's Head##278098 |q 97404 |goto Winterspring 59.33,11.72 |tip {dropsfrom}Kamuro
step
  only haveq(97404)
  talk Sar Browneye##11718
  turnin Too Bad to Bear##97404 |goto Winterspring 58.3,12.79
step
  talk Salfa##11556
  turnin Winterfall Activity##8464 |goto Winterspring 27.73,34.5
step
  only completed(5055) level>=60
  talk Storm Shadowhoof##10303
  accept Shy-Rotam##5056 |goto Winterspring 61.93,38.38
step
  only level>=55
  talk Harlo Wigglesworth##11755
  accept A Little Luck##6606 |goto Winterspring 61.12,38.43
step
  only level>=55
  talk Evie Whirlbrew##11188
  accept Shroud of the Winter Wilds##92859 |goto Winterspring 60.75,37.78
step
  only haveq(6606)
  note Speak with Witch Doctor Mau'ari in Everlook.
  talk Witch Doctor Mau'ari##10307
  turnin A Little Luck##6606 |goto Winterspring 61.92,38.3
step
  only level>=55
  talk Witch Doctor Mau'ari##10307
  accept Luck Be With You##969 |goto Winterspring 61.92,38.3
step
  only level>=60
  talk Umaron Stragarelm##11757
  accept Halt the Hail##97490 |goto Winterspring 61.86,38.23
step
  only haveq(92859)
  note Bring 5 Winterspring Chimaera Fur and 5 Winterspring Owl Feathers to Evie Whirlbrew.
  collect 5 Winterspring Owl Feather##281242 |q 92859/2 |goto Winterspring 60.91,33.9 |tip {dropsfrom}Winterspring Owl, Winterspring Screecher
  collect Chillwind Chimaera Fur##281241 |q 92859 |goto Winterspring 44.88,42.22 |tip {dropsfrom}Fledgling Chillwind, Chillwind Chimaera, Chillwind Ravager
step
  only haveq(97490)
  note Search the southern hills of Winterspring for the giant known as Hailspite and recover the frost moss that grows upon him.
  kill Hailspite##269213 |q 97490 |goto Winterspring 65.63,56.21 |elite
  collect Hailspite Frostmoss##278091 |q 97490 |goto Winterspring 65.63,56.21
step
  only haveq(969)
  note Collect 4 Frostmaul Shards for Witch Doctor Mau'ari in Everlook.
  collect 4 Frostmaul Shards##12334 |q 969 |goto Winterspring 61.84,67.99
step
  only haveq(5056)
  note Storm Shadowhoof at Everlook in Winterspring wants you to defeat Shy-Rotam.
  kill Shy-Rotam##10737 |q 5056 |goto Winterspring 49.81,9.8 |elite
step
  only haveq(969)
  talk Witch Doctor Mau'ari##10307
  turnin Luck Be With You##969 |goto Winterspring 61.92,38.3
step
  only haveq(5056)
  talk Storm Shadowhoof##10303
  turnin Shy-Rotam##5056 |goto Winterspring 61.93,38.38
step
  only haveq(92859)
  talk Evie Whirlbrew##11188
  turnin Shroud of the Winter Wilds##92859 |goto Winterspring 60.75,37.78
step
  only haveq(97490)
  talk Umaron Stragarelm##11757
  turnin Halt the Hail##97490 |goto Winterspring 61.86,38.23
step
  only completed(969) level>=55
  talk Witch Doctor Mau'ari##10307
  accept Cache of Mau'ari##975 |goto Winterspring 61.92,38.3
step
  only completed(5056)
  talk Storm Shadowhoof##10303
  accept Past Endeavors##5057 |goto Winterspring 61.93,38.38
step
  only completed(92859) level>=55
  talk Evie Whirlbrew##11188
  accept Shroud of the Winter Wilds##98462 |goto Winterspring 60.75,37.78
step
  only haveq(975)
  note Speak to Witch Doctor Mau'ari again in a moment to receive the lucky charm.
  talk Witch Doctor Mau'ari##10307
  turnin Cache of Mau'ari##975 |goto Winterspring 61.92,38.3
step
  only haveq(5057)
  talk Storm Shadowhoof##10303
  turnin Past Endeavors##5057 |goto Winterspring 61.93,38.38
step
  only haveq(98462)
  note Bring 5 Chillwind Chimaera Fur and 5 Winterspring Owl Feathers to Evie Whirlbrew.
  collect 5 Winterspring Owl Feather##281242 |q 98462/2 |goto Winterspring 60.91,33.9 |tip {dropsfrom}Winterspring Owl, Winterspring Screecher
  collect 5 Chillwind Chimaera Fur##281241 |q 98462 |goto Winterspring 44.88,42.22 |tip {dropsfrom}Fledgling Chillwind, Chillwind Chimaera, Chillwind Ravager
step
  only haveq(98462)
  talk Evie Whirlbrew##11188
  turnin Shroud of the Winter Wilds##98462 |goto Winterspring 60.75,37.78
step
  only completed(5160) level>=57
  talk Haleh##10929
  accept Wrath of the Blue Flight##5161 |goto Winterspring 54.55,51.2
step
  only completed(5160) haveq(5161)
  note Speak with Haleh if you wish to continue.
  talk Haleh##10929
  turnin Wrath of the Blue Flight##5161 |goto Winterspring 54.55,51.2
step
  only completed(3908)
  note Seek out Gregan Brewspewer in northern Feralas. From him, learn how you may acquire the Videre Elixir, then return to Donova Snowden in Winterspring.
  collect Videre Elixir##11243 |q 3909 |goto Feralas 45.12,25.57 |tip {dropsfrom}Gregan Brewspewer
step
  only completed(3908)
  talk Donova Snowden##9298
  turnin The Videre Elixir##3909 |goto Winterspring 31.27,45.16
step
  only completed(3908)
  talk Donova Snowden##9298
  accept Meet at the Grave##3912 |goto Winterspring 31.27,45.16
step
  note Speak with Winna Hazzard in Felwood.
  talk Winna Hazzard##9996
  turnin A Strange One##6605 |goto Felwood 34.21,52.34 |tip {turninat}Felwood
step
  only completed(4741) haveq(4882)
  note Take the Blue-feathered Necklace to Trull Failbane at Bloodvenom Post.
  talk Trull Failbane##10306
  turnin Guarding Secrets##4882 |goto Felwood 34.73,52.79 |tip {turninat}Felwood
step
  only completed(4741) completed(4882)
  talk Trull Failbane##10306
  accept Guarding Secrets##4883 |goto Felwood 34.73,52.79
step
  only haveq(5084)
  note Search the Deadwood furbolg camp in northern Felwood for a clue.
  click Deadwood Cauldron##176091
  turnin Falling to Corruption##5084 |goto Felwood 60.2,5.84 |tip {turninat}Felwood
step
  only completed(5084)
  click Deadwood Cauldron##176091
  accept Mystery Goo##5085 |goto Felwood 60.2,5.84
step
  only haveq(8471)
  note Take the Winterfall Ritual Totem inside Timbermaw Hold and see if one of the furbolgs there will find a use for the item. The Timbermaw will not speak with you unless you are of Neutral reputation or greater with them.
  talk Kernda##11558
  turnin Winterfall Ritual Totem##8471 |goto Felwood 65.5,3.52 |tip {turninat}Felwood
step
  only haveq(4987)
  note Based on the magic enchanted within the Glyphed Oaken Branch, its delivery to the Cenarion Circle in Thunder Bluff is the next step the tauren druid sought. Seek one of the druids there for assistance.
  talk Nara Wildmane##5770
  turnin Glyphed Oaken Branch##4987 |goto Thunder Bluff 75.65,31.61 |tip {turninat}Thunder Bluff
step
  only completed(4741) haveq(4883)
  note Take the Blue-feathered Necklace to Nara Wildmane.
  talk Nara Wildmane##5770
  turnin Guarding Secrets##4883 |goto Thunder Bluff 75.65,31.61 |tip {turninat}Thunder Bluff
step
  only haveq(8923)
  note Take the Sealed Venom Container to Mux Manascrambler in Gadgetzan.
  talk Mux Manascrambler##16014
  turnin A Supernatural Device##8923 |goto Tanaris 52.47,27.23 |tip {turninat}Tanaris
step
  only completed(3908)
  note Go to the graveyard outside Gadgetzan, and use the Videre Elixir. Follow the rest of Donova's instructions to find Gaeriyan.
  talk Gaeriyan##9299
  turnin Meet at the Grave##3912 |goto Tanaris 53.92,23.33 |tip {turninat}Tanaris
step
  only completed(3908)
  talk Gaeriyan##9299
  accept A Grave Situation##3913 |goto Tanaris 53.92,23.33
step
  only completed(3908)
  note Resurrect, then look for the gravestone that Gaeriyan told you to find.
  click A Conspicuous Gravestone##148504
  turnin A Grave Situation##3913 |goto Tanaris 53.81,29.06 |tip {turninat}Tanaris
step
  only completed(3908)
  click A Conspicuous Gravestone##148504
  accept Linken's Sword##3914 |goto Tanaris 53.81,29.06
step
  only haveq(5085)
  note Report back to Donova Snowden with your findings.
  talk Donova Snowden##9298
  turnin Mystery Goo##5085 |goto Winterspring 31.27,45.16
step
  only completed(5085)
  talk Donova Snowden##9298
  accept Toxic Horrors##5086 |goto Winterspring 31.27,45.16
step
  only completed(3908)
  note Deliver Linken's Superior Sword to Linken in Un'Goro Crater.
  talk Linken##8737
  turnin Linken's Sword##3914 |goto Un'Goro Crater 44.66,8.1 |tip {turninat}Un'Goro Crater
step
  only completed(3908)
  talk Linken##8737
  accept A Gnome's Assistance##3941 |goto Un'Goro Crater 44.66,8.1
step
  only completed(3908)
  note Find J.D. Collie in the cave at Marshal's Refuge.
  talk J.D. Collie##9117
  turnin A Gnome's Assistance##3941 |goto Un'Goro Crater 41.92,2.7 |tip {turninat}Un'Goro Crater
step
  only completed(3908)
  talk J.D. Collie##9117
  accept Linken's Memory##3942 |goto Un'Goro Crater 41.92,2.7
step
  only completed(3908)
  note Find Eridan Bluewind in southern Felwood.
  talk Eridan Bluewind##9116
  turnin Linken's Memory##3942 |goto Felwood 51.35,81.51 |tip {turninat}Felwood
step
  only completed(3908)
  talk Eridan Bluewind##9116
  accept Silver Heart##4084 |goto Felwood 51.35,81.51
step
  only completed(3908)
  note Collect 11 Silvery Claws and 1 Irontree Heart for Eridan Bluewind in Felwood.
  collect 11 Silvery Claws##11172 |q 4084/1 |goto Felwood 48.43,78.77 |tip {dropsfrom}Angerclaw Bear, Angerclaw Grizzly, Angerclaw Mauler
  collect 1 Irontree Heart##11173 |q 4084 |goto Felwood 46.58,23.75 |tip {dropsfrom}Irontree Wanderer, Irontree Stomper
step
  only completed(3908)
  talk Eridan Bluewind##9116
  turnin Silver Heart##4084 |goto Felwood 51.35,81.51 |tip {turninat}Felwood
step
  only completed(3908)
  talk Eridan Bluewind##9116
  accept Aquementas##4005 |goto Felwood 51.35,81.51
step
  only haveq(5086)
  note Collect 3 Toxic Horror Droplets for Donova Snowden in Winterspring.
  collect 3 Toxic Horror Droplet##12822 |q 5086 |goto Felwood 48.91,24.66 |tip {dropsfrom}Toxic Horror
step
  only haveq(5086)
  talk Donova Snowden##9298
  turnin Toxic Horrors##5086 |goto Winterspring 31.27,45.16
step
  only completed(5086)
  talk Donova Snowden##9298
  accept Winterfall Runners##5087 |goto Winterspring 31.27,45.16
step
  only haveq(5087)
  note Find the Winterfall Runners and stop them from delivering their shipment to Winterfall Village.
  collect Winterfall Crate##12829 |q 5087 |goto Winterspring 27.96,34.52 |tip {dropsfrom}Winterfall Runner
step
  only haveq(5087)
  talk Donova Snowden##9298
  turnin Winterfall Runners##5087 |goto Winterspring 31.27,45.16
step
  only completed(5087) level>=59
  talk Donova Snowden##9298
  accept High Chief Winterfall##5121 |goto Winterspring 31.27,45.16
step
  only haveq(5121)
  note Donova Snowden in Winterspring wants you to defeat High Chief Winterfall.
  kill High Chief Winterfall##10738 |q 5121 |goto Winterspring 69.56,38.31 |elite
step
  only completed(5087) level>=59
  kill High Chief Winterfall##10738 |goto Winterspring 69.56,38.31 |elite |tip Loot the quest item here — it starts the quest.
  accept The Final Piece##5123 |goto Winterspring 69.56,38.31
step
  only haveq(5121)
  talk Donova Snowden##9298
  turnin High Chief Winterfall##5121 |goto Winterspring 31.27,45.16
step
  only haveq(5123)
  note Bring the Crudely-written Log to Donova Snowden in Winterspring.
  talk Donova Snowden##9298
  turnin The Final Piece##5123 |goto Winterspring 31.27,45.16
step
  only completed(5123)
  talk Donova Snowden##9298
  accept Words of the High Chief##5128 |goto Winterspring 31.27,45.16
step
  only haveq(5128)
  note Take the Crudely-written Log to Kelek Skykeeper in southern Felwood.
  talk Kelek Skykeeper##10920
  turnin Words of the High Chief##5128 |goto Felwood 51.14,81.75 |tip {turninat}Felwood
step
  only completed(3908)
  note Take the Book of Aquor, the Silvery Claws, and the Irontree Heart to Tanaris.
  collect Silver Totem of Aquementas##11522 |q 4005 |goto Tanaris 70.4,49.9 |tip {dropsfrom}Aquementas
step
  only completed(3908)
  talk J.D. Collie##9117
  turnin Aquementas##4005 |goto Un'Goro Crater 41.92,2.7 |tip {turninat}Un'Goro Crater
step
  only completed(3908)
  talk J.D. Collie##9117
  accept Linken's Adventure##3961 |goto Un'Goro Crater 41.92,2.7
step
  only completed(3908)
  note Take the Silver Totem of Aquementas to Linken in Marshal's Refuge.
  talk Linken##8737
  turnin Linken's Adventure##3961 |goto Un'Goro Crater 44.66,8.1 |tip {turninat}Un'Goro Crater
step
  only completed(3908) level>=56
  talk Linken##8737
  accept It's Dangerous to Go Alone##3962 |goto Un'Goro Crater 44.66,8.1
step
  only completed(3908) haveq(3962)
  note Travel to Fire Plume Ridge, south of Marshal's Refuge.
  kill Blazerunner##9376 |q 3962 |goto Un'Goro Crater 49.41,49.33 |elite
step
  only completed(3908) haveq(3962)
  talk Linken##8737
  turnin It's Dangerous to Go Alone##3962 |goto Un'Goro Crater 44.66,8.1 |tip {turninat}Un'Goro Crater
step
  note {travel}Mount Hyjal
  goto Mount Hyjal 54.05,84.39
]])
