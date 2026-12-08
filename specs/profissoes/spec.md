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

- **Coleta** (`ns.profNodes[186|182]`): o skill de cada nó de minério e erva (pfQuest `meta.lua`; o nome sem o
  escape do Lua — `Khadgar\'s Whisker`); onde nascem, do banco do Forever, pelo nome. Pontos por zona em texto "xxyy" (base 36, ×10).
- **Esfolar** (`ns.profSkin`): as criaturas do banco do Forever que o cmangos diz serem fera (`CreatureType` 1) com
  esfola (`SkinningLootId`); a nova do Forever (fora do cmangos) com o nome de uma fera do jogo clássico, pelo que o
  cmangos diz dessa (o Sand Crawler não esfola); a outra, pelo fim do nome (`FERAS`, fora os tipos que o cmangos não
  esfola: aranha, caranguejo, ave de carniça, coruja). Comuns, com nível e ao
  menos 4 pontos; fora a que ninguém ataca (cmangos: facção 35, amiga de todos — o Gizelton Caravan Kodo —, ou
  `UnitFlags` imune ao jogador — o Khaz Modan Ram, a Pygmy Cockatrice); `a`: a facção de que ela é amiga (o banco do
  Forever: os grifos Wildhammer — Trained Razorbeak, Razorbeak Skylord — da Aliança), que não a esfola
  (`P.SkinPlan`).
- **Pesca** (`ns.profFish[zona] = { r, p }`): o nível de pesca da zona (cmangos `skill_fishing_base_level`; sem
  escapar = r + 95: as iniciais −70, as capitais −20, Moonglade 205, Burning Steppes 330) — as zonas sem pai, nos
  dois continentes, com loot de pesca (sem as instâncias); os pontos (`p`) são os cardumes da zona e, só na zona sem cardume, os NPCs
  de pesca (pescador, fornecedor, treinador: à beira d'água; sem o de evento — o Fishing Promoter da Extravaganza, na
  praça de Ironforge e Orgrimmar) — o neutro em `p`, o de uma facção em `pA`/`pH` (a vila
  dela: Shadowprey, Thelsamar), que só servem a ela (`P.FishPoints(zona, facção)`, no plano e no circuito).
