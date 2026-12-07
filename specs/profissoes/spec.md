# Rotas de profissão

Issue: #149.

## Problema

Pedido em jogo: "precisamos de rotas de up de profissões também, todas elas com os melhores spots, combinações de
profissões pra upar juntas e tudo mais". Escolhas do jogador: página na Central + rota viva no guia; material pelo
mais barato (AH ou coletar); coleta primeiro — e depois "pode fazer tudo de uma vez": as 12 profissões numa entrega.

## Dados (`tools/gen_profs.py` → `ProfData.lua`)

- **Coleta** (`ns.profNodes[186|182]`): o skill de cada nó de minério e erva vem do pfQuest (`db/meta.lua`, "mines" e
  "herbs", nomes de `db/enUS/objects.lua`); onde nascem, do banco do Forever (`objects.json`), pelo nome — o nó novo
  do Forever com nome conhecido entra. Pontos por zona em texto "xxyy" (base 36, ×10).
- **Esfolar** (`ns.profSkin`): as feras comuns do `npcs.json` pelo fim do nome (`FERAS`; aranha não, dá seda), com
  nível e ao menos 4 pontos.
- **Pesca** (`ns.profFish[zona] = { r, p }`): o skill da zona (`PESCA`, tabela clássica; sem escapar = r + 95) e os
  cardumes dela.
- **Criação** (`ns.profRecipes[linha]`): SkillLineAbility, SpellReagents, SpellEffect (24) e SpellName do cliente
  1.60.1.71139 — receita, cores (laranja até o amarelo, cinza; o verde é o meio), reagentes, item feito (fora o que
  não existe no Forever e os feitiços do SoD). `src` = o item de receita ("Plans: X"…) pelo nome, ou 0 (treinador).
- **Reagentes** (`ns.profReagents[item] = { nome, vendedor, fonte }`): vendedor do banco; "m:nó"/"h:nó" (o nó que o
  dá, `MINERIO`), "s:couro" (`COURO`), "smelt:minério" (a fundição da Mineração), "cloth" (`PANO`).
- **Treinos especiais** (`ns.profSpecial[linha][rank]`, `ESPECIAIS`): o que o treinador comum não ensina — o Artesão
  de Alquimia, Ferraria, Encantamento (Annora, dentro de Uldaman: a entrada, `DENTRO`), Engenharia, Couraria,
  Alfaiataria e Culinária (treinador próprio, por facção); o Especialista de Pesca, Culinária e Primeiros Socorros
  (livro: os vendedores do banco, por facção); o Artesão de Pesca e Primeiros Socorros (quest: Nat Pagle, Triage).
  NPC sem posição ou livro sem vendedor da facção para o gerador.

## Núcleo (`Professions.lua`, topo; `tools/profs-tests.lua`)

- **Ranks** (`P.RANKS`): Aprendiz 75 (nível 5), Jornaleiro 150 (skill 50, nível 10), Especialista 225 (125, 20),
  Artesão 300 (200, 35). A rota corta em cada teto e põe o treino que falta (`P.TrainNeeded`).
- **Coleta** (`P.GatherPlan`): por faixa (cortes nos tetos e no skill de cada nó), a zona de maior Σ (pontos do nó ×
  chance no meio da faixa); chance do nó: 1 até +25 do skill dele, cai em linha até 0 em +100. Fora as zonas
  iniciais e capitais da outra facção (`P.ENEMY`); zona de outro continente vale 0,6.
- **Esfolar** (`P.SkinPlan`): o mesmo, com o skill pela fera (`P.SkinReq`: até o 10, 1; até o 20, (L−10)×10; depois
  L×5) e só feras até 3 níveis acima do jogador; cortes a cada 25.
- **Pesca** (`P.FishPlan`): por faixa, a zona de maior nível sem escapar peixe com cardume (as de −70 sempre), o
  mesmo continente antes.
- **Circuito** (`P.Loop`): os pontos em células de 4, as 12 mais cheias, vizinho mais perto + 2-opt.
- **Criação** (`P.CraftPlan`): a cada 5 pontos, a receita aprendível (treinador, ou a de item que o jogador sabe) de
  menor custo esperado por ponto (custo ÷ chance, até o cinza dela); vezes = Σ 1/chance. Sem receita: para ali e
  diz o skill (`stuck`).
- **Guia** (`P.Body`): aprender/treinar = `talk NPC##id |goto … |complete skill(id)>=1` / `skillmax(id)>=teto`; o
  circuito = passos `only skill(id)<fim` com `goto`, 3 voltas; material = `buy`/`collect`; criar =
  `craft N× Receita |complete skill(id)>=fim`.

## Jogo

- **Skill** (`P.Skill`, `ns.ProfSkill`): a linha do cliente pelo nome (feitiço, inglês ou o do addon). Condições
  novas no guia: `skill(id)<n`, `skillmax(id)>=n` (não aprendida: só `<`/`<=` valem).
- **Verbo** `craft` no Parser (texto + `|complete`).
- **Treinador**: o mais perto, da facção; do Jornaleiro em diante, só os das capitais (o júnior das vilas ensina só
  o Aprendiz), se houver. O treino especial do ProfData toma o lugar: livro ("compre e leia X"), quest ("faça a quest
  X") ou o treinador de Artesão (com "dentro de Uldaman" quando é o caso). Nível abaixo do rank: "(pede o nível N)".
- **Material** (`P.Source`): vendedor (venda ×4) > coleta se o jogador tem a parceira (até 10 prata na AH, compra) >
  fundir (Mineração) > AH (Auctionator) > desconhecido. O `collect` de minério/erva aponta o melhor ponto do nó.
- **Página Profissões** (Central): à esquerda as 12, com skill/máximo; à direita a profissão, as combinações (`P.COMBOS`,
  com o porquê; dourada se o jogador não tem a outra) e o plano (treinos, faixas com zona e nós/feras, criações com
  vezes e materiais); "Fazer a rota" → `P:Start`. Atualiza no `SKILL_LINES_CHANGED`.
- **Rota viva** (`P:Start`): o guia dinâmico "Profissoes/<inglês>", salvo em `ns.char.profRoutes` e re-registrado no
  `_INIT`; ao terminar volta ao guia de antes (pulando outra rota de profissão e a do diário). Abre do zero (passos e
  objetivos limpos). Nome da aba no idioma do jogador (`P.TitleOf`: Viewer, Central, toast).

## Fora de escopo

- Preço por servidor sem Auctionator (sem ele: vendedor, coleta, ou "?" com custo neutro).
- Receitas de drop/reputação que o jogador não sabe (só entram se já aprendidas).
- Especializações (Armeiro, Goblin…) e o Artesão além de 300.

## Testes

- `lua5.1 tools/profs-tests.lua`: chance, faixas, circuito, plano de criação (a barata, o cinza, receita de item),
  reagentes, treinos, texto do guia; sanidade do ProfData (nós, feras, cardumes, receitas de 1 a 75 em cada criação,
  treinos especiais nas duas facções).
- `tools/ui-smoke.lua` (claro e escuro): skill do cliente, condições, o plano das 12, livro de Culinária, Artesão de
  Ferraria, a página, a rota viva e a volta ao guia de antes.
