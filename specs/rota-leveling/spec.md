# Rota de leveling com as zonas novas do Forever (issue #97)

## Problema

Os guias de leveling vinham do QuestieDB 1.0.10 (cliente 70245): sem a Riverglades nem Mount Hyjal. A Aliança
parava no 57 e a Horda no 58 só com quests. Sobravam grind (599k XP na Aliança, 938k na Horda) e quests cinza.

## Comportamento

- **R1 Banco atual.** tools/questiedb.py lê o repositório-fonte do QuestieDB, rodando o carregador do próprio
  QuestieDB: base, correções e passes derivados, como no addon empacotado. O caminho do .toc empacotado segue
  valendo. O import usa o QuestV2 do cliente 1.60.1.71139; fonte.json registra a versão e o commit.
- **R2 Zonas novas na cadeia.** A Riverglades (38-44 Aliança, 39-43 Horda, depois de Badlands) e Mount Hyjal (56-60)
  entram nos guias e no `next`.
- **R3 Ordem pelo nível de verdade.** A próxima zona sai do nível simulado do personagem (XP das quests do
  roteador). O prazo de cada guia é o que vier primeiro: a mediana ou 4 níveis antes de 30% dele ficar cinza.
  - Guia de 59+ fica fora da cadeia.
  - Guia pequeno só se funde com outro a até 10 níveis.
  - Quest que pede mais de 3 níveis acima da saída simulada do guia vai para um guia posterior.
  - Humano, Anão e Skyborne entram pelos Eastern Kingdoms. Elfo Noturno segue por Darkshore.
- **R4 Especiais e dados.** Os guias de classe, masmorra e reputação foram regerados do banco novo; o
  pré-requisito de classe fora de masmorra vira `completed()`. QuestLevels.lua passa a vir do banco do Forever
  primeiro, com o pfQuest como reserva. ForeverData.lua foi regerado.
- **R5 Season of Discovery.** As correntes de runa (76000-85999) ficam fora do leveling, menos as de xamã, que já
  estavam.