- **O peixe dos reagentes** (`ns.profFishFor[item] = { { z, p, r, sub | fora | pool + pts, f }, … }`): a chance por
  lançamento (%) em cada lugar de pesca, como no cmangos — o `fishing_loot_template` da área (com as referências; no
  grupo, a linha sem chance divide o que sobra), e a subzona com loot próprio troca o da zona (Rut'theran Village,
  em Teldrassil: só o do mar; Shadowprey Village, em Desolace: a Rockscale Cod, não a truta; as Forgotten Pools, nos
  Barrens: o Deviate Fish). Lugares: a água aberta da zona (`fora`: as subzonas dela com loot próprio sem o peixe), a
  subzona (`sub`; `f`: a facção da vila, `CIDADE` — Southshore, Theramore, Shadowprey, Sen'jin…) e o cardume (`pool`:
  o gameobject de tipo 25 com o loot dele — o Oily Blackmouth School, 85% Oily Blackmouth —; `pts`, os pontos dele na
  zona, do banco do Forever). `r`: o nível de pesca do lugar (o da subzona, se ela tem; o da zona). Só os de ao
  menos 15% (`PEIXE_MIN`), da maior chance; fora o da estação (o peixe com linha de condição em qualquer tabela —
  Summer Bass, Winter Squid —, mesmo onde uma referência o lista sem ela) e o item de vendedor (o carvão, que a lava de
  Un'Goro dá).
- **Criação** (`ns.profRecipes[linha]`): SkillLineAbility, SpellReagents, SpellEffect (24) e SpellName do cliente —
  receita, cores (amarelo e cinza; o verde é o meio), reagentes, item feito (fora o que não existe no Forever e os
  feitiços do SoD, 400000–999999; os novos do Forever, de 1000000, entram). **De onde se aprende e com que skill** (o
  `MinSkillLineRank` do cliente vem 1): `AcquireMethod` 1 = junto com a profissão (skill 1); o treinador do cmangos
  (`npc_trainer` e os modelos; o feitiço de ensinar aponta a receita pelo efeito 36 do `spell_template`) com o
  `reqskillvalue`; ou o item de receita do banco ("Plans: X"…, com fonte) com o `RequiredSkillRank` do ItemSparse
  (sem ele, o amarelo). O nome repete entre linhas e versões: entre os itens com o nome da receita (ou do item
  feito), o que tem skill no ItemSparse, da linha (`RequiredSkill`; os manuais de Primeiros Socorros do Forever pedem
  a 2942, `LINHA_DO_ITEM`) e que se usa antes do cinza; no empate, o primeiro do banco — o "Manual: Major Healing
  Potion" do Pexmit (275, à venda), não o "Recipe:" da Alquimia (290); o "Recipe: Lesser Arcane Elixir" da
  Alquimia, não a fórmula de Encantamento; as Radiant Gloves da Alfaiataria do Forever pelo molde delas. O resto (quest, evento, raide) fica de fora, e também: a receita com recarga (Mooncloth,
  transmutações — `RecoveryTime`/`CategoryRecoveryTime` do cmangos), a dos treinadores de especialização (Goblin,
  Gnomo, Dragonscale, Elemental, Tribal, Armorsmith/Weaponsmith — pelo título; `ESPECIALIZACAO`). `sv = 1`: o item de
  receita é vendido sem limite e não pede reputação (`MinFactionID` do ItemSparse) nem especialização
  (`RequiredAbility`: o Pattern: Storm Gauntlets, do Elemental Leatherworking) — por item: um vendedor comum
  dele (o banco) e, se o cmangos o lista em algum vendedor, ao menos um sem limite; o que o cmangos só tem com
  estoque limitado não é "à venda" nem com o vendedor novo do Forever, que o cmangos não conhece (o estoque dele não
  se sabe: a rota não manda ir comprar o que pode não estar lá); `a = 1`: vem com a profissão;
  `t = { npcs }`: os treinadores (com posição no Forever) que a ensinam; `ps`: a pilha do item feito, quando não é 20
  (a capa, 1; a munição, 200).
- **Reagentes** (`ns.profReagents[item] = { nome, vendedor, fonte, venda, pilha }`): vendedor = o banco tem um
  vendedor comum do item — não o de estoque limitado dele no cmangos (o Vendor-Tron 1000, a Lhara da Feira), não o que
  só aparece num evento (todas as aparições no `game_event_creature`: os do Véu de Inverno), não o agente do Mercado
  Negro (Mister Graphed, em Riverglades: o Pristine Leather, a Torbernite) —: 1 se as duas facções têm um, "A"/"H" se
  só uma (o Thunder Ale e o Rhapsody Malt, só a Aliança: para a Horda, AH), 0 sem; fonte "tipo:o quê:skill" —
  "m:nó:skill" / "h:nó:skill" (o nó de menor skill que o dá; `MINERIO`), "s:couro:skill" (`COURO_SKILL`),
  "smelt:minério:skill[:feitiço]" (só a do cobre vem com a Mineração, skill 1 e sem feitiço; a do treinador leva o
  skill de aprender e o feitiço; a de quest — Dark Iron, Azerothium, Heavy Thorium — o amarelo do cliente e o
  feitiço), "f:fish:skill" (o peixe do `ns.profFishFor`: o skill de pescar sem escapar no lugar mais fácil
  dele, o nível + 95, até 300), ou "cloth" (`PANO`); venda e pilha do ItemSparse (`SellPrice`, `Stackable`). Entram também o que vai
  na fundição das barras usadas, até o minério (a barra de estanho, o carvão, os minérios).
- **Fundição** (`ns.profSmelt[barra] = { sp, n, r = { item, qtd, … }, c = quantas saem, t = { treinadores } | a = 1 |
  q = 1 }`): o feitiço, o que entra (SpellReagents: o bronze, cobre + estanho e saem 2; o aço, ferro + carvão) e de
  onde se aprende — `t`, o treinador de Mineração (a rota ensina); `a`, com a Mineração (o cobre); `q`, quest (o
  jogador tem de saber).
- **Treinadores** (`ns.profTeachers[linha] = { { n, id, zone, x, y, f, cap, rk } }`): os do cmangos que o Forever
  tem (com posição e facção), os ranks que cada um ensina (`rk`, os feitiços de rank: skill pedido 0/50/125/200 →
  teto 75/150/225/300 — o Drakk Stonehand só o Artesão de Couraria, o Simon Tanner só o Artífice) e o maior deles
  (`cap`); quem só ensina receitas (os médicos de Primeiros Socorros) entra com teto 0. Sem os de
  especialização. Annora (Encantamento de Artesão) fica dentro de Uldaman: a entrada (`DENTRO`).
- **Ranks sem treinador** (`ns.profSpecial[linha][rank]`, `ESPECIAIS`): o Especialista de Pesca, Culinária e
  Primeiros Socorros é um livro (os vendedores do banco, por facção); o Artesão deles é uma quest (Nat Pagle,
  Clamlette Surprise, Triage) — o gerador confere no cmangos que a quest dá um rank da linha. Por facção: a que tem
  treinador do rank (com posição) fica sem o especial e treina com ele (o Katoom the Angler, em Revantusk, ensina o
  Artesão de Pesca à Horda; a Aliança faz a quest do Nat Pagle). `lvl`: o nível que o
  livro (`RequiredLevel`; o de Pesca, 20; os outros, nenhum) ou a quest (`MinLevel`) pede.
- **Receitas à venda** (`ns.profRecipeItems[item] = { n, v = { vendedores com posição e facção } }`): só os
  vendedores comuns (a mesma regra dos reagentes: a do Gingerbread Cookie, só no Véu de Inverno, não está à venda).
- **Ferramentas** (`TotemCategory` e `SpellTotems` do cliente): a receita guarda a categoria que pede (`tl`); um
  item serve à categoria do mesmo tipo cuja máscara está contida na dele (o Runed Silver Rod serve ao de cobre).
  `ns.profTools[categoria] = { item, n, sat = { itens que servem }, sp = receita da linha que a cria, v =
  { vendedores } }` — o martelo, a picareta e a faca à venda; os bastões rúnicos, a Arclight Spanner, o Gyromatic
  Micro-Adjustor e a Philosopher's Stone criados. A coleta: `ns.profLineTools` (Mineração → picareta, Esfolar →
  faca, Pesca → a vara, `"pole"`: o feitiço de pescar pede a vara equipada; a vara é a arma da classe 2, subclasse
  20, que se equipa — a Goblin Fishing Pole, `InventoryType` 0, não; nem as de outro tipo com o nome: a Dwarven
  Fishing Pole, arma de fogo, e a Primitive Fishing Pole, arma de haste).

