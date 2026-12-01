-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Leveling/Horde/Desolace (40-45)", {
	faction = "Horde",
	author = "Lodestar Generator",
	next = "Leveling/Horde/Tanaris (43-48)",
	rev = "6b966d59",
}, [[
step
  ding 36
step
  only completed(1262)
  talk Zor Lonetree##4047
  accept Service to the Horde##7541 |goto Orgrimmar 38.93,38.4
step
  only completed(1375) level>=42
  talk Warug##5398
  accept Khan Hratha##1381 |goto Desolace 74.97,68.16
step
  only level>=42
  talk Umarak##253066
  accept Khan Hratha##96222 |goto Desolace 43.47,78.94
step
  only completed(1375) haveq(1381)
  note Maintain your Magram reputation, and bring the Maraudine Key Fragment to Warug in the Magram Village in Desolace.
  kill Khan Hratha##5402 |q 1381 |goto Desolace 29.55,52 |elite
  collect Maraudine Key Fragment##6077 |q 1381 |goto Desolace 29.55,52
step
  only haveq(96222)
  note Bring the Maraudine Key Fragment to Umarak in the Desolace.
  kill Khan Hratha##5402 |q 96222 |goto Desolace 29.55,52 |elite
  collect Maraudine Key Fragment##6077 |q 96222 |goto Desolace 29.55,52
step
  only haveq(96222)
  talk Umarak##253066
  turnin Khan Hratha##96222 |goto Desolace 43.47,78.94
step
  only completed(1375) haveq(1381)
  talk Warug##5398
  turnin Khan Hratha##1381 |goto Desolace 74.97,68.16
step
  only completed(93224,93225) not completed(93226) not completed(93227) not completed(94873) not haveq(93226) not haveq(93227) not haveq(94873)
  talk Gurda Wildmane##5412
  accept Buying Friendship: Magram##94872 |goto Desolace 56.29,59.68
step
  only completed(93224,93225) not completed(93226) not completed(93227) not completed(94873) not haveq(93226) not haveq(93227) not haveq(94873)
  note Bring the Totem Tote to the Magram Quartermaster at Magram Village in the Desolace to significantly increase your reputation with that clan. You must be of at least Neutral standing with the Magram Clan Centaur.
  talk Gorhak##253139
  turnin Buying Friendship: Magram##94872 |goto Desolace 66.25,79.42
step
  only hasitem(260347)
  use Tattered Journal##260347 |tip It starts the quest.
  accept Tattered Journal##93644
step
  only haveq(93644)
  note The text suggests the author of this journal may be somewhere in Shen'dralas.
  collect Tattered Journal##260347 |q 93644 |goto Desolace 63.87,90.46 |tip {dropsfrom}Outcast Necromancer, Magram Necromancer
step
  only completed(1262)
  talk Zor Lonetree##4047
  turnin Service to the Horde##7541 |goto Orgrimmar 38.93,38.4 |tip {turninat}Orgrimmar
step
  only Warlock not completed(4487) not completed(4488) not completed(4489) not haveq(4487) not haveq(4488) not haveq(4489) level>=40
  talk Zevrost##3326
  accept Summon Felsteed##3631 |goto Orgrimmar 48.47,45.43
step
  only level>=42
  talk Dran Droffers##6986
  accept Ripple Recovery##649 |goto Orgrimmar 59.49,36.57
step
  only haveq(649)
  note Talk to Malton Droffers in Orgrimmar.
  talk Malton Droffers##6987
  turnin Ripple Recovery##649 |goto Orgrimmar 59.65,36.94 |tip {turninat}Orgrimmar
step
  only Orc not completed(97018) not completed(97074) not completed(97170) not completed(97188) not completed(97200) not completed(97203) not completed(97204) not completed(97205) not haveq(97018) not haveq(97074) not haveq(97170) not haveq(97188) not haveq(97200) not haveq(97203) not haveq(97204) not haveq(97205) level>=40
  talk Kildar##4752
  accept Learning to Ride##97194 |goto Orgrimmar 69.41,13.1
step
  only Orc not completed(97018) not completed(97074) not completed(97170) not completed(97188) not completed(97200) not completed(97203) not completed(97204) not completed(97205) not haveq(97018) not haveq(97074) not haveq(97170) not haveq(97188) not haveq(97200) not haveq(97203) not haveq(97204) not haveq(97205) haveq(97194)
  note Learn the Apprentice Riding skill from Kildar.
  talk Kildar##4752 |q 97194 |goto Orgrimmar 69.41,13.1
step
  only Orc not completed(97018) not completed(97074) not completed(97170) not completed(97188) not completed(97200) not completed(97203) not completed(97204) not completed(97205) not haveq(97018) not haveq(97074) not haveq(97170) not haveq(97188) not haveq(97200) not haveq(97203) not haveq(97204) not haveq(97205) haveq(97194)
  talk Ogunaro Wolfrunner##3362
  turnin Learning to Ride##97194 |goto Orgrimmar 69.38,12.24 |tip {turninat}Orgrimmar
step
  only Orc not completed(95511) not completed(96982) not completed(96989) not completed(96996) not completed(96997) not completed(97017) not completed(97045) not completed(97046) not completed(97171) not completed(97446) not completed(98166) not completed(99326) not haveq(95511) not haveq(96982) not haveq(96989) not haveq(96996) not haveq(96997) not haveq(97017) not haveq(97045) not haveq(97046) not haveq(97171) not haveq(97446) not haveq(98166) not haveq(99326) level>=40
  talk Ogunaro Wolfrunner##3362
  accept Your First Riding Wolf##96994 |goto Orgrimmar 69.38,12.24
step
  only Orc not completed(95511) not completed(96982) not completed(96989) not completed(96996) not completed(96997) not completed(97017) not completed(97045) not completed(97046) not completed(97171) not completed(97446) not completed(98166) not completed(99326) not haveq(95511) not haveq(96982) not haveq(96989) not haveq(96996) not haveq(96997) not haveq(97017) not haveq(97045) not haveq(97046) not haveq(97171) not haveq(97446) not haveq(98166) not haveq(99326) haveq(96994)
  note Inspect the riding wolves to choose your first mount.
  kill Timber Riding Wolf##267301 |q 96994/3 |goto Orgrimmar 69.54,12.61
  kill Brown Riding Wolf##267299 |q 96994/1 |goto Orgrimmar 69.65,12.39
  kill Dire Riding Wolf##267300 |q 96994/2 |goto Orgrimmar 69.61,12.13
  kill Black Riding Wolf##267302 |q 96994 |goto Orgrimmar 69.48,11.91
step
  only Orc not completed(95511) not completed(96982) not completed(96989) not completed(96996) not completed(96997) not completed(97017) not completed(97045) not completed(97046) not completed(97171) not completed(97446) not completed(98166) not completed(99326) not haveq(95511) not haveq(96982) not haveq(96989) not haveq(96996) not haveq(96997) not haveq(97017) not haveq(97045) not haveq(97046) not haveq(97171) not haveq(97446) not haveq(98166) not haveq(99326) haveq(96994)
  talk Ogunaro Wolfrunner##3362
  turnin Your First Riding Wolf##96994 |goto Orgrimmar 69.38,12.24 |tip {turninat}Orgrimmar
step
  only haveq(1188)
  note Bring the Seaforium Booster to Shreev in Gadgetzan.
  talk Shreev##4708
  turnin Safety First##1188 |goto Tanaris 50.96,27.24 |tip {turninat}Tanaris
step
  only Warlock not completed(4487) not completed(4488) not completed(4489) not haveq(4487) not haveq(4488) not haveq(4489) haveq(3631)
  note Speak to Strahad Farsan in the Barrens.
  talk Strahad Farsan##6251
  turnin Summon Felsteed##3631 |goto The Barrens 62.63,35.5 |tip {turninat}The Barrens
step
  only Troll not completed(95511) not completed(96982) not completed(96994) not completed(96996) not completed(96997) not completed(97017) not completed(97045) not completed(97046) not completed(97171) not completed(97446) not completed(98166) not completed(99326) not haveq(95511) not haveq(96982) not haveq(96994) not haveq(96996) not haveq(96997) not haveq(97017) not haveq(97045) not haveq(97046) not haveq(97171) not haveq(97446) not haveq(98166) not haveq(99326) level>=40
  talk Zjolnir##7952
  accept Your First Riding Raptor##96989 |goto Durotar 55.23,75.65
step
  only Troll not completed(95511) not completed(96982) not completed(96994) not completed(96996) not completed(96997) not completed(97017) not completed(97045) not completed(97046) not completed(97171) not completed(97446) not completed(98166) not completed(99326) not haveq(95511) not haveq(96982) not haveq(96994) not haveq(96996) not haveq(96997) not haveq(97017) not haveq(97045) not haveq(97046) not haveq(97171) not haveq(97446) not haveq(98166) not haveq(99326) haveq(96989)
  note Inspect the riding raptors to choose your first mount.
  talk Emerald Riding Raptor##267291 |q 96989/1 |goto Durotar 55.17,75.64
  talk Turquoise Riding Raptor##267297 |q 96989/2 |goto Durotar 55.16,75.35
  talk Violet Riding Raptor##267298 |q 96989 |goto Durotar 55.14,75.71
step
  only Troll not completed(95511) not completed(96982) not completed(96994) not completed(96996) not completed(96997) not completed(97017) not completed(97045) not completed(97046) not completed(97171) not completed(97446) not completed(98166) not completed(99326) not haveq(95511) not haveq(96982) not haveq(96994) not haveq(96996) not haveq(96997) not haveq(97017) not haveq(97045) not haveq(97046) not haveq(97171) not haveq(97446) not haveq(98166) not haveq(99326) haveq(96989)
  talk Zjolnir##7952
  turnin Your First Riding Raptor##96989 |goto Durotar 55.23,75.65 |tip {turninat}Durotar
step
  only Troll not completed(97018) not completed(97074) not completed(97170) not completed(97188) not completed(97194) not completed(97203) not completed(97204) not completed(97205) not haveq(97018) not haveq(97074) not haveq(97170) not haveq(97188) not haveq(97194) not haveq(97203) not haveq(97204) not haveq(97205) level>=40
  talk Xar'Ti##7953
  accept Learning to Ride##97200 |goto Durotar 55.28,75.49
step
  only Troll not completed(97018) not completed(97074) not completed(97170) not completed(97188) not completed(97194) not completed(97203) not completed(97204) not completed(97205) not haveq(97018) not haveq(97074) not haveq(97170) not haveq(97188) not haveq(97194) not haveq(97203) not haveq(97204) not haveq(97205) haveq(97200)
  note Learn the Apprentice Riding skill from Xar'ti.
  talk Xar'Ti##7953 |q 97200 |goto Durotar 55.28,75.49
step
  only Troll not completed(97018) not completed(97074) not completed(97170) not completed(97188) not completed(97194) not completed(97203) not completed(97204) not completed(97205) not haveq(97018) not haveq(97074) not haveq(97170) not haveq(97188) not haveq(97194) not haveq(97203) not haveq(97204) not haveq(97205) haveq(97200)
  talk Zjolnir##7952
  turnin Learning to Ride##97200 |goto Durotar 55.23,75.65 |tip {turninat}Durotar
step
  only completed(2935) level>=40
  talk Master Gadrin##3188
  accept The Spider God##2936 |goto Durotar 55.95,74.72
step
  only haveq(93644)
  talk Mordent Evenshade##253471
  turnin Tattered Journal##93644 |goto Shen'dralas 35.17,46.61 |tip {turninat}Shen'dralas
step
  click Shen'dralar Pylon##577959
  accept Strange Pylons##92914 |goto Shen'dralas 43.71,34.42
step
  only completed(93066)
  talk Hagiak##253851
  accept Long-Term Solutions##93072 |goto Shen'dralas 59.27,53.93
step
  only completed(93066)
  talk Hagiak##253851
  accept Threat of Starvation##93129 |goto Shen'dralas 59.27,53.93
step
  only completed(93066)
  note Maintain your reputation with the Magram clan and slay 2 Outcast Scouts, 6 Outcast Marauders, and 8 Outcast Necromancers then return to Hagiak at the Magram Front.
  kill Outcast Marauder##254284 |q 93072/2 |goto Shen'dralas 38.41,66.08
  kill Outcast Scout##254283 |q 93072/1 |goto Shen'dralas 37.43,65.36
  kill Outcast Necromancer##11559 |q 93072 |goto Desolace 63.87,90.46
step
  only completed(93066)
  note Maintain your reputation with the Magram, and bring 6 Stolen Supplies back to Hagiak at the Magram Front.
  collect 6 Stolen Supplies##256892 |q 93129 |goto Shen'dralas 30.33,73.02 |tip {dropsfrom}Centaur Supplies
step
  talk Rokren##254040
  accept Going Home##93125 |goto Shen'dralas 34.13,77.89
step
  note Explore Shen'dralas in an effort to find other pylons like the one you found.
  goto Shen'dralas 47.46,76.58 |tip Temple pylon found
step
  only completed(93066)
  talk Hagiak##253851
  turnin Long-Term Solutions##93072 |goto Shen'dralas 59.27,53.93 |tip {turninat}Shen'dralas
step
  only completed(93066)
  talk Hagiak##253851
  turnin Threat of Starvation##93129 |goto Shen'dralas 59.27,53.93 |tip {turninat}Shen'dralas
step
  only completed(93066)
  talk Hagiak##253851
  accept Return to Orgrul##93188 |goto Shen'dralas 59.27,53.93
step
  talk Mordent Evenshade##253471
  turnin Strange Pylons##92914 |goto Shen'dralas 35.17,46.61 |tip {turninat}Shen'dralas
step
  talk Mordent Evenshade##253471
  accept Fragments of the Pylons##96010 |goto Shen'dralas 35.17,46.61
step
  note Maintain your reputation with the Gelkis, and escort Rokren out of the Outcast Hideaway. Then inform Nerlokh near the Valley of Bones about what happened.
  talk Nerlokh##253177
  turnin Going Home##93125 |goto Shen'dralas 20.93,22.68 |tip {turninat}Shen'dralas
step
  only completed(93604)
  talk Kog'thug the Brave##253527
  accept Not on Squealing Terms##93606 |goto Shen'dralas 72.73,31.17
step
  only completed(93604)
  note Quell the quilboar's quarrel by bringing Quolga a Benevolent Bouquet and the Virulent Blood of Agamaggan. The flowers to make the bouquet can be acquired at the Forlorn Gardens, near Shen'dralas in the Desolace.
  collect Benevolent Bouquet##260244 |q 93606 |goto Shen'dralas 72.73,31.17
step
  only completed(93604)
  talk Quolga the Wise##255678
  turnin Not on Squealing Terms##93606 |goto Shen'dralas 58.15,14.78 |tip {turninat}Shen'dralas
step
  only completed(2935) haveq(2936)
  note Read from the Tablet of Theka to learn the name of the Witherbark spider god, then return to Master Gadrin.
  goto Tanaris 38.73,19.88 |tip Find the Spider God's Name
step
  only completed(2935) haveq(2936)
  talk Master Gadrin##3188
  turnin The Spider God##2936 |goto Durotar 55.95,74.72 |tip {turninat}Durotar
step
  only completed(93066)
  note Maintain your reputation with the Magram, and report back to Orgrul near the northern entrance to Valley of Bones.
  talk Orgrul##253136
  turnin Return to Orgrul##93188 |goto Desolace 65.4,84.23
step
  only completed(93066)
  talk Orgrul##253136
  accept Khan Jehn##93196 |goto Desolace 65.4,84.23
step
  note Recover shards and fragments of the pylons, found guarded at the Magram and Gelkis villages. Return them to Mordent Evenshade.
  collect Pylon Fragment##255656 |q 96010/1 |goto Desolace 68.06,78.91 |tip {dropsfrom}Pylon Shard
  collect Pylon Shard##255657 |q 96010 |goto Desolace 36.19,85.64
step
  only completed(93066)
  note Maintain your reputation with the Magram and perform a necromancy ritual to resurrect Khan Jehn. The ritual site can be found in a tent at the central lake of Magram Village.
  talk Khan Jehn##254357 |q 93196 |goto Desolace 73.83,73.89
step
  only completed(93066)
  talk Khan Jehn##254357
  turnin Khan Jehn##93196 |goto Desolace 73.83,73.89
step
  talk Mordent Evenshade##253471
  turnin Fragments of the Pylons##96010 |goto Shen'dralas 35.17,46.61 |tip {turninat}Shen'dralas
step
  talk Mordent Evenshade##253471
  accept Powering the Pylons##96018 |goto Shen'dralas 35.17,46.61
step
  note Acquire the Mana Sieve from within the temple in Shen'dralas and use it to collect Ancient Mana Crystals. Once you have acquired enough mana, empower the pylons and return to Mordent Evenshade.
  talk Mordent Evenshade##253471
  turnin Powering the Pylons##96018 |goto Shen'dralas 35.17,46.61 |tip {turninat}Shen'dralas
step
  talk Mordent Evenshade##253471
  accept A Brief History Lesson##93016 |goto Shen'dralas 35.17,46.61
step
  note Speak with Mordent Evenshade in Shen'dralas for information about the crystals you repaired.
  talk Mordent Evenshade##253471 |q 93016 |goto Shen'dralas 35.17,46.61
step
  talk Mordent Evenshade##253471
  turnin A Brief History Lesson##93016 |goto Shen'dralas 35.17,46.61 |tip {turninat}Shen'dralas
step
  talk Mordent Evenshade##253471
  accept Meeting the Magister##93394 |goto Shen'dralas 35.17,46.61
step
  note Locate Magister Kirandis inside the temple of Shen'dralas.
  talk Magister Kirandis##254656
  turnin Meeting the Magister##93394 |goto Shen'dralas 47.37,76.46 |tip {turninat}Shen'dralas
step
  talk Historian Biraxas##255486
  accept A Heart of Crystal##99257 |goto Shen'dralas 46,78.22
step
  talk Vindael##254717
  accept Phantasmal Problems##93450 |goto Shen'dralas 42,79.02
step
  note Take Vindael's unfinished sword and figure out a way to usher it into the spirit realm, then return the Phantasmal Blade to him at Shen'dralas.
  collect Phantasmal Blade##258735 |q 93450 |goto Shen'dralas 42,79.02
step
  talk Vindael##254717
  turnin Phantasmal Problems##93450 |goto Shen'dralas 42,79.02 |tip {turninat}Shen'dralas
step
  talk Mithera##254578
  accept Forlorn Gardens##93341 |goto Shen'dralas 53.32,76.02
step
  note Investigate the Forlorn Gardens near Shen'dralas and then return to Mithera at the nearby temple.
  goto Shen'dralas 70.33,79.76 |tip Pedestal examined
step
  talk Mithera##254578
  turnin Forlorn Gardens##93341 |goto Shen'dralas 53.32,76.02 |tip {turninat}Shen'dralas
step
  talk Mithera##254578
  accept What They've Done to My Peonies##93362 |goto Shen'dralas 53.32,76.02
step
  talk Mithera##254578
  accept Word of the Woods##93594 |goto Shen'dralas 53.32,76.02
step
  note Cull plants in the Forlorn Garden and then return to Mithera at Shen'dralas.
  kill Rowdy Rose##254566 |q 93362/1 |goto Shen'dralas 66.35,75.33
  kill Terrible Tulip##254567 |q 93362/2 |goto Shen'dralas 67.72,75.43
  kill Malevolent Marigold##254572 |q 93362 |goto Shen'dralas 66.4,67.07
step
  note Find Woodwyrd in the Forlorn Gardens at Shen'dralas in the Desolace.
  talk Woodwyrd##254674
  turnin Word of the Woods##93594 |goto Shen'dralas 69.66,71.78 |tip {turninat}Shen'dralas
step
  talk Woodwyrd##254674
  accept Rot and Regret##93404 |goto Shen'dralas 69.66,71.78
step
  note Venture to Maraudon and recover a Vial of Earth Song Water and return it to Woodwyrd at the Forlorn Gardens in Desolace.
  talk Woodwyrd##254674 |q 93404 |goto Shen'dralas 69.66,71.78
step
  talk Woodwyrd##254674
  turnin Rot and Regret##93404 |goto Shen'dralas 69.66,71.78 |tip {turninat}Shen'dralas
step
  talk Woodwyrd##254674
  accept Passing the Blame##93601 |goto Shen'dralas 69.66,71.78
step
  talk Mithera##254578
  turnin What They've Done to My Peonies##93362 |goto Shen'dralas 53.32,76.02 |tip {turninat}Shen'dralas
step
  note Slay a Decrepit Pylon Protector for their Depleted Crystal Heart and bring it to Historian Biraxas within the temple of Shen'dralas.
  collect Depleted Crystal Heart##286647 |q 99257 |goto Shen'dralas 46.5,32.06 |tip {dropsfrom}Decrepit Pylon Protector
step
  note Seek out a quilboar of significance at the Bristleback Retreat.
  talk Kog'thug the Brave##253527
  turnin Passing the Blame##93601 |goto Shen'dralas 72.73,31.17 |tip {turninat}Shen'dralas
step
  talk Historian Biraxas##255486
  turnin A Heart of Crystal##99257 |goto Shen'dralas 46,78.22 |tip {turninat}Shen'dralas
step
  only level>=43
  talk Historian Biraxas##255486
  accept Mana Mania##99258 |goto Shen'dralas 46,78.22
step
  only haveq(99258)
  note Throw the Depleted Crystal Heart into an Unstable Mana Rift. Return to Historian Biraxas within the temple of Shen'dralas with proof of success or failure.
  kill Nascent Pylon Protector##276401 |q 99258 |goto Shen'dralas 46.32,56.67 |elite
step
  only haveq(99258)
  talk Historian Biraxas##255486
  turnin Mana Mania##99258 |goto Shen'dralas 46,78.22 |tip {turninat}Shen'dralas
step
  note {travel}Tanaris
  goto Tanaris 66.99,22.36
]])