- **R6 Quests que dão bolsa (#137).** Toda quest de leveling cuja recompensa é uma bolsa entra no guia, junto com a
  cadeia que leva a ela. São 29, nas duas facções; ficam de fora a reputação, a Darkmoon, a Season of Discovery e as
  de nível 60 (Rakh'likh).
  - **De onde sai o conjunto (`Router.bolsas`):** os itens da classe Container com `questRewards` no banco corrigido.
    O `questiedb.py` põe essas bolsas no items.json, sem lista fixa.
  - **Filtros:** o `longe` (objetivo ou entrega noutro continente) e a passada final não tiram a quest de bolsa nem
    os pré-requisitos dela fora de classe. A dependente de um pré-requisito tirado vira `completed()`.
  - **Onde cai (`bolsa_na_cadeia`):**
    - A quest vai com o guia do elo anterior quando ele é posterior na cadeia ou fica noutro continente.
    - O elo que pede mais nível que a saída do guia passa para o primeiro guia seguinte do mesmo continente que chega
      lá. A saída é a simulada, com teto no título e no 59. Exemplos: Vyrin's Revenge, de Loch Modan para Redridge;
      The Binding do bruxo da Aliança, para Dustwallow.
    - Se nenhum guia chega ao nível, a cadeia inteira sai, junto com os passos que só esperariam por ela. Foi o caso
      de Rakh'likh, de nível 60: sem a ida a Azshara, e sem os passos mortos de Azshara e das Plaguelands.
    - O título dos guias e as zonas que eles visitam saem da atribuição de antes, então nenhum arquivo muda de nome.
  - **Entrega adiada:** a quest de bolsa pode ter a entrega adiada para um guia que passa pela zona dela, mesmo que
    ele já tenha passado lá antes. Exemplo: Cortello's Riddle (626) entrega nas Hinterlands.
  - **Masmorra (`gen_special.bolsas_de_masmorra`):** a cadeia que começa dentro de uma masmorra vai para o guia dela
    (The Platinum Discs em Uldaman).
  - **Diário (`aberto`):** o limite é de 20 por personagem: as quests do guia, mais as levadas deste guia para um
    seguinte (`transito`), mais a classe com mais quests abertas.
  - **Resultado:** Cortello's Riddle em Stranglethorn 43-50, com a entrega nas Hinterlands; Making Do em Darkshore
    (ida e volta de barco a Stormwind, ~13 min a pé); o The Binding do bruxo da Horda em Thousand Needles.
  - **Verificação:** a demo do router (`bolsas_nos_guias`) confere três coisas e falha sem bolsas no items.json:
    - cada quest de bolsa tem `accept` e `turnin` num guia;
    - todo `completed()` do caminho é satisfeito por algum guia;
    - nenhum `level>=` do caminho passa do teto do guia.
  - **Derivados regerados:** QuestLevels.lua e Caves.lua (Bloodfen Burrow).
- **R7 Classe que o banco não traz (#142).** `CLASSE_OVERRIDES` no router dá a classe a quest nova do Forever que o
  banco deixa para todos e o jogo não oferece: The Knight of Mourning (93030) abre a série da The Reliquary of Tyr
  (99187, paladino) no mesmo NPC e não é oferecida a um xamã da Horda; sai do Tirisfal Glades 53-60 de quem não é
  paladino e entra no guia de classe. Novas entradas vêm das quests que o relatório lista como não oferecidas
  (revamp-polestar R15).

- **R8 QuestieDB 1.1.7 (#146).** O banco passa de 1.1.6 (661d7ff) a 1.1.7 (3d6ad7a): 9 quests novas (sets e
  montaria) e ~200 correções (objetivos, gatilhos, NPCs, XP). O que muda as rotas:
  - **Masmorras novas do Forever rotuladas.** 49 quests que o banco dava sem zona são de The Drowned City,
    Krol'dok Stronghold, Alcaz Prison e Blackmaw Hold. A rota as punha no leveling (Azshara, Felwood, Alterac,
    Un'Goro, Dustwallow, Stranglethorn, Riverglades) e mandava fazer masmorra sozinho; agora viram os guias de
    masmorra delas (Aliança e Horda).
  - **Texto que manda entrar** (`Router._texto_entra`): "Enter Blackmaw Hold", "In the heart of Blackrock
    Spire", "Venture to Maraudon"... faz a quest ser de masmorra mesmo com objetivo no banco (uma fonte do item
    fora, comum e de um ponto só, a deixava no leveling). A gêmea da outra facção sem texto vai junto pelo nome.
    Saem do leveling Blackmaw Pouches (as duas), Mother's Milk e Rot and Regret.
  - **Continuações de masmorra** (`gen_special.continuacoes`): a quest cujo pré-requisito está no guia da
    masmorra e que não está em guia nenhum entra nele (The Web of Magic, Return of the Ring, The Last Barov,
    The Lord of Blackrock...). Antes o leveling as tirava e elas sumiam. Ficam de fora as de profissão (The
    Journey Has Just Begun) e as da zona de outra masmorra (The God Hakkar é do Sunken Temple, não de Zul'Farrak).
  - **Ordem das trilhas.** Cada continente ordena os guias pela mediana inteira e, no empate, pela entrada e pelo
    topo. Sem as quests de Blackmaw Hold, a mediana de Azshara 52-56 caiu um pouco abaixo da de Un'Goro 51-55 e
    Azshara passou à frente (entrada no 49,9 com `ding 51`).
  - **Faixas dos guias.** 14 guias de leveling mudaram de faixa; a chave velha migra pelo `RenamedGuideKey`, menos
    `Alliance/Alterac Mountains (45-53)` e `Horde/Mulgore (29-30)`, sem guia de faixa que cruze: as quests de
    masmorra deles saíram e as outras foram para outros guias (Alterac 34-40, Hinterlands, Blasted Lands; Thousand
    Needles 28-33). A aba fecha e o autopilot escolhe outro guia.
  - **Grind na auditoria** (simulação de cada raça pela cadeia `next`, XP do banco): Aliança cai em toda raça
    (humano 128k → 107k XP, elfo noturno 259k → 199k); a Horda sobe (orc 162k → 205k, morto-vivo 2k → 49k). Contra
    a rota antiga sem as quests que saíram do leveling (que o jogador solo não faz), a Horda fica 18-26k acima (orc
    187k → 205k): 18-26k na entrada de Un'Goro e, no morto-vivo, Felwood de 17k a 49k. Cinza igual ou menos em toda
    raça.
  - **Na página Masmorras** entram as quatro, com a entrada do QuestieDB (`support/Forever/Zones/dungeons.lua`), o
    mapa da instância do Map.db2 e a faixa pelo nível das quests (35-41, 38-46, 50-55, 52-60). O pfQuest não as
    tem: ficam sem chefes nem loot (`nobosses`), e o detalhe diz isso.
  - Derivados regerados: QuestLevels, SpawnAreas, QuestEnders, ForeverData, Caves, DungeonData e SubZones.

## Critérios de aceite

- validate_guides.py APROVADO (0 ocorrências), check_special.py 0 problemas, self-test do router ok (com as 29
  quests de bolsa nos guias).
- Toda raça chega ao 60 na simulação. Em relação ao antes: menos quest cinza e menos grind por facção.
- docs/rota-auditoria-2026-11.md com antes × depois; a suíte Lua inteira verde.
