-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Dungeons/Alliance/The Drowned City", {
	faction = "Alliance",
	author = "Lodestar Generator",
	rev = "1b335946",
}, [[
step
  talk Sergeant Yohwa##733
  accept The Second Rebellion##203 |goto Stranglethorn Vale 38.02,3.33
step
  talk Sergeant Yohwa##733
  accept Bad Medicine##204 |goto Stranglethorn Vale 38.02,3.33
step
  talk Archmage Timear##31439
  accept Ancient Gurubashi Secrets##97130 |goto Alterac Mountains 15.37,74.09
step
  talk Krazek##773
  accept Shady Saltseers##95789 |goto Stranglethorn Vale 26.95,77.21
step
  talk Krazek##773
  accept The Saltseer Captain##95791 |goto Stranglethorn Vale 26.95,77.21
step
  note Kill 15 Kurzen Jungle Fighters.
  kill Kurzen Jungle Fighter##937 |q 203 |goto Stranglethorn Vale 44.64,9.98
step
  note Bring 7 Jungle Remedies and 1 Venom Fern Extract to Sergeant Yohwa at the Rebel Camp.
  collect Jungle Remedy##2633 |q 204/1 |goto Stranglethorn Vale 44.45,9.79 |tip {dropsfrom}Kurzen Medicine Man, Kurzen Headshrinker, Kurzen Witch Doctor
  collect 1 Venom Fern Extract##2634 |q 204 |goto Stranglethorn Vale 44.1,9.54 |tip {dropsfrom}Kurzen Supplies
step
  note Recover an Ancient Gurubashi Idol from the Drowned City.
  collect Ancient Gurubashi Idol##276894 |q 97130 |goto The Drowned City - Dungeon -1,-1 |elite |tip {dropsfrom}Deathless Marrow
step
  note Collect 10 Voodoo Infused Artifacts from Saltseer pirates in the Drowned City.
  collect 10 Voodoo-Infused Artifact##270333 |q 95789 |goto The Drowned City - Dungeon -1,-1 |elite |tip {dropsfrom}Saltseer Murderer, Saltseer Cultist, Saltseer Manhunter
step
  note Slay 3 Saltseer Coroners and Captain Dreadrise in the Drowned City.
  kill Captain Dreadrise##260042 |q 95791 |goto The Drowned City - Dungeon -1,-1 |elite
step
  talk Sergeant Yohwa##733
  turnin The Second Rebellion##203 |goto Stranglethorn Vale 38.02,3.33
step
  talk Sergeant Yohwa##733
  turnin Bad Medicine##204 |goto Stranglethorn Vale 38.02,3.33
step
  talk Archmage Timear##31439
  turnin Ancient Gurubashi Secrets##97130 |goto Alterac Mountains 15.37,74.09
step
  talk Krazek##773
  turnin Shady Saltseers##95789 |goto Stranglethorn Vale 26.95,77.21
step
  talk Krazek##773
  turnin The Saltseer Captain##95791 |goto Stranglethorn Vale 26.95,77.21
step
  talk Brother Nimetz##739
  accept Kurzen's Mystery##207 |goto Stranglethorn Vale 37.83,3.56
step
  note Find the 4 tablets and bring their legends back to Brother Nimetz.
  collect The Fourth Troll Legend##2008 |q 207/4 |goto Stranglethorn Vale 24.7,8.93 |tip {dropsfrom}The Emperor's Tomb
  collect The Third Troll Legend##2007 |q 207/3 |goto Stranglethorn Vale 22.95,12.02 |tip {dropsfrom}Fall of Gurubashi
  collect The First Troll Legend##2005 |q 207/1 |goto Stranglethorn Vale 29.48,19.14 |tip {dropsfrom}Moon Over the Vale
  collect The Second Troll Legend##2006 |q 207 |goto Stranglethorn Vale 24.82,23.03 |tip {dropsfrom}Gri'lek the Wanderer
step
  talk Brother Nimetz##739
  turnin Kurzen's Mystery##207 |goto Stranglethorn Vale 37.83,3.56
step
  talk Brother Nimetz##739
  accept Troll Witchery##205 |goto Stranglethorn Vale 37.83,3.56
step
  note Bring 4 Skullsplitter Fetishes to Brother Nimetz at the Rebel Camp.
  collect 4 Skullsplitter Fetish##2466 |q 205 |goto Stranglethorn Vale 45.92,38 |tip {dropsfrom}Skullsplitter Mystic, Skullsplitter Witch Doctor
step
  talk Brother Nimetz##739
  turnin Troll Witchery##205 |goto Stranglethorn Vale 37.83,3.56
step
  talk Brother Nimetz##739
  accept An Acquaintance in Southshore##95786 |goto Stranglethorn Vale 37.83,3.56
step
  note Find Loremaster Dibbs in Southshore and bring him the Savage Coast Report Bundle.
  talk Loremaster Dibbs##2277
  turnin An Acquaintance in Southshore##95786 |goto Hillsbrad Foothills 50.57,57.09
step
  talk Loremaster Dibbs##2277
  accept Take Two With Water##95787 |goto Hillsbrad Foothills 50.57,57.09
step
  talk Loremaster Dibbs##2277
  accept Magics of the Drowned City##95788 |goto Hillsbrad Foothills 50.57,57.09
step
  note Use the hide and charcoal to create rubbings of the tablets found in the Drowned City.
  collect The First Tablet of I'lalai##270308 |q 95787 |goto The Drowned City - Dungeon -1,-1
step
  note Collect 5 I'lalai Fetishes from trolls in the Drowned City.
  collect 5 I'lalai Fetish##270343 |q 95788 |goto The Drowned City - Dungeon -1,-1 |elite |tip {dropsfrom}Risen Sentry, Profane Necromancer, Undying Offering
step
  talk Loremaster Dibbs##2277
  turnin Take Two With Water##95787 |goto Hillsbrad Foothills 50.57,57.09
step
  talk Loremaster Dibbs##2277
  turnin Magics of the Drowned City##95788 |goto Hillsbrad Foothills 50.57,57.09
step
  talk Loremaster Dibbs##2277
  accept The Web of Magic##95798 |goto Hillsbrad Foothills 50.57,57.09
step
  talk Loremaster Dibbs##2277
  accept Findings for the Explorer's League##95799 |goto Hillsbrad Foothills 50.57,57.09
step
  note Bring the I'lalai Fetish to Abra Cadabra in Dalaran.
  talk Abra Cadabra##252019
  turnin The Web of Magic##95798 |goto Alterac Mountains 12.01,70.45
step
  note Bring Loremaster Dibbs' I'lalai Translations to Historian Karnik in Ironforge.
  talk Historian Karnik##2916
  turnin Findings for the Explorer's League##95799 |goto Ironforge 77.54,11.82
]])
