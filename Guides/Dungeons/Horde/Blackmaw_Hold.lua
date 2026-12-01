-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Dungeons/Horde/Blackmaw Hold", {
	faction = "Horde",
	author = "Lodestar Generator",
	rev = "bd2ccfd4",
}, [[
step
  talk Lorekeeper Nok##249853
  accept The Twin Bears##92066 |goto Azshara 41.31,20.1
step
  kill Swarming Imp##255247 |goto Azshara 35.13,24.07 |tip Loot the quest item here — it starts the quest.
  accept A Lost Memento##92070 |goto Azshara 35.13,24.07
step
  only not completed(92345) not haveq(92345)
  talk Jediga##8587
  accept Beneath Nordrassil##92346 |goto Azshara 22.56,51.42
step
  talk Gorn One Eye##11555
  accept Blackmaw Counter-Offensive##86814 |goto Felwood 65.18,2.68
step
  talk Ogtinc##8405
  accept Claws That Rend, Tusks that Gore##92069 |goto Azshara 42.4,42.62
step
  only Undead Paladin
  talk Knight of Mourning##276110
  accept The Reliquary of Tyr##99187 |goto Tirisfal Glades 17.58,67.6
step
  talk Muln Earthfury##259118
  accept Blackmaw Magic##97198 |goto Mulgore 33.41,22.59
step
  talk Ekkal##235903
  accept Blackmaw Pouches##97327 |goto Azshara 42,38.88
step
  note Find the Totem of Ursoc and the Totem of Ursol inside Blackmaw Hold. Then, return them to Lorekeeper Nok at Ursolan.
  collect Totem of Ursoc##249694 |q 92066 |goto Blackmaw Hold - Dungeon -1,-1
step
  note Find the owner of the Feathered Charm Necklace.
  collect Feathered Charm Necklace##249698 |q 92070 |goto Azshara 35.13,24.07 |tip {dropsfrom}Swarming Imp, Legashi Satyr, Legashi Slayer
step
  note Plant the Timbermaw War Banner at the Legashi Stronghold in Azshara. Kill Prince Halanox, report your victory to Gatekeeper Rageroar at Ursolan.
  kill Prince Halanox##235892 |q 86814 |goto Azshara 67.16,18.61 |elite
step
  note Bring the Claws of the Great Bear and the Tusks of the Unbroken to Ogtinc, in Azshara.
  collect Claws of the Great Bear##249697 |q 92069 |goto Blackmaw Hold - Dungeon -1,-1 |elite |tip {dropsfrom}Withermaw
step
  only Undead Paladin
  note Travel to Blackmaw Hold in Kalimdor, and recover the Reliquary of Tyr.
  collect Reliquary of Tyr##286415 |q 99187 |goto Blackmaw Hold - Dungeon -1,-1 |elite |tip {dropsfrom}Elder Shaman Bloodmane
step
  note Recover a Blackmaw Ritual Totem from Blackmaw Hold.
  collect Blackmaw Ritual Totem##276893 |q 97198 |goto Blackmaw Hold - Dungeon -1,-1 |elite |tip {dropsfrom}Elder Shaman Bloodmane
step
  note Enter Blackmaw Hold and recover 5 Blackmaw Pouches for Ekkal at the Ruins of Eldarath in Azshara.
  collect 5 Blackmaw Pouch##273050 |q 97327 |goto Azshara 35.13,24.07 |tip {dropsfrom}Swarming Imp, Blackmaw Berserker, Blackmaw Thrall
step
  talk Lorekeeper Nok##249853
  turnin The Twin Bears##92066 |goto Azshara 41.31,20.1
step
  talk Unele##249855
  turnin A Lost Memento##92070 |goto Azshara 43.17,18.09
step
  only not completed(92345) not haveq(92345)
  note Speak to Nara Wildmane at Elder Rise in Thunder Bluff.
  talk Nara Wildmane##5770
  turnin Beneath Nordrassil##92346 |goto Thunder Bluff 75.65,31.61
step
  talk Gatekeeper Rageroar##236573
  turnin Blackmaw Counter-Offensive##86814 |goto Azshara 42.28,20.13
step
  talk Ogtinc##8405
  turnin Claws That Rend, Tusks that Gore##92069 |goto Azshara 42.4,42.62
step
  only Undead Paladin
  talk Knight of Mourning##276110
  turnin The Reliquary of Tyr##99187 |goto Tirisfal Glades 17.58,67.6
step
  talk Muln Earthfury##259118
  turnin Blackmaw Magic##97198 |goto Mulgore 33.41,22.59
step
  talk Ekkal##235903
  turnin Blackmaw Pouches##97327 |goto Azshara 42,38.88
step
  talk Nara Wildmane##5770
  accept Get to the Roots of It##92343 |goto Thunder Bluff 75.65,31.61
step
  talk Gatekeeper Rageroar##236573
  accept Blackmaw Reclamation##92065 |goto Azshara 42.28,20.13
step
  talk Ekkal##235903
  accept Blackmaw Pouches##96246 |goto Azshara 42,38.88
step
  note Gather 10 Nordrassil Root Caps inside Blackmaw Hold for Nara Wildmane in Thunder Bluff.
  collect 10 Nordrassil Root Cap##250773 |q 92343 |goto Blackmaw Hold - Dungeon -1,-1
step
  note Bring Varrox Bleakhoof's Head to Gatekeeper Rageroar at Ursolan.
  collect Head of Varrox Bleakhoof##249692 |q 92065 |goto Blackmaw Hold - Dungeon -1,-1 |elite |tip {dropsfrom}Varrox Bleakhoof
step
  collect Blackmaw Pouch##273050 |q 96246 |goto Azshara 35.13,24.07 |tip {dropsfrom}Swarming Imp, Blackmaw Berserker, Blackmaw Thrall
step
  talk Nara Wildmane##5770
  turnin Get to the Roots of It##92343 |goto Thunder Bluff 75.65,31.61
step
  talk Gatekeeper Rageroar##236573
  turnin Blackmaw Reclamation##92065 |goto Azshara 42.28,20.13
step
  talk Ekkal##235903
  turnin Blackmaw Pouches##96246 |goto Azshara 42,38.88
]])
