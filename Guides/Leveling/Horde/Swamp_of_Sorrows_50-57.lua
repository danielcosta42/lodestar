-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Leveling/Horde/Swamp of Sorrows (50-57)", {
	faction = "Horde",
	author = "Lodestar Generator",
	next = "Leveling/Horde/Tirisfal Glades (53-60)",
	rev = "cd8b9ebd",
}, [[
step
  ding 49
step
  talk Fallen Hero of the Horde##7572
  accept Fall From Grace##2784 |goto Swamp of Sorrows 34.29,66.14
step
  note Listen to the Fallen Hero of the Horde tell his story.
  talk Fallen Hero of the Horde##7572 |q 2784 |goto Swamp of Sorrows 34.29,66.14
step
  talk Fallen Hero of the Horde##7572
  turnin Fall From Grace##2784 |goto Swamp of Sorrows 34.29,66.14
step
  talk Fallen Hero of the Horde##7572
  accept The Disgraced One##2621 |goto Swamp of Sorrows 34.29,66.14
step
  note {fp}Breyk
  goto Swamp of Sorrows 46.07,54.83 |tip {vendor}
step
  note Speak to Dispatch Commander Ruag in Stonard.
  talk Dispatch Commander Ruag##7623
  turnin The Disgraced One##2621 |goto Swamp of Sorrows 47.79,54.94
step
  talk Dispatch Commander Ruag##7623
  accept The Missing Orders##2622 |goto Swamp of Sorrows 47.79,54.94
step
  note Speak to Bengor.
  talk Bengor##7643
  turnin The Missing Orders##2622 |goto Swamp of Sorrows 44.97,57.37
step
  talk Bengor##7643
  accept The Swamp Talker##2623 |goto Swamp of Sorrows 44.97,57.37
step
  note Retrieve the Warchief's Orders and return them to the Fallen Hero of the Horde.
  collect Warchief's Orders##8463 |q 2623 |goto Swamp of Sorrows 62.4,84.6 |tip {dropsfrom}Swamp Talker
step
  only completed(3373)
  talk Itharius##5353 |goto Swamp of Sorrows 13.67,71.72 |tip They give you the item that starts the quest.
  accept The Essence of Eranikus##3374 |goto Swamp of Sorrows 13.67,71.72
step
  only completed(3373)
  note Bring the Oathstone of Ysera's Dragonflight and the Chained Essence of Eranikus to Itharius in the Swamp of Sorrows. It is there that you will make your choice to aid Ysera's Dragonflight or not.
  collect Chained Essence of Eranikus##10455 |q 3374 |goto Swamp of Sorrows 13.67,71.72 |tip Crafted or bought.
step
  only completed(3373)
  talk Itharius##5353
  turnin The Essence of Eranikus##3374 |goto Swamp of Sorrows 13.67,71.72
step
  talk Fallen Hero of the Horde##7572
  turnin The Swamp Talker##2623 |goto Swamp of Sorrows 34.29,66.14
step
  talk Fallen Hero of the Horde##7572
  accept A Tale of Sorrow##2801 |goto Swamp of Sorrows 34.29,66.14
step
  note Listen to the Fallen Hero of the Horde tell his story.
  talk Fallen Hero of the Horde##7572 |q 2801 |goto Swamp of Sorrows 34.29,66.14
step
  talk Fallen Hero of the Horde##7572
  turnin A Tale of Sorrow##2801 |goto Swamp of Sorrows 34.29,66.14
step
  talk Fallen Hero of the Horde##7572
  accept The Stones That Bind Us##2681 |goto Swamp of Sorrows 34.29,66.14
step
  only completed(93678)
  talk Magtoor##1776
  accept Visions of Another##93679 |goto Swamp of Sorrows 25.98,31.4
step
  only completed(93678)
  note Watch Onku's vision with Magtoor.
  talk Magtoor##1776
  turnin Visions of Another##93679 |goto Swamp of Sorrows 25.98,31.4
step
  only completed(93678)
  talk Magtoor##1776
  accept The Found One##93684 |goto Swamp of Sorrows 25.98,31.4
step
  only Warrior level>=50
  talk Christoph Walker##4593
  accept A Troubled Spirit##8417 |goto Undercity 46.93,15.23
step
  only Warrior haveq(8417)
  note Speak with the Fallen Hero of the Horde at the entrance to the Blasted Lands.
  talk Fallen Hero of the Horde##7572
  turnin A Troubled Spirit##8417 |goto Swamp of Sorrows 34.29,66.14
step
  only Warrior level>=50
  talk Fallen Hero of the Horde##7572
  accept Warrior Kinship##8423 |goto Swamp of Sorrows 34.29,66.14
step
  only completed(93678)
  note Find the draenei searching for draenethyst in the Blasted Lands.
  talk Kum'isha the Collector##7363
  turnin The Found One##93684 |goto Blasted Lands 51.98,35.65 |tip {turninat}Blasted Lands
step
  only completed(93678)
  talk Kum'isha the Collector##7363
  accept To Serve Kum'isha##93685 |goto Blasted Lands 51.98,35.65
step
  only Warrior haveq(8423)
  note Kill 7 Helboar in the Blasted Lands and return to the Fallen Hero of the Horde.
  kill Helboar##5993 |q 8423 |goto Blasted Lands 50.2,38.6
step
  note Free nine Servants of Razelikh, three Servants of Sevine, three Servants of Allistarj, and three Servants of Grol. Return to the Fallen Hero when your task is complete. You must remain within close proximity of the stones or the process will fail.
  kill Servant of Sevine##7671 |q 2681/4 |goto Blasted Lands 40.99,40.09
  kill Servant of Razelikh##7668 |q 2681/1 |goto Blasted Lands 54.09,52.49
  kill Servant of Allistarj##7670 |q 2681/3 |goto Blasted Lands 63.33,40.83
  kill Servant of Grol##7669 |q 2681 |goto Blasted Lands 41.22,14.43
step
  only completed(93678)
  note Find a Flawless Draenethyst Sphere in the Blasted Lands, and bring it to Kum'isha the Collector.
  collect Flawless Draenethyst Sphere##8244 |q 93685 |goto Blasted Lands 41.7,14.64 |tip {dropsfrom}Dreadmaul Ogre, Dreadmaul Ogre Mage, Dreadmaul Brute
step
  only completed(93678)
  talk Kum'isha the Collector##7363
  turnin To Serve Kum'isha##93685 |goto Blasted Lands 51.98,35.65 |tip {turninat}Blasted Lands
step
  only completed(93678)
  talk Kum'isha the Collector##7363
  accept To Serve The Draenei##93572 |goto Blasted Lands 51.98,35.65
step
  only completed(93678)
  note Protect the draenei refugees as they pass through Kum'isha's rift to Outland. None of the refugees may die.
  talk Kum'isha the Collector##7363
  turnin To Serve The Draenei##93572 |goto Blasted Lands 51.98,35.65 |tip {turninat}Blasted Lands
step
  only Warrior haveq(8423)
  talk Fallen Hero of the Horde##7572
  turnin Warrior Kinship##8423 |goto Swamp of Sorrows 34.29,66.14
step
  talk Fallen Hero of the Horde##7572
  turnin The Stones That Bind Us##2681 |goto Swamp of Sorrows 34.29,66.14
step
  only Warrior completed(8423) level>=50
  talk Fallen Hero of the Horde##7572
  accept War on the Shadowsworn##8424 |goto Swamp of Sorrows 34.29,66.14
step
  talk Fallen Hero of the Horde##7572
  accept Heroes of Old##2702 |goto Swamp of Sorrows 34.29,66.14
step
  note Speak to Corporal Thund Splithoof.
  talk Corporal Thund Splithoof##7750
  turnin Heroes of Old##2702 |goto Swamp of Sorrows 33.49,65.99
step
  talk Corporal Thund Splithoof##7750
  accept Heroes of Old##2701 |goto Swamp of Sorrows 33.49,65.99
step
  note Open the chest and claim your reward.
  turnin Heroes of Old##2701 |goto Swamp of Sorrows 33.26,66.22
step
  talk Fallen Hero of the Horde##7572
  accept Kirith##2721 |goto Swamp of Sorrows 34.29,66.14
step
  note Find out what became of Lieutenant Kirith.
  talk Spirit of Kirith##7729
  turnin Kirith##2721 |goto Blasted Lands 68.8,31.07 |tip {turninat}Blasted Lands
step
  talk Spirit of Kirith##7729
  accept The Cover of Darkness##2743 |goto Blasted Lands 68.8,31.07
step
  only Warrior haveq(8424)
  note Slaughter the Shadowsworn in the Blasted Lands and return to the Fallen Hero of the Horde.
  kill Shadowsworn Thug##6005 |q 8424/3 |goto Blasted Lands 64.69,32.93
  kill Shadowsworn Cultist##6004 |q 8424/2 |goto Blasted Lands 64.77,33.72
  kill Shadowsworn Adept##6006 |q 8424 |goto Blasted Lands 64.08,35.24
step
  only Warrior haveq(8424)
  talk Fallen Hero of the Horde##7572
  turnin War on the Shadowsworn##8424 |goto Swamp of Sorrows 34.29,66.14
step
  note Return to the Fallen Hero of the Horde with your findings.
  talk Fallen Hero of the Horde##7572
  turnin The Cover of Darkness##2743 |goto Swamp of Sorrows 34.29,66.14
step
  talk Fallen Hero of the Horde##7572
  accept The Demon Hunter##2744 |goto Swamp of Sorrows 34.29,66.14
step
  note Speak with Loramus Thalipedes in Azshara.
  talk Loramus Thalipedes##7783 |q 2744 |goto Azshara 60.82,66.35
step
  talk Loramus Thalipedes##7783
  turnin The Demon Hunter##2744 |goto Azshara 60.82,66.35 |tip {turninat}Azshara
step
  talk Loramus Thalipedes##7783
  accept Loramus##3141 |goto Azshara 60.82,66.35
step
  note Listen to Loramus Thalipedes tell his story.
  talk Loramus Thalipedes##7783 |q 3141 |goto Azshara 60.82,66.35
step
  talk Loramus Thalipedes##7783
  turnin Loramus##3141 |goto Azshara 60.82,66.35 |tip {turninat}Azshara
step
  talk Loramus Thalipedes##7783
  accept Breaking the Ward##3508 |goto Azshara 60.82,66.35
step
  note Wait for Loramus to complete the enlightenment spell.
  talk Loramus Thalipedes##7783
  turnin Breaking the Ward##3508 |goto Azshara 60.82,66.35 |tip {turninat}Azshara
step
  talk Loramus Thalipedes##7783
  accept The Name of the Beast##3509 |goto Azshara 60.82,66.35
step
  note Speak with Lord Arkkoroc in Azshara. Begin your search at the waters edge to find the Temple of Arkkoran.
  talk Lord Arkkoroc##6134
  turnin The Name of the Beast##3509 |goto Azshara 77.13,42.79 |tip {turninat}Azshara
step
  only level>=58
  talk Lord Arkkoroc##6134
  accept The Name of the Beast##3510 |goto Azshara 77.13,42.79
step
  only haveq(3510)
  note Slay Hetaera and bring back Hetaera's Bloodied Head, Hetaera's Beaten Head, and Hetaera's Bruised Head to Lord Arkkoroc.
  kill Hetaera##6140 |q 3510 |goto Azshara 56.73,44.79 |elite
  collect Hetaera's Beaten Head##10599 |q 3510 |goto Azshara 56.73,44.79
step
  only haveq(3510)
  talk Lord Arkkoroc##6134
  turnin The Name of the Beast##3510 |goto Azshara 77.13,42.79 |tip {turninat}Azshara
step
  only completed(3510)
  talk Lord Arkkoroc##6134
  accept The Name of the Beast##3511 |goto Azshara 77.13,42.79
step
  only haveq(3511)
  note Take the temper back to Loramus Thalipedes.
  talk Loramus Thalipedes##7783
  turnin The Name of the Beast##3511 |goto Azshara 60.82,66.35 |tip {turninat}Azshara
step
  only completed(3511)
  talk Loramus Thalipedes##7783
  accept Azsharite##3602 |goto Azshara 60.82,66.35
step
  only haveq(3602)
  note Recover twenty Crystallized Azsharite from southern Azshara. You may use the Felhound to assist you in 'sniffing' out the location of cleverly hidden deposits.
  collect Crystallized Azsharite##10714 |q 3602 |goto Azshara 55.65,83.31 |tip {dropsfrom}Azsharite Formation
step
  only haveq(3602)
  talk Loramus Thalipedes##7783
  turnin Azsharite##3602 |goto Azshara 60.82,66.35 |tip {turninat}Azshara
step
  only completed(3602)
  talk Loramus Thalipedes##7783
  accept The Formation of Felbane##3621 |goto Azshara 60.82,66.35
step
  note {travel}Tirisfal Glades
  goto Tirisfal Glades 83.13,68.94
]])
