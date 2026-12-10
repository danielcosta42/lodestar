-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Leveling/Horde/Thousand Needles (37-41)", {
	faction = "Horde",
	author = "Lodestar Generator",
	next = "Leveling/Horde/Swamp of Sorrows (35-44)",
	rev = "783263cb",
}, [[
step
  ding 36
step
  only completed(1176)
  talk Pozzik##4630
  accept Goblin Sponsorship##1178 |goto Thousand Needles 80.18,75.88
step
  only completed(1183)
  talk Pozzik##4630
  accept The Eighteenth Pilot##1186 |goto Thousand Needles 80.18,75.88
step
  only completed(1183)
  note Speak with Razzeric on the Shimmering Flats.
  talk Razzeric##4706
  turnin The Eighteenth Pilot##1186 |goto Thousand Needles 80.33,76.09
step
  only completed(1183)
  talk Razzeric##4706
  accept Razzeric's Tweaking##1187 |goto Thousand Needles 80.33,76.09
step
  only completed(1137)
  talk Pozzik##4630
  accept Keeping Pace##1190 |goto Thousand Needles 80.18,75.88
step
  only completed(1119) not completed(1121) not haveq(1121)
  talk Kravel Koalbeard##4452
  accept Get the Gnomes Drunk##1120 |goto Thousand Needles 77.79,77.27
step
  only completed(1119) not completed(1121) not haveq(1121)
  note Bring the Fool's Stout to the Gnome Pit Boss.
  talk Gnome Pit Boss##4495
  turnin Get the Gnomes Drunk##1120 |goto Thousand Needles 77.56,76.94
step
  only completed(1137)
  note Have Zamek create a diversion, then steal Rizzle's plans for Pozzik on the Shimmering Flats.
  click Rizzle's Unguarded Plans##20805
  turnin Keeping Pace##1190 |goto Thousand Needles 77.21,77.39
step
  only completed(1137)
  click Rizzle's Unguarded Plans##20805
  accept Rizzle's Schematics##1194 |goto Thousand Needles 77.21,77.39
step
  only completed(1137)
  note Bring the Sample of Indurium Ore to Pozzik on the Shimmering Flats.
  talk Pozzik##4630
  turnin Rizzle's Schematics##1194 |goto Thousand Needles 80.18,75.88
step
  only completed(1176)
  note Speak to Gazlowe in Ratchet.
  talk Gazlowe##3391
  turnin Goblin Sponsorship##1178 |goto The Barrens 62.68,36.23 |tip {turninat}The Barrens
step
  only completed(1183)
  note Retrieve the Seaforium Booster for Razzeric in the Shimmering Flats.
  collect Seaforium Booster##5862 |q 1187 |goto Dustwallow Marsh 54.07,56.49 |tip {dropsfrom}Gizmorium Shipping Crate
step
  only completed(1183)
  talk Razzeric##4706
  turnin Razzeric's Tweaking##1187 |goto Thousand Needles 80.33,76.09
step
  only completed(1183)
  talk Razzeric##4706
  accept Safety First##1188 |goto Thousand Needles 80.33,76.09
step
  note {travel}Swamp of Sorrows
  goto Swamp of Sorrows 47.74,55.2
]])
