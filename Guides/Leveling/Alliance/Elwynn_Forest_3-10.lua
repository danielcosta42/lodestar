-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Leveling/Alliance/Elwynn Forest (3-10)", {
	faction = "Alliance",
	author = "Lodestar Generator",
	next = "Leveling/Alliance/Westfall (10-16)",
	rev = "e9fc137d",
}, [[
step
  only level>=1
  talk Deputy Willem##823
  accept A Threat Within##783 |goto Elwynn Forest 48.17,42.94
step
  only haveq(783)
  note Speak with Marshal McBride.
  talk Marshal McBride##197
  turnin A Threat Within##783 |goto Elwynn Forest 48.92,41.61
step
  only completed(783) level>=1
  talk Marshal McBride##197
  accept Kobold Camp Cleanup##7 |goto Elwynn Forest 48.92,41.61
step
  only completed(783) level>=1
  talk Deputy Willem##823
  accept Eagan Peltskinner##5261 |goto Elwynn Forest 48.17,42.94
step
  only haveq(5261)
  note Speak with Eagan Peltskinner.
  talk Eagan Peltskinner##196
  turnin Eagan Peltskinner##5261 |goto Elwynn Forest 48.94,40.16
step
  only level>=1
  talk Eagan Peltskinner##196
  accept Wolves Across the Border##33 |goto Elwynn Forest 48.94,40.16
step
  only haveq(33)
  note Bring 8 pieces of Tough Wolf Meat to Eagan Peltskinner outside Northshire Abbey.
  collect 8 Tough Wolf Meat##750 |q 33 |goto Elwynn Forest 49.41,37.75 |tip {dropsfrom}Timber Wolf, Young Wolf
step
  only haveq(33)
  talk Eagan Peltskinner##196
  turnin Wolves Across the Border##33 |goto Elwynn Forest 48.94,40.16
step
  only completed(783)
  talk Deputy Willem##823
  accept Brotherhood of Thieves##18 |goto Elwynn Forest 48.17,42.94
step
  only Warlock not completed(1599) not haveq(1599)
  talk Drusilla La Salle##459
  accept The Stolen Tome##1598 |goto Elwynn Forest 49.87,42.65
step
  only haveq(18)
  note Bring 12 Red Burlap Bandanas to Deputy Willem outside the Northshire Abbey.
  collect 12 Red Burlap Bandana##752 |q 18 |goto Elwynn Forest 54.14,47.84 |tip {dropsfrom}Defias Thug
step
  only Warlock not completed(1599) not haveq(1599)
  note Retrieve the Powers of the Void for Drusilla La Salle.
  collect Powers of the Void##6785 |q 1598 |goto Elwynn Forest 56.71,43.96 |tip {dropsfrom}Stolen Books
step
  only haveq(18)
  talk Deputy Willem##823
  turnin Brotherhood of Thieves##18 |goto Elwynn Forest 48.17,42.94
step
  only Warlock not completed(1599) not haveq(1599)
  talk Drusilla La Salle##459
  turnin The Stolen Tome##1598 |goto Elwynn Forest 49.87,42.65
step
  only completed(18)
  talk Deputy Willem##823
  accept Milly Osworth##3903 |goto Elwynn Forest 48.17,42.94
step
  only completed(18)
  talk Milly Osworth##9296
  accept Milly's Harvest##3904 |goto Elwynn Forest 50.69,39.35
step
  only completed(18)
  talk Deputy Willem##823
  accept Bounty on Garrick Padfoot##6 |goto Elwynn Forest 48.17,42.94
step
  talk Falkhaan Isenstrider##6774
  accept Rest and Relaxation##2158 |goto Elwynn Forest 45.56,47.74
step
  only haveq(3904)
  note Bring 8 crates of Milly's Harvest to Milly Osworth at Northshire Abbey.
  collect 8 Milly's Harvest##11119 |q 3904 |goto Elwynn Forest 53.93,48.78
step
  only haveq(3903)
  note Speak with Milly Osworth.
  talk Milly Osworth##9296
  turnin Milly Osworth##3903 |goto Elwynn Forest 50.69,39.35
step
  only haveq(3904)
  talk Milly Osworth##9296
  turnin Milly's Harvest##3904 |goto Elwynn Forest 50.69,39.35
step
  only completed(3904)
  talk Milly Osworth##9296
  accept Grape Manifest##3905 |goto Elwynn Forest 50.69,39.35
step
  only haveq(3905)
  note Bring the Grape Manifest to Brother Neals in Northshire Abbey.
  talk Brother Neals##952
  turnin Grape Manifest##3905 |goto Elwynn Forest 49.47,41.59
step
  only haveq(7)
  note Kill 10 Kobold Vermin, then return to Marshal McBride.
  kill Kobold Vermin##6 |q 7 |goto Elwynn Forest 49.17,36.55
step
  only hasitem(247834)
  use Nibbled-On Book##247834 |tip It starts the quest.
  accept Nibbled-On Book##91741
step
  only haveq(7)
  talk Marshal McBride##197
  turnin Kobold Camp Cleanup##7 |goto Elwynn Forest 48.92,41.61
step
  only haveq(91741)
  note Return the book to Brother Paxton.
  talk Brother Paxton##951
  turnin Nibbled-On Book##91741 |goto Elwynn Forest 49.61,40.41
step
  only completed(7)
  talk Marshal McBride##197
  accept Investigate Echo Ridge##15 |goto Elwynn Forest 48.92,41.61
step
  only Human Warrior completed(7)
  talk Marshal McBride##197
  accept Simple Letter##3100 |goto Elwynn Forest 48.92,41.61
step
  only Human Paladin completed(7)
  talk Marshal McBride##197
  accept Consecrated Letter##3101 |goto Elwynn Forest 48.92,41.61
step
  only Human Rogue completed(7)
  talk Marshal McBride##197
  accept Encrypted Letter##3102 |goto Elwynn Forest 48.92,41.61
step
  only Human Priest completed(7)
  talk Marshal McBride##197
  accept Hallowed Letter##3103 |goto Elwynn Forest 48.92,41.61
step
  only Human Mage completed(7)
  talk Marshal McBride##197
  accept Glyphic Letter##3104 |goto Elwynn Forest 48.92,41.61
step
  only Human Warlock completed(7)
  talk Marshal McBride##197
  accept Tainted Letter##3105 |goto Elwynn Forest 48.92,41.61
step
  only completed(91741)
  talk Brother Paxton##951
  accept Book Inventory##92124 |goto Elwynn Forest 49.61,40.41
step
  only Human Hunter completed(7)
  talk Marshal McBride##197
  accept A Scribbled Letter##92479 |goto Elwynn Forest 48.92,41.61
step
  only Human Warrior haveq(3100)
  note Read the Simple Letter and speak to Llane Beshere in Northshire Abbey.
  talk Llane Beshere##911
  turnin Simple Letter##3100 |goto Elwynn Forest 50.24,42.29
step
  only Human Paladin haveq(3101)
  note Read the Consecrated Letter and speak to Brother Sammuel in Northshire Abbey.
  talk Brother Sammuel##925
  turnin Consecrated Letter##3101 |goto Elwynn Forest 50.43,42.12
step
  only Human Rogue haveq(3102)
  note Read the Encrypted Letter and speak to Jorik Kerridan in the stable behind Northshire Abbey.
  talk Jorik Kerridan##915
  turnin Encrypted Letter##3102 |goto Elwynn Forest 50.31,39.92
step
  only Human Priest haveq(3103)
  note Read the Hallowed Letter and speak to Priestess Anetta in Northshire Abbey.
  talk Priestess Anetta##375
  turnin Hallowed Letter##3103 |goto Elwynn Forest 49.81,39.49
step
  only Human Mage haveq(3104)
  note Read the Glyphic Letter and speak to Khelden Bremen inside Northshire Abbey.
  talk Khelden Bremen##198
  turnin Glyphic Letter##3104 |goto Elwynn Forest 49.66,39.4
step
  only Human Warlock haveq(3105)
  note Read the Tainted Letter and speak to Drusilla La Salle next to Northshire Abbey.
  talk Drusilla La Salle##459
  turnin Tainted Letter##3105 |goto Elwynn Forest 49.87,42.65
step
  only haveq(92124)
  note Speak to Daniel, Brother Paxton's assistant in the library.
  talk Daniel##247229
  turnin Book Inventory##92124 |goto Elwynn Forest 49.48,40.67
step
  only Human Hunter haveq(92479)
  note Read the Scribbled Letter and speak to Tordrin Stemblade in Northshire Abbey.
  talk Tordrin Sternblade##248415
  turnin A Scribbled Letter##92479 |goto Elwynn Forest 51.21,40.8
step
  only completed(92124)
  talk Brother Paxton##951
  accept Rascally Rodents##91743 |goto Elwynn Forest 49.61,40.41
step
  only haveq(15)
  note Kill 10 Kobold Workers, then report back to Marshal McBride.
  kill Kobold Worker##257 |q 15 |goto Elwynn Forest 48.09,34.03
step
  only haveq(91743)
  note Retrieve 8 Stolen Books from kobolds in Northshire Valley and return them to Brother Paxton.
  collect 8 Stolen Book##247839 |q 91743 |goto Elwynn Forest 49.17,36.55 |tip {dropsfrom}Kobold Vermin, Kobold Worker, Kobold Laborer
step
  only haveq(15)
  talk Marshal McBride##197
  turnin Investigate Echo Ridge##15 |goto Elwynn Forest 48.92,41.61
step
  only haveq(91743)
  talk Brother Paxton##951
  turnin Rascally Rodents##91743 |goto Elwynn Forest 49.61,40.41
step
  only completed(91743)
  talk Brother Paxton##951
  accept Mining Consultant##91745 |goto Elwynn Forest 49.61,40.41
step
  only completed(15)
  talk Marshal McBride##197
  accept Skirmish at Echo Ridge##21 |goto Elwynn Forest 48.92,41.61
step
  only haveq(91745)
  note Talk to Kelsey Fargo outside the Echo Ridge Mine in Northshire Valley.
  talk Kelsey Fargo##247226
  turnin Mining Consultant##91745 |goto Elwynn Forest 47.18,32.16
step
  only completed(91745)
  talk Kelsey Fargo##247226
  accept The Big Picture##91752 |goto Elwynn Forest 47.18,32.16
step
  only haveq(21)
  note Kill 12 Kobold Laborers, then return to Marshal McBride at Northshire Abbey.
  kill Kobold Laborer##80 |q 21 |goto Elwynn Forest 48.47,28.05
step
  only haveq(91752)
  note Retrieve a Sack of "Picture" Books from Shinyfinder Narf. Bring the sack to Marshal McBride just inside Northshire's Abbey.
  kill Shinyfinder Narf##248362 |q 91752 |goto Elwynn Forest 49.22,28.01 |elite
  collect Sack of "Picture" Books##247886 |q 91752 |goto Elwynn Forest 49.22,28.01
step
  only haveq(21)
  talk Marshal McBride##197
  turnin Skirmish at Echo Ridge##21 |goto Elwynn Forest 48.92,41.61
step
  only haveq(91752)
  talk Marshal McBride##197
  turnin The Big Picture##91752 |goto Elwynn Forest 48.92,41.61
step
  only completed(91752)
  talk Marshal McBride##197
  accept Follow That Kobold!##91758 |goto Elwynn Forest 48.92,41.61
step
  only completed(21)
  talk Marshal McBride##197
  accept Report to Goldshire##54 |goto Elwynn Forest 48.92,41.61
step
  only not completed(96628) not completed(96630) not completed(96638) not completed(96652) not completed(96656) not completed(96659) not haveq(96628) not haveq(96630) not haveq(96638) not haveq(96652) not haveq(96656) not haveq(96659) completed(21)
  talk Marshal McBride##197
  accept The Adventurer##96627 |goto Elwynn Forest 48.92,41.61
step
  only Human Priest
  talk Priestess Anetta##375
  accept In Favor of the Light##5623 |goto Elwynn Forest 49.81,39.49
step
  only haveq(91758)
  note Speak to Tordrin Sternblade near the stable behind Northshire's Abbey.
  talk Tordrin Sternblade##248415
  turnin Follow That Kobold!##91758 |goto Elwynn Forest 51.21,40.8
step
  only completed(91758)
  talk Tordrin Sternblade##248415
  accept Shhh! We're Hunting Kobolds##91772 |goto Elwynn Forest 51.21,40.8
step
  only haveq(6)
  note Kill Garrick Padfoot and bring his head to Deputy Willem at Northshire Abbey.
  collect Garrick's Head##182 |q 6 |goto Elwynn Forest 57.52,48.25 |tip {dropsfrom}Garrick Padfoot
step
  only haveq(6)
  talk Deputy Willem##823
  turnin Bounty on Garrick Padfoot##6 |goto Elwynn Forest 48.17,42.94
step
  only haveq(91772)
  note Follow the kobold tracks and report to Marshal Dughan in Goldshire with your findings and the Kobold Tracking Kit.
  click Kobold Tracks##563442 |q 91772 |goto Elwynn Forest 45.76,56.45
step
  only haveq(54)
  note Take Marshal McBride's Documents to Marshal Dughan in Goldshire.
  talk Marshal Dughan##240
  turnin Report to Goldshire##54 |goto Elwynn Forest 42.11,65.93
step
  note Speak with Innkeeper Farley at the Lion's Pride Inn.
  talk Innkeeper Farley##295
  turnin Rest and Relaxation##2158 |goto Elwynn Forest 43.77,65.8
step
  only Human Priest
  note Speak to Priestess Josetta in Elwynn Forest.
  talk Priestess Josetta##377
  turnin In Favor of the Light##5623 |goto Elwynn Forest 43.28,65.72
step
  only haveq(91772)
  talk Marshal Dughan##240
  turnin Shhh! We're Hunting Kobolds##91772 |goto Elwynn Forest 42.11,65.93
step
  only not completed(96628) not completed(96630) not completed(96638) not completed(96652) not completed(96656) not completed(96659) not haveq(96628) not haveq(96630) not haveq(96638) not haveq(96652) not haveq(96656) not haveq(96659) haveq(96627)
  note Speak to Sam Sarsparilla near Goldshire.
  talk Sam Sarsaparilla##263399
  turnin The Adventurer##96627 |goto Elwynn Forest 44.9,63.36
step
  only completed(91772) level>=6
  talk Marshal Dughan##240
  accept Book Return##91775 |goto Elwynn Forest 42.11,65.93
step
  only not completed(96101) not completed(96604) not completed(96605) not completed(96606) not completed(96607) not completed(96608) not haveq(96101) not haveq(96604) not haveq(96605) not haveq(96606) not haveq(96607) not haveq(96608)
  talk Sam Sarsaparilla##263399
  accept The Great Outdoors##95998 |goto Elwynn Forest 44.9,63.36
step
  talk Remy "Two Times"##241
  accept Gold Dust Exchange##47 |goto Elwynn Forest 42.14,67.26
step
  talk William Pestle##253
  accept Kobold Candles##60 |goto Elwynn Forest 43.32,65.7
step
  talk Marshal Dughan##240
  accept The Fargodeep Mine##62 |goto Elwynn Forest 42.11,65.93
step
  only Human Priest
  talk Priestess Josetta##377
  accept Garments of the Light##5624 |goto Elwynn Forest 43.28,65.72
step
  only not completed(96101) not completed(96604) not completed(96605) not completed(96606) not completed(96607) not completed(96608) not haveq(96101) not haveq(96604) not haveq(96605) not haveq(96606) not haveq(96607) not haveq(96608)
  note Sit near Sam's Basic Campfire and wait until you receive the Boosted Rest buff.
  click Basic Campfire##460003 |q 95998 |goto Elwynn Forest 44.94,63.2
step
  only not completed(96101) not completed(96604) not completed(96605) not completed(96606) not completed(96607) not completed(96608) not haveq(96101) not haveq(96604) not haveq(96605) not haveq(96606) not haveq(96607) not haveq(96608)
  talk Sam Sarsaparilla##263399
  turnin The Great Outdoors##95998 |goto Elwynn Forest 44.9,63.36
step
  only not completed(96629) not completed(96634) not completed(96646) not completed(96655) not completed(96658) not completed(96661) not haveq(96629) not haveq(96634) not haveq(96646) not haveq(96655) not haveq(96658) not haveq(96661)
  talk Sam Sarsaparilla##263399
  accept Camping 101: Cooking##96626 |goto Elwynn Forest 44.9,63.36
step
  only not completed(96629) not completed(96634) not completed(96646) not completed(96655) not completed(96658) not completed(96661) not haveq(96629) not haveq(96634) not haveq(96646) not haveq(96655) not haveq(96658) not haveq(96661)
  note Speak with Tomas in Goldshire to learn to become a cook.
  talk Tomas##1430 |q 96626 |goto Elwynn Forest 44.37,65.99
step
  only not completed(96629) not completed(96634) not completed(96646) not completed(96655) not completed(96658) not completed(96661) not haveq(96629) not haveq(96634) not haveq(96646) not haveq(96655) not haveq(96658) not haveq(96661)
  talk Tomas##1430
  turnin Camping 101: Cooking##96626 |goto Elwynn Forest 44.37,65.99
step
  note Explore the Fargodeep Mine, then return to Marshal Dughan in Goldshire.
  goto Elwynn Forest 40.56,82.26 |tip Scout through the Fargodeep Mine
step
  only haveq(91775)
  note Find 6 Lost Books and "Fun with Elementals" and return them to Marshal Dughan.
  kill Nimsy##248464 |q 91775/1 |goto Elwynn Forest 41.62,79.9 |elite
  collect Picture Book: Fun with Elementals##248002 |q 91775/1 |goto Elwynn Forest 41.62,79.9
  collect 6 Lost Book##248001 |q 91775 |goto Elwynn Forest 60.91,59.71 |tip {dropsfrom}Kobold Miner, Kobold Tunneler
step
  only haveq(91775)
  talk Marshal Dughan##240
  turnin Book Return##91775 |goto Elwynn Forest 42.11,65.93
step
  talk "Auntie" Bernice Stonefield##246
  accept Lost Necklace##85 |goto Elwynn Forest 34.49,84.25
step
  note Speak with Billy Maclure.
  talk Billy Maclure##247
  turnin Lost Necklace##85 |goto Elwynn Forest 43.13,85.72
step
  talk Billy Maclure##247
  accept Pie for Billy##86 |goto Elwynn Forest 43.13,85.72
step
  talk Maybell Maclure##251
  accept Young Lovers##106 |goto Elwynn Forest 43.15,89.62
step
  note Give Maybell's Love Letter to Tommy Joe Stonefield.
  talk Tommy Joe Stonefield##252
  turnin Young Lovers##106 |goto Elwynn Forest 29.84,86
step
  talk Tommy Joe Stonefield##252
  accept Speak with Gramma##111 |goto Elwynn Forest 29.84,86
step
  note Bring 4 Chunks of Boar Meat to Auntie Bernice Stonefield at the Stonefield's Farm.
  collect 4 Chunk of Boar Meat##769 |q 86 |goto Elwynn Forest 38.56,86.16 |tip {dropsfrom}Stonetusk Boar, Porcine Entourage, Rockhide Boar
step
  talk "Auntie" Bernice Stonefield##246
  turnin Pie for Billy##86 |goto Elwynn Forest 34.49,84.25
step
  note Speak with Gramma Stonefield.
  talk Gramma Stonefield##248
  turnin Speak with Gramma##111 |goto Elwynn Forest 34.94,83.86
step
  talk "Auntie" Bernice Stonefield##246
  accept Back to Billy##84 |goto Elwynn Forest 34.49,84.25
step
  talk Gramma Stonefield##248
  accept Note to William##107 |goto Elwynn Forest 34.94,83.86
step
  note Bring the Pork Belly Pie to Billy Maclure at the Maclure Vineyards.
  talk Billy Maclure##247
  turnin Back to Billy##84 |goto Elwynn Forest 43.13,85.72
step
  talk Marshal Dughan##240
  turnin The Fargodeep Mine##62 |goto Elwynn Forest 42.11,65.93
step
  note Take Gramma Stonefield's Note to William Pestle.
  talk William Pestle##253
  turnin Note to William##107 |goto Elwynn Forest 43.32,65.7
step
  talk William Pestle##253
  accept Collecting Kelp##112 |goto Elwynn Forest 43.32,65.7
step
  only completed(91775)
  talk Marshal Dughan##240
  accept Rare Books##91777 |goto Elwynn Forest 42.11,65.93
step
  talk Jason Mathers##383
  accept A Net Disaster##99127 |goto Elwynn Forest 47.46,62.18
step
  talk Lee Brown##1651
  accept Bottles and Baubles##99143 |goto Elwynn Forest 47.61,62.32
step
  only Human Priest
  note Find Guard Roberts and heal his wounds using Lesser Heal (Rank 2). Afterwards, grant him Power Word: Fortitude and then return to Priestess Josetta in Goldshire.
  talk Guard Roberts##12423 |q 5624 |goto Elwynn Forest 48.15,68.05
step
  only Human Priest
  talk Priestess Josetta##377
  turnin Garments of the Light##5624 |goto Elwynn Forest 43.28,65.72
step
  note Check the fishing traps in Crystal Lake.
  collect Half-Eaten Fish##286205 |q 99127 |goto Elwynn Forest 48.87,64.86 |tip {dropsfrom}Fishing Trap
step
  talk Jason Mathers##383
  turnin A Net Disaster##99127 |goto Elwynn Forest 47.46,62.18
step
  talk Jason Mathers##383
  accept Slimy Menace##99128 |goto Elwynn Forest 47.46,62.18
step
  note Bring 4 Crystal Kelp Fronds to William Pestle in Goldshire.
  collect 4 Crystal Kelp Frond##1256 |q 112 |goto Elwynn Forest 54.9,66.75 |tip {dropsfrom}Murloc, Murloc Streamrunner
step
  note Kill 7 Murlocs and 4 Murloc Streamrunner at Crystal Lake, then return to Jason Mathers.
  kill Murloc##285 |q 99128/1 |goto Elwynn Forest 54.9,66.75
  kill Murloc Streamrunner##735 |q 99128 |goto Elwynn Forest 51.98,66.25
step
  note Collect 6 pieces of shiny junk from the nearby Murloc camp.
  collect 6 Shiny Junk##286209 |q 99143 |goto Elwynn Forest 55.72,67.03 |tip {dropsfrom}Junk Pile
step
  talk Jason Mathers##383
  turnin Slimy Menace##99128 |goto Elwynn Forest 47.46,62.18
step
  talk Lee Brown##1651
  turnin Bottles and Baubles##99143 |goto Elwynn Forest 47.61,62.32
step
  talk Jason Mathers##383
  accept A Man About a Murloc##99129 |goto Elwynn Forest 47.46,62.18
step
  talk William Pestle##253
  turnin Collecting Kelp##112 |goto Elwynn Forest 43.32,65.7
step
  note Speak with Remy "Two Times" about Jason's murloc problems.
  talk Remy "Two Times"##241
  turnin A Man About a Murloc##99129 |goto Elwynn Forest 42.14,67.26
step
  talk William Pestle##253
  accept The Escape##114 |goto Elwynn Forest 43.32,65.7
step
  talk Remy "Two Times"##241
  accept An Enticing Offer##99130 |goto Elwynn Forest 42.14,67.26
step
  note Take the Invisibility Liquor to Maybell Maclure.
  talk Maybell Maclure##251
  turnin The Escape##114 |goto Elwynn Forest 43.15,89.62
step
  talk Billy Maclure##247
  accept Goldtooth##87 |goto Elwynn Forest 43.13,85.72
step
  note Bring Bernice's Necklace to "Auntie" Bernice Stonefield at the Stonefield Farm.
  collect Bernice's Necklace##981 |q 87 |goto Elwynn Forest 41.71,78.03 |tip {dropsfrom}Goldtooth
step
  talk "Auntie" Bernice Stonefield##246
  turnin Goldtooth##87 |goto Elwynn Forest 34.49,84.25
step
  talk Ma Stonefield##244
  accept Princess Must Die!##88 |goto Elwynn Forest 34.66,84.48
step
  note Collect 6 Vials of Animal Blood and 18 Duskweed Petals for murloc bait, then return to Remy "Two Times" in Goldshire.
  collect 6 Vial of Animal Blood##286215 |q 99130/1 |goto Elwynn Forest 38.56,86.16 |tip {dropsfrom}Stonetusk Boar, Young Forest Bear
  collect 18 Duskweed Petal##286214 |q 99130 |goto Elwynn Forest 41.22,86.01 |tip {dropsfrom}Overgrown Duskweed
step
  talk Remy "Two Times"##241
  turnin An Enticing Offer##99130 |goto Elwynn Forest 42.14,67.26
step
  talk Remy "Two Times"##241
  accept Baited for Success##99131 |goto Elwynn Forest 42.14,67.26
step
  talk Remy "Two Times"##241
  accept A Fishy Peril##40 |goto Elwynn Forest 42.14,67.26
step
  talk Marshal Dughan##240
  accept The Jasperlode Mine##76 |goto Elwynn Forest 42.11,65.93
step
  note Remy "Two Times" wants you to speak with Marshal Dughan in Goldshire.
  talk Marshal Dughan##240
  turnin A Fishy Peril##40 |goto Elwynn Forest 42.11,65.93
step
  talk Marshal Dughan##240
  accept Further Concerns##35 |goto Elwynn Forest 42.11,65.93
step
  note Return to Jason Mathers.
  talk Jason Mathers##383
  turnin Baited for Success##99131 |goto Elwynn Forest 47.46,62.18
step
  note Bring 10 Gold Dust to Remy "Two Times" in Goldshire. Gold Dust is gathered from Kobolds in Elwynn Forest.
  collect 10 Gold Dust##773 |q 47 |goto Elwynn Forest 60.91,59.71 |tip {dropsfrom}Kobold Miner, Kobold Tunneler, Kobold Geomancer
step
  note Bring 8 Large Candles to William Pestle in Goldshire.
  collect 8 Large Candle##772 |q 60 |goto Elwynn Forest 60.91,59.71 |tip {dropsfrom}Kobold Miner, Kobold Tunneler, Kobold Geomancer
step
  note Explore the Jasperlode Mine, then report back to Marshal Dughan in Goldshire.
  goto Elwynn Forest 61.93,53.16 |tip Scout through the Jasperlode Mine
step
  only haveq(91777)
  note Recover "Geomancy for Curious Young Wizards" and "Arcane Explainer: Magical Stuff in Simple Words" and return them to Brother Paxton inside Northshire's Abbey.
  collect Geomancy for Curious Young Wizards##248003 |q 91777 |goto Elwynn Forest 64.49,56.55 |tip {dropsfrom}Kobold Geomancer, Geosculptor Yip
step
  only hasitem(1307)
  use Gold Pickup Schedule##1307 |tip It starts the quest.
  accept The Collector##123
step
  only haveq(91777)
  talk Brother Paxton##951
  turnin Rare Books##91777 |goto Elwynn Forest 49.61,40.41
step
  talk Remy "Two Times"##241
  turnin Gold Dust Exchange##47 |goto Elwynn Forest 42.14,67.26
step
  talk William Pestle##253
  turnin Kobold Candles##60 |goto Elwynn Forest 43.32,65.7
step
  talk Marshal Dughan##240
  turnin The Jasperlode Mine##76 |goto Elwynn Forest 42.11,65.93
step
  only haveq(123)
  note Go to Marshal Dughan in Goldshire and give him The Collector's Schedule.
  talk Marshal Dughan##240
  turnin The Collector##123 |goto Elwynn Forest 42.11,65.93
step
  talk William Pestle##253
  accept Shipment to Stormwind##61 |goto Elwynn Forest 43.32,65.7
step
  only completed(123)
  talk Marshal Dughan##240
  accept Manhunt##147 |goto Elwynn Forest 42.11,65.93
step
  talk Marshal Dughan##240
  accept Westbrook Garrison Needs Help!##239 |goto Elwynn Forest 42.11,65.93
step
  talk Marshal Dughan##240
  accept Report to Gryan Stoutmantle##109 |goto Elwynn Forest 42.11,65.93
step
  note Go to the Westbrook Garrison and speak with Deputy Rainer.
  talk Deputy Rainer##963
  turnin Westbrook Garrison Needs Help!##239 |goto Elwynn Forest 24.23,74.45
step
  talk Deputy Rainer##963
  accept Riverpaw Gnoll Bounty##11 |goto Elwynn Forest 24.23,74.45
step
  talk Sergeant De Vries##955
  accept An Apple Treat##91738 |goto Elwynn Forest 24.08,73.2
step
  collect Thunder Applejack##247824 |q 91738 |goto Elwynn Forest 24.08,73.2 |tip Crafted or bought.
step
  only level>=11
  click Wanted Poster##68
  accept WANTED: "Hogger"##176 |goto Elwynn Forest 24.55,74.69
step
  talk Sergeant De Vries##955
  turnin An Apple Treat##91738 |goto Elwynn Forest 24.08,73.2
step
  only haveq(176)
  note Slay the gnoll Hogger and bring his Huge Gnoll Claw to Marshal Dughan.
  kill Hogger##448 |q 176 |goto Elwynn Forest 25.02,92.9 |elite
  collect Huge Gnoll Claw##1931 |q 176 |goto Elwynn Forest 25.02,92.9
step
  only level>=11
  kill Croaky##248278 |goto Elwynn Forest 76.41,84.79 |elite |tip Loot the quest item here — it starts the quest.
  accept Croaky's Head##91740 |goto Elwynn Forest 76.41,84.79
step
  note Kill Princess, grab her collar, then bring it back to Ma Stonefield at the Stonefield Farm.
  collect Brass Collar##1006 |q 88 |goto Elwynn Forest 69.66,79.25 |tip {dropsfrom}Princess
step
  only haveq(147)
  note Find and kill "the Collector" then return to Marshal Dughan with The Collector's Ring.
  collect The Collector's Ring##2239 |q 147 |goto Elwynn Forest 71.09,80.65 |tip {dropsfrom}Morgan the Collector
step
  note Marshal Dughan wants you to speak with Guard Thomas.
  talk Guard Thomas##261
  turnin Further Concerns##35 |goto Elwynn Forest 73.97,72.18
step
  talk Sara Timberlain##278
  accept Red Linen Goods##83 |goto Elwynn Forest 79.46,68.79
step
  talk Guard Thomas##261
  accept Find the Lost Guards##37 |goto Elwynn Forest 73.97,72.18
step
  talk Guard Thomas##261
  accept Protect the Frontier##52 |goto Elwynn Forest 73.97,72.18
step
  talk Ormin Pelford##248265
  accept Downstream##91733 |goto Elwynn Forest 76.54,71.92
step
  only haveq(91740)
  note Deliver Croaky's Head to Merell Ross at Ridgepoint Tower.
  talk Merell Ross##248277
  turnin Croaky's Head##91740 |goto Elwynn Forest 84.75,79.3
step
  note Kill 8 Prowlers and 5 Young Forest Bears, and then return to Guard Thomas at the east Elwynn bridge.
  kill Prowler##118 |q 52/1 |goto Elwynn Forest 83.83,71.99
step
  note Guard Thomas wants you to travel north up the river and search for the two lost guards, Rolf and Malakai.
  click A half-eaten body##55
  turnin Find the Lost Guards##37 |goto Elwynn Forest 72.66,60.34
step
  note Kill 8 Prowlers and 5 Young Forest Bears, and then return to Guard Thomas at the east Elwynn bridge.
  kill Young Forest Bear##822 |q 52 |goto Elwynn Forest 63.4,76.8
step
  talk Guard Thomas##261
  turnin Protect the Frontier##52 |goto Elwynn Forest 73.97,72.18
step
  note Collect the Waterlogged Axe, Waterlogged Saw, and Waterlogged Toolbox that have washed downstream from Eastvale Logging Camp, then return to Ormin Pelford.
  collect Waterlogged Saw##247813 |q 91733/2 |goto Elwynn Forest 74.25,76.37
  collect Waterlogged Axe##247817 |q 91733/1 |goto Elwynn Forest 76.73,82.46
  collect Waterlogged Toolbox##247818 |q 91733 |goto Elwynn Forest 77.28,86.8
step
  talk Ormin Pelford##248265
  turnin Downstream##91733 |goto Elwynn Forest 76.54,71.92
step
  only level>=12
  kill Elmpaw##248299 |goto Elwynn Forest 79.7,80.88 |elite |tip Loot the quest item here — it starts the quest.
  accept Elmpaw's Head##91746 |goto Elwynn Forest 79.7,80.88
step
  talk Hagar Lowe##248266
  accept Good Steel##91732 |goto Elwynn Forest 82.47,63.83
step
  talk Supervisor Raelen##10616
  accept A Bundle of Trouble##5545 |goto Elwynn Forest 81.38,66.11
step
  click A half-eaten body##55
  accept Discover Rolf's Fate##45 |goto Elwynn Forest 72.66,60.34
step
  note Bring 8 Bundles of Wood to Raelen at the Eastvale Logging Camp.
  collect 8 Bundle of Wood##13872 |q 5545 |goto Elwynn Forest 80.24,61.47
step
  note Search the murloc village for Rolf, or signs of his death.
  click Rolf's corpse##56
  turnin Discover Rolf's Fate##45 |goto Elwynn Forest 79.8,55.5
step
  talk Supervisor Raelen##10616
  turnin A Bundle of Trouble##5545 |goto Elwynn Forest 81.38,66.11
step
  click Rolf's corpse##56
  accept Report to Thomas##71 |goto Elwynn Forest 79.8,55.5
step
  note Deliver Rolf and Malakai's Medallions to Guard Thomas at the eastern Elwynn bridge.
  talk Guard Thomas##261
  turnin Report to Thomas##71 |goto Elwynn Forest 73.97,72.18
step
  talk Guard Thomas##261
  accept Deliver Thomas' Report##39 |goto Elwynn Forest 73.97,72.18
step
  talk Hamish Bergwort##248242
  accept Delicate Instruments##91723 |goto Elwynn Forest 65.1,69.84
step
  talk Blixie Fitzwink##248248
  accept Stolen Enchanting Supplies##91725 |goto Elwynn Forest 63.2,72.6
step
  note Kill 8 Kobold Geomancers in Jasperlode Mine, then return to Hamish Bergwort in the Tower of Azora.
  kill Kobold Geomancer##476 |q 91723 |goto Elwynn Forest 64.49,56.55
step
  note Collect 4 Mining Tools from Jasperlode Mine, then return to Hagar Lowe in Eastvale Logging Camp.
  collect 4 Mining Tools##247816 |q 91732 |goto Elwynn Forest 61.15,51.39
step
  note Bring 8 Painted Gnoll Armbands to Deputy Rainer at the Barracks.
  collect 8 Painted Gnoll Armband##782 |q 11 |goto Elwynn Forest 67.83,46.44 |tip {dropsfrom}Riverpaw Runt, Riverpaw Outrunner
step
  note Collect 5 Stolen Enchanting Supplies from gnoll camps around Stone Cairn Lake, then return to Blixie Fitzwink near the Tower of Azora.
  collect 5 Stolen Enchanting Supplies##247805 |q 91725 |goto Elwynn Forest 68.01,41.5
step
  talk Hagar Lowe##248266
  turnin Good Steel##91732 |goto Elwynn Forest 82.47,63.83
step
  talk Hamish Bergwort##248242
  turnin Delicate Instruments##91723 |goto Elwynn Forest 65.1,69.84
step
  talk Blixie Fitzwink##248248
  turnin Stolen Enchanting Supplies##91725 |goto Elwynn Forest 63.2,72.6
step
  talk Hamish Bergwort##248242
  accept Delicate Instruments##91724 |goto Elwynn Forest 65.1,69.84
step
  note Bring 6 Red Linen Bandanas to Sara Timberlain at the Eastvale Logging Camp.
  collect 6 Red Linen Bandana##1019 |q 83 |goto Elwynn Forest 47.48,74.13 |tip {dropsfrom}Defias Bandit, Defias Rogue Wizard, Defias Ambusher
step
  only haveq(91746)
  note Deliver Elmpaw's Head to Helene Peltskinner near Goldshire.
  talk Helene Peltskinner##6306
  turnin Elmpaw's Head##91746 |goto Elwynn Forest 46.24,62.24
step
  only haveq(176)
  talk Marshal Dughan##240
  turnin WANTED: "Hogger"##176 |goto Elwynn Forest 42.11,65.93
step
  only haveq(147)
  talk Marshal Dughan##240
  turnin Manhunt##147 |goto Elwynn Forest 42.11,65.93
step
  note Report to Marshal Dughan in Goldshire.
  talk Marshal Dughan##240
  turnin Deliver Thomas' Report##39 |goto Elwynn Forest 42.11,65.93
step
  talk Ma Stonefield##244
  turnin Princess Must Die!##88 |goto Elwynn Forest 34.66,84.48
step
  talk Deputy Rainer##963
  turnin Riverpaw Gnoll Bounty##11 |goto Elwynn Forest 24.23,74.45
step
  talk Marshal Dughan##240
  accept Cloth and Leather Armor##59 |goto Elwynn Forest 42.11,65.93
step
  only Warrior not completed(1639) not completed(1678) not completed(1683) not haveq(1639) not haveq(1678) not haveq(1683)
  talk Lyria Du Lac##913
  accept A Warrior's Training##1638 |goto Elwynn Forest 41.09,65.77
step
  only Warlock
  talk Remen Marcot##6121
  accept Gakin's Summons##1685 |goto Elwynn Forest 44.49,66.27
step
  only not Dwarf not NightElf not Skyborne Mage not completed(1880) not haveq(1880)
  talk Zaldimar Wefhellt##328
  accept Speak with Jennea##1860 |goto Elwynn Forest 43.25,66.19
step
  only Rogue
  talk Keryn Sylvius##917
  accept Seek out SI: 7##2205 |goto Elwynn Forest 43.87,65.94
step
  only Dwarf Priest not completed(5634) not completed(5636) not completed(5637) not completed(5638) not completed(5639) not completed(5640) not haveq(5634) not haveq(5636) not haveq(5637) not haveq(5638) not haveq(5639) not haveq(5640)
  talk Priestess Josetta##377
  accept Desperate Prayer##5635 |goto Elwynn Forest 43.28,65.72
step
  only Human Priest not completed(94773) not completed(94775) not completed(94776) not completed(94777) not completed(94778) not completed(94779) not haveq(94773) not haveq(94775) not haveq(94776) not haveq(94777) not haveq(94778) not haveq(94779)
  talk Priestess Josetta##377
  accept Divine Grace##94774 |goto Elwynn Forest 43.28,65.72
step
  only Hunter
  talk Josephine Carson##251507
  accept Taming the Beast##94792 |goto Elwynn Forest 41.15,66.23
step
  only Gnome Priest not completed(94817) not completed(94821) not completed(94823) not completed(94824) not completed(94825) not completed(94826) not haveq(94817) not haveq(94821) not haveq(94823) not haveq(94824) not haveq(94825) not haveq(94826)
  talk Priestess Josetta##377
  accept Confounding Flash##94822 |goto Elwynn Forest 43.28,65.72
step
  only Hunter
  note Use the Taming Rod to tame a Rockhide Boar. Practice your skills, then return the Taming Rod to Josephine Carson.
  use Rockhide Boar##524 |q 94792 |goto Elwynn Forest 57.17,76.38 |tip {useit}
step
  only Hunter
  talk Josephine Carson##251507
  turnin Taming the Beast##94792 |goto Elwynn Forest 41.15,66.23
step
  only Hunter
  talk Josephine Carson##251507
  accept Taming the Beast##94863 |goto Elwynn Forest 41.15,66.23
step
  only Hunter
  note Use the Taming Rod to tame a Gray Forest Wolf. Practice your skills, then return the Taming Rod to Josephine Carson.
  use Gray Forest Wolf##1922 |q 94863 |goto Elwynn Forest 65.11,64.36 |tip {useit}
step
  note Give Sara Timberlain the Stormwind Armor Marker.
  talk Sara Timberlain##278
  turnin Cloth and Leather Armor##59 |goto Elwynn Forest 79.46,68.79
step
  talk Sara Timberlain##278
  turnin Red Linen Goods##83 |goto Elwynn Forest 79.46,68.79
step
  talk Guard Thomas##261
  accept Bounty on Murlocs##46 |goto Elwynn Forest 73.97,72.18
step
  note Kill 8 Defias Rogue Wizards at Stone Cairn Lake, then return to Hamish Bergwort in the Tower of Azora.
  kill Defias Rogue Wizard##474 |q 91724 |goto Elwynn Forest 73.38,52.48
step
  note Bring 8 Torn Murloc Fins to Guard Thomas at the east Elwynn bridge.
  collect 8 Torn Murloc Fin##780 |q 46 |goto Elwynn Forest 78.45,56.16 |tip {dropsfrom}Murloc Forager, Murloc Lurker, Croaky
step
  talk Guard Thomas##261
  turnin Bounty on Murlocs##46 |goto Elwynn Forest 73.97,72.18
step
  talk Hamish Bergwort##248242
  turnin Delicate Instruments##91724 |goto Elwynn Forest 65.1,69.84
step
  only Hunter
  talk Josephine Carson##251507
  turnin Taming the Beast##94863 |goto Elwynn Forest 41.15,66.23
step
  only Hunter
  talk Josephine Carson##251507
  accept Taming the Beast##94864 |goto Elwynn Forest 41.15,66.23
step
  only Hunter
  note Use the Taming Rod to tame a Young Forest Bear. Practice your skills, then return the Taming Rod to Josephine Carson.
  use Young Forest Bear##822 |q 94864 |goto Elwynn Forest 63.4,76.8 |tip {useit}
step
  only Hunter
  talk Josephine Carson##251507
  turnin Taming the Beast##94864 |goto Elwynn Forest 41.15,66.23
step
  only Hunter
  talk Josephine Carson##251507
  accept Training the Beast##94793 |goto Elwynn Forest 41.15,66.23
step
  only Hunter
  note Speak to Isaac Chan in Goldshire.
  talk Isaac Chan##258930
  turnin Training the Beast##94793 |goto Elwynn Forest 41.79,66.37
step
  talk Smith Argus##514
  accept Elmore's Task##1097 |goto Elwynn Forest 41.71,65.54
step
  only Warrior not completed(1639) not completed(1678) not completed(1683) not haveq(1639) not haveq(1678) not haveq(1683)
  note Speak with Harry Burlguard.
  talk Harry Burlguard##6089
  turnin A Warrior's Training##1638 |goto Stormwind City 77.13,53.26 |tip {turninat}Stormwind City
step
  only Warrior not completed(1678) not completed(1683) not haveq(1678) not haveq(1683)
  talk Harry Burlguard##6089
  accept Bartleby the Drunk##1639 |goto Stormwind City 77.13,53.26
step
  only Warrior not completed(1678) not completed(1683) not haveq(1678) not haveq(1683)
  note Speak with Bartleby.
  talk Bartleby##6090
  turnin Bartleby the Drunk##1639 |goto Stormwind City 76.76,52.55 |tip {turninat}Stormwind City
step
  only Warrior
  talk Bartleby##6090
  accept Beat Bartleby##1640 |goto Stormwind City 76.76,52.55
step
  only Warrior
  note Beat Bartleby, then talk to him.
  talk Bartleby##6090 |q 1640 |goto Stormwind City 76.76,52.55
step
  only Warrior
  talk Bartleby##6090
  turnin Beat Bartleby##1640 |goto Stormwind City 76.76,52.55 |tip {turninat}Stormwind City
step
  only Warrior
  talk Bartleby##6090
  accept Bartleby's Mug##1665 |goto Stormwind City 76.76,52.55
step
  only Warrior
  note Bring Bartleby's Mug to Burlguard
  talk Harry Burlguard##6089
  turnin Bartleby's Mug##1665 |goto Stormwind City 77.13,53.26 |tip {turninat}Stormwind City
step
  only Warrior
  talk Harry Burlguard##6089
  accept Marshal Haggard##1666 |goto Stormwind City 77.13,53.26
step
  only Rogue
  note Deliver Keryn Sylvius's package to Master Mathias Shaw at the Stormwind Barracks.
  talk Master Mathias Shaw##332
  turnin Seek out SI: 7##2205 |goto Stormwind City 78.31,70.74 |tip {turninat}Stormwind City
step
  only Rogue
  talk Master Mathias Shaw##332
  accept Snatch and Grab##2206 |goto Stormwind City 78.31,70.74
step
  talk Renato Gallina##1432
  accept Wine Shop Advert##332 |goto Stormwind City 63.76,73.59
step
  note Bring William's Shipment to Morgan Pestle in the Stormwind Trade District.
  talk Morgan Pestle##279
  turnin Shipment to Stormwind##61 |goto Stormwind City 63.16,74.41 |tip {turninat}Stormwind City
step
  note Go to the Gallina Winery, and bring Suzetta Gallina the Wine Ticket for a free bottle of wine.
  talk Suzetta Gallina##1431
  turnin Wine Shop Advert##332 |goto Stormwind City 60.28,76.75 |tip {turninat}Stormwind City
step
  talk Harlan Bagley##1427
  accept Harlan Needs a Resupply##333 |goto Stormwind City 62.32,67.95
step
  note Go to the Canal Tailor Shop and bring Rema Schneider the Cloth Request from Harlan Bagley.
  talk Rema Schneider##1428
  turnin Harlan Needs a Resupply##333 |goto Stormwind City 58.09,67.49 |tip {turninat}Stormwind City
step
  talk Rema Schneider##1428
  accept Package for Thurman##334 |goto Stormwind City 58.09,67.49
step
  note Go to the Larson Clothiers in the Stormwind Mage Quarter, and give Thurman Schneider his Sewing Kit.
  talk Thurman Schneider##1429
  turnin Package for Thurman##334 |goto Stormwind City 52.59,83.4 |tip {turninat}Stormwind City
step
  only not Dwarf not NightElf not Skyborne Mage not completed(1880) not haveq(1880)
  note Speak with Jennea Cannon in Stormwind.
  talk Jennea Cannon##5497
  turnin Speak with Jennea##1860 |goto Stormwind City 49.56,85.8 |tip {turninat}Stormwind City
step
  only not Dwarf not NightElf Mage not completed(1880) not haveq(1880)
  talk Jennea Cannon##5497
  accept Mirror Lake##1861 |goto Stormwind City 49.56,85.8
step
  only Warlock
  note Report to Gakin the Darkbinder in the Mage Quarter of Stormwind.
  talk Gakin the Darkbinder##6122
  turnin Gakin's Summons##1685 |goto Stormwind City 39.22,85.23 |tip {turninat}Stormwind City
step
  only Warlock
  talk Gakin the Darkbinder##6122
  accept Surena Caledon##1688 |goto Stormwind City 39.22,85.23
step
  only Dwarf Priest not completed(5634) not completed(5636) not completed(5637) not completed(5638) not completed(5639) not completed(5640) not haveq(5634) not haveq(5636) not haveq(5637) not haveq(5638) not haveq(5639) not haveq(5640)
  note Speak to High Priestess Laurena in Stormwind.
  talk High Priestess Laurena##376
  turnin Desperate Prayer##5635 |goto Stormwind City 49.53,44.6 |tip {turninat}Stormwind City
step
  only Human Priest not completed(94773) not completed(94775) not completed(94776) not completed(94777) not completed(94778) not completed(94779) not haveq(94773) not haveq(94775) not haveq(94776) not haveq(94777) not haveq(94778) not haveq(94779)
  note Speak to High Priestess Laurena in Stormwind.
  talk High Priestess Laurena##376
  turnin Divine Grace##94774 |goto Stormwind City 49.53,44.6 |tip {turninat}Stormwind City
step
  note Speak with Grimand Elmore.
  talk Grimand Elmore##1416
  turnin Elmore's Task##1097 |goto Stormwind City 59.73,33.78 |tip {turninat}Stormwind City
step
  only Gnome Priest not completed(94817) not completed(94821) not completed(94823) not completed(94824) not completed(94825) not completed(94826) not haveq(94817) not haveq(94821) not haveq(94823) not haveq(94824) not haveq(94825) not haveq(94826)
  note Speak to High Priestess Mims in Ironforge.
  talk High Priestess Mims##258785
  turnin Confounding Flash##94822 |goto Dun Morogh 55.05,22.38 |tip {turninat}Dun Morogh
step
  only Warrior
  note Speak with Marshal Haggard.
  talk Marshal Haggard##294
  turnin Marshal Haggard##1666 |goto Elwynn Forest 84.61,69.38
step
  only Warrior
  talk Marshal Haggard##294
  accept Dead-tooth Jack##1667 |goto Elwynn Forest 84.61,69.38
step
  only Warrior
  note Retrieve Haggard's Badge from Dead-tooth Jack's camp, and return to Marshal Haggard.
  collect Marshal Haggard's Badge##6782 |q 1667 |goto Elwynn Forest 89.33,78.88 |tip {dropsfrom}Dead-tooth's Strongbox
step
  only Warrior
  talk Marshal Haggard##294
  turnin Dead-tooth Jack##1667 |goto Elwynn Forest 84.61,69.38
step
  only Warlock
  note Retrieve Surena's Choker for Gakin the Darkbinder in Stormwind.
  collect Surena's Choker##6810 |q 1688 |goto Elwynn Forest 71.01,80.77 |tip {dropsfrom}Surena Caledon
step
  only Rogue
  note Find the Defias Dockmaster and recover the Shipping Schedule for Master Mathias Shaw.
  collect Defias Shipping Schedule##7675 |q 2206 |goto Elwynn Forest 48.06,86.96 |tip {dropsfrom}Defias Dockmaster
step
  only hasitem(1972)
  use Westfall Deed##1972 |tip It starts the quest.
  accept Furlbrow's Deed##184
step
  only not Dwarf not NightElf Mage not completed(1880) not haveq(1880)
  note Bring a Mirror Lake sample to Jennea Cannon in Stormwind.
  collect Mirror Lake Water Sample##7206 |q 1861 |goto Elwynn Forest 28.57,61.39 |tip {dropsfrom}Mirror Lake Waterwall
step
  only Warlock
  talk Gakin the Darkbinder##6122
  turnin Surena Caledon##1688 |goto Stormwind City 39.22,85.23 |tip {turninat}Stormwind City
step
  only Warlock
  talk Gakin the Darkbinder##6122
  accept The Binding##1689 |goto Stormwind City 39.22,85.23
step
  only Warlock
  note Using the Bloodstone Choker, summon and subdue a voidwalker, then return the Bloodstone Choker to Gakin the Darkbinder in Stormwind.
  use Summoned Voidwalker##5676 |q 1689 |tip {useit}
step
  only Warlock
  talk Gakin the Darkbinder##6122
  turnin The Binding##1689 |goto Stormwind City 39.22,85.23 |tip {turninat}Stormwind City
step
  only not Dwarf not NightElf Mage not completed(1880) not haveq(1880)
  talk Jennea Cannon##5497
  turnin Mirror Lake##1861 |goto Stormwind City 49.56,85.8 |tip {turninat}Stormwind City
step
  only Rogue
  talk Master Mathias Shaw##332
  turnin Snatch and Grab##2206 |goto Stormwind City 78.31,70.74 |tip {turninat}Stormwind City
step
  only haveq(184) not Rogue not Warlock not Warrior
  note Bring Furlbrow's Deed to Farmer Furlbrow.
  talk Farmer Furlbrow##237
  turnin Furlbrow's Deed##184 |goto Westfall 59.95,19.36 |tip {turninat}Westfall
step
  note Talk to Gryan Stoutmantle. He usually can be found in the stone tower on Sentinel Hill, just off the road, in the middle of Westfall.
  talk Gryan Stoutmantle##234
  turnin Report to Gryan Stoutmantle##109 |goto Westfall 56.33,47.52 |tip {turninat}Westfall
step
  only haveq(184)
  note Bring Furlbrow's Deed to Farmer Furlbrow.
  talk Farmer Furlbrow##237
  turnin Furlbrow's Deed##184 |goto Westfall 59.95,19.36 |tip {turninat}Westfall
step
  note {travel}Westfall
  goto Westfall 56.42,47.62
]])
