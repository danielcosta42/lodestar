# Rotas de profissão

Issue: #149.

## Problema

Pedido em jogo: "precisamos de rotas de up de profissões também, todas elas com os melhores spots, combinações de
profissões pra upar juntas e tudo mais". Escolhas do jogador: página na Central + rota viva no guia; material pelo
mais barato (AH ou coletar); coleta primeiro — e depois "pode fazer tudo de uma vez": as 12 profissões numa entrega.

## Dados (`tools/gen_profs.py` → `ProfData.lua`)

    python3 tools/gen_profs.py <pasta do QuestieDB> <pasta do pfQuest> <ClassicDB_*.sql.gz do cmangos>

Fontes: o banco do Forever (`tools/build/forever`, posições e facções), o QuestieDB (itens e quests), o pfQuest (MIT:
o skill dos nós e os cardumes), o cliente 1.60.1.71139 (DB2 da wago.tools) e o **cmangos classic-db** (GPL-2.0, o
jogo clássico 1.12; `tools/cmangos.py` lê o dump) — o que o cliente não traz.

- **Coleta** (`ns.profNodes[186|182]`): o skill de cada nó de minério e erva (pfQuest `meta.lua`); onde nascem, do
  banco do Forever, pelo nome. Pontos por zona em texto "xxyy" (base 36, ×10).
- **Esfolar** (`ns.profSkin`): as criaturas do banco do Forever que o cmangos diz serem fera (`CreatureType` 1) com
  esfola (`SkinningLootId`); a nova do Forever (fora do cmangos), pelo fim do nome (`FERAS`). Comuns, com nível e ao
  menos 4 pontos.