## Núcleo (`Professions.lua`, topo; `tools/profs-tests.lua`)

- **Ranks** (`P.RANKS`): Aprendiz 75 (nível 5), Jornaleiro 150 (skill 50, nível 10), Especialista 225 (125, 20),
  Artesão 300 (200, 35). As faixas de treino não se sobrepõem: cada uma começa no teto da anterior.
- **Coleta** (`P.GatherPlan`): por faixa (cortes nos tetos e no skill de cada nó), a zona de maior Σ (pontos do nó ×
  chance no meio da faixa); chance do nó: 1 até +25 do skill dele, cai em linha até 0 em +100. Fora as zonas
  iniciais e capitais da outra facção (`P.ENEMY`); zona de outro continente vale 0,6. A faixa seguinte na mesma zona
  só se junta à de antes com os mesmos nós (o nó que libera no meio entra no circuito; o que fica cinza sai).
- **Esfolar** (`P.SkinPlan`): o mesmo, com o skill pela fera (`P.SkinReq`) e só feras com a faixa toda até 3 níveis
  acima do jogador.
- **Pesca** (`P.FishPlan`): por faixa, a zona de maior nível sem escapar peixe com ponto para a facção do jogador
  (`P.FishPoints`; as de −70 sempre), o mesmo continente antes; fora a terra inicial da outra facção.
