-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Dungeons/Alliance/Uldaman", {
	faction = "Alliance",
	author = "Lodestar Generator",
	rev = "18c3a1e0",
}, [[
step
  click Crumpled Map##2868
  accept A Sign of Hope##720 |goto Badlands 53.03,33.94
step
  only Mage completed(1955)
  talk Tabetha##6546
  accept Power in Uldaman##1956 |goto Dustwallow Marsh 46.06,57.09
step
  talk Prospector Stormpike##1356
  accept The Lost Dwarves##2398 |goto Ironforge 74.64,11.74
step
  kill Shadowforge Surveyor##4844 |goto Badlands 48.2,11 |tip Loot the quest item here — it starts the quest.
  accept The Shattered Necklace##2198 |goto Badlands 48.2,11
step
  talk Pratt McGrubben##7852
  accept Wild Leather Armor##2847 |goto Feralas 30.63,42.71
step
  click The Discs of Norgannon##131474
  accept The Platinum Discs##2278 |goto Uldaman - Dungeon -1,-1
step
  only Mage completed(1955)
  note Retrieve an Obsidian Power Source and bring it to Tabetha in Dustwallow Marsh.
  collect Obsidian Power Source##8053 |q 1956 |goto Uldaman - Dungeon -1,-1 |elite |tip {dropsfrom}Obsidian Sentinel
step
  note Bring 10 Thick Leather to Pratt McGrubben in Feathermoon Stronghold.
  talk Lhara##14846
  collect 10 Thick Leather##4304 |q 2847 |goto Elwynn Forest 41.2,69.9
step
  note Speak with stone watcher and learn what ancient lore it keeps. Once you have learned what lore it has to offer, activate the Discs of Norgannon.
  talk Lore Keeper of Norgannon##7172 |q 2278
step
  note Find Prospector Ryedol and let him know Hammertoe Grez is alive.
  talk Prospector Ryedol##2910
  turnin A Sign of Hope##720 |goto Badlands 53.42,43.39
step
  only Mage completed(1955)
  talk Tabetha##6546
  turnin Power in Uldaman##1956 |goto Dustwallow Marsh 46.06,57.09
step
  note Find Baelog in Uldaman.
  talk Baelog##6906
  turnin The Lost Dwarves##2398 |goto Uldaman - Dungeon -1,-1
step
  note Search for the original creator of the shattered necklace to learn of its potential value.
  talk Talvash del Kissel##6826
  turnin The Shattered Necklace##2198 |goto Ironforge 36.38,3.61
step
  talk Pratt McGrubben##7852
  turnin Wild Leather Armor##2847 |goto Feralas 30.63,42.71
step
  turnin The Platinum Discs##2278 |goto Uldaman - Dungeon -1,-1
step
  talk Prospector Ryedol##2910
  accept A Sign of Hope##721 |goto Badlands 53.42,43.39
step
  talk Talvash del Kissel##6826
  accept Lore for a Price##2199 |goto Ironforge 36.38,3.61
step
  talk Pratt McGrubben##7852
  accept Wild Leather Shoulders##2848 |goto Feralas 30.63,42.71
step
  click The Discs of Norgannon##131474
  accept The Platinum Discs##2279 |goto Uldaman - Dungeon -1,-1
step
  note Bring five silver bars to Talvash del Kissel in Ironforge.
  collect Silver Bar##2842 |q 2199 |goto Redridge Mountains 15.87,36.18 |tip {dropsfrom}Battered Chest
step
  note Bring 6 Thick Armor Kits and a Wildvine to Pratt McGrubben in Feathermoon Stronghold.
  collect 6 Thick Armor Kit##8173 |q 2848 |goto Uldaman - Dungeon -1,-1 |elite |tip {dropsfrom}Olaf
step
  note Find Hammertoe Grez in Uldaman.
  talk Hammertoe Grez##2909
  turnin A Sign of Hope##721 |goto Badlands 37.9,10.59
step
  talk Talvash del Kissel##6826
  turnin Lore for a Price##2199 |goto Ironforge 36.38,3.61
step
  talk Pratt McGrubben##7852
  turnin Wild Leather Shoulders##2848 |goto Feralas 30.63,42.71
step
  note Take the miniature version of the Discs of Norgannon to the Explorers' League in Ironforge.
  talk High Explorer Magellas##5387
  turnin The Platinum Discs##2279 |goto Ironforge 69.93,18.55
step
  talk Hammertoe Grez##2909
  accept Amulet of Secrets##722 |goto Badlands 37.9,10.59
step
  talk Talvash del Kissel##6826
  accept Back to Uldaman##2200 |goto Ironforge 36.38,3.61
step
  talk High Explorer Magellas##5387
  accept The Platinum Discs##2439 |goto Ironforge 69.93,18.55
step
  note Find Hammertoe's Amulet and return it to him in Uldaman.
  kill Magregan Deepshadow##2932 |q 722 |goto Badlands 38.99,19.73 |elite
  collect Hammertoe's Amulet##4635 |q 722 |goto Badlands 38.99,19.73
step
  talk Hammertoe Grez##2909
  turnin Amulet of Secrets##722 |goto Badlands 37.9,10.59
step
  note Search for clues as to the current disposition of Talvash's necklace within Uldaman. The slain paladin he mentioned was the person who had it last.
  talk Remains of a Paladin##6912
  turnin Back to Uldaman##2200 |goto Uldaman - Dungeon -1,-1
step
  note Take your reward voucher to Dinita Stonemantle in the Vault of Ironforge.
  talk Dinita Stonemantle##7292
  turnin The Platinum Discs##2439 |goto Ironforge 33.88,59.15
step
  talk Hammertoe Grez##2909
  accept Prospect of Faith##723 |goto Badlands 37.9,10.59
step
  talk Remains of a Paladin##6912
  accept Find the Gems##2201 |goto Uldaman - Dungeon -1,-1
step
  note Find the ruby, sapphire, and topaz that are scattered throughout Uldaman. Once acquired, contact Talvash del Kissel remotely by using the Phial of Scrying he previously gave you.
  collect Shattered Necklace Ruby##7669 |q 2201 |goto Uldaman - Dungeon -1,-1 |tip {dropsfrom}Shadowforge Cache
step
  note Take Hammertoe's Amulet to Prospector Ryedol in the Badlands.
  talk Prospector Ryedol##2910
  turnin Prospect of Faith##723 |goto Badlands 53.42,43.39
step
  turnin Find the Gems##2201 |goto Uldaman - Dungeon -1,-1
step
  talk Prospector Ryedol##2910
  accept Prospect of Faith##724 |goto Badlands 53.42,43.39
step
  click Talvash's Scrying Bowl##112877
  accept Restoring the Necklace##2204 |goto Uldaman - Dungeon -1,-1
step
  note Obtain a power source from the most powerful construct you can find in Uldaman, and deliver it to Talvash del Kissel in Ironforge.
  collect Shattered Necklace Power Source##7672 |q 2204 |goto Uldaman - Dungeon -1,-1 |elite |tip {dropsfrom}Archaedas
step
  note Take Hammertoe's Amulet to Historian Karnik in Ironforge.
  talk Historian Karnik##2916
  turnin Prospect of Faith##724 |goto Ironforge 77.54,11.82
step
  talk Talvash del Kissel##6826
  turnin Restoring the Necklace##2204 |goto Ironforge 36.38,3.61
step
  talk Historian Karnik##2916
  accept Passing Word of a Threat##725 |goto Ironforge 77.54,11.82
step
  note Find Advisor Belgrum and give him his note.
  talk Advisor Belgrum##2918
  turnin Passing Word of a Threat##725 |goto Ironforge 77.34,9.71
step
  talk Advisor Belgrum##2918
  accept Passing Word of a Threat##726 |goto Ironforge 77.34,9.71
step
  note Speak to Historian Karnik.
  talk Historian Karnik##2916
  turnin Passing Word of a Threat##726 |goto Ironforge 77.54,11.82
step
  talk Historian Karnik##2916
  accept An Ambassador of Evil##762 |goto Ironforge 77.54,11.82
step
  note Kill Ambassador Infernus in Angor Fortress and bring proof of his death to Advisor Belgrum in Ironforge.
  kill Ambassador Infernus##2745 |q 762 |goto Badlands 42.1,28.88 |elite
  collect Ambassador Infernus' Bracer##4621 |q 762 |goto Badlands 42.1,28.88
step
  talk Advisor Belgrum##2918
  turnin An Ambassador of Evil##762 |goto Ironforge 77.34,9.71
step
  talk Advisor Belgrum##2918
  accept The Lost Tablets of Will##1139 |goto Ironforge 77.34,9.71
step
  note Find the Tablet of Will, and return them to Advisor Belgrum in Ironforge.
  collect Tablet of Will##5824 |q 1139 |goto Uldaman - Dungeon -1,-1
step
  talk Advisor Belgrum##2918
  turnin The Lost Tablets of Will##1139 |goto Ironforge 77.34,9.71
]])
