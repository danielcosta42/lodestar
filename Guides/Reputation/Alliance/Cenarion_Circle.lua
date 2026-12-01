-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Reputation/Alliance/Cenarion Circle", {
	faction = "Alliance",
	author = "Lodestar Generator",
	rev = "a1cd7d08",
}, [[
step
  only NightElf Druid not completed(5924) not completed(5925) not haveq(5924) not haveq(5925)
  talk Denatharion##4218
  accept Heeding the Call##5923 |goto Darnassus 34.77,7.37
step
  only NightElf Druid not completed(5924) not completed(5925) not haveq(5924) not haveq(5925)
  note Speak with Mathrengyl Bearwalker in the Cenarion Enclave, Darnassus.
  talk Mathrengyl Bearwalker##4217
  turnin Heeding the Call##5923 |goto Darnassus 35.37,8.4
step
  only NightElf Druid
  talk Mathrengyl Bearwalker##4217
  accept Moonglade##5921 |goto Darnassus 35.37,8.4
step
  only NightElf Druid
  note Use the spell "Teleport: Moonglade" to travel to Moonglade. When you arrive, speak with Dendrite Starblaze in the village of Nighthaven.
  talk Dendrite Starblaze##11802
  turnin Moonglade##5921 |goto Moonglade 56.21,30.64
step
  only NightElf Druid
  talk Dendrite Starblaze##11802
  accept Great Bear Spirit##5929 |goto Moonglade 56.21,30.64
step
  only NightElf Druid
  note Seek out the Great Bear Spirit in northwestern Moonglade and learn what it has to share with you about the nature of the bear. When finished, return to Dendrite Starblaze in Nighthaven, Moonglade.
  talk Great Bear Spirit##11956 |q 5929 |goto Moonglade 39.11,27.5
step
  only NightElf Druid
  talk Dendrite Starblaze##11802
  turnin Great Bear Spirit##5929 |goto Moonglade 56.21,30.64
step
  only NightElf Druid
  talk Dendrite Starblaze##11802
  accept Back to Darnassus##5931 |goto Moonglade 56.21,30.64
step
  only NightElf Druid
  note Return to Darnassus and speak with Mathrengyl Bearwalker in the Cenarion Enclave.
  talk Mathrengyl Bearwalker##4217
  turnin Back to Darnassus##5931 |goto Darnassus 35.37,8.4
step
  only NightElf Druid
  talk Mathrengyl Bearwalker##4217
  accept Body and Heart##6001 |goto Darnassus 35.37,8.4
step
  only NightElf Druid
  note Use the Cenarion Moondust on the Moonkin Stone of Auberdine to bring forth Lunaclaw. From there, you must face Lunaclaw and earn the strength of body and heart it possesses.
  use Lunaclaw Spirit##12144 |q 6001 |tip {useit}
step
  only NightElf Druid
  talk Mathrengyl Bearwalker##4217
  turnin Body and Heart##6001 |goto Darnassus 35.37,8.4
step
  only Skyborne Druid
  talk Sheldras Moontree##5504
  accept Moonglade##94914 |goto Stormwind City 35.84,67.38
step
  only Skyborne Druid
  note Use the spell "Teleport: Moonglade" to travel to Moonglade. When you arrive, speak with Dendrite Starblaze in the village of Nighthaven.
  talk Dendrite Starblaze##11802
  turnin Moonglade##94914 |goto Moonglade 56.21,30.64
step
  only Skyborne Druid
  talk Lotheluum Starbreeze##252359
  accept The Great Ursera Spirit##94006 |goto Zephras Isle 63.99,75.08
step
  only Skyborne Druid
  note Speak with Urs'endris near the falls northeast of Valanaar.
  talk Urs'endris##255853
  turnin The Great Ursera Spirit##94006 |goto Zephras Isle 69.81,61.71
step
  only not Human not Dwarf not Gnome Druid
  talk Mathrengyl Bearwalker##4217
  accept Lessons Anew##6121 |goto Darnassus 35.37,8.4
step
  only not Human not Dwarf not Gnome Druid
  note Travel to Moonglade and speak with Dendrite Starblaze in the village of Nighthaven.
  talk Dendrite Starblaze##11802
  turnin Lessons Anew##6121 |goto Moonglade 56.21,30.64
step
  only not Human not Dwarf not Gnome Druid
  talk Dendrite Starblaze##11802
  accept The Principal Source##6122 |goto Moonglade 56.21,30.64
step
  only not Human not Dwarf not Gnome Druid
  note Use the Empty Cliffspring Falls Sampler to draw a sample of water from the mouth of the cave by the falls.
  collect Filled Cliffspring Falls Sampler##15845 |q 6122 |goto Darkshore 54.92,33.31 |tip {dropsfrom}Cliffspring Falls Cave Mouth
step
  only not Human not Dwarf not Gnome Druid
  talk Alanndarian Nightsong##3702
  turnin The Principal Source##6122 |goto Darkshore 37.69,40.66
step
  only not Human not Dwarf not Gnome Druid
  talk Alanndarian Nightsong##3702
  accept Gathering the Cure##6123 |goto Darkshore 37.69,40.66
step
  only not Human not Dwarf not Gnome Druid
  note Bring 5 Earthroot and 12 Lunar Funguses to Alanndarian Nightsong in Auberdine so she may make a curative salve.
  collect 12 Lunar Fungus##15851 |q 6123/2 |goto Darkshore 43.8,50.23 |tip {dropsfrom}Lunar Fungal Bloom
  collect 5 Earthroot##2449 |q 6123 |goto Teldrassil 57.1,68.98 |tip {dropsfrom}Lasher Sproutling, Wrathvine
step
  only not Human not Dwarf not Gnome Druid
  talk Alanndarian Nightsong##3702
  turnin Gathering the Cure##6123 |goto Darkshore 37.69,40.66
step
  only not Human not Dwarf not Gnome Druid
  talk Alanndarian Nightsong##3702
  accept Curing the Sick##6124 |goto Darkshore 37.69,40.66
step
  only not Human not Dwarf not Gnome Druid
  note Use the Curative Animal Salve on 10 Sickly Deer that are located throughout Darkshore; doing so should cure them. Sickly Deer have been reported starting south of the Cliffspring River to the north of Auberdine and extending all the way into southern Darkshore where the edge of Ashenvale begins.
  use Sickly Deer##12298 |q 6124 |goto Darkshore 43.81,48.22 |tip {useit}
step
  only not Human not Dwarf not Gnome Druid
  talk Dendrite Starblaze##11802
  turnin Curing the Sick##6124 |goto Moonglade 56.21,30.64
step
  only NightElf Druid
  talk Dendrite Starblaze##11802
  accept Power over Poison##6125 |goto Moonglade 56.21,30.64
step
  only NightElf Druid
  note Return to Mathrengyl Bearwalker in the Cenarion Enclave, Darnassus.
  talk Mathrengyl Bearwalker##4217
  turnin Power over Poison##6125 |goto Darnassus 35.37,8.4
step
  only NightElf Druid
  talk Mathrengyl Bearwalker##4217
  accept A Lesson to Learn##26 |goto Darnassus 35.37,8.4
step
  only NightElf Druid
  note Speak with Dendrite Starblaze in the village of Nighthaven, Moonglade.
  talk Dendrite Starblaze##11802
  turnin A Lesson to Learn##26 |goto Moonglade 56.21,30.64
step
  only NightElf Druid
  talk Dendrite Starblaze##11802
  accept Trial of the Lake##29 |goto Moonglade 56.21,30.64
step
  only NightElf Druid
  note Find a Shrine Bauble in Lake Elune'ara, and take it to the Shrine of Remulos in northwestern Moonglade. Once there, use the Shrine Bauble.
  click Shrine Of Remulos##15885 |q 29 |goto Moonglade 36,41.42
step
  only NightElf Druid
  talk Tajarri##11799
  turnin Trial of the Lake##29 |goto Moonglade 36.52,40.1
step
  only not Human not Dwarf not Gnome Druid not Skyborne
  talk Tajarri##11799
  accept Trial of the Sea Lion##272 |goto Moonglade 36.52,40.1
step
  only not Human not Dwarf not Gnome Druid not Skyborne
  note Find the Half Pendant of Aquatic Agility and the Half Pendant of Aquatic Endurance. Speak with the residents of Moonglade to learn clues as to where these items may be located.
  collect Pendant of the Sea Lion##15885 |q 272 |goto Moonglade 36,41.42 |tip {dropsfrom}Shrine Of Remulos
step
  only not Human not Dwarf not Gnome Druid not Skyborne
  talk Dendrite Starblaze##11802
  turnin Trial of the Sea Lion##272 |goto Moonglade 56.21,30.64
step
  only NightElf Druid not Skyborne
  talk Dendrite Starblaze##11802
  accept Aquatic Form##5061 |goto Moonglade 56.21,30.64
step
  only NightElf Druid not Skyborne
  note Return to Darnassus and show Mathrengyl Bearwalker the Pendant of the Sea Lion.
  talk Mathrengyl Bearwalker##4217
  turnin Aquatic Form##5061 |goto Darnassus 35.37,8.4
step
  only not Human not Dwarf not Gnome Druid not completed(98340) not haveq(98340)
  talk Mathrengyl Bearwalker##4217
  accept The Great Cat Spirit##98393 |goto Darnassus 35.37,8.4
step
  only not Human not Dwarf not Gnome Druid not completed(98340) not haveq(98340)
  note Speak with Dendrite Starblaze in the village of Nighthaven, Moonglade.
  talk Dendrite Starblaze##11802
  turnin The Great Cat Spirit##98393 |goto Moonglade 56.21,30.64
step
  only Skyborne not Hunter not Mage not Paladin not Priest not Rogue not Shaman not Warlock not Warrior not completed(98394) not completed(98405) not haveq(98394) not haveq(98405)
  talk Dendrite Starblaze##11802
  accept The Great Windborne Cat Spirit##98341 |goto Moonglade 56.21,30.64
step
  only Skyborne not Hunter not Mage not Paladin not Priest not Rogue not Shaman not Warlock not Warrior not completed(98394) not completed(98405) not haveq(98394) not haveq(98405)
  note Seek out the Avatar of Saeyleenan in the southern part Moonglade and learn what it has to share with you about the nature of the windborne cat.
  talk Avatar of Saeyleenan##272054
  turnin The Great Windborne Cat Spirit##98341 |goto Moonglade 43.92,73.44
step
  only Skyborne Druid not Hunter not Mage not Paladin not Priest not Rogue not Shaman not Warlock not Warrior not completed(98342) not completed(98394) not completed(98396) not completed(98405) not haveq(98342) not haveq(98394) not haveq(98396) not haveq(98405)
  talk Avatar of Saeyleenan##272054
  accept The Great Windborne Cat Spirit##98404 |goto Moonglade 43.92,73.44
step
  only Skyborne Druid not Hunter not Mage not Paladin not Priest not Rogue not Shaman not Warlock not Warrior not completed(98342) not completed(98394) not completed(98396) not completed(98405) not haveq(98342) not haveq(98394) not haveq(98396) not haveq(98405)
  note Recover the Relic of the Fang, Relic of the Claw, and Relic of the Silent Shadow from the Stormrage Barrow Den, and return them to the Avatar of Saeyleenan.
  collect Relic of the Fang##280502 |q 98404/1 |goto Moonglade 72.41,65.9
  collect Relic of the Silent Shadow##280680 |q 98404/3 |goto Moonglade 74.43,65.27
  collect Relic of the Claw##280679 |q 98404 |goto Moonglade 75.24,67.34
step
  only Skyborne Druid not Hunter not Mage not Paladin not Priest not Rogue not Shaman not Warlock not Warrior not completed(98342) not completed(98394) not completed(98396) not completed(98405) not haveq(98342) not haveq(98394) not haveq(98396) not haveq(98405)
  talk Avatar of Saeyleenan##272054
  turnin The Great Windborne Cat Spirit##98404 |goto Moonglade 43.92,73.44
step
  only Skyborne not Hunter not Mage not Paladin not Priest not Rogue not Shaman not Warlock not Warrior not completed(98342) not completed(98394) not completed(98396) not completed(98405) not completed(98731) not completed(98739) not haveq(98342) not haveq(98394) not haveq(98396) not haveq(98405) not haveq(98731) not haveq(98739)
  talk Avatar of Saeyleenan##272054
  accept Blessings of the Great Windborne Cat Spirit##98738 |goto Moonglade 43.92,73.44
step
  only Skyborne not Hunter not Mage not Paladin not Priest not Rogue not Shaman not Warlock not Warrior not completed(98342) not completed(98394) not completed(98396) not completed(98405) not completed(98731) not completed(98739) not haveq(98342) not haveq(98394) not haveq(98396) not haveq(98405) not haveq(98731) not haveq(98739)
  note Speak to Dendrite.
  talk Dendrite Starblaze##11802
  turnin Blessings of the Great Windborne Cat Spirit##98738 |goto Moonglade 56.21,30.64
step
  only NightElf Druid not completed(98341) not completed(98405) not haveq(98341) not haveq(98405)
  talk Dendrite Starblaze##11802
  accept The Great Cat Spirit##98394 |goto Moonglade 56.21,30.64
step
  only NightElf Druid not completed(98341) not completed(98405) not haveq(98341) not haveq(98405)
  note Seek out the Great Cat Spirit in southern part Moonglade and learn what it has to share with you about the nature of the cat.
  talk Great Cat Spirit##11957
  turnin The Great Cat Spirit##98394 |goto Moonglade 58.39,73.52
step
  only NightElf Druid not completed(98341) not completed(98342) not completed(98404) not completed(98405) not haveq(98341) not haveq(98342) not haveq(98404) not haveq(98405)
  talk Great Cat Spirit##11957
  accept The Great Cat Spirit##98396 |goto Moonglade 58.39,73.52
step
  only NightElf Druid not completed(98341) not completed(98342) not completed(98404) not completed(98405) not haveq(98341) not haveq(98342) not haveq(98404) not haveq(98405)
  note Recover the Relic of the Fang, Relic of the Claw, and Relic of the Silent Shadow from the Stormrage Barrow Den, and return them to the Great Cat Spirit.
  collect Relic of the Fang##280502 |q 98396/1 |goto Moonglade 72.41,65.9
  collect Relic of the Silent Shadow##280680 |q 98396/3 |goto Moonglade 74.43,65.27
  collect Relic of the Claw##280679 |q 98396 |goto Moonglade 75.24,67.34
step
  only NightElf Druid not completed(98341) not completed(98342) not completed(98404) not completed(98405) not haveq(98341) not haveq(98342) not haveq(98404) not haveq(98405)
  talk Great Cat Spirit##11957
  turnin The Great Cat Spirit##98396 |goto Moonglade 58.39,73.52
step
  only NightElf Druid not completed(98341) not completed(98342) not completed(98404) not completed(98405) not completed(98738) not completed(98739) not haveq(98341) not haveq(98342) not haveq(98404) not haveq(98405) not haveq(98738) not haveq(98739)
  talk Great Cat Spirit##11957
  accept Blessings of the Great Cat Spirit##98731 |goto Moonglade 58.39,73.52
step
  only NightElf Druid not completed(98341) not completed(98342) not completed(98404) not completed(98405) not completed(98738) not completed(98739) not haveq(98341) not haveq(98342) not haveq(98404) not haveq(98405) not haveq(98738) not haveq(98739)
  note Speak to Dendrite.
  talk Dendrite Starblaze##11802
  turnin Blessings of the Great Cat Spirit##98731 |goto Moonglade 56.21,30.64
step
  only not completed(7064) not haveq(7064)
  talk Keeper Marandis##13698
  accept Corruption of Earth and Seed##7065 |goto Desolace 63.83,10.67
step
  only not completed(7064) not haveq(7064)
  note Slay Princess Theradras and return to Keeper Marandis at Nijel's Point in Desolace.
  kill Princess Theradras##12201 |q 7065 |goto Maraudon - Dungeon -1,-1 |elite
step
  only not completed(7064) not haveq(7064)
  talk Keeper Marandis##13698
  turnin Corruption of Earth and Seed##7065 |goto Desolace 63.83,10.67
step
  talk Zaetar's Spirit##12238
  accept Seed of Life##7066 |goto Maraudon - Dungeon -1,-1
step
  note Seek out Remulos in Moonglade and give him the Seed of Life.
  talk Keeper Remulos##11832
  turnin Seed of Life##7066 |goto Moonglade 36.18,41.79
step
  talk Mulgris Deepriver##10739
  accept The Wildlife Suffers Too##4984 |goto Western Plaguelands 53.73,64.66
step
  note Destroy 8 Diseased Wolves, and then return to Mulgris Deepriver at the Writhing Haunt, Western Plaguelands.
  kill Diseased Wolf##1817 |q 4984 |goto Western Plaguelands 46.52,44.91
step
  talk Mulgris Deepriver##10739
  turnin The Wildlife Suffers Too##4984 |goto Western Plaguelands 53.73,64.66
step
  talk Mulgris Deepriver##10739
  accept The Wildlife Suffers Too##4985 |goto Western Plaguelands 53.73,64.66
step
  note Destroy 8 Diseased Grizzlies, and then return to Mulgris Deepriver at the Writhing Haunt, Western Plaguelands.
  kill Diseased Grizzly##1816 |q 4985 |goto Western Plaguelands 59.01,51.61
step
  talk Mulgris Deepriver##10739
  turnin The Wildlife Suffers Too##4985 |goto Western Plaguelands 53.73,64.66
step
  talk Cenarion Emissary Jademoon##15187
  accept Taking Back Silithus##8275 |goto Ironforge 58.54,47.32
step
  note Talk to Windcaller Proudhorn at Cenarion Hold in Silithus.
  talk Windcaller Proudhorn##15191
  turnin Taking Back Silithus##8275 |goto Silithus 51.15,38.29
step
  talk Windcaller Proudhorn##15191
  accept Securing the Supply Lines##8280 |goto Silithus 51.15,38.29
step
  note Windcaller Proudhorn at Cenarion Hold in Silithus wants you to kill 15 Dredge Strikers.
  kill Dredge Striker##11740 |q 8280 |goto Silithus 55.73,28.63
step
  talk Windcaller Proudhorn##15191
  turnin Securing the Supply Lines##8280 |goto Silithus 51.15,38.29
step
  talk Windcaller Proudhorn##15191
  accept Stepping Up Security##8281 |goto Silithus 51.15,38.29
step
  note Windcaller Proudhorn at Cenarion Hold in Silithus wants you to slay 20 Dredge Crushers.
  kill Dredge Crusher##11741 |q 8281 |goto Silithus 38.71,54.21
step
  talk Windcaller Proudhorn##15191
  turnin Stepping Up Security##8281 |goto Silithus 51.15,38.29
step
  talk Beetix Ficklespragg##15189
  accept Deadly Desert Venom##8277 |goto Silithus 51.61,38.63
step
  note Beetix Ficklespragg at Cenarion Hold in Silithus wants you to gather 8 Stonelash Scorpid Stingers and 8 Sand Skitterer Fangs. Return to her when you have completed the task.
  collect 8 Sand Skitterer Fang##20376 |q 8277/2 |goto Silithus 58.46,27.73 |tip {dropsfrom}Sand Skitterer
  collect 8 Stonelash Scorpid Stinger##20373 |q 8277 |goto Silithus 59.92,28.13 |tip {dropsfrom}Stonelash Scorpid
step
  talk Beetix Ficklespragg##15189
  turnin Deadly Desert Venom##8277 |goto Silithus 51.61,38.63
step
  talk Beetix Ficklespragg##15189
  accept Noggle's Last Hope##8278 |goto Silithus 51.61,38.63
step
  note Beetix Ficklespragg at Cenarion Hold in Silithus wants you to gather 3 Stonelash Pincer Stingers, 3 Stonelash Flayer Stingers and 3 Rock Stalker Fangs.
  collect 3 Stonelash Pincer Stinger##20374 |q 8278/2 |goto Silithus 38.44,55.6 |tip {dropsfrom}Stonelash Pincer
  collect 3 Rock Stalker Fang##20377 |q 8278/3 |goto Silithus 38.53,75.75 |tip {dropsfrom}Rock Stalker
  collect 3 Stonelash Flayer Stinger##20375 |q 8278 |goto Silithus 36.03,78.08 |tip {dropsfrom}Stonelash Flayer
step
  talk Beetix Ficklespragg##15189
  turnin Noggle's Last Hope##8278 |goto Silithus 51.61,38.63
step
  talk Noggle Ficklespragg##15190
  accept Noggle's Lost Satchel##8282 |goto Silithus 51.63,38.5
step
  note Retrieve Noggle's Satchel from the mountains in the south of Silithus and return it to him at Cenarion Hold.
  collect Noggle's Satchel##20379 |q 8282 |goto Silithus 44.56,91.38
step
  talk Noggle Ficklespragg##15190
  turnin Noggle's Lost Satchel##8282 |goto Silithus 51.63,38.5
step
  only not completed(1019) not completed(1047) not haveq(1019) not haveq(1047)
  talk Crier Goodman##2198
  accept The New Frontier##1015 |goto Stormwind City 56.39,74.09
step
  only not completed(1019) not completed(1047) not haveq(1019) not haveq(1047)
  note Speak with Arch Druid Fandral Staghelm at the Cenarion Enclave of Darnassus about the Cenarion Circle's call to explore the frontiers of Kalimdor.
  talk Arch Druid Fandral Staghelm##3516
  turnin The New Frontier##1015 |goto Darnassus 34.81,9.26
step
  talk Arch Druid Fandral Staghelm##3516
  accept The New Frontier##6761 |goto Darnassus 34.81,9.26
step
  note Speak with Mathrengyl Bearwalker at the Cenarion Enclave of Darnassus.
  talk Mathrengyl Bearwalker##4217
  turnin The New Frontier##6761 |goto Darnassus 35.37,8.4
step
  talk Mathrengyl Bearwalker##4217
  accept Rabine Saturna##6762 |goto Darnassus 35.37,8.4
step
  note Speak with Rabine Saturna in the village of Nighthaven, Moonglade. Moonglade lies between Felwood and Winterspring, accessible through a path out of Timbermaw Hold.
  talk Rabine Saturna##11801
  turnin Rabine Saturna##6762 |goto Moonglade 51.69,45.1
step
  talk Rabine Saturna##11801
  accept Wasteland##1124 |goto Moonglade 51.69,45.1
step
  note Speak with Layo Starstrike near the Valor's Rest graveyard of Silithus, showing him Rabine's Letter.
  talk Layo Starstrike##13220
  turnin Wasteland##1124 |goto Silithus 81.87,18.93
step
  talk Layo Starstrike##13220
  accept The Spirits of Southwind##1125 |goto Silithus 81.87,18.93
step
  note Free the spirits of 8 Tortured Druids and 8 Tortured Sentinels in Southwind Village, and then return to Layo Starstrike at the Valor's Rest graveyard of Silithus.
  kill Tortured Sentinel##12179 |q 1125/2 |goto Silithus 63.59,52.79
  kill Tortured Druid##12178 |q 1125 |goto Silithus 62.65,52.84
step
  talk Layo Starstrike##13220
  turnin The Spirits of Southwind##1125 |goto Silithus 81.87,18.93
step
  talk Layo Starstrike##13220
  accept Hive in the Tower##1126 |goto Silithus 81.87,18.93
step
  note Scale the tower of Southwind Village and locate a means to stir the silithid hive into activity. Bring back anything unusual you may uncover when doing so to Layo Starstrike at the Valor's Rest graveyard of Silithus.
  collect Encrusted Silithid Object##17346 |q 1126 |goto Silithus 60.2,52.6 |tip {dropsfrom}Hive'Ashi Ambusher
step
  talk Layo Starstrike##13220
  turnin Hive in the Tower##1126 |goto Silithus 81.87,18.93
step
  talk Layo Starstrike##13220
  accept Umber, Archivist##6844 |goto Silithus 81.87,18.93
step
  note Take the Encrusted Silithid Object to Umber - the Cenarion Circle's archivist - in the village of Nighthaven, Moonglade.
  talk Umber##11939
  turnin Umber, Archivist##6844 |goto Moonglade 44.88,35.6
step
  talk Umber##11939
  accept Uncovering Past Secrets##6845 |goto Moonglade 44.88,35.6
step
  note Speak with Rabine Saturna in the village of Nighthaven, Moonglade.
  talk Rabine Saturna##11801
  turnin Uncovering Past Secrets##6845 |goto Moonglade 51.69,45.1
step
  talk Umber##11939
  accept Under the Chitin Was...##1185 |goto Moonglade 44.88,35.6
step
  talk Umber##11939
  turnin Under the Chitin Was...##1185 |goto Moonglade 44.88,35.6
step
  talk Calandrath##15174
  accept Desert Recipe##8307 |goto Silithus 51.89,39.16
step
  note Look for information about cooking Sandworm Meat at the Twilight's Hammer camp west of Cenarion Hold.
  turnin Desert Recipe##8307 |goto Silithus 37.94,45.31
step
  click Sandy Cookbook##180503
  accept Sharing the Knowledge##8313 |goto Silithus 37.94,45.31
step
  note Bring the Torn Recipe Page to Calandrath at the inn in Cenarion Hold.
  talk Calandrath##15174
  turnin Sharing the Knowledge##8313 |goto Silithus 51.89,39.16
step
  talk Calandrath##15174
  accept Kitchen Assistance##8317 |goto Silithus 51.89,39.16
step
  note Calandrath at Cenarion Hold needs a batch of 10 Smoked Desert Dumplings.
  collect 10 Smoked Desert Dumplings##20452 |q 8317 |goto Silithus 51.89,39.16 |tip Crafted or bought.
step
  talk Calandrath##15174
  turnin Kitchen Assistance##8317 |goto Silithus 51.89,39.16
step
  talk Velician##278305
  accept The Dying God##96321 |goto Mount Hyjal 36.68,78.23
step
  note Find someone on Mount Hyjal who may be interested in the Faintly Glowing Staff.
  talk Curious Crow##257753
  turnin The Dying God##96321 |goto Mount Hyjal 48.26,85.72
step
  talk Curious Crow##257753
  accept An Oldstone But An Old Friend##96131 |goto Mount Hyjal 48.26,85.72
step
  note Take the Faintly Glowing Branch to Ketharas.
  talk Ketharas##256222
  turnin An Oldstone But An Old Friend##96131 |goto Mount Hyjal 73.34,81.88
step
  talk Ketharas##256222
  accept Aid from Moonglade##92612 |goto Mount Hyjal 73.34,81.88
step
  note Travel to Nighthaven, in Moonglade, and ask Dendrite Starblaze for assistance on Ketharas' behalf.
  talk Dendrite Starblaze##11802
  turnin Aid from Moonglade##92612 |goto Moonglade 56.21,30.64
step
  talk Dendrite Starblaze##11802
  accept The Ancient, Orokai##96209 |goto Moonglade 56.21,30.64
step
  note Seek out Orokai in Moonglade.
  talk Orokai##216289
  turnin The Ancient, Orokai##96209 |goto Moonglade 41.45,43.63
step
  talk Orokai##216289
  accept Stolen Power##95006 |goto Moonglade 41.45,43.63
step
  note Speak with Orokai when you are ready to see what he learned from the Faintly Glowing Branch.
  goto Moonglade 40.58,43.45 |tip Events Observed
step
  talk Dendrite Starblaze##11802
  turnin Stolen Power##95006 |goto Moonglade 56.21,30.64
step
  talk Dendrite Starblaze##11802
  accept The Pact##93773 |goto Moonglade 56.21,30.64
step
  note Report back Ketharas on Mount Hyjal.
  talk Ketharas##256222
  turnin The Pact##93773 |goto Mount Hyjal 73.34,81.88
step
  talk Ketharas##256222
  accept Taking to New Heights##92171 |goto Mount Hyjal 73.34,81.88
step
  note Travel to the Shrine of Aviana on Mount Hyjal and seek out Skylord Omnuron for aid.
  talk Skylord Omnuron##254131
  turnin Taking to New Heights##92171 |goto Mount Hyjal 54.31,63.95
step
  talk Skylord Omnuron##254131
  accept A Bit of the Sky##92500 |goto Mount Hyjal 54.31,63.95
step
  note Find the Jewel of the Horizon in the Wormwing harpy nests on Mount Hyjal and bring it to Ketharas.
  collect The Jewel of the Horizon##272974 |q 92500 |goto Mount Hyjal 47.75,59.46
step
  talk Ketharas##256222
  turnin A Bit of the Sky##92500 |goto Mount Hyjal 73.34,81.88
step
  talk Ketharas##256222
  accept The Capricious Corvid##96930 |goto Mount Hyjal 73.34,81.88
step
  note Return to the Curious Crow.
  talk Curious Crow##257753
  turnin The Capricious Corvid##96930 |goto Mount Hyjal 48.26,85.72
step
  talk Curious Crow##257753
  accept Heading Up the Mountain##96931 |goto Mount Hyjal 48.26,85.72
step
  note Touch the Crow Effigy on the bridge overlooking the Cradle of Tranquility to call the Wild God, Jereman.
  talk Jereman##267158
  turnin Heading Up the Mountain##96931 |goto Mount Hyjal 41.15,45.16
step
  talk Jereman##267158
  accept The Balance of Life and Death##96939 |goto Mount Hyjal 41.15,45.16
step
  note Speak to the Wild God, Marrosis.
  talk Marrosis##267113
  turnin The Balance of Life and Death##96939 |goto Mount Hyjal 27.1,49.99
step
  talk Marrosis##267113
  accept Stolen Life##92317 |goto Mount Hyjal 27.1,49.99
step
  note Acquire a Drop of Stolen Life from the Scourge in the ruins on Mount Hyjal, then return to Ketharas.
  collect Drop of Stolen Life##272973 |q 92317 |goto Mount Hyjal 23.86,55.19 |tip {dropsfrom}Fleshflay Ravener, Forgotten Soldier, Fleshflayer Ravener
step
  talk Ketharas##256222
  turnin Stolen Life##92317 |goto Mount Hyjal 73.34,81.88
step
  talk Geologist Larksbane##15183
  accept The Twilight Mystery##8284 |goto Silithus 49.67,37.46
step
  note Geologist Larksbane at Cenarion Hold in Silithus wants you to collect 8 Twilight Tablet Fragments.
  collect 8 Twilight Tablet Fragment##20378 |q 8284 |goto Silithus 20.72,10.25
step
  talk Geologist Larksbane##15183
  turnin The Twilight Mystery##8284 |goto Silithus 49.67,37.46
step
  talk Geologist Larksbane##15183
  accept The Deserter##8285 |goto Silithus 49.67,37.46
step
  note Take the restored tablet to Hermit Ortell in Silithus.
  talk Hermit Ortell##15194
  turnin The Deserter##8285 |goto Silithus 67.19,69.76
step
  talk Hermit Ortell##15194
  accept The Twilight Lexicon##8279 |goto Silithus 67.19,69.76
step
  note Bring the three chapters of the Twilight Lexicon to Hermit Ortell in Silithus.
  collect Twilight Lexicon - Chapter 3##20396 |q 8279/3 |goto Silithus 40.86,42.22 |tip {dropsfrom}Twilight Keeper Havunth
  collect Twilight Lexicon - Chapter 1##20394 |q 8279/1 |goto Silithus 26.35,36.62 |tip {dropsfrom}Twilight Keeper Mayna
  collect Twilight Lexicon - Chapter 2##20395 |q 8279 |goto Silithus 16.09,86.37 |tip {dropsfrom}Twilight Keeper Exeter
step
  talk Hermit Ortell##15194
  turnin The Twilight Lexicon##8279 |goto Silithus 67.19,69.76
step
  talk Hermit Ortell##15194
  accept A Terrible Purpose##8287 |goto Silithus 67.19,69.76
step
  note Take the Decoded Tablet Parchment to Commander Mar'alith.
  talk Commander Mar'alith##15181
  turnin A Terrible Purpose##8287 |goto Silithus 49.2,34.18
step
  talk Jereman##267158
  accept A Clever Creature##96964 |goto Mount Hyjal 41.15,45.16
step
  note Speak to the Wild God Renalard.
  talk Renalard##259695
  turnin A Clever Creature##96964 |goto Mount Hyjal 60.04,49.35
step
  talk Renalard##259695
  accept Ashes of the Legion Ascent##92335 |goto Mount Hyjal 60.04,49.35
step
  note Fetch a pinch of Azgalor's Ashes from the ruins of Dae'gun on Mount Hyjal.
  collect Azgalor's Ashes##253239 |q 92335 |goto Mount Hyjal 49.39,34.48 |tip {dropsfrom}Azgalor's Remains
step
  talk Ketharas##256222
  turnin Ashes of the Legion Ascent##92335 |goto Mount Hyjal 73.34,81.88
step
  talk Ketharas##256222
  accept The Staff of the Mountain##90647 |goto Mount Hyjal 73.34,81.88
step
  note Bring the Staff of the Mountain to Tiala Whitemane at the Summit of Eternity.
  talk Tiala Whitemane##40833
  turnin The Staff of the Mountain##90647 |goto Mount Hyjal 68.85,50.6
step
  talk Tiala Whitemane##40833
  accept Paying Back the Pact##92169 |goto Mount Hyjal 68.85,50.6
step
  note Use the Staff of the Mountain on 10  members of the Blackthorne Pact on the Summit of Eternity to remove their wards and then kill them.
  get Paying Back the Pact |q 92169
step
  talk Tiala Whitemane##40833
  turnin Paying Back the Pact##92169 |goto Mount Hyjal 68.85,50.6
step
  talk Tiala Whitemane##40833
  accept Ve'han's Fall##92833 |goto Mount Hyjal 68.85,50.6
step
  note Use the Staff of the Mountain to strip Ve'han Talongrasp of his stolen power, then destroy him.
  kill Ve'han Talongrasp##267182 |q 92833 |goto Mount Hyjal 76.02,34.05 |elite
step
  talk Tiala Whitemane##40833
  turnin Ve'han's Fall##92833 |goto Mount Hyjal 68.85,50.6
step
  click Wanted Poster: Deathclasp##180448
  accept Wanted - Deathclasp, Terror of the Sands##8283 |goto Silithus 51.35,38.27
step
  note Bring Deathclasp's Pincer to Vish Kozus, Captain of the Guard.
  kill Deathclasp##15196 |q 8283 |goto Silithus 45.07,92.31 |elite
  collect Deathclasp's Pincer##20385 |q 8283 |goto Silithus 45.07,92.31
step
  talk Vish Kozus##15182
  turnin Wanted - Deathclasp, Terror of the Sands##8283 |goto Silithus 50.75,33.65
step
  talk Rabine Saturna##11801
  accept A Reliquary of Purity##5527 |goto Moonglade 51.69,45.1
step
  note Travel to Silithus and search for a Reliquary of Purity within the ruins of Southwind Village. If you are able to find it, return with it to Rabine Saturna in Nighthaven, Moonglade.
  collect Reliquary of Purity##22201 |q 5527 |goto Silithus 63.23,55.35 |tip {dropsfrom}Dusty Reliquary
step
  talk Rabine Saturna##11801
  turnin A Reliquary of Purity##5527 |goto Moonglade 51.69,45.1
step
  talk Rabine Saturna##11801
  accept Shards of the Felvine##5526 |goto Moonglade 51.69,45.1
step
  note Find the Felvine in Dire Maul and acquire a shard from it. Chances are you'll only be able to procure one with the demise of Alzzin the Wildshaper. Use the Reliquary of Purity to securely seal the shard inside, and return it to Rabine Saturna in Nighthaven, Moonglade.
  collect Sealed Reliquary of Purity##18540 |q 5526 |goto Moonglade 51.69,45.1
step
  talk Rabine Saturna##11801
  turnin Shards of the Felvine##5526 |goto Moonglade 51.69,45.1
step
  talk Commander Mar'alith##15181
  accept Dearest Natalia##8304 |goto Silithus 49.2,34.18
step
  note Commander Mar'alith at Cenarion Hold in Silithus wants you to question the inhabitants of Bronzebeard's Encampment. You will find Bronzebeard's Encampment south of Cenarion Hold.
  talk Frankal Stonebridge##15171 |q 8304/1 |goto Silithus 40.81,88.86
  talk Rutgar Glyphshaper##15170 |q 8304 |goto Silithus 41.28,88.45
step
  talk Commander Mar'alith##15181
  turnin Dearest Natalia##8304 |goto Silithus 49.2,34.18
step
  talk Commander Mar'alith##15181
  accept Into The Maw of Madness##8306 |goto Silithus 49.2,34.18
step
  note Commander Mar'alith at Cenarion Hold in Silithus wants you to find his beloved Natalia. The information that you gathered points to Hive'Regal in the south as being the area in which you may find Mistress Natalia Mar'alith.
  kill Mistress Natalia Mar'alith##15215 |q 8306 |goto Kalimdor - the continent map 44.4,86.11 |elite
step
  talk Commander Mar'alith##15181
  turnin Into The Maw of Madness##8306 |goto Silithus 49.2,34.18
step
  talk Bor Wildmane##15306
  accept Secret Communication##8318 |goto Silithus 48.57,37.78
step
  note Bring 10 Encrypted Twilight Texts to Bor Wildmane in Cenarion Hold.
  collect 10 Encrypted Twilight Text##20404 |q 8318 |goto Silithus 40.86,42.22 |tip {dropsfrom}Twilight Keeper Havunth, Twilight Avenger, Twilight Geolord
step
  talk Bor Wildmane##15306
  turnin Secret Communication##8318 |goto Silithus 48.57,37.78
step
  talk Bor Wildmane##15306
  accept Encrypted Twilight Texts##8319 |goto Silithus 48.57,37.78
step
  collect Encrypted Twilight Text##20404 |q 8319 |goto Silithus 40.86,42.22 |tip {dropsfrom}Twilight Keeper Havunth, Twilight Avenger, Twilight Geolord
step
  talk Bor Wildmane##15306
  turnin Encrypted Twilight Texts##8319 |goto Silithus 48.57,37.78
step
  talk Aurel Goldleaf##15282
  accept A Humble Offering##9248 |goto Silithus 51.96,38.16
step
  note Aurel Goldleaf at Cenarion Hold in Silithus wants you to bring her 1 Abyssal Scepter. You must also be Honored with the Cenarion Circle.
  kill Prince Skaldrenox##15203 |q 9248 |goto Silithus 25.56,34.04 |raid
  collect 1 Abyssal Scepter##20515 |q 9248 |goto Silithus 25.56,34.04
step
  talk Aurel Goldleaf##15282
  turnin A Humble Offering##9248 |goto Silithus 51.96,38.16
step
  talk Marshal Bluewall##17080
  accept Scouring the Desert##9419 |goto Silithus 33.29,51.06
step
  note Find and deliver Silithyst to the Silithyst Extractor, then speak with Marshal Bluewall at the Alliance encampment near Hive'Zora.
  get Scouring the Desert |q 9419
step
  talk Marshal Bluewall##17080
  turnin Scouring the Desert##9419 |goto Silithus 33.29,51.06
step
  kill Hive'Zora Wasp##11727 |goto Silithus 27.87,61.78 |tip Loot the quest item here — it starts the quest.
  accept Brann Bronzebeard's Lost Letter##8308 |goto Silithus 27.87,61.78
step
  note Take Brann Bronzebeard's Letter to Bronzebeard's Encampment in southern Silithus.
  talk Rutgar Glyphshaper##15170
  turnin Brann Bronzebeard's Lost Letter##8308 |goto Silithus 41.28,88.45
step
  talk Rutgar Glyphshaper##15170
  accept Glyph Chasing##8309 |goto Silithus 41.28,88.45
step
  note Rutgar Glyphshaper at Bronzebeard's Encampment in Silithus wants you to venture to Hive'Ashi, Hive'Zora, and Hive'Regal and recover Glyphed Rubbings from the Glyphed Crystals of each hive.
  collect Hive'Zora Rubbing##20454 |q 8309/2 |goto Silithus 37.27,62.5 |tip {dropsfrom}Hive'Zora Glyphed Crystal
  collect Hive'Ashi Rubbing##20455 |q 8309/1 |goto Silithus 50.87,26.76 |tip {dropsfrom}Hive'Ashi Glyphed Crystal
  collect Hive'Regal Rubbing##20456 |q 8309 |goto Kalimdor - the continent map 44.4,86.1 |tip {dropsfrom}Hive'Regal Glyphed Crystal
step
  talk Rutgar Glyphshaper##15170
  turnin Glyph Chasing##8309 |goto Silithus 41.28,88.45
step
  talk Frankal Stonebridge##15171
  accept Breaking the Code##8310 |goto Silithus 40.81,88.86
step
  note Frankal Stonebridge at Bronzebeard's Encampment in Silithus wants you to recover a Hive'Zora Silithid Brain, Hive'Ashi Silithid Brain, and a Hive'Regal Silithid Brain. Return to Frankal when you have completed this task.
  kill Hive'Regal Ambusher##11730 |q 8310/3 |goto Silithus 58.08,86.89 |elite
  collect Hive'Regal Silithid Brain##20459 |q 8310/3 |goto Silithus 58.08,86.89
  collect Hive'Ashi Silithid Brain##20457 |q 8310/1 |goto Silithus 61.73,52.51 |tip {dropsfrom}Hive'Ashi Drone, Hive'Ashi Stinger, Hive'Ashi Worker
  collect Hive'Zora Silithid Brain##20458 |q 8310 |goto Silithus 27.87,61.78 |tip {dropsfrom}Hive'Zora Wasp, Hive'Zora Waywatcher, Hive'Zora Tunneler
step
  talk Frankal Stonebridge##15171
  turnin Breaking the Code##8310 |goto Silithus 40.81,88.86
step
  talk Rutgar Glyphshaper##15170
  accept Unraveling the Mystery##8314 |goto Silithus 41.28,88.45
step
  note Rutgar Glyphshaper at Bronzebeard's Encampment wants you to deliver the Glyphed Crystal Prism to Geologist Larksbane at the Cenarion Hold in Silithus.
  talk Geologist Larksbane##15183
  turnin Unraveling the Mystery##8314 |goto Silithus 49.67,37.46
step
  talk Geologist Larksbane##15183
  accept The Calling##8315 |goto Silithus 49.67,37.46
step
  note Geologist Larksbane at Cenarion Hold in Silithus wants you to recover the Crystal Unlocking Mechanism from the Qiraji Emissary.
  kill Emissary Roman'khan##14862 |q 8315 |goto Silithus 48.77,58.14 |raid
  collect Crystal Unlocking Mechanism##20465 |q 8315 |goto Silithus 48.77,58.14
step
  talk Geologist Larksbane##15183
  turnin The Calling##8315 |goto Silithus 49.67,37.46
step
  only Warrior
  talk Geologist Larksbane##15183
  accept Armaments of War##8316 |goto Silithus 49.67,37.46
step
  only Warrior
  talk Geologist Larksbane##15183
  turnin Armaments of War##8316 |goto Silithus 49.67,37.46
step
  only Paladin
  talk Geologist Larksbane##15183
  accept Armaments of War##8376 |goto Silithus 49.67,37.46
step
  only Paladin
  talk Geologist Larksbane##15183
  turnin Armaments of War##8376 |goto Silithus 49.67,37.46
step
  only Hunter
  talk Geologist Larksbane##15183
  accept Armaments of War##8377 |goto Silithus 49.67,37.46
step
  only Hunter
  talk Geologist Larksbane##15183
  turnin Armaments of War##8377 |goto Silithus 49.67,37.46
step
  only Rogue
  talk Geologist Larksbane##15183
  accept Armaments of War##8378 |goto Silithus 49.67,37.46
step
  only Rogue
  talk Geologist Larksbane##15183
  turnin Armaments of War##8378 |goto Silithus 49.67,37.46
step
  only Priest
  talk Geologist Larksbane##15183
  accept Armaments of War##8379 |goto Silithus 49.67,37.46
step
  only Priest
  talk Geologist Larksbane##15183
  turnin Armaments of War##8379 |goto Silithus 49.67,37.46
step
  only not Warrior not Paladin not Hunter not Rogue not Priest not Shaman not Druid
  talk Geologist Larksbane##15183
  accept Armaments of War##8381 |goto Silithus 49.67,37.46
step
  only not Warrior not Paladin not Hunter not Rogue not Priest not Shaman not Druid
  talk Geologist Larksbane##15183
  turnin Armaments of War##8381 |goto Silithus 49.67,37.46
step
  only Druid
  talk Geologist Larksbane##15183
  accept Armaments of War##8382 |goto Silithus 49.67,37.46
step
  only Druid
  talk Geologist Larksbane##15183
  turnin Armaments of War##8382 |goto Silithus 49.67,37.46
step
  kill Ysondre##14887 |goto Duskwood 46.5,39.6 |raid |tip Loot the quest item here — it starts the quest.
  accept Shrouded in Nightmare##8446 |goto Duskwood 46.5,39.6
step
  note Find someone capable of deciphering the meaning behind the Nightmare Engulfed Object.
  talk Keeper Remulos##11832
  turnin Shrouded in Nightmare##8446 |goto Moonglade 36.18,41.79
step
  talk Keeper Remulos##11832
  accept Waking Legends##8447 |goto Moonglade 36.18,41.79
step
  note Wait for Keeper Remulos at the Moonglade to cleanse the Nightmare Engulfed Object.
  goto Moonglade 40,48.6 |tip Waking Legends.
step
  talk Keeper Remulos##11832
  turnin Waking Legends##8447 |goto Moonglade 36.18,41.79
step
  kill Ossirian the Unscarred##15339 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip Loot the quest item here — it starts the quest.
  accept The Fall of Ossirian##8791 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1
step
  note Deliver the Head of Ossirian the Unscarred to Commander Mar'alith at Cenarion Hold in Silithus.
  talk Commander Mar'alith##15181
  turnin The Fall of Ossirian##8791 |goto Silithus 49.2,34.18
step
  talk Windcaller Kaldon##15540
  accept Field Duty##8507 |goto Silithus 49.98,36.35
step
  note Report for duty at the Ironforge Brigade post near Hive'Zora. Prepare your Unsigned Field Duty Papers and obtain Signed Field Duty Papers from Captain Blackanvil and return to Windcaller Kaldon at Cenarion Hold in Silithus.
  collect Signed Field Duty Papers##20810 |q 8507 |goto Silithus 49.98,36.35
step
  talk Windcaller Kaldon##15540
  turnin Field Duty##8507 |goto Silithus 49.98,36.35
step
  talk Windcaller Kaldon##15540
  accept Cenarion Battlegear##8800 |goto Silithus 49.98,36.35
step
  note Talk to Vargus at Cenarion Hold in Silithus.
  talk Vargus##15176
  turnin Cenarion Battlegear##8800 |goto Silithus 51.23,38.86
step
  talk Vargus##15176
  accept Volunteer's Battlegear##8548 |goto Silithus 51.23,38.86
step
  note Bring 5 Cenarion Combat Badges, 3 Cenarion Logistics Badges and 7 Cenarion Tactical Badges to Vargus at Cenarion Hold in Silithus. You must also attain Friendly reputation with Cenarion Circle to be able to complete this quest.
  collect 5 Cenarion Combat Badge##20802 |q 8548/1
  collect 3 Cenarion Logistics Badge##20800 |q 8548/2
  collect 7 Cenarion Tactical Badge##20801 |q 8548
step
  talk Vargus##15176
  turnin Volunteer's Battlegear##8548 |goto Silithus 51.23,38.86
step
  talk Windcaller Kaldon##15540
  accept Allegiance to Cenarion Circle##9338 |goto Silithus 49.98,36.35
step
  collect Cenarion Combat Badge##20802 |q 9338/1
  collect Cenarion Logistics Badge##20800 |q 9338/2
  collect Cenarion Tactical Badge##20801 |q 9338
step
  talk Windcaller Kaldon##15540
  turnin Allegiance to Cenarion Circle##9338 |goto Silithus 49.98,36.35
step
  talk Baristolth of the Shifting Sands##15180
  accept What Tomorrow Brings##8286 |goto Silithus 49.45,36.45
step
  note Venture to the Caverns of Time in Tanaris and find Anachronos, Brood of Nozdormu.
  talk Anachronos##15192 |q 8286 |goto Tanaris 65.27,50.03
step
  talk Baristolth of the Shifting Sands##15180
  turnin What Tomorrow Brings##8286 |goto Silithus 49.45,36.45
step
  talk Baristolth of the Shifting Sands##15180
  accept Only One May Rise##8288 |goto Silithus 49.45,36.45
step
  note Return the Head of the Broodlord Lashlayer to Baristolth of the Shifting Sands at Cenarion Hold in Silithus.
  collect Head of the Broodlord Lashlayer##20383 |q 8288 |goto Blackwing Lair - Dungeon -1,-1 |raid |tip {dropsfrom}Broodlord Lashlayer
step
  talk Baristolth of the Shifting Sands##15180
  turnin Only One May Rise##8288 |goto Silithus 49.45,36.45
step
  talk Baristolth of the Shifting Sands##15180
  accept The Path of the Righteous##8301 |goto Silithus 49.45,36.45
step
  note Collect 200 Silithid Carapace Fragments and return to Baristolth.
  collect 200 Silithid Carapace Fragment##20384 |q 8301 |goto Silithus 27.87,61.78 |tip {dropsfrom}Hive'Zora Wasp, Hive'Ashi Stinger, Hive'Ashi Worker
step
  talk Baristolth of the Shifting Sands##15180
  turnin The Path of the Righteous##8301 |goto Silithus 49.45,36.45
step
  talk Baristolth of the Shifting Sands##15180
  accept Anachronos##8303 |goto Silithus 49.45,36.45
step
  note Seek out Anachronos at the Caverns of Time in Tanaris.
  talk Anachronos##15192
  turnin Anachronos##8303 |goto Tanaris 65.27,50.03
step
  talk Anachronos##15192
  accept Long Forgotten Memories##8305 |goto Tanaris 65.27,50.03
step
  note Locate the Crystalline Tear in Silithus and gaze into its depths.
  turnin Long Forgotten Memories##8305 |goto Silithus 28.68,89.14
step
  click Crystalline Tear##180633
  accept A Pawn on the Eternal Board##8519 |goto Silithus 28.68,89.14
step
  note Learn all that you can of the past, then speak with Anachronos at the Caverns of Time in Tanaris.
  goto Silithus 29.04,92.09 |tip The War of the Shifting Sands
step
  talk Anachronos##15192
  turnin A Pawn on the Eternal Board##8519 |goto Tanaris 65.27,50.03
step
  talk Anachronos##15192
  accept The Charge of the Dragonflights##8555 |goto Tanaris 65.27,50.03
step
  talk Anachronos##15192
  turnin The Charge of the Dragonflights##8555 |goto Tanaris 65.27,50.03
step
  talk Spirit of Azuregos##15481
  accept Azuregos's Magical Ledger##8575 |goto Azshara 52.98,81.73
step
  note Deliver Azuregos's Magical Ledger to Narain Soothfancy in Tanaris.
  talk Narain Soothfancy##11811
  turnin Azuregos's Magical Ledger##8575 |goto Tanaris 65.24,18.58
step
  talk Narain Soothfancy##11811
  accept Translating the Ledger##8576 |goto Tanaris 65.24,18.58
step
  talk Narain Soothfancy##11811
  turnin Translating the Ledger##8576 |goto Tanaris 65.24,18.58
step
  talk Narain Soothfancy##11811
  accept Stewvul, Ex-B.F.F.##8577 |goto Tanaris 65.24,18.58
step
  note Narain Soothfancy wants you to find his ex-best friend forever (BFF), Stewvul, and take back the scrying goggles that Stewvul stole from him.
  turnin Stewvul, Ex-B.F.F.##8577 |goto Silverpine Forest 46.19,86.68
step
  click Inconspicuous Crate##180642
  accept Scrying Goggles? No Problem!##8578 |goto Silverpine Forest 46.19,86.68
step
  note Find Narain's Scrying Goggles and return them to Narain Soothfancy in Tanaris.
  collect Narain's Scrying Goggles##20951 |q 8578 |goto Molten Core - Dungeon -1,-1 |elite |tip {dropsfrom}Flamewaker, Ragnaros, Magmadar
step
  talk Narain Soothfancy##11811
  turnin Scrying Goggles? No Problem!##8578 |goto Tanaris 65.24,18.58
step
  talk Vaelastrasz the Corrupt##13020
  accept Nefarius's Corruption##8730 |goto Blackwing Lair - Dungeon -1,-1
step
  note Slay Nefarian and recover the Red Scepter Shard. Return the Red Scepter Shard to Anachronos at the Caverns of Time in Tanaris. You have 5 hours to complete this task.
  collect Red Scepter Shard##21138 |q 8730 |goto Blackwing Lair - Dungeon -1,-1 |raid |tip {dropsfrom}Nefarian
step
  talk Anachronos##15192
  turnin Nefarius's Corruption##8730 |goto Tanaris 65.27,50.03
step
  talk Bor Wildmane##15306
  accept Abyssal Contacts##8361 |goto Silithus 48.57,37.78
step
  note Bor Wildmane at Cenarion Hold in Silithus wants you to destroy an Abyssal Templar and bring him an Abyssal Crest as proof of the deed.
  kill Crimson Templar##15209 |q 8361 |goto Silithus 38.29,46.46 |elite
  collect Abyssal Crest##20513 |q 8361 |goto Silithus 38.29,46.46
step
  talk Bor Wildmane##15306
  turnin Abyssal Contacts##8361 |goto Silithus 48.57,37.78
step
  talk Bor Wildmane##15306
  accept Abyssal Crests##8362 |goto Silithus 48.57,37.78
step
  kill Crimson Templar##15209 |q 8362 |goto Silithus 38.29,46.46 |elite
  collect Abyssal Crest##20513 |q 8362 |goto Silithus 38.29,46.46
step
  talk Bor Wildmane##15306
  turnin Abyssal Crests##8362 |goto Silithus 48.57,37.78
step
  talk Huum Wildmane##15270
  accept Twilight Geolords##8320 |goto Silithus 48.62,37.87
step
  note Kill 10 Twilight Geolords, then return to Huum Wildmane in Cenarion Hold.
  kill Twilight Geolord##11881 |q 8320 |goto Silithus 24.82,38.48
step
  talk Huum Wildmane##15270
  turnin Twilight Geolords##8320 |goto Silithus 48.62,37.87
step
  talk Huum Wildmane##15270
  accept Vyral the Vile##8321 |goto Silithus 48.62,37.87
step
  note Bring Vyral's Signet Ring to Huum Wildmane in Cenarion Hold.
  collect Vyral's Signet Ring##20466 |q 8321 |goto Silithus 72.39,15.58 |tip {dropsfrom}Vyral the Vile
step
  talk Huum Wildmane##15270
  turnin Vyral the Vile##8321 |goto Silithus 48.62,37.87
step
  talk Huum Wildmane##15270
  accept Aurel Goldleaf##8331 |goto Silithus 48.62,37.87
step
  note Speak with Aurel Goldleaf in Cenarion Hold.
  talk Aurel Goldleaf##15282
  turnin Aurel Goldleaf##8331 |goto Silithus 51.96,38.16
step
  talk Aurel Goldleaf##15282
  accept Dukes of the Council##8332 |goto Silithus 51.96,38.16
step
  note Bring 1 Large Brilliant Shard and 3 Abyssal Crests to Aurel Goldleaf in Cenarion Hold.
  kill Crimson Templar##15209 |q 8332/2 |goto Silithus 38.29,46.46 |elite
  collect 3 Abyssal Crest##20513 |q 8332/2 |goto Silithus 38.29,46.46
  collect 1 Large Brilliant Shard##14344 |q 8332 |tip Crafted or bought.
step
  talk Aurel Goldleaf##15282
  turnin Dukes of the Council##8332 |goto Silithus 51.96,38.16
step
  talk Bor Wildmane##15306
  accept Signet of the Dukes##8348 |goto Silithus 48.57,37.78
step
  note Bring the Abyssal Signet to Bor Wildmane in Cenarion Hold.
  kill The Duke of Cynders##15206 |q 8348 |goto Silithus 24.7,32.65 |elite
  collect Abyssal Signet##20514 |q 8348 |goto Silithus 24.7,32.65
step
  talk Bor Wildmane##15306
  turnin Signet of the Dukes##8348 |goto Silithus 48.57,37.78
step
  talk Bor Wildmane##15306
  accept Abyssal Signets##8363 |goto Silithus 48.57,37.78
step
  kill The Duke of Cynders##15206 |q 8363 |goto Silithus 24.7,32.65 |elite
  collect Abyssal Signet##20514 |q 8363 |goto Silithus 24.7,32.65
step
  talk Bor Wildmane##15306
  turnin Abyssal Signets##8363 |goto Silithus 48.57,37.78
step
  talk Huum Wildmane##15270
  accept Goldleaf's Discovery##8343 |goto Silithus 48.62,37.87
step
  note Speak with Aurel Goldleaf in Cenarion Hold.
  talk Aurel Goldleaf##15282
  turnin Goldleaf's Discovery##8343 |goto Silithus 51.96,38.16
step
  talk Aurel Goldleaf##15282
  accept Lords of the Council##8341 |goto Silithus 51.96,38.16
step
  note Bring 5 Large Brilliant Shards and 3 Abyssal Signets to Aurel Goldleaf in Cenarion Hold.
  kill The Duke of Cynders##15206 |q 8341/2 |goto Silithus 24.7,32.65 |elite
  collect 3 Abyssal Signet##20514 |q 8341/2 |goto Silithus 24.7,32.65
  collect 5 Large Brilliant Shard##14344 |q 8341 |tip Crafted or bought.
step
  talk Aurel Goldleaf##15282
  turnin Lords of the Council##8341 |goto Silithus 51.96,38.16
step
  talk Bor Wildmane##15306
  accept Scepter of the Council##8352 |goto Silithus 48.57,37.78
step
  note Bring an Abyssal Scepter to Bor Wildmane in Cenarion Hold.
  kill Prince Skaldrenox##15203 |q 8352 |goto Silithus 25.56,34.04 |raid
  collect Abyssal Scepter##20515 |q 8352 |goto Silithus 25.56,34.04
step
  talk Bor Wildmane##15306
  turnin Scepter of the Council##8352 |goto Silithus 48.57,37.78
step
  talk Bor Wildmane##15306
  accept Abyssal Scepters##8364 |goto Silithus 48.57,37.78
step
  kill Prince Skaldrenox##15203 |q 8364 |goto Silithus 25.56,34.04 |raid
  collect Abyssal Scepter##20515 |q 8364 |goto Silithus 25.56,34.04
step
  talk Bor Wildmane##15306
  turnin Abyssal Scepters##8364 |goto Silithus 48.57,37.78
step
  talk Aurel Goldleaf##15282
  accept Bor Wildmane##8349 |goto Silithus 51.96,38.16
step
  note Speak with Bor Wildmane in Cenarion Hold.
  talk Bor Wildmane##15306
  turnin Bor Wildmane##8349 |goto Silithus 48.57,37.78
step
  talk Aurel Goldleaf##15282
  accept Bor Wishes to Speak##8351 |goto Silithus 51.96,38.16
step
  note Speak with Bor Wildmane in Cenarion Hold.
  talk Bor Wildmane##15306
  turnin Bor Wishes to Speak##8351 |goto Silithus 48.57,37.78
step
  only Warrior
  talk Windcaller Yessendra##15498
  accept Signet of Unyielding Strength##8556 |goto Silithus 52.05,38.16
step
  only Warrior
  note Bring 1 Qiraji Magisterial Ring, 2 Lambent Idols, 5 Bronze Scarabs and 5 Ivory Scarabs to Windcaller Yessendra in Silithus. You must also attain Honored reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Magisterial Ring##20884 |q 8556 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}Ossirian the Unscarred, Moam, General Rajaxx
step
  only Warrior
  talk Windcaller Yessendra##15498
  turnin Signet of Unyielding Strength##8556 |goto Silithus 52.05,38.16
step
  only Priest
  talk Windcaller Yessendra##15498
  accept Ring of Infinite Wisdom##8697 |goto Silithus 52.05,38.16
step
  only Priest
  note Bring 1 Qiraji Ceremonial Ring, 2 Obsidian Idols, 5 Silver Scarabs and 5 Bone Scarabs to Windcaller Yessendra in Silithus. You must also attain Honored reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Ceremonial Ring##20888 |q 8697 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}Ossirian the Unscarred, Moam, General Rajaxx
step
  only Priest
  talk Windcaller Yessendra##15498
  turnin Ring of Infinite Wisdom##8697 |goto Silithus 52.05,38.16
step
  only Mage
  talk Windcaller Yessendra##15498
  accept Band of Vaulted Secrets##8699 |goto Silithus 52.05,38.16
step
  only Mage
  note Bring 1 Qiraji Magisterial Ring, 2 Azure Idols, 5 Gold Scarabs and 5 Clay Scarabs to Windcaller Yessendra in Silithus. You must also attain Honored reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Magisterial Ring##20884 |q 8699 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}Ossirian the Unscarred, Moam, General Rajaxx
step
  only Mage
  talk Windcaller Yessendra##15498
  turnin Band of Vaulted Secrets##8699 |goto Silithus 52.05,38.16
step
  only Druid
  talk Windcaller Yessendra##15498
  accept Band of Unending Life##8700 |goto Silithus 52.05,38.16
step
  only Druid
  note Bring 1 Qiraji Magisterial Ring, 2 Alabaster Idols, 5 Bronze Scarabs and 5 Ivory Scarabs to Windcaller Yessendra in Silithus. You must also attain Honored reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Magisterial Ring##20884 |q 8700 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}Ossirian the Unscarred, Moam, General Rajaxx
step
  only Druid
  talk Windcaller Yessendra##15498
  turnin Band of Unending Life##8700 |goto Silithus 52.05,38.16
step
  only Rogue
  talk Windcaller Yessendra##15498
  accept Band of Veiled Shadows##8701 |goto Silithus 52.05,38.16
step
  only Rogue
  note Bring 1 Qiraji Ceremonial Ring, 2 Onyx Idols, 5 Stone Scarabs and 5 Crystal Scarabs to Windcaller Yessendra in Silithus. You must also attain Honored reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Ceremonial Ring##20888 |q 8701 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}Ossirian the Unscarred, Moam, General Rajaxx
step
  only Rogue
  talk Windcaller Yessendra##15498
  turnin Band of Veiled Shadows##8701 |goto Silithus 52.05,38.16
step
  only Warlock
  talk Windcaller Yessendra##15498
  accept Ring of Unspoken Names##8702 |goto Silithus 52.05,38.16
step
  only Warlock
  note Bring 1 Qiraji Ceremonial Ring, 2 Jasper Idols, 5 Stone Scarabs and 5 Crystal Scarabs to Windcaller Yessendra in Silithus. You must also attain Honored reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Ceremonial Ring##20888 |q 8702 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}Ossirian the Unscarred, Moam, General Rajaxx
step
  only Warlock
  talk Windcaller Yessendra##15498
  turnin Ring of Unspoken Names##8702 |goto Silithus 52.05,38.16
step
  only Paladin
  talk Windcaller Yessendra##15498
  accept Ring of Eternal Justice##8703 |goto Silithus 52.05,38.16
step
  only Paladin
  note Bring 1 Qiraji Magisterial Ring, 2 Vermillion Idols, 5 Silver Scarabs and 5 Bone Scarabs to Windcaller Yessendra in Silithus. You must also attain Honored reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Magisterial Ring##20884 |q 8703 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}Ossirian the Unscarred, Moam, General Rajaxx
step
  only Paladin
  talk Windcaller Yessendra##15498
  turnin Ring of Eternal Justice##8703 |goto Silithus 52.05,38.16
step
  only Hunter
  talk Windcaller Yessendra##15498
  accept Signet of the Unseen Path##8704 |goto Silithus 52.05,38.16
step
  only Hunter
  note Bring 1 Qiraji Ceremonial Ring, 2 Amber Idols, 5 Gold Scarabs and 5 Clay Scarabs to Windcaller Yessendra in Silithus. You must also attain Honored reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Ceremonial Ring##20888 |q 8704 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}Ossirian the Unscarred, Moam, General Rajaxx
step
  only Hunter
  talk Windcaller Yessendra##15498
  turnin Signet of the Unseen Path##8704 |goto Silithus 52.05,38.16
step
  talk Vargus##15176
  accept Veteran's Battlegear##8572 |goto Silithus 51.23,38.86
step
  note Bring 7 Cenarion Combat Badges, 4 Cenarion Logistics Badges and 4 Cenarion Tactical Badges to Vargus at Cenarion Hold in Silithus. You must also attain Honored reputation with Cenarion Circle to be able to complete this quest.
  collect 7 Cenarion Combat Badge##20802 |q 8572/1
  collect 4 Cenarion Logistics Badge##20800 |q 8572/2
  collect 4 Cenarion Tactical Badge##20801 |q 8572
step
  talk Vargus##15176
  turnin Veteran's Battlegear##8572 |goto Silithus 51.23,38.86
step
  talk Vargus##15176
  accept Champion's Battlegear##8573 |goto Silithus 51.23,38.86
step
  note Bring 15 Cenarion Combat Badges, 20 Cenarion Logistics Badges, 20 Cenarion Tactical Badges and 1 Mark of Cenarius to Vargus at Cenarion Hold in Silithus. You must also attain Exalted reputation with Cenarion Circle to be able to complete this quest.
  collect 15 Cenarion Combat Badge##20802 |q 8573/1
  collect 20 Cenarion Logistics Badge##20800 |q 8573/2
  collect 20 Cenarion Tactical Badge##20801 |q 8573/3
  collect 1 Mark of Cenarius##21508 |q 8573
step
  talk Vargus##15176
  turnin Champion's Battlegear##8573 |goto Silithus 51.23,38.86
step
  talk Vargus##15176
  accept Stalwart's Battlegear##8574 |goto Silithus 51.23,38.86
step
  note Bring 15 Cenarion Combat Badges, 20 Cenarion Logistics Badges, 17 Cenarion Tactical Badges and 1 Mark of Remulos to Vargus at Cenarion Hold in Silithus. You must also attain Revered reputation with Cenarion Circle to be able to complete this quest.
  collect 15 Cenarion Combat Badge##20802 |q 8574/1
  collect 20 Cenarion Logistics Badge##20800 |q 8574/2
  collect 17 Cenarion Tactical Badge##20801 |q 8574/3
  collect 1 Mark of Remulos##21515 |q 8574
step
  talk Vargus##15176
  turnin Stalwart's Battlegear##8574 |goto Silithus 51.23,38.86
step
  only Warrior
  talk Warden Haro##15499
  accept Sickle of Unyielding Strength##8558 |goto Silithus 51.14,38.94
step
  only Warrior
  note Bring 1 Qiraji Spiked Hilt, 2 Alabaster Idols, 5 Crystal Scarabs and 5 Stone Scarabs to Warden Haro in Silithus. You must also attain Exalted reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Spiked Hilt##20886 |q 8558 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}Ossirian the Unscarred, Moam, Ayamiss the Hunter
step
  only Warrior
  talk Warden Haro##15499
  turnin Sickle of Unyielding Strength##8558 |goto Silithus 51.14,38.94
step
  only Priest
  talk Warden Haro##15499
  accept Gavel of Infinite Wisdom##8705 |goto Silithus 51.14,38.94
step
  only Priest
  note Bring 1 Qiraji Ornate Hilt, 2 Lambent Idols, 5 Bronze Scarabs and 5 Ivory Scarabs to Warden Haro in Silithus. You must also attain Exalted reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Ornate Hilt##20890 |q 8705 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}Ossirian the Unscarred, Moam, Ayamiss the Hunter
step
  only Priest
  talk Warden Haro##15499
  turnin Gavel of Infinite Wisdom##8705 |goto Silithus 51.14,38.94
step
  only Mage
  talk Warden Haro##15499
  accept Blade of Vaulted Secrets##8707 |goto Silithus 51.14,38.94
step
  only Mage
  note Bring 1 Qiraji Ornate Hilt, 2 Obsidian Idols, 5 Silver Scarabs and 5 Bone Scarabs to Warden Haro in Silithus. You must also attain Exalted reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Ornate Hilt##20890 |q 8707 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}Ossirian the Unscarred, Moam, Ayamiss the Hunter
step
  only Mage
  talk Warden Haro##15499
  turnin Blade of Vaulted Secrets##8707 |goto Silithus 51.14,38.94
step
  only Druid
  talk Warden Haro##15499
  accept Mace of Unending Life##8708 |goto Silithus 51.14,38.94
step
  only Druid
  note Bring 1 Qiraji Ornate Hilt, 2 Jasper Idols, 5 Crystal Scarabs and 5 Stone Scarabs to Warden Haro in Silithus. You must also attain Exalted reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Ornate Hilt##20890 |q 8708 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}Ossirian the Unscarred, Moam, Ayamiss the Hunter
step
  only Druid
  talk Warden Haro##15499
  turnin Mace of Unending Life##8708 |goto Silithus 51.14,38.94
step
  only Rogue
  talk Warden Haro##15499
  accept Dagger of Veiled Shadows##8709 |goto Silithus 51.14,38.94
step
  only Rogue
  note Bring 1 Qiraji Spiked Hilt, 2 Vermillion Idols, 5 Gold Scarabs and 5 Clay Scarabs to Warden Haro in Silithus. You must also attain Exalted reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Spiked Hilt##20886 |q 8709 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}Ossirian the Unscarred, Moam, Ayamiss the Hunter
step
  only Rogue
  talk Warden Haro##15499
  turnin Dagger of Veiled Shadows##8709 |goto Silithus 51.14,38.94
step
  only Warlock
  talk Warden Haro##15499
  accept Kris of Unspoken Names##8710 |goto Silithus 51.14,38.94
step
  only Warlock
  note Bring 1 Qiraji Ornate Hilt, 2 Onyx Idols, 5 Gold Scarabs and 5 Clay Scarabs to Warden Haro in Silithus. You must also attain Exalted reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Ornate Hilt##20890 |q 8710 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}Ossirian the Unscarred, Moam, Ayamiss the Hunter
step
  only Warlock
  talk Warden Haro##15499
  turnin Kris of Unspoken Names##8710 |goto Silithus 51.14,38.94
step
  only Paladin
  talk Warden Haro##15499
  accept Blade of Eternal Justice##8711 |goto Silithus 51.14,38.94
step
  only Paladin
  note Bring 1 Qiraji Spiked Hilt, 2 Amber Idols, 5 Bronze Scarabs and 5 Ivory Scarabs to Warden Haro in Silithus. You must also attain Exalted reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Spiked Hilt##20886 |q 8711 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}Ossirian the Unscarred, Moam, Ayamiss the Hunter
step
  only Paladin
  talk Warden Haro##15499
  turnin Blade of Eternal Justice##8711 |goto Silithus 51.14,38.94
step
  only Hunter
  talk Warden Haro##15499
  accept Scythe of the Unseen Path##8712 |goto Silithus 51.14,38.94
step
  only Hunter
  note Bring 1 Qiraji Spiked Hilt, 2 Azure Idols, 5 Silver Scarabs and 5 Bone Scarabs to Warden Haro in Silithus. You must also attain Exalted reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Spiked Hilt##20886 |q 8712 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}Ossirian the Unscarred, Moam, Ayamiss the Hunter
step
  only Hunter
  talk Warden Haro##15499
  turnin Scythe of the Unseen Path##8712 |goto Silithus 51.14,38.94
step
  talk Dirk Thunderwood##16091
  accept The Perfect Poison##9023 |goto Silithus 52.13,39.14
step
  note Dirk Thunderwood at Cenarion Hold wants you to bring him Venoxis's Venom Sac and Kurinnaxx's Venom Sac.
  collect Venoxis's Venom Sac##22216 |q 9023 |goto Zul'Gurub - Dungeon -1,-1 |raid |tip {dropsfrom}High Priest Venoxis
step
  talk Dirk Thunderwood##16091
  turnin The Perfect Poison##9023 |goto Silithus 52.13,39.14
step
  only Warrior
  talk Keyl Swiftclaw##15500
  accept Drape of Unyielding Strength##8557 |goto Silithus 51.76,39.54
step
  only Warrior
  note Bring 1 Qiraji Martial Drape, 2 Onyx Idols, 5 Silver Scarabs and 5 Bone Scarabs to Keyl Swiftclaw in Silithus. You must also obtain Revered reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Martial Drape##20885 |q 8557 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}General Rajaxx, Kurinnaxx, Ayamiss the Hunter
step
  only Warrior
  talk Keyl Swiftclaw##15500
  turnin Drape of Unyielding Strength##8557 |goto Silithus 51.76,39.54
step
  only Priest
  talk Keyl Swiftclaw##15500
  accept Shroud of Infinite Wisdom##8689 |goto Silithus 51.76,39.54
step
  only Priest
  note Bring 1 Qiraji Martial Drape, 2 Jasper Idols, 5 Gold Scarabs and 5 Clay Scarabs to Keyl Swiftclaw in Silithus. You must also obtain Revered reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Martial Drape##20885 |q 8689 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}General Rajaxx, Kurinnaxx, Ayamiss the Hunter
step
  only Priest
  talk Keyl Swiftclaw##15500
  turnin Shroud of Infinite Wisdom##8689 |goto Silithus 51.76,39.54
step
  only Mage
  talk Keyl Swiftclaw##15500
  accept Drape of Vaulted Secrets##8691 |goto Silithus 51.76,39.54
step
  only Mage
  note Bring 1 Qiraji Martial Drape, 2 Alabaster Idols, 5 Stone Scarabs and 5 Crystal Scarabs to Keyl Swiftclaw in Silithus. You must also obtain Revered reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Martial Drape##20885 |q 8691 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}General Rajaxx, Kurinnaxx, Ayamiss the Hunter
step
  only Mage
  talk Keyl Swiftclaw##15500
  turnin Drape of Vaulted Secrets##8691 |goto Silithus 51.76,39.54
step
  only Druid
  talk Keyl Swiftclaw##15500
  accept Cloak of Unending Life##8692 |goto Silithus 51.76,39.54
step
  only Druid
  note Bring 1 Qiraji Regal Drape, 2 Vermillion Idols, 5 Silver Scarabs and 5 Bone Scarabs to Keyl Swiftclaw in Silithus. You must also obtain Revered reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Regal Drape##20889 |q 8692 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}General Rajaxx, Kurinnaxx, Ayamiss the Hunter
step
  only Druid
  talk Keyl Swiftclaw##15500
  turnin Cloak of Unending Life##8692 |goto Silithus 51.76,39.54
step
  only Rogue
  talk Keyl Swiftclaw##15500
  accept Cloak of Veiled Shadows##8693 |goto Silithus 51.76,39.54
step
  only Rogue
  note Bring 1 Qiraji Martial Drape, 2 Azure Idols, 5 Bronze Scarabs and 5 Ivory Scarabs to Keyl Swiftclaw in Silithus. You must also obtain Revered reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Martial Drape##20885 |q 8693 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}General Rajaxx, Kurinnaxx, Ayamiss the Hunter
step
  only Rogue
  talk Keyl Swiftclaw##15500
  turnin Cloak of Veiled Shadows##8693 |goto Silithus 51.76,39.54
step
  only Warlock
  talk Keyl Swiftclaw##15500
  accept Shroud of Unspoken Names##8694 |goto Silithus 51.76,39.54
step
  only Warlock
  note Bring 1 Qiraji Regal Drape, 2 Amber Idols, 5 Ivory Scarabs and 5 Bronze Scarabs to Keyl Swiftclaw in Silithus. You must also obtain Revered reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Regal Drape##20889 |q 8694 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}General Rajaxx, Kurinnaxx, Ayamiss the Hunter
step
  only Warlock
  talk Keyl Swiftclaw##15500
  turnin Shroud of Unspoken Names##8694 |goto Silithus 51.76,39.54
step
  only Paladin
  talk Keyl Swiftclaw##15500
  accept Cape of Eternal Justice##8695 |goto Silithus 51.76,39.54
step
  only Paladin
  note Bring 1 Qiraji Regal Drape, 2 Obsidian Idols, 5 Gold Scarabs and 5 Clay Scarabs to Keyl Swiftclaw in Silithus. You must also obtain Revered reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Regal Drape##20889 |q 8695 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}General Rajaxx, Kurinnaxx, Ayamiss the Hunter
step
  only Paladin
  talk Keyl Swiftclaw##15500
  turnin Cape of Eternal Justice##8695 |goto Silithus 51.76,39.54
step
  only Hunter
  talk Keyl Swiftclaw##15500
  accept Cloak of the Unseen Path##8696 |goto Silithus 51.76,39.54
step
  only Hunter
  note Bring 1 Qiraji Regal Drape, 2 Lambent Idols, 5 Stone Scarabs and 5 Crystal Scarabs to Keyl Swiftclaw in Silithus. You must also obtain Revered reputation with Cenarion Circle to complete this quest.
  collect 1 Qiraji Regal Drape##20889 |q 8696 |goto Ruins of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}General Rajaxx, Kurinnaxx, Ayamiss the Hunter
step
  only Hunter
  talk Keyl Swiftclaw##15500
  turnin Cloak of the Unseen Path##8696 |goto Silithus 51.76,39.54
step
  talk Narain Soothfancy##11811
  accept Never Ask Me About My Business##8584 |goto Tanaris 65.24,18.58
step
  note Narain Soothfancy in Tanaris wants you to speak with Dirge Quikcleave in Gadgetzan.
  talk Dirge Quikcleave##8125
  turnin Never Ask Me About My Business##8584 |goto Tanaris 52.63,28.11
step
  talk Dirge Quikcleave##8125
  accept The Isle of Dread!##8585 |goto Tanaris 52.63,28.11
step
  note Recover Lakmaeran's Carcass and 20 Chimaerok Tenderloins for Dirge Quikcleave in Tanaris.
  kill Lord Lakmaeran##12803 |q 8585/1 |goto Feralas 29.34,72.63 |elite
  collect Lakmaeran's Carcass##21027 |q 8585/1 |goto Feralas 29.34,72.63
  kill Chimaerok##12800 |q 8585 |goto Feralas 29.82,80.93 |elite
  collect 20 Chimaerok Tenderloin##21024 |q 8585 |goto Feralas 29.82,80.93
step
  talk Dirge Quikcleave##8125
  turnin The Isle of Dread!##8585 |goto Tanaris 52.63,28.11
step
  talk Dirge Quikcleave##8125
  accept Dirge's Kickin' Chimaerok Chops##8586 |goto Tanaris 52.63,28.11
step
  note Dirge Quikcleave in Gadgetzan wants you to bring him 20 Goblin Rocket Fuel and 20 Deeprock Salt.
  collect 20 Goblin Rocket Fuel##9061 |q 8586/1 |goto Silithus 62.65,52.84 |tip {dropsfrom}Tortured Druid, Hive'Ashi Drone
  collect 20 Deeprock Salt##8150 |q 8586 |goto Badlands 40.51,78.29 |tip {dropsfrom}Rock Elemental, Stone Golem, Lesser Rock Elemental
step
  talk Dirge Quikcleave##8125
  turnin Dirge's Kickin' Chimaerok Chops##8586 |goto Tanaris 52.63,28.11
step
  talk Dirge Quikcleave##8125
  accept Return to Narain##8587 |goto Tanaris 52.63,28.11
step
  note Deliver the 500 Pound Chicken to Narain Soothfancy in Tanaris.
  talk Narain Soothfancy##11811
  turnin Return to Narain##8587 |goto Tanaris 65.24,18.58
step
  talk Narain Soothfancy##11811
  accept Draconic for Dummies##8597 |goto Tanaris 65.24,18.58
step
  note Find Narain Soothfancy's book, buried on an island in the South Seas.
  turnin Draconic for Dummies##8597 |goto Azeroth - the world map 29.99,89.15
step
  click Freshly Dug Dirt##180652
  accept rAnS0m##8598 |goto Azeroth - the world map 29.99,89.15
step
  note Return the Ransom Letter to Narain Soothfancy in Tanaris.
  talk Narain Soothfancy##11811
  turnin rAnS0m##8598 |goto Tanaris 65.24,18.58
step
  talk Narain Soothfancy##11811
  accept Decoy!##8606 |goto Tanaris 65.24,18.58
step
  note Narain Soothfancy in Tanaris wants you to travel to Winterspring and place the Bag of Gold at the drop off point documented by the booknappers.
  kill Number Two##15554 |q 8606 |goto Winterspring 67.2,72.6 |elite
step
  talk Narain Soothfancy##11811
  turnin Decoy!##8606 |goto Tanaris 65.24,18.58
step
  talk Narain Soothfancy##11811
  accept The Only Prescription##8620 |goto Tanaris 65.24,18.58
step
  note Recover the 8 lost chapters of Draconic for Dummies and combine them with the Magical Book Binding and return the completed book of Draconic for Dummies: Volume II to Narain Soothfancy in Tanaris.
  collect Draconic For Dummies: Volume II##21111 |q 8620 |goto Tanaris 65.24,18.58
step
  talk Narain Soothfancy##11811
  turnin The Only Prescription##8620 |goto Tanaris 65.24,18.58
step
  talk Narain Soothfancy##11811
  accept The Good News and The Bad News##8728 |goto Tanaris 65.24,18.58
step
  note Narain Soothfancy in Tanaris wants you to bring him 20 Arcanite Bars, 10 Elementium Ore, 10 Azerothian Diamonds, and 10 Blue Sapphires.
  collect 20 Arcanite Bar##12360 |q 8728/1 |tip Crafted or bought.
  collect 10 Elementium Ore##18562 |q 8728/2 |goto Blackwing Lair - Dungeon -1,-1 |elite |tip {dropsfrom}Blackwing Technician
  collect 10 Azerothian Diamond##12800 |q 8728/3 |goto Burning Steppes 64.33,43.33 |tip {dropsfrom}Small Thorium Vein, Rich Thorium Vein
  collect 10 Blue Sapphire##12361 |q 8728 |goto Western Plaguelands 47.11,50.51 |tip {dropsfrom}Skeletal Terror, Scarlet Worker, Blighted Zombie
step
  talk Narain Soothfancy##11811
  turnin The Good News and The Bad News##8728 |goto Tanaris 65.24,18.58
step
  talk Narain Soothfancy##11811
  accept The Wrath of Neptulon##8729 |goto Tanaris 65.24,18.58
step
  note Use the Arcanite Buoy at the Swirling Maelstrom at the Bay of Storms in Azshara.
  collect Blue Scepter Shard##21137 |q 8729 |goto Tanaris 65.24,18.58 |raid |tip {dropsfrom}Maws
step
  talk Anachronos##15192
  turnin The Wrath of Neptulon##8729 |goto Tanaris 65.27,50.03
step
  talk Kandrostrasz##15503
  accept Mortal Champions##8579 |goto Temple of Ahn'Qiraj - Dungeon -1,-1
step
  collect Qiraji Lord's Insignia##21229 |q 8579 |goto Temple of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}The Prophet Skeram, Emperor Vek'nilash, Emperor Vek'lor
step
  talk Kandrostrasz##15503
  turnin Mortal Champions##8579 |goto Temple of Ahn'Qiraj - Dungeon -1,-1
step
  talk Kandrostrasz##15503
  accept Mortal Champions##8595 |goto Temple of Ahn'Qiraj - Dungeon -1,-1
step
  collect Qiraji Lord's Insignia##21229 |q 8595 |goto Temple of Ahn'Qiraj - Dungeon -1,-1 |raid |tip {dropsfrom}The Prophet Skeram, Emperor Vek'nilash, Emperor Vek'lor
step
  talk Kandrostrasz##15503
  turnin Mortal Champions##8595 |goto Temple of Ahn'Qiraj - Dungeon -1,-1
step
  kill C'Thun##15727 |goto Temple of Ahn'Qiraj - Dungeon -1,-1 |raid |tip Loot the quest item here — it starts the quest.
  accept C'Thun's Legacy##8801 |goto Temple of Ahn'Qiraj - Dungeon -1,-1
step
  note Take the Eye of C'Thun to Caelastrasz in the Temple of Ahn'Qiraj.
  talk Caelestrasz##15379
  turnin C'Thun's Legacy##8801 |goto Temple of Ahn'Qiraj - Dungeon -1,-1
step
  talk Caelestrasz##15379
  accept The Savior of Kalimdor##8802 |goto Temple of Ahn'Qiraj - Dungeon -1,-1
step
  note Take the Eye of C'Thun to Anachronos at the Caverns of Time.
  talk Anachronos##15192
  turnin The Savior of Kalimdor##8802 |goto Tanaris 65.27,50.03
step
  talk Malfurion Stormrage##15362
  accept Eranikus, Tyrant of the Dream##8733 |goto The Temple of Atal'Hakkar - Dungeon -1,-1
step
  note Travel to the continent of Teldrassil and find Malfurion's agent somewhere outside the walls of Darnassus.
  talk Forest Wisp##15624
  turnin Eranikus, Tyrant of the Dream##8733 |goto Teldrassil 37.55,47.92
step
  talk Forest Wisp##15624
  accept Tyrande and Remulos##8734 |goto Teldrassil 37.55,47.92
step
  note Travel to the Moonglade and speak to Keeper Remulos.
  talk Keeper Remulos##11832
  turnin Tyrande and Remulos##8734 |goto Moonglade 36.18,41.79
step
  talk Keeper Remulos##11832
  accept The Nightmare's Corruption##8735 |goto Moonglade 36.18,41.79
step
  note Travel to the four Emerald Dream portals in Azeroth and collect a Fragment of the Nightmare's Corruption from each. Return to Keeper Remulos in the Moonglade when you have completed this task.
  kill Emeraldon Tree Warder##12475 |q 8735/1 |goto Ashenvale 92.83,39.48 |elite
  collect Fragment of the Nightmare's Corruption##21147 |q 8735/1 |goto Ashenvale 92.83,39.48
  kill Twilight Corrupter##15625 |q 8735/2 |goto Duskwood 48.6,40 |raid
  collect Fragment of the Nightmare's Corruption##21149 |q 8735/2 |goto Duskwood 48.6,40
  kill Jademir Tree Warder##5319 |q 8735/3 |goto Feralas 50.65,10.6 |elite
  collect Fragment of the Nightmare's Corruption##21148 |q 8735/3 |goto Feralas 50.65,10.6
  kill Verdantine Tree Warder##12479 |q 8735 |goto The Hinterlands 65.36,24.9 |elite
  collect Fragment of the Nightmare's Corruption##21146 |q 8735 |goto The Hinterlands 65.36,24.9
step
  talk Keeper Remulos##11832
  turnin The Nightmare's Corruption##8735 |goto Moonglade 36.18,41.79
step
  talk Keeper Remulos##11832
  accept The Nightmare Manifests##8736 |goto Moonglade 36.18,41.79
step
  note Defend Nighthaven from Eranikus. Do not let Keeper Remulos perish. Do not slay Eranikus. Defend yourself. Await Tyrande.
  goto Moonglade 51.8,36.4 |tip The Redemption of Eranikus
step
  talk Keeper Remulos##11832
  turnin The Nightmare Manifests##8736 |goto Moonglade 36.18,41.79
step
  talk Keeper Remulos##11832
  accept The Champion Returns##8741 |goto Moonglade 36.18,41.79
step
  note Take the Green Scepter Shard to Anachronos at the Caverns of Time in Tanaris.
  talk Anachronos##15192
  turnin The Champion Returns##8741 |goto Tanaris 65.27,50.03
step
  talk Anachronos##15192
  accept The Might of Kalimdor##8742 |goto Tanaris 65.27,50.03
step
  talk Anachronos##15192
  turnin The Might of Kalimdor##8742 |goto Tanaris 65.27,50.03
step
  click The Scarab Gong##180717
  accept Bang a Gong!##8743 |goto Silithus 25.72,90.86
step
  collect The Scepter of the Shifting Sands##21175 |q 8743 |goto Silithus 25.72,90.86 |tip Crafted or bought.
step
  turnin Bang a Gong!##8743 |goto Silithus 25.72,90.86
]])