- **Circuito** (`P.Loop`): os pontos em células de 4, as 12 mais cheias, vizinho mais perto + 2-opt.
- **Criação** (`P.CraftPlan`): a cada 5 pontos, a receita aprendível de menor custo esperado por ponto ((custo +
  `CRAFT_COST`) ÷ chance, até o cinza dela; vezes = Σ 1/chance, guardadas ponto a ponto em `parts`). O `CRAFT_COST`
  (50 cobre por vez: o tempo de criar e juntar) tira a receita quase de graça do verde fundo. Aprendível: a do treinador (a partir do skill de aprender; com
  `taught`, só se um treinador da facção a ensina; a que vem com a profissão sempre), a de item que o jogador sabe,
  ou a de item à venda num vendedor da facção (`buyable`), que custa `BUY_FACTOR` (1,5)× — a ida ao vendedor — e é
  comprada uma vez (`buy`). Com `tools`, a receita que pede ferramenta só entra se dá para tê-la naquele skill (o
  jogador tem, um vendedor da facção vende, ou a linha a cria: a receita dela aprendível nesse skill e as
  ferramentas dela também). Sem nenhuma: para ali (`stuck`).
- **Lotes** (`P.Batches`, `P.Slots`): o passo se parte ponto a ponto em lotes cujos reagentes e o que se cria
  ocupam até `BAG_SLOTS` (16) espaços da bolsa (pela pilha do ProfData) — o `collect`/`buy` conta a bolsa, e 1660
  barras ou 71 capas não cabem. Cada lote: material e criar até o skill do fim dele. Um ponto sozinho que já passa
  (perto do cinza, o item que não empilha) fica inteiro, e o passo de criar avisa: venda ou desencante no caminho; o
  item que não empilha nada (pilha 1) e que os passos seguintes do plano não gastam todo avisa para limpar a bolsa
  antes do lote seguinte (a poção empilha; o Fine Leather Belt avisa quando nenhum passo o vira Dark Leather Belt;
  o que uma receita seguinte gasta, não).