- **Pesca** (`ns.profFish[zona] = { r, p }`): o skill da zona (`PESCA`, tabela clássica; sem escapar = r + 95); os
  pontos são os cardumes e os NPCs de pesca da zona (pescador, fornecedor, treinador: à beira d'água).
- **Criação** (`ns.profRecipes[linha]`): SkillLineAbility, SpellReagents, SpellEffect (24) e SpellName do cliente —
  receita, cores (amarelo e cinza; o verde é o meio), reagentes, item feito (fora o que não existe no Forever e os
  feitiços do SoD, 400000–999999; os novos do Forever, de 1000000, entram). **De onde se aprende e com que skill** (o
  `MinSkillLineRank` do cliente vem 1): `AcquireMethod` 1 = junto com a profissão (skill 1); o treinador do cmangos
  (`npc_trainer` e os modelos; o feitiço de ensinar aponta a receita pelo efeito 36 do `spell_template`) com o
  `reqskillvalue`; ou o item de receita do banco ("Plans: X"…, com fonte) com o `RequiredSkillRank` do ItemSparse
  (sem ele, o amarelo). O resto (especialização, quest, evento, raide) fica de fora. `sv = 1`: o item de receita é
  vendido sem limite.
- **Reagentes** (`ns.profReagents[item] = { nome, vendedor, fonte }`): vendedor = o banco tem vendedor e o cmangos
  não o limita (o de estoque limitado, como a Lhara da Feira, não conta); fonte "m:nó"/"h:nó" (`MINERIO`), "s:couro"
  (`COURO`), "smelt:minério", "cloth" (`PANO`).
- **Treinadores** (`ns.profTeachers[linha] = { { n, id, zone, x, y, f, cap } }`): os do cmangos que o Forever tem
  (com posição e facção), e até onde cada um ensina (o maior feitiço de rank: skill pedido 0/50/125/200 → teto
  75/150/225/300). Annora (Encantamento de Artesão) fica dentro de Uldaman: a entrada (`DENTRO`).
- **Ranks sem treinador** (`ns.profSpecial[linha][rank]`, `ESPECIAIS`): o Especialista de Pesca, Culinária e
  Primeiros Socorros é um livro (os vendedores do banco, por facção); o Artesão deles é uma quest (Nat Pagle,
  Clamlette Surprise, Triage) — o gerador confere no cmangos que a quest dá um rank da linha.
- **Receitas à venda** (`ns.profRecipeItems[item] = { n, v = { vendedores com posição e facção } }`).

## Núcleo (`Professions.lua`, topo; `tools/profs-tests.lua`)

- **Ranks** (`P.RANKS`): Aprendiz 75 (nível 5), Jornaleiro 150 (skill 50, nível 10), Especialista 225 (125, 20),
  Artesão 300 (200, 35). As faixas de treino não se sobrepõem: cada uma começa no teto da anterior.
- **Coleta** (`P.GatherPlan`): por faixa (cortes nos tetos e no skill de cada nó), a zona de maior Σ (pontos do nó ×
  chance no meio da faixa); chance do nó: 1 até +25 do skill dele, cai em linha até 0 em +100. Fora as zonas
  iniciais e capitais da outra facção (`P.ENEMY`); zona de outro continente vale 0,6.
- **Esfolar** (`P.SkinPlan`): o mesmo, com o skill pela fera (`P.SkinReq`) e só feras até 3 níveis acima do jogador.
- **Pesca** (`P.FishPlan`): por faixa, a zona de maior nível sem escapar peixe com ponto (as de −70 sempre), o mesmo
  continente antes.
- **Circuito** (`P.Loop`): os pontos em células de 4, as 12 mais cheias, vizinho mais perto + 2-opt.
- **Criação** (`P.CraftPlan`): a cada 5 pontos, a receita aprendível de menor custo esperado por ponto (custo ÷
  chance, até o cinza dela; vezes = Σ 1/chance). Aprendível: do treinador (a partir do skill de aprender), a de item
  que o jogador sabe, ou a de item à venda num vendedor da facção (`buyable`), que custa `BUY_FACTOR` (1,5)× — a ida
  ao vendedor — e é comprada uma vez (`buy`). Sem nenhuma: para ali (`stuck`).
- **Guia** (`P.Body`): aprender/treinar = `talk NPC##id |goto … |complete skill(id)>=1` / `skillmax(id)>=teto`; o
  circuito = passos `only skill(id)<fim` com `goto`, 3 voltas, e um passo final que espera no primeiro ponto
  (`goto … |complete skill(id)>=fim`); material = `buy`/`collect` com `only skill(id)<fim da faixa dele`; criar =
  `craft N× Receita |complete skill(id)>=fim`.

## Jogo

- **Skill** (`P.Skill`, `ns.ProfSkill`): a linha do cliente pelo `skillID` (qualquer idioma); sem ele, pelo nome
  (feitiço, inglês ou o do addon). Condições no guia: `skill(id)<n`, `skillmax(id)>=n` (não aprendida: só `<`/`<=`).
- **Verbo** `craft` no Parser (texto + `|complete`).
- **Treino**: o treinador mais perto (mesmo continente) da facção que ensina o rank (`ns.profTeachers`); o livro
  ("compre e leia X") ou a quest ("faça a quest X") do `ns.profSpecial`; dentro de instância, "dentro de X"; nível
  abaixo do rank, "(pede o nível N)". Sem ninguém nos dados: a linha da página diz (para aprender, cai na lista de
  serviços, `Trainers.lua`).
- **Material** (`P.Source`): vendedor (venda ×4) > coleta se o jogador tem a parceira (até 10 prata na AH, compra) >
  fundir (Mineração) > AH (Auctionator) > desconhecido. O `collect` de minério/erva aponta o melhor ponto do nó.
- **Receita à venda**: o passo "comprar X" no vendedor mais perto da facção, antes dos materiais.
- **Página Profissões** (Central): à esquerda as 12, com skill/máximo; à direita a profissão, as combinações
  (`P.COMBOS`, com o porquê; dourada se o jogador não tem a outra) e o plano (treinos, faixas com zona e nós/feras,
  receitas a comprar, criações com vezes e materiais); "Fazer a rota" → `P:Start`. Atualiza no
  `SKILL_LINES_CHANGED`.
- **Rota viva** (`P:Start`): o guia dinâmico "Profissoes/<inglês>", salvo em `ns.char.profRoutes` e re-registrado no
  `_INIT`; ao terminar volta ao guia de antes — a cadeia inteira, pulando rotas de profissão e a do diário. Abre do
  zero (passos e objetivos limpos). Nome da aba no idioma do jogador (`P.TitleOf`: Viewer, Central, toast). Com ela
  aberta, o Arrumar o diário e o Equipamento contam a rota de antes (como na do diário).

## Fora de escopo

- Preço por servidor sem Auctionator (sem ele: vendedor, coleta, ou "?" com custo neutro).
- Receitas de drop, reputação e vendedor de estoque limitado (só entram se já aprendidas).
- Especializações (Armeiro, Goblin…) e o Artesão além de 300.

## Testes

- `lua5.1 tools/profs-tests.lua`: chance, faixas, circuito e espera, plano de criação (a barata, o cinza, receita de
  item, receita à venda), reagentes, treinos, texto do guia; dados reais: skill de aprender de receitas conhecidas
  (Copper Chain Belt 35, Wool Bandage 80), receitas que não se aprendem fora, couro da Feira não é de vendedor,
  feras que não se esfolam fora, pesca nas zonas iniciais das duas facções, cada linha × facção × rank com quem
  ensine, o plano de 1 a 300 de cada criação.
- `tools/ui-smoke.lua` (claro e escuro): skill pelo id e pelo nome, condições, o plano das 12, livro de Culinária,
  Artesão de Ferraria (Brikk Keencraft), faixas sem sobrepor e materiais por faixa, a página, a rota viva, o passo de
  espera, a cadeia de rotas e a volta ao guia de antes.
