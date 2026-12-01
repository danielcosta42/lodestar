-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Dungeons/Horde/Uldaman", {
	faction = "Horde",
	author = "Lodestar Generator",
	rev = "78b03190",
}, [[
step
  only Mage completed(1955)
  talk Tabetha##6546
  accept Power in Uldaman##1956 |goto Dustwallow Marsh 46.06,57.09
step
  talk Dran Droffers##6986
  accept Necklace Recovery##2283 |goto Orgrimmar 59.49,36.57
step
  talk Jangdor Swiftstrider##7854
  accept Wild Leather Armor##2854 |goto Feralas 74.43,42.91
step
  click The Discs of Norgannon##131474
  accept The Platinum Discs##2278 |goto Uldaman - Dungeon -1,-1
step
  only Mage completed(1955)
  note Retrieve an Obsidian Power Source and bring it to Tabetha in Dustwallow Marsh.
  collect Obsidian Power Source##8053 |q 1956 |goto Uldaman - Dungeon -1,-1 |elite |tip {dropsfrom}Obsidian Sentinel
step
  note Look for a valuable necklace within the Uldaman dig site and bring it back to Dran Droffers in Orgrimmar. The necklace may be damaged.
  collect Shattered Necklace##7666 |q 2283 |goto Badlands 48.2,11 |tip {dropsfrom}Shadowforge Surveyor, Shadowforge Ruffian, Shadowforge Digger
step
  note Bring 10 Thick Leather to Jangdor Swiftstrider in Camp Mojache.
  talk Lhara##14846
  collect 10 Thick Leather##4304 |q 2854 |goto Elwynn Forest 41.2,69.9
step
  note Speak with stone watcher and learn what ancient lore it keeps. Once you have learned what lore it has to offer, activate the Discs of Norgannon.
  talk Lore Keeper of Norgannon##7172 |q 2278
step
  only Mage completed(1955)
  talk Tabetha##6546
  turnin Power in Uldaman##1956 |goto Dustwallow Marsh 46.06,57.09
step
  talk Dran Droffers##6986
  turnin Necklace Recovery##2283 |goto Orgrimmar 59.49,36.57
step
  talk Jangdor Swiftstrider##7854
  turnin Wild Leather Armor##2854 |goto Feralas 74.43,42.91
step
  turnin The Platinum Discs##2278 |goto Uldaman - Dungeon -1,-1
step
  talk Dran Droffers##6986
  accept Necklace Recovery, Take 2##2284 |goto Orgrimmar 59.49,36.57
step
  talk Jangdor Swiftstrider##7854
  accept Wild Leather Shoulders##2855 |goto Feralas 74.43,42.91
step
  click The Discs of Norgannon##131474
  accept The Platinum Discs##2280 |goto Uldaman - Dungeon -1,-1
step
  note Bring 6 Thick Armor Kits and a Wildvine to Jangdor Swiftstrider in Camp Mojache.
  collect 6 Thick Armor Kit##8173 |q 2855 |goto Uldaman - Dungeon -1,-1 |elite |tip {dropsfrom}Olaf
step
  note Find a clue as to the gems' whereabouts in the depths of Uldaman.
  talk Remains of a Paladin##6912
  turnin Necklace Recovery, Take 2##2284 |goto Uldaman - Dungeon -1,-1
step
  talk Jangdor Swiftstrider##7854
  turnin Wild Leather Shoulders##2855 |goto Feralas 74.43,42.91
step
  note Take the miniature version of the Discs of Norgannon to the one of the sages in Thunder Bluff.
  talk Sage Truthseeker##3978
  turnin The Platinum Discs##2280 |goto Thunder Bluff 34.4,46.87
step
  talk Remains of a Paladin##6912
  accept Translating the Journal##2318 |goto Uldaman - Dungeon -1,-1
step
  talk Sage Truthseeker##3978
  accept The Platinum Discs##2440 |goto Thunder Bluff 34.4,46.87
step
  note Find someone who can translate the paladin's journal. The closest location that might have someone is Kargath, in the Badlands.
  talk Jarkal Mossmeld##6868
  turnin Translating the Journal##2318 |goto Badlands 2.42,46.06
step
  note Take the reward voucher to Bena Winterhoof in Thunder Bluff.
  talk Bena Winterhoof##3009
  turnin The Platinum Discs##2440 |goto Thunder Bluff 46.62,33.17
step
  talk Jarkal Mossmeld##6868
  accept Translating the Journal##2338 |goto Badlands 2.42,46.06
step
  note Let Jarkal borrow the necklace. In exchange, he will translate the journal for you.
  talk Jarkal Mossmeld##6868
  turnin Translating the Journal##2338 |goto Badlands 2.42,46.06
step
  talk Jarkal Mossmeld##6868
  accept Find the Gems and Power Source##2339 |goto Badlands 2.42,46.06
step
  note Recover all three gems and a power source for the necklace from Uldaman, and then bring them to Jarkal Mossmeld in Kargath. Jarkal believes a power source might be found on the strongest construct present in Uldaman.
  collect Shattered Necklace Ruby##7669 |q 2339 |goto Uldaman - Dungeon -1,-1 |tip {dropsfrom}Shadowforge Cache
step
  talk Jarkal Mossmeld##6868
  turnin Find the Gems and Power Source##2339 |goto Badlands 2.42,46.06
step
  talk Jarkal Mossmeld##6868
  accept Deliver the Gems##2340 |goto Badlands 2.42,46.06
step
  note Deliver the Necklace and Gem Salvage to Dran Droffers in Orgrimmar.
  talk Dran Droffers##6986
  turnin Deliver the Gems##2340 |goto Orgrimmar 59.49,36.57
step
  talk Dran Droffers##6986
  accept Necklace Recovery, Take 3##2341 |goto Orgrimmar 59.49,36.57
step
  note Visit Jarkal Mossmeld in Kargath to see if he was successful.
  talk Jarkal Mossmeld##6868
  turnin Necklace Recovery, Take 3##2341 |goto Badlands 2.42,46.06
]])