- **Conta de chance**: as vezes de um lote são média + `MARGIN_SD` (1) desvio (a soma das geométricas de cada
  ponto, variância (1−p)/p²). Ainda assim pode faltar: o passo de criar tem `only … hasitem(reagente,qtd)` (o
  material de uma vez) e sai sozinho quando acaba; o guia cai no passo de juntar mais (mais 1 desvio, "o material
  acabou antes do N"; `only … not hasitem(reagente,pedido)`: some enquanto o material do lote dura e não entra no "a
  seguir") e no de criar de novo. Faltou de novo: no meio da receita, o lote seguinte cobre; no último lote dela, o
  criar de novo não tem `hasitem` e espera o skill (a receita seguinte pode pedir o skill que falta). "A seguir"
  (Viewer), na rota de profissão, julga os passos como se o jogador seguisse o plano (`hasitem` vale com
  `sim.items`: o criar do lote aparece, o juntar mais não) e não repete o criar do mesmo lote (o mesmo `complete` do
  criar atual ou do último mostrado); o criar do lote seguinte aparece. No juntar mais (o material acabou), os
  juntar mais seguidos valem pela bolsa de verdade (o do outro reagente vem a seguir). Só o `hasitem(id,n)` (o
  material) é simulado; o `hasitem(id)` da ferramenta é a bolsa de verdade — o "a seguir" mostra comprar a vara.
- **Página**: as vezes de cada passo com uma margem só (`P.Total`: média + 1 desvio do passo inteiro) — a sobra de
  cada lote serve ao seguinte, a soma das margens dos lotes não se compra.
- **Guia** (`P.Body`): aprender/treinar = `talk NPC##id |goto … |complete skill(id)>=1` / `skillmax(id)>=teto`; o
  circuito = passos `only skill(id)<fim` com `goto`, 3 voltas, e um passo final que espera no primeiro ponto
  (`goto … |complete skill(id)>=fim`); aprender a receita = `talk Treinador##id |goto … |complete knows(feitiço)`
  com `only skill(id)<fim`; comprar a receita = `buy 1 Receita##item |complete knows(feitiço)` (ler gasta o item);
  material = `buy`/`collect` com `only skill(id)<fim do lote`; criar = `only skill(id)<fim hasitem(…)…` +
  `craft N× Receita |complete skill(id)>=fim do lote`; depois dele, juntar mais e criar de novo (só com a conta de
  chance). A ferramenta: `only not hasitem(a) not hasitem(b)…` (cada item que serve: o passo some com qualquer um
  na bolsa, sem depender do skill); comprar `buy 1 Ferramenta##item |goto vendedor`; criar
  `craft 1× Ferramenta |complete hasitem(item)`.

## Jogo

- **Skill** (`P.Skill`, `ns.ProfSkill`): `C_SkillInfo.GetSkillLineInfoByID` (não depende do cabeçalho aberto na
  lista); sem a API, a lista: pelo `skillID` (qualquer idioma), sem ele pelo nome (feitiço, inglês ou o do addon).
  Condições no guia: `skill(id)<n`, `skillmax(id)>=n` (não aprendida: só `<`/`<=`) e `knows(feitiço)`
  (`IsPlayerSpell`). O `SKILL_LINES_CHANGED` atualiza a página e confere o guia (`ns.scheduleCheck`).
- **Verbo** `craft` no Parser (texto + `|complete`).
- **Treino**: o treinador mais perto (mesmo continente) da facção que ensina o rank (`rk` do `ns.profTeachers`); o
  livro ("compre e leia X") ou a quest ("faça a quest X") do `ns.profSpecial`; dentro de instância, "dentro de X" —
  e só se ninguém de fora no continente ensina (a Annora, em Uldaman, nível 37–47: o Artesão de Encantamento); o
  mesmo para o neutro na terra inicial da outra facção (`P.ENEMY`: o Twizwick, em Mulgore, para a Aliança);
  nível abaixo do pedido (o do rank no treinador; o do livro ou da quest no especial), "(pede o nível N)". Sem ninguém nos dados: a linha da página diz (para aprender, cai na lista de
  serviços, `Trainers.lua`).
- **Material** (`P.Source`): vendedor (venda ×4) > coleta ou fundição se o jogador tem a parceira com o skill da
  fonte (a fundição: com a Mineração, do treinador ou, a de quest, sabida — e o que entra nela dá para colher,
  fundir ou comprar no vendedor; até 10 prata na AH, compra; o peixe cru com a Pesca — "f:fish:skill"). A barra fundida custa o que entra nela por barra que
  sai (o aço: o ferro e o carvão); antes do material da receita, "aprender Smelt X" no treinador de Mineração da
  facção — a de cada barra dela e a das barras que entram (o estanho no bronze, o ferro no aço), numa visita ao que
  ensina todas (a Silvered Bronze Gauntlets: bronze, estanho e prata juntas) — e, antes do `collect` da barra,
  comprar o que entra do vendedor (o carvão); a nota diz os minérios a minerar e fundir (Copper Ore + Tin Ore) e o
  ponto é a zona com todos eles (o maior mínimo entre os nós; no continente do jogador, o outro só sem nenhuma aqui:
  na Horda em Kalimdor, o bronze não vai a Durotar, que não tem estanho, nem a Westfall) > AH (Auctionator) > desconhecido. O custo segue o
  valor do item (a AH; sem ela, venda ×4): colher custa `GATHER_FACTOR` (metade) dele — o mesmo na AH até 10 prata
  (só o lugar muda, sem salto); o desconhecido, o dobro. O `collect` de minério/erva aponta o melhor ponto do nó — a zona com mais pontos dele no continente do jogador
  (o outro só sem nenhuma aqui: o Leste tem muito mais pontos e ganharia sempre). O do peixe (a Culinária com a
  Pesca), a vara antes (como a picareta) e o lugar do `ns.profFishFor` que a Pesca do jogador pesca sem escapar (o
  nível + 95; o teto de 300 só sem outro lugar: o de nível 330 não pesca no 300 — a Bay of Storms perde para a
  Jagged Reef), depois o do continente, depois o de mais chance; fora a terra inicial da outra facção
  (`P.ENEMY`) e a vila dela (`f`). A nota diz o lugar — "pesque nos cardumes X (zona)", "pesque em subzona (zona)",
  "pesque em zona, longe de: subzonas", "pesque em qualquer água de zona" — e o ponto é só o do cardume (na água
  aberta e na subzona o mapa não diz onde: o passo vai sem `|goto`).
- **Receitas**: a do treinador que o jogador não sabe: "aprender X" no treinador mais perto da facção que a ensina
  — logo depois de um treino de rank, o do treino, se a ensina (o jogador está ali); e, logo depois do treino, mesmo
  com a primeira da faixa já sabida (ou à venda, ou que vem com a profissão), as que ele ensina e o skill deixa —
  (dentro de instância, "dentro de X", e por último, como no treino), antes do primeiro "fazer" dela — e, na mesma visita, as próximas da faixa que ele ensina e o skill já deixa; a à
  venda: "comprar X" no vendedor mais perto da facção. O que a rota manda aprender ou comprar vale como sabido nas
  faixas seguintes (não compra de novo).
- **Ferramentas**: o cliente pede a ferramenta na bolsa para criar e para colher (a vara, equipada). Antes da
  primeira receita que pede uma que o jogador não tem (bolsa e equipado, `GetItemCount`) e a rota ainda não deu:
  a de vendedor, "comprar X" no mais perto da facção; a criada, aprender a receita dela (treinador ou vendedor), o
  material de uma e "criar 1" — e antes as ferramentas que ela pede (a chave pede o martelo). A receita dela vai
  na visita ao treinador que ensina as receitas da faixa (se ele a ensina e o skill deixa) — também a da primeira
  receita da visita: a ferramenta (material e criar) vem depois de aprender e comprar as receitas —, não numa volta
  depois.
  Na coleta, antes do primeiro circuito e do treino da faixa (a vara: "equipe para pescar"; o Artesão da Pesca é a
  quest de pescar do Nat Pagle); sem circuito (faixa sem lugar para o nível), sem a ferramenta. O material de minerar ou esfolar da parceira
  (o minério, a barra, o couro), a picareta ou a faca antes do primeiro `collect`. A página mostra cada uma. A ferramenta feita como receita de
  skill (a chave, o bastão) avisa no "limpar a bolsa" para guardar uma.
- **No 300** (nada a subir): sem rota e sem passo de ferramenta (a página diz "já no 300").
- **Faixa sem lugar** (coleta, esfolar ou pesca sem zona para o nível do jogador): a rota para ali, sem o treino
  dessa faixa (que pode pedir um nível que o jogador não tem), e a página diz "suba de nível e reabra a rota".
- **Página Profissões** (Central, entre Colecionáveis e Segredos — `order` 5.2): à esquerda as 12, com skill/máximo; à direita a profissão, as combinações
  (`P.COMBOS`, com o porquê; dourada se o jogador não tem a outra; sem nenhuma — Primeiros Socorros —, sem o título)
  e o plano (treinos, faixas com zona e nós/feras,
  receitas a comprar, criações com vezes e materiais); "Fazer a rota" → `P:Start`. Atualiza no
  `SKILL_LINES_CHANGED`. No menu da Central, com a página nova, os itens se aproximam (passo até 34) para o último
  caber acima do rodapé (Configurações e Relatório).
- **Rota viva** (`P:Start`): o guia dinâmico "Profissoes/<inglês>", salvo em `ns.char.profRoutes` e re-registrado no
  `_INIT`; ao terminar volta ao guia de antes — a cadeia inteira, pulando rotas de profissão e a do diário. Abre do
  zero (passos e objetivos limpos). Nome da aba no idioma do jogador (`P.TitleOf`: Viewer, Central, toast). Com ela
  aberta, o Arrumar o diário e o Equipamento contam a rota de antes (como na do diário).

## Fora de escopo

- Preço por servidor sem Auctionator (sem ele, o valor de venda do item como régua).
- Receitas de drop, reputação e vendedor de estoque limitado (só entram se já aprendidas).
- Especializações (Armeiro, Goblin…) e o Artesão além de 300.

## Testes

- `lua5.1 tools/profs-tests.lua`: chance, faixas, circuito e espera, plano de criação (a barata, o cinza, receita de
  item, receita à venda), reagentes, treinos, texto do guia; dados reais: skill de aprender de receitas conhecidas
  (Copper Chain Belt 35, Wool Bandage 80), receitas que não se aprendem fora, couro da Feira não é de vendedor,
  feras que não se esfolam (o caranguejo, as aves e corujas novas do Forever) e que não se atacam fora (a amiga
  de uma facção fora do plano dela: os grifos Wildhammer, para a Aliança, do 40 ao 60), pesca nas zonas iniciais das duas facções, cada linha × facção × rank com quem
  ensine (pelo `rk`: o Drakk Stonehand só o Artesão, o teto é o maior rank), o nível dos livros e das quests de
  Artesão, o especial só para a facção sem treinador do rank (o Katoom para a Horda), o plano de 1 a 300 de cada criação (a Alfaiataria até 295: dali, só drop), receitas com recarga, de
  especialização (do treinador e o item com `RequiredAbility`) e de reputação fora, quem ensina cada receita, o skill da fonte do reagente (e o feitiço da
  fundição de quest), o custo de criar, os lotes que cabem na bolsa (em todo plano real), a compra da receita que
  conclui com `knows()`, a pilha do item feito (capa e munição), as ervas com apóstrofo, o aviso de bolsa cheia, a
  margem do lote e a variância de cada ponto, o `only hasitem` do criar, o juntar mais com `not hasitem`, o total da
  página com uma margem só; o plano sem a receita cuja ferramenta não dá para ter, os passos da ferramenta (`sem`,
  criar até tê-la), cada categoria pedida com a ferramenta nos dados (vendedor nas duas facções ou receita na
  linha), o bastão, a chave, o martelo, a picareta, a faca e a vara (sem a Goblin, a Dwarven e a Primitive Fishing Pole; com uma delas na
  bolsa, a rota ainda compra a vara); a fundição com o
  feitiço, o que entra (bronze, aço) nos reagentes e quem ensina (um treinador de Mineração nas duas facções); o nível
  de pesca do cmangos (as capitais −20, Moonglade, Burning Steppes; sem as instâncias), o peixe pela subzona (a
  Smallfish longe de Rut'theran Village; Shadowprey Village com a Rockscale Cod, sem a truta, vila da Horda;
  Revantusk e Sen'jin) e pelo cardume (o Oily Blackmouth School nos Barrens), o carvão de vendedor, os pontos de pesca da facção (cada uma com onde
  pescar em cada nível, fora da terra da outra; sem o Fishing Promoter; Shadowprey só para a Horda; Hillsbrad pelos cardumes, sem Southshore; NPC de facção só na zona sem cardume; o plano de pesca das
  duas facções nunca na vila nem na terra inicial da outra), cada lugar com um tipo só, o nível da zona e o skill da fonte pelo lugar mais fácil; o item
  de receita do mesmo nome (o manual do Major Healing Potion no 275, o Lesser Arcane Elixir da Alquimia, as Radiant
  Gloves da Alfaiataria); o peixe cru com o skill de pescar (25, 225; até 300), onde sai (a Brilliant Smallfish em
  Elwynn; cada zona com cardume, ≥ 15%, da maior) e o da estação fora.
- `tools/ui-smoke.lua` (claro e escuro): skill pelo id da API, pelo skillID e pelo nome, condições, o plano das 12,
  livro de Culinária, Artesão de Ferraria (Brikk Keencraft), faixas sem sobrepor e materiais por faixa, aprender cada
  receita antes de fazê-la, a receita à venda comprada uma vez (e concluída com `knows()`), o skill da parceira para
  fundir, o custo pelo valor (sem piso, sem salto nos 10 prata com a AH), o `collect` de erva com o ponto do nó, Annora "dentro de Uldaman" (no aprender e no treino de
  Artesão), nenhum material
  além da bolsa (cada lote cabe ou avisa; limpar só o que não empilha e o plano não gasta depois — o Fine Leather
  Belt da Couraria do 1), Esfolamento 255 no nível 18 só com o "sem lugar" (nem a faca) e 225/225 sem o treino de
  Artesão, a vara antes da quest de Artesão da Pesca (a Horda, com o Katoom the Angler), a receita logo depois do treino com o treinador dele (75, 150
  e 225 das criações), cada treino com quem ensina o rank (as 12, as duas facções, do aprender ao 225, de quatro
  lugares num mapa falso; ninguém de dentro de instância ou da terra inicial da outra facção se alguém de fora ensina, salvo na visita do treino; a receita
  que o do treino ensina e o skill da faixa deixa, na visita do treino), o nível do livro (o de Pesca pede 20; os outros, não), o `need` só no meio da
  receita, sem material o guia sai do criar para o de juntar mais, "a seguir" no material (o criar do lote), no criar
  (nem o juntar mais nem o criar de novo), no meio da receita (o criar do lote seguinte) e no juntar mais de dois
  reagentes (o do outro), o total da
  página menor que a soma dos lotes, a página (Primeiros Socorros sem o título das combinações), o Thunder Ale de
  vendedor só para a Aliança, o menu da Central acima do rodapé (Profissões entre
  Colecionáveis e Segredos), a rota viva, o passo de espera, a cadeia de rotas e a volta ao guia de antes;
  as ferramentas: cada criar e cada circuito com a ferramenta antes (o martelo da Ferraria, que some com o que serve
  na bolsa; nenhum passo com ela na bolsa), o Runed Copper Rod criado antes do primeiro encantamento (o `only` some
  com o de prata) e o de prata depois (aprendido na mesma visita ao treinador, como a chave da Engenharia sem
  Mineração; a de toda ferramenta do Encantamento ao lado de outra receita no mesmo treinador), a picareta antes do
  minério da parceira, a fundição do treinador aprendida antes de fundir (o Mithril com Mineração 175; a Dark Iron
  só sabida) com a das barras que entram, numa visita (o estanho no bronze; o ferro no aço, e o carvão comprado; o
  bronze e a prata da mesma receita, sem voltar ao treinador depois de juntar), a zona da barra com todos os
  minérios e a nota com eles, no continente do jogador (o bronze e a Coarse Stone da Horda em Kalimdor, a erva da
  Alquimia), a Mineração no 300 sem rota, o custo do aço pelo ferro e o carvão, a barra custando
  o minério, o "a seguir" no aprender da Pesca mostrando a vara, a receita barata cuja ferramenta não dá para ter fora do plano, a Engenharia
  com o martelo e a chave (aprender antes de criar; guardar uma das feitas), e a picareta, a faca e a vara (com
  "equipe") logo depois de aprender; a Culinária com a Pesca (300 e 100, as duas facções): o peixe que ela alcança
  pescado, não comprado, a vara antes, o lugar onde ele sai (a nota diz qual), que o skill pesca sem escapar e não é
  da outra facção nem vila dela, o ponto só no cardume e o guia montado; a nota e o `|goto` de cada lugar (cardume,
  subzona, longe de, a zona inteira; a vila da Horda, nada para a Aliança), a maior chance (a lista em qualquer
  ordem), o continente antes da chance, o skill antes do continente e o 330 só sem outro lugar; a rota de Pesca das
  duas facções com pontos em cada circuito; sem a Pesca, nada de pescar.
