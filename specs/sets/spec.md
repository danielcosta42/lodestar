# Sets no Equipamento

Issue: #147.

## Problema

Pedido em jogo: "na parte de equipamentos, faz a rota do set 0.5 e todos os sets disponiveis". Escolhas do jogador:
todos os sets (masmorra 0 e 0.5, raides, PvP, profissão) e, para as peças que caem de chefe, uma lista com a ordem
das masmorras.

## Dados (`tools/gen_sets.py` → `SetData.lua`)

- **Quais sets:** os do ItemSet.db2 do cliente 1.60.1.71139 (wago.tools, em `tools/build/`) com todas as peças no
  banco do Forever (QuestieDB fonte, carregado pelo próprio QuestieDB). Fica de fora o Season of Discovery: peças de
  200000 a 239999 e as do `sodBaseItems.lua` do QuestieDB (Inquisition, Fireleaf... passam de 239999) — o cliente
  as traz, o servidor não. 229 sets.
- **Classe:** os sets de classe (tiers 0, 0.5, 1, 2, 3, Zul'Gurub, Ahn'Qiraj) pela tabela `CLASSE` do gerador — o
  ItemSparse deste cliente não tem essas peças ou as dá para todas; o set novo do Forever com o nome de um deles (as
  versões dos tiers que caem no mundo) herda a classe; nos outros, o AllowableClass do ItemSparse (com as nove
  classes, é sem classe). Sem classe: o set aparece para quem usa a armadura dele — a mais pesada da classe no 60 ou,
  antes do 40, a de agora (caçador e xamã de couro, guerreiro e paladino de malha) — ou, sem armadura (armas, joias),
  para todos.
- **Origem de cada peça**, nesta ordem: chefe do DungeonData (com a chance) > drop do pfQuest numa instância (a
  unidade de maior chance; o QuestieDB não tem a origem de várias peças de raide, como o Stormrage Belt. A peça que o
  pfQuest dá a mais de um chefe sem chance — as de T1/T2 — fica com a raide do tier (`TIER_RAIDE`: T1 Molten Core, T2
  Blackwing Lair, T3 Naxxramas) ou, fora dos tiers, com a da maioria das peças do set, e os chefes dela juntos (até
  três nomes; o empate com chance a mantém) > quest >
  vendedor > NPC do QuestieDB (dentro de instância: a instância; fora: o NPC, ou o mundo com mais de 6) > profissão
  (o set pede perícia, ou a peça não tem origem no banco). A instância sai da área (support/Forever/Zones/dungeons.lua
  do QuestieDB, com as áreas alternativas).
- **Categoria do set:** a origem da maioria das peças — masmorra, raide, quest (o 0.5, Zul'Gurub, Ahn'Qiraj,
  Naxxramas), vendedor/reputação, profissão, mundo; PvP pelo título no nome (Champion's, Warlord's, Lieutenant
  Commander's, Field Marshal's...), com a facção.
- `ns.setQuests[q] = { nome, facção, zona, x, y }` (quem dá a quest) e `ns.setNpcs[npc] = { nome, zona, x, y }`.

## Comportamento (Equipamento > Sets)

- O seletor da página ganha o terceiro modo, **Sets**, que toma o lugar da coluna de spec e da tabela.
- **Lista:** os sets do jogador (`GearSets.ForPlayer`: a classe; o PvP só da facção dele), por categoria (masmorra,
  cadeias de quest, raide, PvP, vendedor, profissão, mundo) e id, com "tem/total" — peça na bolsa, no banco ou
  vestida.
- **Detalhe:** cada peça com a origem ("Stratholme · Baron Rivendare · 12%", "Quest: Just Compensation", "Vendedor:
  ...") ou "Você já tem"; o tooltip do item.
- **Onde pegar o que falta** (`GearSets.Plan`): as instâncias com as peças que faltam, a de mais peças primeiro (no
  empate, a que cabe no nível, `Dungeons.Fit`), com os chefes e **Guia** (o guia da masmorra) ou **Guiar** (a
  entrada); a quest da facção do jogador com **Guia** (o guia que a aceita — a linha `accept`, não um `##id` de NPC
  ou item com o mesmo número; o 0.5 está na sintonia "Dungeon Set 2") ou a seta até quem a dá; só a da outra facção
  (o paladino da Horda do Forever não tem o 0.5 dele no banco): "não está no banco para a sua facção", sem ação; o
  vendedor e o NPC com a seta; o mundo, o PvP (vendedor de honra da capital) e a profissão como texto.
- Os nomes dos itens chegam do servidor aos poucos: a página se redesenha quando chegam.

## Testes

`tools/sets-tests.lua`: a lista do jogador (classe, armadura, facção, ordem), o progresso, a ordem de onde fazer
(mais peças, nível, PvP), a quest da facção, e a sanidade do SetData (toda peça com origem, o 0 e o 0.5 de toda
classe na categoria certa, quests e NPCs com lugar, sem Season of Discovery). `tools/ui-smoke.lua` ("GearSets"): o
modo troca a tela, a lista do guerreiro da Aliança, o detalhe do 0.5 com a quest e o guia, as masmorras do 0 em
ordem, e a volta ao modo Agora.

## Critérios de aceite

1. Equipamento > Sets lista o 0 e o 0.5 da sua classe (e os outros sets dela), com o progresso.
2. No 0, "Onde pegar" mostra as masmorras na ordem de mais peças, com Guia/Guiar.
3. No 0.5, a quest da sua facção abre o guia "Dungeon Set 2".
4. Uma peça na bolsa ou no banco conta como tida.
