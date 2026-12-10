-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Leveling/Horde/Durotar (5-12)", {
	faction = "Horde",
	author = "Lodestar Generator",
	next = "Leveling/Horde/The Barrens (12-19)",
	rev = "4d92b738",
}, [[
step
  only level>=1
  talk Kaltunk##10176
  accept Your Place In The World##4641 |goto Durotar 43.29,68.53
step
  only level>=1
  talk Gornek##3143
  accept Wayward Weapons##97279 |goto Durotar 42.06,68.33
step
  only haveq(4641)
  note Speak with Gornek. You recall Kaltunk marking your map with his location and mentioning that Gornek resided in the Den, a building to the west.
  talk Gornek##3143
  turnin Your Place In The World##4641 |goto Durotar 42.06,68.33
step
  only level>=1
  talk Gornek##3143
  accept Cutting Teeth##788 |goto Durotar 42.06,68.33
step
  only haveq(788)
  note Kill 10 Mottled Boars then return to Gornek at the Den.
  kill Mottled Boar##3098 |q 788 |goto Durotar 44.49,65.1
step
  only haveq(97279)
  note Collect 6 Abandoned Training Weapons, then return to Kzan Thornslash in the Den.
  collect 6 Abandoned Training Weapon##277653 |q 97279 |goto Durotar 44.01,65.29
step
  only haveq(788)
  talk Gornek##3143
  turnin Cutting Teeth##788 |goto Durotar 42.06,68.33
step
  only haveq(97279)
  talk Kzan Thornslash##3159
  turnin Wayward Weapons##97279 |goto Durotar 40.47,68
step
  only completed(788)
  talk Gornek##3143
  accept Sting of the Scorpid##789 |goto Durotar 42.06,68.33
step
  only Orc Warrior completed(788)
  talk Gornek##3143
  accept Simple Parchment##2383 |goto Durotar 42.06,68.33
step
  only Troll Warrior completed(788)
  talk Gornek##3143
  accept Simple Tablet##3065 |goto Durotar 42.06,68.33
step
  only Troll Hunter completed(788)
  talk Gornek##3143
  accept Etched Tablet##3082 |goto Durotar 42.06,68.33
step
  only Troll Rogue completed(788)
  talk Gornek##3143
  accept Encrypted Tablet##3083 |goto Durotar 42.06,68.33
step
  only Troll Shaman completed(788)
  talk Gornek##3143
  accept Rune-Inscribed Tablet##3084 |goto Durotar 42.06,68.33
step
  only Troll Priest completed(788)
  talk Gornek##3143
  accept Hallowed Tablet##3085 |goto Durotar 42.06,68.33
step
  only Troll Mage completed(788)
  talk Gornek##3143
  accept Glyphic Tablet##3086 |goto Durotar 42.06,68.33
step
  only Orc Hunter completed(788)
  talk Gornek##3143
  accept Etched Parchment##3087 |goto Durotar 42.06,68.33
step
  only Orc Rogue completed(788)
  talk Gornek##3143
  accept Encrypted Parchment##3088 |goto Durotar 42.06,68.33
step
  only Orc Shaman completed(788)
  talk Gornek##3143
  accept Rune-Inscribed Parchment##3089 |goto Durotar 42.06,68.33
step
  only Orc Warlock completed(788)
  talk Gornek##3143
  accept Tainted Parchment##3090 |goto Durotar 42.06,68.33
step
  only Troll Warlock completed(788)
  talk Gornek##3143
  accept Tainted Tablet##98575 |goto Durotar 42.06,68.33
step
  only Orc Mage completed(788)
  talk Gornek##3143
  accept Glyphic Parchment##98576 |goto Durotar 42.06,68.33
step
  only Orc Warrior haveq(2383)
  note Read the Simple Parchment and speak to Frang in the Valley of Trials.
  talk Frang##3153
  turnin Simple Parchment##2383 |goto Durotar 42.89,69.44
step
  only Troll Warrior haveq(3065)
  note Read the Simple Tablet and speak to Frang in the Valley of Trials.
  talk Frang##3153
  turnin Simple Tablet##3065 |goto Durotar 42.89,69.44
step
  only Troll Hunter haveq(3082)
  note Speak to Jen'shan in the Valley of Trials.
  talk Jen'shan##3154
  turnin Etched Tablet##3082 |goto Durotar 42.84,69.33
step
  only Troll Rogue haveq(3083)
  note Read the Encrypted Tablet and speak to Rwag in the Valley of Trials.
  talk Rwag##3155
  turnin Encrypted Tablet##3083 |goto Durotar 41.28,68
step
  only Troll Shaman haveq(3084)
  note Speak to Shikrik in the Valley of Trials.
  talk Shikrik##3157
  turnin Rune-Inscribed Tablet##3084 |goto Durotar 42.39,69
step
  only Troll Priest haveq(3085)
  note Read the Hallowed Tablet and speak to Ken'jai outside the Den in the Valley of Trials.
  talk Ken'jai##3707
  turnin Hallowed Tablet##3085 |goto Durotar 42.36,68.81
step
  only Troll Mage haveq(3086)
  note Read the Glyphic Tablet and speak with Mai'ah near the entrance to the Den in the Valley of Trials.
  talk Mai'ah##5884
  turnin Glyphic Tablet##3086 |goto Durotar 42.51,69.04
step
  only Orc Hunter haveq(3087)
  note Read the Etched Parchment and speak to Jen'shan in the Valley of Trials.
  talk Jen'shan##3154
  turnin Etched Parchment##3087 |goto Durotar 42.84,69.33
step
  only Orc Rogue haveq(3088)
  note Read the Encrypted Parchment and speak to Rwag in the Valley of Trials.
  talk Rwag##3155
  turnin Encrypted Parchment##3088 |goto Durotar 41.28,68
step
  only Orc Shaman haveq(3089)
  note Read the Rune-Inscribed Parchment and speak to Shikrik in the Valley of Trials.
  talk Shikrik##3157
  turnin Rune-Inscribed Parchment##3089 |goto Durotar 42.39,69
step
  only Orc Warlock haveq(3090)
  note Read the Tainted Parchment and speak to Nartok inside the Den in the Valley of Trials.
  talk Nartok##3156
  turnin Tainted Parchment##3090 |goto Durotar 40.65,68.52
step
  only Troll Warlock haveq(98575)
  note Read the Tainted Tablet and speak to Nartok inside the Den in the Valley of Trials.
  talk Nartok##3156
  turnin Tainted Tablet##98575 |goto Durotar 40.65,68.52
step
  only Orc Mage haveq(98576)
  note Read the Glyphic Parchment and speak with Mai'ah near the entrance to the Den in the Valley of Trials.
  talk Mai'ah##5884
  turnin Glyphic Parchment##98576 |goto Durotar 42.51,69.04
step
  only not Warlock
  talk Zureetha Fargaze##3145
  accept Vile Familiars##792 |goto Durotar 42.85,69.15
step
  only completed(788)
  talk Galgar##9796
  accept Galgar's Cactus Apple Surprise##4402 |goto Durotar 42.73,67.23
step
  only haveq(789)
  note Get 10 Scorpid Worker Tails for Gornek in the Den.
  collect 10 Scorpid Worker Tail##4862 |q 789 |goto Durotar 41.37,63.37 |tip {dropsfrom}Scorpid Worker, Sarkoth
step
  only haveq(4402)
  note Bring Galgar 10 Cactus Apples. You remember him saying that they could be found near cactuses.
  collect 10 Cactus Apple##11583 |q 4402 |goto Durotar 43.81,62.83
step
  only haveq(789)
  talk Gornek##3143
  turnin Sting of the Scorpid##789 |goto Durotar 42.06,68.33
step
  only haveq(4402)
  talk Galgar##9796
  turnin Galgar's Cactus Apple Surprise##4402 |goto Durotar 42.73,67.23
step
  talk Foreman Thazz'ril##11378
  accept Lazy Peons##5441 |goto Durotar 44.63,68.65
step
  note Use the Foreman's Blackjack on Lazy Peons when they're sleeping. Wake up 5 peons, then return the Foreman's Blackjack to Foreman Thazz'ril in the Valley of Trials.
  use Lazy Peon##10556 |q 5441 |goto Durotar 45.65,65.7 |tip {useit}
step
  talk Foreman Thazz'ril##11378
  turnin Lazy Peons##5441 |goto Durotar 44.63,68.65
step
  talk Foreman Thazz'ril##11378
  accept Thazz'ril's Pick##6394 |goto Durotar 44.63,68.65
step
  only Warlock not completed(1470) not haveq(1470)
  talk Ruzan##5765
  accept Vile Familiars##1485 |goto Durotar 42.59,69
step
  talk Hana'zua##3287
  accept Sarkoth##790 |goto Durotar 40.6,62.58
step
  note Kill Sarkoth and bring his claw back to Hana'zua.
  collect Sarkoth's Mangled Claw##4905 |q 790 |goto Durotar 40.5,66.83 |tip {dropsfrom}Sarkoth
step
  only not Warlock
  note Kill 12 Vile Familiars.
  kill Vile Familiar##3101 |q 792 |goto Durotar 44.24,55.26
step
  only Warlock not completed(1470) not haveq(1470)
  note Bring 6 Vile Familiar Heads to Ruzan.
  collect 6 Vile Familiar Head##6487 |q 1485 |goto Durotar 44.24,55.26 |tip {dropsfrom}Vile Familiar
step
  note Bring Thazz'ril's Pick to Foreman Thazz'ril.
  collect Thazz'ril's Pick##16332 |q 6394 |goto Durotar 43.73,53.79
step
  talk Hana'zua##3287
  turnin Sarkoth##790 |goto Durotar 40.6,62.58
step
  talk Hana'zua##3287
  accept Sarkoth##804 |goto Durotar 40.6,62.58
step
  only not Warlock
  talk Zureetha Fargaze##3145
  turnin Vile Familiars##792 |goto Durotar 42.85,69.15
step
  only Troll Priest
  talk Ken'jai##3707
  accept In Favor of Spirituality##5649 |goto Durotar 42.36,68.81
step
  only Shaman not completed(1519) not completed(92466) not haveq(1519) not haveq(92466)
  talk Canaga Earthcaller##5887
  accept Call of Earth##1516 |goto Durotar 42.4,69.17
step
  note Bring the news of Hana'zua's plight to Gornek at the Den.
  talk Gornek##3143
  turnin Sarkoth##804 |goto Durotar 42.06,68.33
step
  only Warlock not completed(1470) not haveq(1470)
  talk Ruzan##5765
  turnin Vile Familiars##1485 |goto Durotar 42.59,69
step
  only Warlock
  talk Ruzan##5765
  accept Vile Familiars##1499 |goto Durotar 42.59,69
step
  talk Foreman Thazz'ril##11378
  turnin Thazz'ril's Pick##6394 |goto Durotar 44.63,68.65
step
  only Warlock
  note Speak with Zureetha Fargaze.
  talk Zureetha Fargaze##3145
  turnin Vile Familiars##1499 |goto Durotar 42.85,69.15
step
  talk Zureetha Fargaze##3145
  accept Burning Blade Medallion##794 |goto Durotar 42.85,69.15
step
  note Bring the Burning Blade Medallion to Zureetha Fargaze, outside The Den.
  collect Burning Blade Medallion##4859 |q 794 |goto Durotar 42.71,52.95 |tip {dropsfrom}Yarrog Baneshadow
step
  only Shaman not completed(1519) not completed(92466) not haveq(1519) not haveq(92466)
  note Bring 2 Felstalker Hooves to Canaga Earthcaller in the Valley of Trials.
  collect 2 Felstalker Hoof##6640 |q 1516 |goto Durotar 44.29,54.19 |tip {dropsfrom}Felstalker
step
  talk Zureetha Fargaze##3145
  turnin Burning Blade Medallion##794 |goto Durotar 42.85,69.15
step
  talk Zureetha Fargaze##3145
  accept Report to Sen'jin Village##805 |goto Durotar 42.85,69.15
step
  only Shaman not completed(1519) not completed(92466) not haveq(1519) not haveq(92466)
  talk Canaga Earthcaller##5887
  turnin Call of Earth##1516 |goto Durotar 42.4,69.17
step
  only Shaman not completed(1520) not completed(92467) not completed(94374) not haveq(1520) not haveq(92467) not haveq(94374)
  talk Canaga Earthcaller##5887
  accept Call of Earth##1517 |goto Durotar 42.4,69.17
step
  only not completed(96627) not completed(96628) not completed(96630) not completed(96638) not completed(96656) not completed(96659) not haveq(96627) not haveq(96628) not haveq(96630) not haveq(96638) not haveq(96656) not haveq(96659)
  click Lost Journal##654925
  accept The Adventurer##96652 |goto Durotar 42.8,69.14
step
  only Shaman not completed(1520) not completed(92467) not completed(94374) not haveq(1520) not haveq(92467) not haveq(94374)
  note Find Spirit Rock and drink the Earth Sapta.
  talk Minor Manifestation of Earth##5891
  turnin Call of Earth##1517 |goto Durotar 44.03,76.2
step
  only Shaman not completed(1518) not completed(92468) not completed(94375) not haveq(1518) not haveq(92468) not haveq(94375)
  talk Minor Manifestation of Earth##5891
  accept Call of Earth##1521 |goto Durotar 44.03,76.2
step
  talk Master Gadrin##3188
  accept Report to Orgnil##823 |goto Durotar 55.95,74.72
step
  note Speak with Master Gadrin in Sen'jin Village.
  talk Master Gadrin##3188
  turnin Report to Sen'jin Village##805 |goto Durotar 55.95,74.72
step
  talk Vel'rin Fang##3194
  accept Legging It##96821 |goto Durotar 55.96,73.93
step
  note Kill 6 Ridgeshade Creepers and 6 Ridgeshade Lurkers in southern Durotar, then report to Gar'thok in Razor Hill.
  kill Ridgeshade Creeper##266850 |q 96821/1 |goto Durotar 52.17,57.06
  kill Ridgeshade Lurker##266849 |q 96821 |goto Durotar 51.32,49.48
step
  only not completed(95998) not completed(96101) not completed(96605) not completed(96606) not completed(96607) not completed(96608) not haveq(95998) not haveq(96101) not haveq(96605) not haveq(96606) not haveq(96607) not haveq(96608)
  talk Brakk##265809
  accept The Great Outdoors##96604 |goto Durotar 52.02,47.3
step
  only not completed(96627) not completed(96628) not completed(96630) not completed(96638) not completed(96656) not completed(96659) not haveq(96627) not haveq(96628) not haveq(96630) not haveq(96638) not haveq(96656) not haveq(96659)
  note Bring the journal to Brakk near Razor Hill.
  talk Brakk##265809
  turnin The Adventurer##96652 |goto Durotar 52.02,47.3
step
  only Troll Priest
  talk Tai'jin##3706
  accept Garments of Spirituality##5648 |goto Durotar 54.26,42.93
step
  only Troll Priest
  note Speak to Tai'jin in Durotar.
  talk Tai'jin##3706
  turnin In Favor of Spirituality##5649 |goto Durotar 54.26,42.93
step
  talk Gar'Thok##3139
  turnin Legging It##96821 |goto Durotar 51.95,43.5
step
  talk Gar'Thok##3139
  accept Vanquish the Betrayers##784 |goto Durotar 51.95,43.5
step
  only not completed(95998) not completed(96101) not completed(96605) not completed(96606) not completed(96607) not completed(96608) not haveq(95998) not haveq(96101) not haveq(96605) not haveq(96606) not haveq(96607) not haveq(96608)
  note Sit near Brakk's Basic Campfire and wait until you receive the Boosted Rest buff.
  click Basic Campfire##460003 |q 96604 |goto Durotar 52.09,47.39
step
  only not completed(95998) not completed(96101) not completed(96605) not completed(96606) not completed(96607) not completed(96608) not haveq(95998) not haveq(96101) not haveq(96605) not haveq(96606) not haveq(96607) not haveq(96608)
  talk Brakk##265809
  turnin The Great Outdoors##96604 |goto Durotar 52.02,47.3
step
  only not completed(96626) not completed(96629) not completed(96634) not completed(96646) not completed(96658) not completed(96661) not haveq(96626) not haveq(96629) not haveq(96634) not haveq(96646) not haveq(96658) not haveq(96661)
  talk Brakk##265809
  accept Camping 101: Cooking##96655 |goto Durotar 52.02,47.3
step
  talk Cook Torka##3191
  accept Break a Few Eggs##815 |goto Durotar 51.11,42.45
step
  talk Cook Torka##3191
  accept This Fruit Could Bite Back##96825 |goto Durotar 51.11,42.45
step
  only not completed(96626) not completed(96629) not completed(96634) not completed(96646) not completed(96658) not completed(96661) not haveq(96626) not haveq(96629) not haveq(96634) not haveq(96646) not haveq(96658) not haveq(96661)
  note Speak with Cook Torka in Razor Hill to learn to become a cook.
  talk Cook Torka##3191 |q 96655 |goto Durotar 51.11,42.45
step
  only not completed(96626) not completed(96629) not completed(96634) not completed(96646) not completed(96658) not completed(96661) not haveq(96626) not haveq(96629) not haveq(96634) not haveq(96646) not haveq(96658) not haveq(96661)
  talk Cook Torka##3191
  turnin Camping 101: Cooking##96655 |goto Durotar 51.11,42.45
step
  talk Turroc##266940
  accept For Honor##96822 |goto Durotar 53.95,42.59
step
  collect Benedict's Chest##3239 |goto Durotar 59.26,57.65 |tip Loot the quest item here — it starts the quest.
  accept The Admiral's Orders##830 |goto Durotar 59.26,57.65
step
  note Kill 10 Kul Tiras Sailors, 8 Kul Tiras Marines and Lieutenant Benedict and return to Gar'Thok in Razor Hill.
  kill Lieutenant Benedict##3192 |q 784/3 |goto Durotar 59.72,58.27
  kill Kul Tiras Marine##3129 |q 784/2 |goto Durotar 59.59,56.75
  kill Kul Tiras Sailor##3128 |q 784 |goto Durotar 57.11,57.24
step
  note Collect the Raider's Battleaxe, Raider's Bow, and Raider's Shield from the Tiragarde Keep outskirts, then return them to Turroc in Razor Hill.
  collect Raider's Battleaxe##275716 |q 96822/2 |goto Durotar 57.37,56.43
  collect Raider's Bow##275713 |q 96822/1 |goto Durotar 59.39,56.41
  collect Raider's Shield##275717 |q 96822 |goto Durotar 56.54,53
step
  talk Gar'Thok##3139
  turnin Vanquish the Betrayers##784 |goto Durotar 51.95,43.5
step
  talk Gar'Thok##3139
  accept From The Wreckage....##825 |goto Durotar 51.95,43.5
step
  note Take Admiral Proudmoore's Orders to Gar'Thok in Razor Hill.
  talk Gar'Thok##3139
  turnin The Admiral's Orders##830 |goto Durotar 51.95,43.5
step
  talk Gar'Thok##3139
  accept The Admiral's Orders##831 |goto Durotar 51.95,43.5
step
  talk Turroc##266940
  turnin For Honor##96822 |goto Durotar 53.95,42.59
step
  talk Furl Scornbrow##3147
  accept Carry Your Weight##791 |goto Durotar 49.88,40.39
step
  only level>=8
  kill Ukorsbane##266851 |goto Durotar 51.51,56.42 |elite |tip Loot the quest item here — it starts the quest.
  accept Ukor's Lost Pack##96876 |goto Durotar 51.51,56.42
step
  note Cook Torka in Razor Hill wants you to collect 8 Prickly Pear Fruit from the Razormane Grounds west of town.
  collect 8 Prickly Pear Fruit##275718 |q 96825 |goto Durotar 47.05,49.84
step
  note Gar'Thok of Razor Hill wants you to retrieve 3 Gnomish Tools from the wreckage off the coast.
  collect 3 Gnomish Tools##4863 |q 825 |goto Durotar 63.81,53.01 |tip {dropsfrom}Gnomish Toolbox
step
  only haveq(96876)
  note Return the pack to Ukor in southern Durotar.
  talk Ukor##6786
  turnin Ukor's Lost Pack##96876 |goto Durotar 52.06,68.31
step
  talk Ukor##6786
  accept A Peon's Burden##2161 |goto Durotar 52.06,68.31
step
  talk Pal'juh##275811
  accept Lost in the Shadows##99123 |goto Durotar 46.3,78.64
step
  note Help Pal'juh escape Kolkar Crag and bring news of your success to Master Vornal in Sen'jin Village.
  goto Durotar 51.41,79.29 |tip Escort Pal'juh out of Kolkar Crag.
step
  talk Xar'Ti##7953
  accept Bloodtalon Matriarch##97223 |goto Durotar 55.28,75.49
step
  talk Master Gadrin##3188
  accept Minshina's Skull##808 |goto Durotar 55.95,74.72
step
  talk Master Vornal##3304
  accept Forgotten Loa Idols##97225 |goto Durotar 55.94,74.39
step
  talk Master Vornal##3304
  turnin Lost in the Shadows##99123 |goto Durotar 55.94,74.39
step
  talk Master Vornal##3304
  accept A Solvent Spirit##818 |goto Durotar 55.94,74.39
step
  note Bring 4 Intact Makrura Eyes and 8 vials of Crawler Mucus to Master Vornal in Sen'jin Village.
  collect 4 Intact Makrura Eye##4887 |q 818/1 |goto Durotar 61.06,72.51 |tip {dropsfrom}Makrura Clacker, Makrura Shellhide, Makrura Elder
  collect Crawler Mucus##4888 |q 818 |goto Durotar 62.67,58.23 |tip {dropsfrom}Pygmy Surf Crawler, Surf Crawler, Encrusted Surf Crawler
step
  talk Vel'rin Fang##3194
  accept Practical Prey##817 |goto Durotar 55.96,73.93
step
  talk Master Vornal##3304
  turnin A Solvent Spirit##818 |goto Durotar 55.94,74.39
step
  talk Lar Prowltusk##3140
  accept Thwarting Kolkar Aggression##786 |goto Durotar 54.44,74.35
step
  note Lar Prowltusk outside of Sen'jin Village wants you to destroy the 3 sets of Attack Plans held within Kolkar Crag.
  click Attack Plan: Sen'jin Village##3190 |q 786/2 |goto Durotar 47.66,77.34
  click Attack Plan: Orgrimmar##3192 |q 786/3 |goto Durotar 46.23,78.94
  click Attack Plan: Valley of Trials##3189 |q 786 |goto Durotar 49.81,81.29
step
  note Furl Scornbrow in the Razor Hill watchtower wants 8 Canvas Scraps.
  collect 8 Canvas Scraps##4870 |q 791 |goto Durotar 49.89,80.03 |tip {dropsfrom}Kolkar Drudge, Kolkar Outrunner, Kul Tiras Sailor
step
  note Retrieve Minshina's skull from the circle of power on the Echo Isles.
  collect Minshina's Skull##4864 |q 808 |goto Durotar 67.45,87.81 |tip {dropsfrom}Imprisoned Darkspear
step
  note Bring 3 Taillasher Eggs to Cook Torka in Razor Hill.
  collect 3 Taillasher Egg##4890 |q 815 |goto Durotar 68.01,80.41 |tip {dropsfrom}Taillasher Eggs
step
  note Bring 4 Durotar Tiger Furs to Vel'rin Fang in Sen'jin Village.
  collect 4 Durotar Tiger Fur##4892 |q 817 |goto Durotar 64.64,84.97 |tip {dropsfrom}Durotar Tiger, Shal'ma
step
  note Collect 8 Forgotten Loa Idols from the Echo Isles. Bring them to Master Gadrin in Sen'jin Village.
  collect 8 Forgotten Loa Idol##277135 |q 97225 |goto Durotar 67.01,83.39
step
  note Bring Eggs of the Bloodtalon Matriarch to Xar'Ti in Sen'jin Village.
  collect Bloodtalon Matriarch Eggs##277128 |q 97223 |goto Durotar 68.81,71.78 |tip {dropsfrom}Bloodtalon Matriarch
step
  talk Lar Prowltusk##3140
  turnin Thwarting Kolkar Aggression##786 |goto Durotar 54.44,74.35
step
  talk Master Gadrin##3188
  turnin Minshina's Skull##808 |goto Durotar 55.95,74.72
step
  talk Vel'rin Fang##3194
  turnin Practical Prey##817 |goto Durotar 55.96,73.93
step
  talk Xar'Ti##7953
  turnin Bloodtalon Matriarch##97223 |goto Durotar 55.28,75.49
step
  talk Master Gadrin##3188
  turnin Forgotten Loa Idols##97225 |goto Durotar 55.95,74.72
step
  talk Master Gadrin##3188
  accept Zalazane##826 |goto Durotar 55.95,74.72
step
  note Defeat Zalazane.
  kill Hexed Troll##3207 |q 826 |goto Durotar 67.7,83.67
step
  only not Hunter
  talk Master Gadrin##3188
  turnin Zalazane##826 |goto Durotar 55.95,74.72
step
  talk Gar'Thok##3139
  accept Encroachment##837 |goto Durotar 51.95,43.5
step
  talk Gar'Thok##3139
  turnin From The Wreckage....##825 |goto Durotar 51.95,43.5
step
  talk Furl Scornbrow##3147
  turnin Carry Your Weight##791 |goto Durotar 49.88,40.39
step
  talk Cook Torka##3191
  turnin Break a Few Eggs##815 |goto Durotar 51.11,42.45
step
  note Speak with Orgnil Soulscar in Razor Hill.
  talk Orgnil Soulscar##3142
  turnin Report to Orgnil##823 |goto Durotar 52.24,43.15
step
  note Bring Ukor's Burden to Innkeeper Grosk in Razor Hill.
  talk Innkeeper Grosk##6928
  turnin A Peon's Burden##2161 |goto Durotar 51.51,41.64
step
  talk Cook Torka##3191
  turnin This Fruit Could Bite Back##96825 |goto Durotar 51.11,42.45
step
  talk Orgnil Soulscar##3142
  accept A Missing Hand##99048 |goto Durotar 52.24,43.15
step
  only Troll Priest
  note Find Grunt Kor'ja and heal her wounds using Lesser Heal (Rank 2). Afterwards, grant her Power Word: Fortitude and then return to Tai'jin at Razor Hill.
  talk Grunt Kor'ja##12430 |q 5648 |goto Durotar 53.1,46.46
step
  only Troll Priest
  talk Tai'jin##3706
  turnin Garments of Spirituality##5648 |goto Durotar 54.26,42.93
step
  note Find Heglan Shadeeye north of Tiragarde Keep.
  talk Heglan Shadeeye##275657
  turnin A Missing Hand##99048 |goto Durotar 58.6,45.6
step
  talk Heglan Shadeeye##275657
  accept Threat from Below##99049 |goto Durotar 58.6,45.6
step
  note Find signs of what attacked Heglan Shadeeye.
  collect Orcish Dagger##286012 |q 99049/1 |goto Durotar 58.85,44.35 |tip {dropsfrom}Abandoned Dagger
  collect Broken Bone Trident##286010 |q 99049/3 |goto Durotar 60.11,44.8 |tip {dropsfrom}Weapon Piece
  collect Banner Scrap##286011 |q 99049 |goto Durotar 60.08,42.45 |tip {dropsfrom}Strange Debris
step
  note Kill 4 Razormane Quilboars, 4 Razormane Scouts, 4 Razormane Dustrunners and 4 Razormane Battleguards for Gar'Thok at Razor Hill.
  kill Razormane Quilboar##3111 |q 837/1 |goto Durotar 47.6,48.6
  kill Razormane Scout##3112 |q 837/2 |goto Durotar 47.4,49.4
  kill Razormane Battleguard##3114 |q 837/4 |goto Durotar 42.4,40.6
  kill Razormane Dustrunner##3113 |q 837 |goto Durotar 42,40.4
step
  talk Gar'Thok##3139
  turnin Encroachment##837 |goto Durotar 51.95,43.5
step
  talk Orgnil Soulscar##3142
  turnin Threat from Below##99049 |goto Durotar 52.24,43.15
step
  talk Orgnil Soulscar##3142
  accept Threat from Below##99051 |goto Durotar 52.24,43.15
step
  only Warlock
  talk Ophek##3294
  accept Gan'rul's Summons##1506 |goto Durotar 54.37,41.29
step
  only Shaman not completed(1522) not completed(1523) not completed(2984) not haveq(1522) not haveq(1523) not haveq(2984)
  talk Swart##3173
  accept Call of Fire##2983 |goto Durotar 54.42,42.59
step
  only Troll Priest not completed(5652) not completed(5655) not completed(5656) not completed(5657) not haveq(5652) not haveq(5655) not haveq(5656) not haveq(5657)
  talk Tai'jin##3706
  accept Hex of Weakness##5654 |goto Durotar 54.26,42.93
step
  note Collect 9 Naga Spinefins.
  collect 9 Naga Spinefin##286008 |q 99051 |goto Durotar 58.75,25.89 |tip {dropsfrom}Spitelash Scout, Spitelash Attendant
step
  only hasitem(277661)
  use Dull Storm Orb##277661 |tip It starts the quest.
  accept A Simmering Storm##97281
step
  only haveq(97281)
  note Bring the Dull Stormy Orb to Rezlak near Drygulch Ravine.
  talk Rezlak##3293
  turnin A Simmering Storm##97281 |goto Durotar 46.37,22.94
step
  talk Rezlak##3293
  accept Winds in the Desert##834 |goto Durotar 46.37,22.94
step
  only completed(97281)
  talk Rezlak##3293
  accept Stormy Potential##97282 |goto Durotar 46.37,22.94
step
  only haveq(97282)
  note Bring 5 Charged Thunder Lizard Organs to Rezlak near Drygulch Ravine.
  collect 5 Charged Thunder Lizard Organ##277665 |q 97282 |goto Durotar 39.15,29.29 |tip {dropsfrom}Thunder Lizard, Lightning Hide, Halikor
step
  note Retrieve 5 Sacks of Supplies and return them to Rezlak near Orgrimmar.
  collect 5 Sack of Supplies##4918 |q 834 |goto Durotar 49.63,32.11 |tip {dropsfrom}Stolen Supply Sack
step
  talk Rezlak##3293
  turnin Winds in the Desert##834 |goto Durotar 46.37,22.94
step
  only haveq(97282)
  talk Rezlak##3293
  turnin Stormy Potential##97282 |goto Durotar 46.37,22.94
step
  talk Rezlak##3293
  accept Securing the Lines##835 |goto Durotar 46.37,22.94
step
  note Kill 12 Dustwind Savages and 8 Dustwind Storm Witches for Rezlak near Drygulch Ravine.
  kill Dustwind Storm Witch##3118 |q 835/2 |goto Durotar 51.56,21.65
  kill Dustwind Savage##3117 |q 835 |goto Durotar 54.03,23.56
step
  talk Rezlak##3293
  turnin Securing the Lines##835 |goto Durotar 46.37,22.94
step
  talk Misha Tor'kren##3193
  accept Lost But Not Forgotten##816 |goto Durotar 43.1,30.24
step
  only level>=12
  kill Halikor##266852 |goto Durotar 40.68,30.13 |elite |tip Loot the quest item here — it starts the quest.
  accept Halikor's Hoof##96877 |goto Durotar 40.68,30.13
step
  talk Orgnil Soulscar##3142
  turnin Threat from Below##99051 |goto Durotar 52.24,43.15
step
  only level>=11
  talk Orgnil Soulscar##3142
  accept Threat from Below##99052 |goto Durotar 52.24,43.15
step
  talk Orgnil Soulscar##3142
  accept Dark Storms##806 |goto Durotar 52.24,43.15
step
  only Orc Rogue not completed(1885) not haveq(1885)
  talk Kaplak##3170
  accept Therzok##1859 |goto Durotar 51.98,43.69
step
  talk Takrin Pathseeker##3336
  accept Conscript of the Horde##840 |goto Durotar 50.84,43.59
step
  only Tauren Hunter not completed(6065) not completed(6066) not haveq(6065) not haveq(6066)
  talk Thotar##3171
  accept The Hunter's Path##6067 |goto Durotar 51.85,43.49
step
  only Skyborne Shaman
  talk Swart##3173
  accept Call of Fire##98517 |goto Durotar 54.42,42.59
step
  note Bring a sign of Kron's fate to Misha Tor'kren at the farmstead northwest of Razor Hill.
  collect Kron's Amulet##4891 |q 816 |goto Durotar 34.14,46.04 |tip {dropsfrom}Dreadmaw Crocolisk, Corrupted Dreadmaw Crocolisk
step
  talk Misha Tor'kren##3193
  turnin Lost But Not Forgotten##816 |goto Durotar 43.1,30.24
step
  note Bring Fizzle's Claw to Orgnil Soulscar in Razor Hill.
  collect Fizzle's Claw##4869 |q 806 |goto Durotar 42.12,26.66 |tip {dropsfrom}Fizzle Darkstorm
step
  talk Orgnil Soulscar##3142
  turnin Dark Storms##806 |goto Durotar 52.24,43.15
step
  talk Orgnil Soulscar##3142
  accept Margoz##828 |goto Durotar 52.24,43.15
step
  note Speak with Margoz.
  talk Margoz##3208
  turnin Margoz##828 |goto Durotar 56.41,20.04
step
  talk Margoz##3208
  accept Skull Rock##827 |goto Durotar 56.41,20.04
step
  only haveq(99052)
  note Kill the sea giant along Durotar's north coast and bring back proof of your accomplishment.
  kill Aggor the Young##275666 |q 99052 |goto Durotar 59.22,17.6 |elite
  collect Aggor's Belt##286009 |q 99052 |goto Durotar 59.22,17.6
step
  kill Gazz'uz##3204 |goto Durotar 52.61,8.82 |tip Loot the quest item here — it starts the quest.
  accept Burning Shadows##832 |goto Durotar 52.61,8.82
step
  note Gather Searing Collars from the cultists in Skull Rock.
  collect Searing Collar##4871 |q 827 |goto Durotar 53.15,29.14 |tip {dropsfrom}Burning Blade Thug, Burning Blade Neophyte, Burning Blade Fanatic
step
  talk Margoz##3208
  turnin Skull Rock##827 |goto Durotar 56.41,20.04
step
  talk Margoz##3208
  accept Neeru Fireblade##829 |goto Durotar 56.41,20.04
step
  talk Master Gadrin##3188
  turnin Zalazane##826 |goto Durotar 55.95,74.72
step
  only not Undead not Tauren not Skyborne Hunter not completed(6068) not completed(6070) not haveq(6068) not haveq(6070)
  talk Kali Remik##11814
  accept The Hunter's Path##6069 |goto Durotar 56.13,74.24
step
  only not Undead not Tauren not Skyborne Hunter not completed(6068) not completed(6070) not haveq(6068) not haveq(6070)
  note Speak with Thotar at Razor Hill.
  talk Thotar##3171
  turnin The Hunter's Path##6069 |goto Durotar 51.85,43.49
step
  only haveq(99052)
  talk Orgnil Soulscar##3142
  turnin Threat from Below##99052 |goto Durotar 52.24,43.15
step
  only not Undead not Tauren not Skyborne Hunter
  talk Thotar##3171
  accept Taming the Beast##6062 |goto Durotar 51.85,43.49
step
  only not Undead not Tauren not Skyborne Hunter
  note Use the Taming Rod to tame a Dire Mottled Boar. Practice your skills, then return the Taming Rod to Thotar in Razor Hill.
  use Dire Mottled Boar##3099 |q 6062 |goto Durotar 51.71,46.04 |tip {useit}
step
  only not Undead not Tauren not Skyborne Hunter
  talk Thotar##3171
  turnin Taming the Beast##6062 |goto Durotar 51.85,43.49
step
  only not Undead not Tauren not Skyborne Hunter
  talk Thotar##3171
  accept Taming the Beast##6083 |goto Durotar 51.85,43.49
step
  only not Undead not Tauren not Skyborne Hunter
  note Use the Taming Rod to tame a Surf Crawler. Practice your skills, then return the Taming Rod to Thotar at Razor Hill.
  use Surf Crawler##3107 |q 6083 |goto Durotar 64.15,78.85 |tip {useit}
step
  only not Undead not Tauren not Skyborne Hunter
  talk Thotar##3171
  turnin Taming the Beast##6083 |goto Durotar 51.85,43.49
step
  only not Undead not Tauren not Skyborne Hunter
  talk Thotar##3171
  accept Taming the Beast##6082 |goto Durotar 51.85,43.49
step
  only not Undead not Tauren not Skyborne Hunter
  note Use the Taming Rod to tame an Armored Scorpid. Practice your skills, then return to Thotar at Razor Hill.
  use Armored Scorpid##3126 |q 6082 |goto Durotar 44.45,33.61 |tip {useit}
step
  only not Undead not Tauren not Skyborne Hunter
  talk Thotar##3171
  turnin Taming the Beast##6082 |goto Durotar 51.85,43.49
step
  only not Tauren not Skyborne Hunter not Undead
  talk Thotar##3171
  accept Training the Beast##6081 |goto Durotar 51.85,43.49
step
  talk Rhinag##3190
  accept Need for a Cure##812 |goto Durotar 41.54,18.6
step
  only Mage not completed(1882) not haveq(1882)
  talk Uthel'nay##7311
  accept Speak with Un'thuwa##1883 |goto Orgrimmar 39.16,86.27
step
  only Troll Priest not completed(5652) not completed(5655) not completed(5656) not completed(5657) not haveq(5652) not haveq(5655) not haveq(5656) not haveq(5657)
  note Speak to Ur'kyo in Orgrimmar.
  talk Ur'kyo##6018
  turnin Hex of Weakness##5654 |goto Orgrimmar 35.59,87.82 |tip {turninat}Orgrimmar
step
  note Take this eye to Neeru Fireblade.
  talk Neeru Fireblade##3216
  turnin Burning Shadows##832 |goto Orgrimmar 49.47,50.59 |tip {turninat}Orgrimmar
step
  note Bring an Example Collar to Neeru Fireblade in Orgrimmar.
  talk Neeru Fireblade##3216
  turnin Neeru Fireblade##829 |goto Orgrimmar 49.47,50.59 |tip {turninat}Orgrimmar
step
  note Find Kor'ghan in Orgrimmar and get the Venomtail Antidote. Then bring the antidote to Rhinag near the northwestern border of Durotar.
  collect Venomtail Antidote##4904 |q 812 |goto Orgrimmar 47.24,53.58 |tip {dropsfrom}Kor'ghan
step
  only Orc Rogue not completed(1885) not haveq(1885)
  note Speak with Therzok in the Cleft of Shadow in Orgrimmar.
  talk Therzok##6446
  turnin Therzok##1859 |goto Orgrimmar 42.73,53.55 |tip {turninat}Orgrimmar
step
  only Warlock
  note Speak with Gan'rul Bloodeye in Orgrimmar.
  talk Gan'rul Bloodeye##5875
  turnin Gan'rul's Summons##1506 |goto Orgrimmar 48.25,45.28 |tip {turninat}Orgrimmar
step
  only Orc Warlock
  talk Gan'rul Bloodeye##5875
  accept Creature of the Void##1501 |goto Orgrimmar 48.25,45.28
step
  only haveq(96877)
  note Deliver Halikor's Hoof to Orgrimmar.
  talk Kamari##5811
  turnin Halikor's Hoof##96877 |goto Orgrimmar 63.28,44.75 |tip {turninat}Orgrimmar
step
  only Tauren Druid not completed(5926) not completed(5928) not haveq(5926) not haveq(5928)
  talk Innkeeper Gryshka##6929
  accept Heeding the Call##5927 |goto Orgrimmar 54.1,68.41
step
  only not Tauren not Skyborne Hunter not Undead
  note Speak with Ormak Grimshot in Orgrimmar.
  talk Ormak Grimshot##3352
  turnin Training the Beast##6081 |goto Orgrimmar 66.05,18.53 |tip {turninat}Orgrimmar
step
  note Deliver Admiral Proudmoore's Orders to Nazgrel in Thrall's chamber in Orgrimmar.
  talk Nazgrel##3230
  turnin The Admiral's Orders##831 |goto Orgrimmar 32.3,35.75 |tip {turninat}Orgrimmar
step
  talk Thrall##4949
  accept Hidden Enemies##5726 |goto Orgrimmar 31.73,37.82
step
  talk Rhinag##3190
  turnin Need for a Cure##812 |goto Durotar 41.54,18.6
step
  only Orc Warlock
  note Retrieve the Tablet of Verga for Gan'rul Bloodeye in Orgrimmar.
  collect Tablet of Verga##6535 |q 1501 |goto Durotar 51.62,9.76 |tip {dropsfrom}Burning Blade Stash
step
  note Bring a Lieutenant's Insignia to Thrall in Orgrimmar.
  collect Lieutenant's Insignia##14544 |q 5726 |goto Durotar 52.47,9.23 |tip {dropsfrom}Burning Blade Fanatic, Burning Blade Apprentice
step
  only Mage not completed(1882) not haveq(1882)
  note Speak with Un'thuwa.
  talk Un'Thuwa##5880
  turnin Speak with Un'thuwa##1883 |goto Durotar 56.31,75.11
step
  only not Tauren not Skyborne Mage not completed(1882) not haveq(1882)
  talk Un'Thuwa##5880
  accept Ju-Ju Heaps##1884 |goto Durotar 56.31,75.11
step
  only not Tauren not Skyborne Mage not completed(1882) not haveq(1882)
  note Destroy 4 Ju-Ju Heaps, then return to Un'thuwa in Sen'jin Village.
  click Ju-Ju Heap##102986 |q 1884 |goto Durotar 67.79,83.37
step
  only not Tauren not Skyborne Mage not completed(1882) not haveq(1882)
  talk Un'Thuwa##5880
  turnin Ju-Ju Heaps##1884 |goto Durotar 56.31,75.11
step
  only Orc Warlock
  talk Gan'rul Bloodeye##5875
  turnin Creature of the Void##1501 |goto Orgrimmar 48.25,45.28 |tip {turninat}Orgrimmar
step
  only Orc Warlock
  talk Gan'rul Bloodeye##5875
  accept The Binding##1504 |goto Orgrimmar 48.25,45.28
step
  talk Thrall##4949
  turnin Hidden Enemies##5726 |goto Orgrimmar 31.73,37.82 |tip {turninat}Orgrimmar
step
  talk Thrall##4949
  accept Hidden Enemies##5727 |goto Orgrimmar 31.73,37.82
step
  only Orc Warlock
  note Using the Glyphs of Summoning, summon and subdue a voidwalker, then return the Glyphs of Summoning to Gan'rul Bloodeye in Orgrimmar.
  use Summoned Voidwalker##5676 |q 1504 |tip {useit}
step
  only Orc Warlock
  talk Gan'rul Bloodeye##5875
  turnin The Binding##1504 |goto Orgrimmar 48.25,45.28 |tip {turninat}Orgrimmar
step
  note Take the Lieutenant's Insignia to Neeru Fireblade and speak to him. Gauge if he believes you are a member of the Burning Blade and then return to Thrall in Orgrimmar.
  talk Neeru Fireblade##3216 |q 5727 |goto Orgrimmar 49.47,50.59
step
  talk Thrall##4949
  turnin Hidden Enemies##5727 |goto Orgrimmar 31.73,37.82 |tip {turninat}Orgrimmar
step
  only Tauren Druid not completed(5926) not completed(5928) not haveq(5926) not haveq(5928)
  note Speak with Turak Runetotem on the Elder Rise of Thunder Bluff.
  talk Turak Runetotem##3033
  turnin Heeding the Call##5927 |goto Thunder Bluff 76.48,27.22 |tip {turninat}Thunder Bluff
step
  only Tauren Hunter not completed(6065) not completed(6066) not haveq(6065) not haveq(6066)
  note Speak with Yaw Sharpmane in Bloodhoof Village.
  talk Yaw Sharpmane##3065
  turnin The Hunter's Path##6067 |goto Mulgore 46.93,59.65 |tip {turninat}Mulgore
step
  only Shaman not completed(1518) not completed(92468) not completed(94375) not haveq(1518) not haveq(92468) not haveq(94375)
  note Bring the Rough Quartz to Seer Ravenfeather in Camp Narache.
  talk Seer Ravenfeather##5888
  turnin Call of Earth##1521 |goto Mulgore 44.35,76.77 |tip {turninat}Mulgore
step
  only Skyborne Shaman
  note Report to Sessaria Skystride or Aarnor Galestrike on Zephras Isle to continue your training as a Shaman.
  talk Sessaria Skystride##252382
  turnin Call of Fire##98517 |goto Zephras Isle 58.31,78.51 |tip {turninat}Zephras Isle
step
  note Follow the western road from Razor Hill to the Barrens over a bridge.
  talk Kargal Battlescar##3337
  turnin Conscript of the Horde##840 |goto The Barrens 62.26,19.38 |tip {turninat}The Barrens
step
  only Shaman not completed(1522) not completed(1523) not completed(2984) not haveq(1522) not haveq(1523) not haveq(2984)
  note Find Kranal Fiss in the Barrens.
  talk Kranal Fiss##5907
  turnin Call of Fire##2983 |goto The Barrens 56.03,19.89 |tip {turninat}The Barrens
step
  note {travel}The Barrens
  goto The Barrens 51.44,30.15
]])
