-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Leveling/Alliance/Swamp of Sorrows (55-57)", {
	faction = "Alliance",
	author = "Lodestar Generator",
	next = "Leveling/Alliance/Eastern Plaguelands (56-60)",
	rev = "aa4ac475",
}, [[
step
  ding 51
step
  only completed(1469)
  talk Brohann Caskbelly##5384
  accept Into The Temple of Atal'Hakkar##1475 |goto Stormwind City 69.45,40.4
step
  only Warrior
  talk Kelv Sternhammer##5113
  accept A Troubled Spirit##8417 |goto Ironforge 70.34,90.65
step
  only haveq(2783)
  note Speak with the Fallen Hero of the Horde at the border of the Blasted Lands and the swamp.
  talk Fallen Hero of the Horde##7572
  turnin Petty Squabbles##2783 |goto Swamp of Sorrows 34.29,66.14
step
  only Warrior
  note Speak with the Fallen Hero of the Horde at the entrance to the Blasted Lands.
  talk Fallen Hero of the Horde##7572
  turnin A Troubled Spirit##8417 |goto Swamp of Sorrows 34.29,66.14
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
  only completed(2623,2783)
  talk Fallen Hero of the Horde##7572
  accept A Tale of Sorrow##2801 |goto Swamp of Sorrows 34.29,66.14
step
  only completed(2623,2783)
  note Listen to the Fallen Hero of the Horde tell his story.
  talk Fallen Hero of the Horde##7572 |q 2801 |goto Swamp of Sorrows 34.29,66.14
step
  only completed(2623,2783)
  talk Fallen Hero of the Horde##7572
  turnin A Tale of Sorrow##2801 |goto Swamp of Sorrows 34.29,66.14
step
  only completed(2623,2783)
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
  only completed(1469)
  note Gather 10 Atal'ai Tablets for Brohann Caskbelly in Stormwind.
  collect 10 Atal'ai Tablet##6288 |q 1475 |goto Swamp of Sorrows 76.07,47.44
step
  only completed(1469)
  talk Brohann Caskbelly##5384
  turnin Into The Temple of Atal'Hakkar##1475 |goto Stormwind City 69.45,40.4 |tip {turninat}Stormwind City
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
  only completed(2623,2783)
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
  only completed(2623,2783)
  talk Fallen Hero of the Horde##7572
  turnin The Stones That Bind Us##2681 |goto Swamp of Sorrows 34.29,66.14
step
  only completed(2623,2783)
  talk Fallen Hero of the Horde##7572
  accept Heroes of Old##2702 |goto Swamp of Sorrows 34.29,66.14
step
  only completed(2623,2783)
  note Speak to Corporal Thund Splithoof.
  talk Corporal Thund Splithoof##7750
  turnin Heroes of Old##2702 |goto Swamp of Sorrows 33.49,65.99
step
  only completed(2623,2783)
  talk Corporal Thund Splithoof##7750
  accept Heroes of Old##2701 |goto Swamp of Sorrows 33.49,65.99
step
  only completed(2623,2783)
  note Open the chest and claim your reward.
  turnin Heroes of Old##2701 |goto Swamp of Sorrows 33.26,66.22
step
  only completed(2623,2783)
  talk Fallen Hero of the Horde##7572
  accept Kirith##2721 |goto Swamp of Sorrows 34.29,66.14
step
  only completed(2623,2783)
  note Find out what became of Lieutenant Kirith.
  talk Spirit of Kirith##7729
  turnin Kirith##2721 |goto Blasted Lands 68.8,31.07 |tip {turninat}Blasted Lands
step
  only completed(2623,2783)
  talk Spirit of Kirith##7729
  accept The Cover of Darkness##2743 |goto Blasted Lands 68.8,31.07
step
  only completed(2623,2783)
  note Return to the Fallen Hero of the Horde with your findings.
  talk Fallen Hero of the Horde##7572
  turnin The Cover of Darkness##2743 |goto Swamp of Sorrows 34.29,66.14
step
  only completed(2623,2783)
  talk Fallen Hero of the Horde##7572
  accept The Demon Hunter##2744 |goto Swamp of Sorrows 34.29,66.14
step
  only completed(2623,2783)
  note Speak with Loramus Thalipedes in Azshara.
  talk Loramus Thalipedes##7783 |q 2744 |goto Azshara 60.82,66.35
step
  only completed(2623,2783)
  talk Loramus Thalipedes##7783
  turnin The Demon Hunter##2744 |goto Azshara 60.82,66.35 |tip {turninat}Azshara
step
  only completed(2623,2783)
  talk Loramus Thalipedes##7783
  accept Loramus##3141 |goto Azshara 60.82,66.35
step
  only completed(2623,2783)
  note Listen to Loramus Thalipedes tell his story.
  talk Loramus Thalipedes##7783 |q 3141 |goto Azshara 60.82,66.35
step
  only completed(2623,2783)
  talk Loramus Thalipedes##7783
  turnin Loramus##3141 |goto Azshara 60.82,66.35 |tip {turninat}Azshara
step
  only completed(2623,2783)
  talk Loramus Thalipedes##7783
  accept Breaking the Ward##3508 |goto Azshara 60.82,66.35
step
  only completed(2623,2783)
  note Wait for Loramus to complete the enlightenment spell.
  talk Loramus Thalipedes##7783
  turnin Breaking the Ward##3508 |goto Azshara 60.82,66.35 |tip {turninat}Azshara
step
  only completed(2623,2783)
  talk Loramus Thalipedes##7783
  accept The Name of the Beast##3509 |goto Azshara 60.82,66.35
step
  only completed(2623,2783)
  note Speak with Lord Arkkoroc in Azshara. Begin your search at the waters edge to find the Temple of Arkkoran.
  talk Lord Arkkoroc##6134
  turnin The Name of the Beast##3509 |goto Azshara 77.13,42.79 |tip {turninat}Azshara
step
  only completed(2623,2783) level>=58
  talk Lord Arkkoroc##6134
  accept The Name of the Beast##3510 |goto Azshara 77.13,42.79
step
  only completed(2623,2783) haveq(3510)
  note Slay Hetaera and bring back Hetaera's Bloodied Head, Hetaera's Beaten Head, and Hetaera's Bruised Head to Lord Arkkoroc.
  kill Hetaera##6140 |q 3510 |goto Azshara 56.73,44.79 |elite
  collect Hetaera's Beaten Head##10599 |q 3510 |goto Azshara 56.73,44.79
step
  only completed(2623,2783) haveq(3510)
  talk Lord Arkkoroc##6134
  turnin The Name of the Beast##3510 |goto Azshara 77.13,42.79 |tip {turninat}Azshara
step
  only completed(2623,2783) completed(3510)
  talk Lord Arkkoroc##6134
  accept The Name of the Beast##3511 |goto Azshara 77.13,42.79
step
  only completed(2623,2783) haveq(3511)
  note Take the temper back to Loramus Thalipedes.
  talk Loramus Thalipedes##7783
  turnin The Name of the Beast##3511 |goto Azshara 60.82,66.35 |tip {turninat}Azshara
step
  only completed(2623,2783) completed(3511)
  talk Loramus Thalipedes##7783
  accept Azsharite##3602 |goto Azshara 60.82,66.35
step
  only completed(2623,2783) haveq(3602)
  note Recover twenty Crystallized Azsharite from southern Azshara. You may use the Felhound to assist you in 'sniffing' out the location of cleverly hidden deposits.
  collect Crystallized Azsharite##10714 |q 3602 |goto Azshara 55.65,83.31 |tip {dropsfrom}Azsharite Formation
step
  only completed(2623,2783) haveq(3602)
  talk Loramus Thalipedes##7783
  turnin Azsharite##3602 |goto Azshara 60.82,66.35 |tip {turninat}Azshara
step
  only completed(2623,2783) completed(3602)
  talk Loramus Thalipedes##7783
  accept The Formation of Felbane##3621 |goto Azshara 60.82,66.35
step
  note {travel}Eastern Plaguelands
  goto Eastern Plaguelands 69.93,53.72
]])
