-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Dungeons/Horde/Alcaz Prison", {
	faction = "Horde",
	author = "Lodestar Generator",
	rev = "ab21e658",
}, [[
step
  talk Nazeer Bloodpike##4791
  accept The Elite of the Elite##95284 |goto Dustwallow Marsh 35.21,30.66
step
  only not completed(96377) not completed(96379) not haveq(96377) not haveq(96379)
  talk Nazgrel##3230
  accept State Secrets##96376 |goto Orgrimmar 32.3,35.75
step
  talk Mason Connery##264770
  accept The Man in the Iron Chains##96335 |goto The Drowned City - Dungeon -1,-1
step
  only not completed(96377) not completed(96379) not haveq(96377) not haveq(96379)
  collect Document Box##274041 |q 96376 |goto Orgrimmar 32.3,35.75
step
  note Recover the Alcaz Shackle Key from The Questioner in Alcaz Prison.
  collect Ornate Shackle Key##274029 |q 96335 |goto Alcaz Prison - Dungeon -1,-1 |elite |tip {dropsfrom}The Questioner
step
  note Find the missing Kor'kron Elites.
  talk Sergeant Ulka##260383
  turnin The Elite of the Elite##95284 |goto Dustwallow Marsh 70.3,18.85
step
  only not completed(96377) not completed(96379) not haveq(96377) not haveq(96379)
  talk Nazgrel##3230
  turnin State Secrets##96376 |goto Orgrimmar 32.3,35.75
step
  talk Mason Connery##264770
  turnin The Man in the Iron Chains##96335 |goto The Drowned City - Dungeon -1,-1
step
  talk Sergeant Ulka##260383
  accept Right Place, Wrong Time##95285 |goto Dustwallow Marsh 70.3,18.85
step
  talk Mason Connery##264770
  accept More Valuable Than Gold##96337 |goto The Drowned City - Dungeon -1,-1
step
  note Speak with Sergeant Ulka to learn more about the situation on Alcaz Isle.
  talk Sergeant Ulka##260383 |q 95285 |goto Dustwallow Marsh 70.3,18.85
step
  note Use the note provided by Mason Connery to find his hidden treasure.
  click Loose Floorboard##653847 |q 96337 |goto Westfall 43.37,67.83
step
  talk Sergeant Ulka##260383
  turnin Right Place, Wrong Time##95285 |goto Dustwallow Marsh 70.3,18.85
step
  turnin More Valuable Than Gold##96337 |goto Westfall 43.42,67.89
step
  talk Sergeant Ulka##260383
  accept No Orc Left Behind##95309 |goto Dustwallow Marsh 70.3,18.85
step
  talk Sergeant Ulka##260383
  accept A Little Payback##96332 |goto Dustwallow Marsh 70.3,18.85
step
  talk Sergeant Ulka##260383
  accept Blood Red Bandanas##96334 |goto Dustwallow Marsh 70.3,18.85
step
  note Enter the Alcaz Prison and find Commander Folkar.
  kill Katerina the Cleaner##257016 |q 95309 |goto Alcaz Prison - Dungeon -1,-1 |elite
step
  note Enter the Alcaz Prison and slay 15 Strashasz Soldiers, 8 Strashaz Enchantresses, and bring the head of Tidemistress Ca'zass to Sergeant Ulka.
  get A Little Payback |q 96332
step
  note Enter Alcaz Prison and collect 8 Blood Red Bandanas from the human guards there.
  collect 8 Blood Red Bandana##274028 |q 96334 |goto Alcaz Prison - Dungeon -1,-1 |elite |tip {dropsfrom}Alcaz Chaplain, Defias Truthfinder, Defias Mercenary
step
  talk Commander Folkar##260386
  turnin No Orc Left Behind##95309 |goto Alcaz Prison - Dungeon -1,-1
step
  talk Sergeant Ulka##260383
  turnin A Little Payback##96332 |goto Dustwallow Marsh 70.3,18.85
step
  talk Eitrigg##3144
  turnin Blood Red Bandanas##96334 |goto Orgrimmar 34.28,39.35
step
  talk Commander Folkar##260386
  accept The Honor of the Kor'kron##95454 |goto Alcaz Prison - Dungeon -1,-1
step
  note Look for King Varian Wrynn in Alcaz Prison.
  kill Blazeroar##255702 |q 95454 |goto Alcaz Prison - Dungeon -1,-1 |elite
step
  turnin The Honor of the Kor'kron##95454 |goto Alcaz Prison - Dungeon -1,-1
step
  click Perfumed Note##630604
  accept Bad News for Folkar##96369 |goto Alcaz Prison - Dungeon -1,-1
step
  note Report back to Commander Folkar.
  talk Commander Folkar##260386
  turnin Bad News for Folkar##96369 |goto Alcaz Prison - Dungeon -1,-1
step
  talk Commander Folkar##260386
  accept Thrall Needs to Know##95483 |goto Alcaz Prison - Dungeon -1,-1
step
  note Bring word of Varian Wrynn's fate to Thrall in Orgrimmar.
  talk Thrall##4949
  turnin Thrall Needs to Know##95483 |goto Orgrimmar 31.73,37.82
]])
