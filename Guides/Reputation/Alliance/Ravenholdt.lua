-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Reputation/Alliance/Ravenholdt", {
	faction = "Alliance",
	author = "Lodestar Generator",
	rev = "84ea65e2",
}, [[
step
  only Rogue
  talk Master Mathias Shaw##332 |goto Stormwind City 78.31,70.74 |tip They give you the item that starts the quest.
  accept The Manor, Ravenholdt##6681 |goto Stormwind City 78.31,70.74
step
  only Rogue
  note Take the Seal of Ravenholdt to Fahrad at Ravenholdt Manor, hidden away in the hills of Hillsbrad.
  talk Ravenholdt##13936 |q 6681 |goto Hillsbrad Foothills 78.64,17.84
step
  only Rogue
  talk Fahrad##6707
  turnin The Manor, Ravenholdt##6681 |goto Alterac Mountains 84.45,80.32
step
  only Rogue
  talk Myrokos Silentform##13085
  accept Syndicate Sabotage##96779 |goto Alterac Mountains 84.93,80.38
step
  only Rogue
  note Find Lord Tomas inside Durnholde Keep, in Hillsbrad Foothills, and kill him. Then, return to Myrokos Silentform.
  kill Lord Tomas##266216 |q 96779 |goto Hillsbrad Foothills 79.99,45.79
step
  only Rogue
  talk Myrokos Silentform##13085
  turnin Syndicate Sabotage##96779 |goto Alterac Mountains 84.93,80.38
step
  only Rogue
  talk Myrokos Silentform##13085
  accept What's the Big Idea?##96781 |goto Alterac Mountains 84.93,80.38
step
  only Rogue
  note Steal Barton's Scouting Report by pickpocketing it from him. Then, bring the report to Myrokos Silentform at Ravenholdt Manor.
  collect Barton's Scouting Report##275482 |q 96781 |goto Alterac Mountains 61.95,45.41 |tip {dropsfrom}Barton
step
  only Rogue
  talk Myrokos Silentform##13085
  turnin What's the Big Idea?##96781 |goto Alterac Mountains 84.93,80.38
step
  only Rogue
  talk Myrokos Silentform##13085
  accept Covert Extraction##96782 |goto Alterac Mountains 84.93,80.38
step
  only Rogue
  note Find the Blade of House Perenolde and the Royal Aegis of Perenolde among the ruins of Alterac. Then, bring them to Myrokos Silentform.
  collect Blade of House Perenolde##275635 |q 96782/1 |goto Alterac Mountains 38.53,57.94
  collect Royal Aegis of Perenolde##275636 |q 96782 |goto Alterac Mountains 41.41,40.19
step
  only Rogue
  talk Myrokos Silentform##13085
  turnin Covert Extraction##96782 |goto Alterac Mountains 84.93,80.38
step
  only Rogue
  talk Myrokos Silentform##13085
  accept A Way In##96783 |goto Alterac Mountains 84.93,80.38
step
  only Rogue
  note Steal a Syndicate uniform from Northfold Manor to infiltrate Stromgarde Keep.
  turnin A Way In##96783 |goto Arathi Highlands 32.29,26.57
step
  only Rogue
  click Syndicate Footlocker##656157
  accept Master of Disguise##96784 |goto Arathi Highlands 32.29,26.57
step
  only Rogue
  note While disguised as a member of the Syndicate, find someone inside Stromgarde Keep who knows about the secret deal.
  talk Anastasia Miller##266847
  turnin Master of Disguise##96784 |goto Arathi Highlands 26.81,64.44
step
  only Rogue
  talk Anastasia Miller##266847
  accept Ain't No Telling##96785 |goto Arathi Highlands 26.81,64.44
step
  only Rogue
  note Find something within Stromgarde Keep to convince Anastasia to give up details of the secret deal.
  collect Stolen Funds##275709 |q 96785 |goto Arathi Highlands 29.47,65.03 |tip {dropsfrom}Anastasia's Stash
step
  only Rogue
  talk Anastasia Miller##266847
  turnin Ain't No Telling##96785 |goto Arathi Highlands 26.81,64.44
step
  only Rogue
  talk Anastasia Miller##266847
  accept The Syndicate Sting##96786 |goto Arathi Highlands 26.81,64.44
step
  only Rogue
  note Break up the secret deal, and take the object being traded to the Syndicate. Then, return to Myrokos Silentform at Ravenholdt Manor.
  collect Intercepted Shipment##275882 |q 96786 |goto Arathi Highlands 15.52,42.88 |tip {dropsfrom}Secret Shipment
step
  only Rogue
  talk Myrokos Silentform##13085
  turnin The Syndicate Sting##96786 |goto Alterac Mountains 84.93,80.38
step
  only Rogue
  talk Osborne the Night Man##918
  accept A Simple Request##8233 |goto Stormwind City 77.43,65.31
step
  only Rogue
  note Speak with Lord Jorach Ravenholdt in Ravenholdt Manor.
  talk Lord Jorach Ravenholdt##6768
  turnin A Simple Request##8233 |goto Alterac Mountains 86.02,78.88
step
  only Rogue
  talk Lord Jorach Ravenholdt##6768
  accept Sealed Azure Bag##8234 |goto Alterac Mountains 86.02,78.88
step
  only Rogue
  note Retrieve the Sealed Azure Bag from the Timbermaw Shaman in Azshara. Then take the bag to Archmage Xylem, also found in Azshara.
  collect Sealed Azure Bag##19775 |q 8234 |goto Azshara 44.78,22.51 |tip {dropsfrom}Timbermaw Shaman, Blackmaw Shaman
step
  only Rogue
  talk Archmage Xylem##8379
  turnin Sealed Azure Bag##8234 |goto Azshara 29.25,40.21
step
  only Rogue
  talk Archmage Xylem##8379
  accept Encoded Fragments##8235 |goto Azshara 29.25,40.21
step
  only Rogue
  note Bring 10 Encoded Fragments to Archmage Xylem in Azshara.
  collect 10 Encoded Fragment##20023 |q 8235 |goto Azshara 71.73,29.47 |tip {dropsfrom}Forest Ooze
step
  only Rogue
  talk Archmage Xylem##8379
  turnin Encoded Fragments##8235 |goto Azshara 29.25,40.21
step
  only Rogue
  talk Archmage Xylem##8379
  accept The Azure Key##8236 |goto Azshara 29.25,40.21
step
  only Rogue
  note Return the Azure Key to Lord Jorach Ravenholdt.
  collect Azure Key##20022 |q 8236 |goto The Temple of Atal'Hakkar - Dungeon -1,-1 |elite |tip {dropsfrom}Morphaz
step
  only Rogue
  talk Lord Jorach Ravenholdt##6768
  turnin The Azure Key##8236 |goto Alterac Mountains 86.02,78.88
step
  only Rogue
  talk Ravenholdt Guard##6766
  accept Syndicate Emblems##6701 |goto Alterac Mountains 84.59,78.71
step
  only Rogue
  collect Syndicate Emblem##17124 |q 6701 |goto Alterac Mountains 39.62,15.8 |tip {dropsfrom}Syndicate Assassin, Syndicate Footpad, Syndicate Spy
step
  only Rogue
  talk Ravenholdt Guard##6766
  turnin Syndicate Emblems##6701 |goto Alterac Mountains 84.59,78.71
step
  talk Fahrad##6707
  accept Junkboxes Needed##8249 |goto Alterac Mountains 84.45,80.32
step
  collect Heavy Junkbox##16885 |q 8249 |goto Dustwallow Marsh 66.82,50.1 |tip {dropsfrom}Theramore Guard
step
  talk Fahrad##6707
  turnin Junkboxes Needed##8249 |goto Alterac Mountains 84.45,80.32
step
  talk Fahrad##6707
  accept Junkboxes Needed##98529 |goto Alterac Mountains 84.45,80.32
step
  talk Fahrad##6707
  turnin Junkboxes Needed##98529 |goto Alterac Mountains 84.45,80.32
]])
