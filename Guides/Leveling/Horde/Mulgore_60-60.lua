-- AUTO-GERADO pelo roteador Lodestar. Fonte: QuestieDB do Forever (dados abertos).
local ADDON, ns = ...
if not ns then return end
ns:RegisterGuide("Leveling/Horde/Mulgore (60-60)", {
	faction = "Horde",
	author = "Lodestar Generator",
	rev = "585b3776",
}, [[
step
  ding 56
step
  talk Mayena Earthseeker##263445
  accept Crystalline Elements##95928 |goto Mulgore 34.97,22.08
step
  note Bring Mayena Earthseeker a Moist Crystal, a Charged Crystal, a Noxious Crystal and a Fiery Crystal from Shaper's Terrace.
  collect Fiery Crystal##271894 |q 95928/1 |tip {dropsfrom}Fiery Crystal Fragment
  collect Charged Crystal##271898 |q 95928/2 |tip {dropsfrom}Charged Crystal Fragment
  collect Noxious Crystal##271902 |q 95928/3 |tip {dropsfrom}Noxious Crystal Fragment
  collect Moist Crystal##271912 |q 95928 |tip {dropsfrom}Moist Crystal Fragment
step
  talk Nuara Tremorhoof##272633
  accept Unstable Magic##98477 |goto Mulgore 33.54,22.66
step
  note Bring 10 Motes of Unstable Magic to Nuara Tremorhoof.
  collect 10 Mote of Unstable Magic##274964 |q 98477 |goto Mulgore 33.54,22.66 |tip Crafted or bought.
step
  talk Mayena Earthseeker##263445
  turnin Crystalline Elements##95928 |goto Mulgore 34.97,22.08
step
  talk Nuara Tremorhoof##272633
  turnin Unstable Magic##98477 |goto Mulgore 33.54,22.66
]])
