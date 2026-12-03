-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Dungeons/Horde/Gnomeregan", {
	faction = "Horde",
	author = "Lodestar Generator",
	rev = "6bb82fd7",
}, [[
step
  only not completed(4601) not completed(4602) not haveq(4601) not haveq(4602)
  click The Sparklematic 5200##142487
  accept The Sparklematic 5200!##2951 |goto Gnomeregan - Dungeon -1,-1
step
  kill Dark Iron Agent##6212 |goto Gnomeregan - Dungeon -1,-1 |elite |tip Loot the quest item here — it starts the quest.
  accept Grime-Encrusted Ring##2945 |goto Gnomeregan - Dungeon -1,-1
step
  talk Nogg##3412
  accept Rig Wars##2841 |goto Orgrimmar 75.99,25.41
step
  only not completed(4601) not completed(4602) not haveq(4601) not haveq(4602)
  note Insert a Grime-Encrusted Item into the Sparklematic 5200, and be sure to have three silver coins to start the machine.
  collect Grime-Encrusted Object##9308 |q 2951 |goto Gnomeregan - Dungeon -1,-1 |elite |tip {dropsfrom}Caverndeep Ambusher, Caverndeep Burrower, Caverndeep Reaver
step
  note Retrieve the Rig Blueprints and Thermaplugg's Safe Combination from Gnomeregan and bring them to Nogg in Orgrimmar.
  collect Rig Blueprints##9153 |q 2841 |goto Gnomeregan - Dungeon -1,-1 |tip {dropsfrom}Thermaplugg's Safe
step
  only not completed(4601) not completed(4602) not haveq(4601) not haveq(4602)
  turnin The Sparklematic 5200!##2951 |goto Gnomeregan - Dungeon -1,-1
step
  note Figure out a way to remove the grime from the Grime-Encrusted Ring.
  turnin Grime-Encrusted Ring##2945 |goto Gnomeregan - Dungeon -1,-1
step
  talk Nogg##3412
  turnin Rig Wars##2841 |goto Orgrimmar 75.99,25.41
step
  only not completed(4605) not completed(4606) not haveq(4605) not haveq(4606)
  click The Sparklematic 5200##142487
  accept The Sparklematic 5200!##2952 |goto Gnomeregan - Dungeon -1,-1
step
  click The Sparklematic 5200##142487
  accept Return of the Ring##2949 |goto Gnomeregan - Dungeon -1,-1
step
  only not completed(4605) not completed(4606) not haveq(4605) not haveq(4606)
  turnin The Sparklematic 5200!##2952 |goto Gnomeregan - Dungeon -1,-1
step
  note You may either keep the ring, or you may find the person responsible for the imprint and engravings on the inside of the band.
  talk Nogg##3412
  turnin Return of the Ring##2949 |goto Orgrimmar 75.99,25.41
step
  talk Nogg##3412
  accept Nogg's Ring Redo##2950 |goto Orgrimmar 75.99,25.41
step
  note Bring the Brilliant Gold Ring, a Silver Bar, a Moss Agate, and 30 silver coins to Nogg in Orgrimmar.
  collect Silver Bar##2842 |q 2950/1 |goto Redridge Mountains 15.87,36.18 |tip {dropsfrom}Battered Chest
  collect Moss Agate##1206 |q 2950 |goto Arathi Highlands 48.32,64.36 |tip {dropsfrom}Tin Vein, Silver Vein
step
  talk Nogg##3412
  turnin Nogg's Ring Redo##2950 |goto Orgrimmar 75.99,25.41
]])
