-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Dungeons/Alliance/Alcaz Prison", {
	faction = "Alliance",
	author = "Lodestar Generator",
	rev = "e3671d5c",
}, [[
step
  talk Archmage Lan'dalock##20735
  accept The Dragon's Journal##96772 |goto Alterac Mountains 15.3,73.93
step
  talk Master Mathias Shaw##332
  accept Our Man in Theramore##95194 |goto Stormwind City 78.31,70.74
step
  only not completed(96376) not completed(96379) not haveq(96376) not haveq(96379)
  talk Renzik "The Shiv"##6946
  accept State Secrets##96377 |goto Stormwind City 78.29,71.14
step
  talk Mason Connery##264770
  accept The Man in the Iron Chains##96335 |goto The Drowned City - Dungeon -1,-1
step
  note Recover Zarla's Journal from the depths of Alcaz Prison.
  collect Zarla's Journal##276890 |q 96772 |goto Alcaz Prison - Dungeon -1,-1 |elite |tip {dropsfrom}Blazeroar
step
  only not completed(96376) not completed(96379) not haveq(96376) not haveq(96379)
  collect Document Box##274041 |q 96377 |goto Stormwind City 78.29,71.14
step
  note Recover the Alcaz Shackle Key from The Questioner in Alcaz Prison.
  collect Ornate Shackle Key##274029 |q 96335 |goto Alcaz Prison - Dungeon -1,-1 |elite |tip {dropsfrom}The Questioner
step
  talk Archmage Lan'dalock##20735
  turnin The Dragon's Journal##96772 |goto Alterac Mountains 15.3,73.93
step
  note Seek out the SI:7 agent stationed on Theramore Isle.
  talk Sully McCleary##260146
  turnin Our Man in Theramore##95194 |goto Dustwallow Marsh 66.21,45.08
step
  only not completed(96376) not completed(96379) not haveq(96376) not haveq(96379)
  talk Renzik "The Shiv"##6946
  turnin State Secrets##96377 |goto Stormwind City 78.29,71.14
step
  talk Mason Connery##264770
  turnin The Man in the Iron Chains##96335 |goto The Drowned City - Dungeon -1,-1
step
  talk Sully McCleary##260146
  accept Watch Yer Back##95196 |goto Dustwallow Marsh 66.21,45.08
step
  talk Mason Connery##264770
  accept More Valuable Than Gold##96337 |goto The Drowned City - Dungeon -1,-1
step
  note Meet Sully McCleary in Dustwallow Marsh and learn more about your mission.
  talk Sully McCleary##260271 |q 95196 |goto Dustwallow Marsh 63.45,42.33
step
  note Use the note provided by Mason Connery to find his hidden treasure.
  click Loose Floorboard##653847 |q 96337 |goto Westfall 43.37,67.83
step
  talk Sully McCleary##260271
  turnin Watch Yer Back##95196 |goto Dustwallow Marsh 63.45,42.33
step
  turnin More Valuable Than Gold##96337 |goto Westfall 43.42,67.89
step
  talk Sully McCleary##260271
  accept The Return of the King?##95198 |goto Dustwallow Marsh 63.45,42.33
step
  note Use the SI:7 Disguise Kit to eavesdrop on Jaina and her inner circle at the Theramore Mage Tower.
  goto Dustwallow Marsh 66.39,49.41 |tip Relieve Jaina's guard and eavesdrop
step
  talk Sully McCleary##260271
  turnin The Return of the King?##95198 |goto Dustwallow Marsh 63.45,42.33
step
  talk Sully McCleary##260271
  accept The Secret Prison##95262 |goto Dustwallow Marsh 63.45,42.33
step
  talk Sully McCleary##260271
  accept A Bit of Wet Work##96381 |goto Dustwallow Marsh 63.45,42.33
step
  note Enter Alcaz Prison and learn what became of the King of Stormwind.
  kill Blazeroar##255702 |q 95262 |goto Alcaz Prison - Dungeon -1,-1 |elite
step
  note Enter the Alcaz Prison and slay 15  Strashasz Soldiers, 8 Strashaz Enchantresses, and bring the head of Tidemistress Ca'zass to Sully McCleary.
  get A Bit of Wet Work |q 96381
step
  turnin The Secret Prison##95262 |goto Alcaz Prison - Dungeon -1,-1
step
  talk Sully McCleary##260271
  turnin A Bit of Wet Work##96381 |goto Dustwallow Marsh 63.45,42.33
step
  click Perfumed Note##630604
  accept Somber News##95263 |goto Alcaz Prison - Dungeon -1,-1
step
  note Return to Sully McCleary in Dustwallow Marsh.
  talk Sully McCleary##260271
  turnin Somber News##95263 |goto Dustwallow Marsh 63.45,42.33
]])
