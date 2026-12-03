-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Dungeons/Alliance/Blackmaw Hold", {
	faction = "Alliance",
	author = "Lodestar Generator",
	rev = "ed555691",
}, [[
step
  talk Lorekeeper Nok##249853
  accept The Twin Bears##92066 |goto Azshara 41.31,20.1
step
  kill Swarming Imp##255247 |goto Azshara 35.13,24.07 |tip Loot the quest item here — it starts the quest.
  accept A Lost Memento##92070 |goto Azshara 35.13,24.07
step
  only not completed(92346) not haveq(92346)
  talk Commander Truesong##239822
  accept Beneath Nordrassil##92345 |goto Azshara 11.81,78.36
step
  talk Gorn One Eye##11555
  accept Blackmaw Counter-Offensive##86814 |goto Felwood 65.18,2.68
step
  talk Ogtinc##8405
  accept Claws That Rend, Tusks that Gore##92069 |goto Azshara 42.4,42.62
step
  talk Archmage Timear##31439
  accept Blackmaw Magic##97173 |goto Alterac Mountains 15.37,74.09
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
  note Recover a Blackmaw Ritual Totem from Blackmaw Hold.
  collect Blackmaw Ritual Totem##276893 |q 97173 |goto Blackmaw Hold - Dungeon -1,-1 |elite |tip {dropsfrom}Elder Shaman Bloodmane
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
  only not completed(92346) not haveq(92346)
  note Speak to Mathrengyl Bearwalker at the Cenarion Enclave in Darnassus.
  talk Mathrengyl Bearwalker##4217
  turnin Beneath Nordrassil##92345 |goto Darnassus 35.37,8.4
step
  talk Gatekeeper Rageroar##236573
  turnin Blackmaw Counter-Offensive##86814 |goto Azshara 42.28,20.13
step
  talk Ogtinc##8405
  turnin Claws That Rend, Tusks that Gore##92069 |goto Azshara 42.4,42.62
step
  talk Archmage Timear##31439
  turnin Blackmaw Magic##97173 |goto Alterac Mountains 15.37,74.09
step
  talk Ekkal##235903
  turnin Blackmaw Pouches##97327 |goto Azshara 42,38.88
step
  talk Mathrengyl Bearwalker##4217
  accept Get to the Roots of It##92344 |goto Darnassus 35.37,8.4
step
  talk Gatekeeper Rageroar##236573
  accept Blackmaw Reclamation##92065 |goto Azshara 42.28,20.13
step
  talk Ekkal##235903
  accept Blackmaw Pouches##96246 |goto Azshara 42,38.88
step
  note Gather 10 Nordrassil Root Caps inside Blackmaw Hold for Mathrengyl Bearwalker in Darnassus.
  collect 10 Nordrassil Root Cap##250773 |q 92344 |goto Blackmaw Hold - Dungeon -1,-1
step
  note Bring Varrox Bleakhoof's Head to Gatekeeper Rageroar at Ursolan.
  collect Head of Varrox Bleakhoof##249692 |q 92065 |goto Blackmaw Hold - Dungeon -1,-1 |elite |tip {dropsfrom}Varrox Bleakhoof
step
  collect Blackmaw Pouch##273050 |q 96246 |goto Azshara 35.13,24.07 |tip {dropsfrom}Swarming Imp, Blackmaw Berserker, Blackmaw Thrall
step
  talk Mathrengyl Bearwalker##4217
  turnin Get to the Roots of It##92344 |goto Darnassus 35.37,8.4
step
  talk Gatekeeper Rageroar##236573
  turnin Blackmaw Reclamation##92065 |goto Azshara 42.28,20.13
step
  talk Ekkal##235903
  turnin Blackmaw Pouches##96246 |goto Azshara 42,38.88
]])
