-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Dungeons/Alliance/Krol'dok Stronghold", {
	faction = "Alliance",
	author = "Lodestar Generator",
	rev = "e7272738",
}, [[
step
  talk Ashe Amberhall##257591
  accept Curious Trinkets##94881 |goto Riverglades 66.75,81.1
step
  talk Ashe Amberhall##257591
  accept Scraps of Knowledge##94879 |goto Riverglades 66.75,81.1
step
  kill Tunk##259256 |goto Krol'dok Stronghold - Dungeon -1,-1 |elite |tip Loot the quest item here — it starts the quest.
  accept Krol'dok Moulding##94980 |goto Krol'dok Stronghold - Dungeon -1,-1
step
  talk Ranath Nightstride##268425
  accept Vengeance of the Highborne##96771 |goto Alterac Mountains 17.8,65.95
step
  talk Demar Brant##257558
  accept Eye of Mugg##94982 |goto Riverglades 66.67,81.01
step
  note Retrieve 25 Twilight Charms from Twilight Shadowmancers and Twilight Neophytes in Sunnyglade for Ashe Amberhall in Farholde Keep.
  collect 25 Twilight Charm##266425 |q 94881 |goto Riverglades 47.83,47.48 |tip {dropsfrom}Twilight Neophyte, Twilight Shadowmancer
step
  note Collect 5 Twilight Pages from within Sunnyglade for Ashe Amberall in Farholde Keep.
  collect 5 Twilight Page##266424 |q 94879 |goto Riverglades 45.82,50.12
step
  note Travel to Krol'dok Stronghold and slay Zalfan Moonshadow.
  kill Zalfan Moonshadow##268423 |q 96771 |goto Krol'dok Stronghold - Dungeon -1,-1 |elite
step
  note Infiltrate Krol'dok Stronghold and return to Commander Brant with proof of their leader's demise.
  collect Eye of Mugg##267086 |q 94982 |goto Krol'dok Stronghold - Dungeon -1,-1 |elite |tip {dropsfrom}Overlord Mugg
step
  talk Ashe Amberhall##257591
  turnin Curious Trinkets##94881 |goto Riverglades 66.75,81.1
step
  talk Ashe Amberhall##257591
  turnin Scraps of Knowledge##94879 |goto Riverglades 66.75,81.1
step
  note Find someone in Farholde Keep who may know about the mould.
  talk Alphonse Dumas##259250
  turnin Krol'dok Moulding##94980 |goto Riverglades 64.46,82.03
step
  talk Ranath Nightstride##268425
  turnin Vengeance of the Highborne##96771 |goto Alterac Mountains 17.8,65.95
step
  talk Demar Brant##257558
  turnin Eye of Mugg##94982 |goto Riverglades 66.67,81.01
step
  talk Alphonse Dumas##259250
  accept Key Ingredients##94981 |goto Riverglades 64.46,82.03
step
  talk Demar Brant##257558
  accept The Western Front##94886 |goto Riverglades 66.67,81.01
step
  talk Ashe Amberhall##257591
  accept A Small Favor##94907 |goto Riverglades 66.75,81.1
step
  note Bring 4 Thick Leather and 12 Iron Bars to Alphonse Dumas.
  talk Lhara##14846
  collect 4 Thick Leather##4304 |q 94981/1 |goto Elwynn Forest 41.2,69.9
  collect 12 Iron Bar##3575 |q 94981 |tip Crafted or bought.
step
  note Summon a Twilight's Thrall from a conduit within the Twilight Shroud and capture it with Amberhall's Soulstone.
  use Twilight Thrall##258652 |q 94907 |goto Riverglades 26.62,47.77 |tip {useit}
step
  talk Alphonse Dumas##259250
  turnin Key Ingredients##94981 |goto Riverglades 64.46,82.03
step
  note Find Sergeant Riftan near the Twilight's Shroud to the west.
  talk Sergeant Riftan##258023
  turnin The Western Front##94886 |goto Riverglades 30.71,49.06
step
  talk Ashe Amberhall##257591
  turnin A Small Favor##94907 |goto Riverglades 66.75,81.1
step
  talk Sergeant Riftan##258023
  accept No Soldier Left Behind##94888 |goto Riverglades 30.71,49.06
step
  talk Sergeant Riftan##258023
  accept Carving a Path##94889 |goto Riverglades 30.71,49.06
step
  talk Ashe Amberhall##257591
  accept Tome of Twilight##94984 |goto Riverglades 66.75,81.1
step
  note Rescue 5 Farholde Scouts within the Twilight's Shroud for Sergeant Riftan.
  talk Farholde Scout##256904 |q 94888 |goto Riverglades 28.52,41.9
step
  note Defeat 8 Twilight Fanatics, 8 Twilight Corrupters, and 8 Twilight Champions within the Twilight's Shroud for Sergeant Riftan.
  kill Twilight Corrupter##256797 |q 94889/2 |goto Riverglades 28.33,42.55
  kill Twilight Champion##256799 |q 94889/3 |goto Riverglades 28.76,43.33
  kill Twilight Fanatic##256795 |q 94889 |goto Riverglades 29.4,42.73
step
  note Kill Nar'gurk within Krol'dok Stronghold and recover any valuable information.
  collect Tome of Twilight##267104 |q 94984 |goto Krol'dok Stronghold - Dungeon -1,-1 |elite |tip {dropsfrom}Nar'gurk
step
  talk Sergeant Riftan##258023
  turnin No Soldier Left Behind##94888 |goto Riverglades 30.71,49.06
step
  talk Sergeant Riftan##258023
  turnin Carving a Path##94889 |goto Riverglades 30.71,49.06
step
  talk Ashe Amberhall##257591
  turnin Tome of Twilight##94984 |goto Riverglades 66.75,81.1
step
  talk Sergeant Riftan##258023
  accept Bring Me His Head##94890 |goto Riverglades 30.71,49.06
step
  note Defeat Overlord Kilgar within the Twilight's Shroud and bring his head to Sergeant Riftan.
  kill Overlord Kilgar##256881 |q 94890 |goto Riverglades 25.95,44.24 |elite
  collect Kilgar's Head##265837 |q 94890 |goto Riverglades 25.95,44.24
step
  talk Sergeant Riftan##258023
  turnin Bring Me His Head##94890 |goto Riverglades 30.71,49.06
step
  talk Sergeant Riftan##258023
  accept Twilight Mementos##94983 |goto Riverglades 30.71,49.06
step
  note Collect 8 Cultist Bangles from the Twilight's Hammer in Krol'dok Stronghold.
  collect 8 Twilight Bangle##267234 |q 94983 |goto Krol'dok Stronghold - Dungeon -1,-1 |elite |tip {dropsfrom}Twilight Grunt, Twilight Warlock, Twilight Outrider
step
  talk Sergeant Riftan##258023
  turnin Twilight Mementos##94983 |goto Riverglades 30.71,49.06
step
  talk Sergeant Riftan##258023
  accept Lingering Essence##94997 |goto Riverglades 30.71,49.06
step
  note Bring the Satchel of Cursed Mementos to Ashe Amberhall in Farholde Keep.
  talk Ashe Amberhall##257591
  turnin Lingering Essence##94997 |goto Riverglades 66.75,81.1
step
  talk Ashe Amberhall##257591
  accept Curios of Curiosity##94998 |goto Riverglades 66.75,81.1
step
  note Bring the Satchel of Mementos to Melanie Sable.
  talk Melanie Sable##259287
  turnin Curios of Curiosity##94998 |goto Riverglades 66.21,83.36
]])
