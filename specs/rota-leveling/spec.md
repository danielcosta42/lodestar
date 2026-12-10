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

- **R9 A rota como o jogador a anda (#151).** O feedback veio da Barrens: o guia passava pela Crossroads com
  Harpy Lieutenants pronta e só mandava entregar na volta de Camp Taurajo, e havia passo de entrega sem NPC.
  - **Auditoria** (`tools/route_audit.py`).
    - **Quem anda:** a cadeia `next` de cada raça × classe — por facção, as 20 combinações do jogo clássico, a
      Skyborne com as 8 classes e as outras que um `only` de guia cita (o Forever tem Undead Paladin e Orc Mage,
      Troll Warlock, Dwarf Shaman, Gnome Priest e Human Hunter): 31 perfis por facção. O guia que nenhuma cadeia
      alcança (Alterac Mountains e Mulgore de nível 60) é andado por todo perfil da facção, do `ding` da entrada,
      conhecendo todos os voos.
    - **Como anda:** avalia o `only` como o Guide.lua e pula o passo que o jogo pularia. Como lá, `isdead` é
      falso, `skill(id)<N` é verdadeiro (a perícia que o perfil não aprendeu fica abaixo) e `level>=` sem o número
      é falso.
      - Conhece o voo da capital da raça (a Skyborne, nenhum) e aprende o do passo `{fp}`.
      - A entrega com o objetivo só na nota, a quem deu a quest, faz a quest ali (Mapping the Way Forward se
        explora em Shaper's Terrace e se entrega em Ironforge). A outro NPC ("Speak with Senani…"), a nota é a
        própria entrega.
    - **Como mede:** em jardas de caminhada (`tools/mundo.py`).
      - A coordenada de mundo sai dos retângulos do UiMapAssignment do build pinado, baixado se faltar. Sem ele, é
        erro, não medida vazia.
      - O trecho conta a pé ou de voo, o que for mais rápido, entre os mestres que o perfil conhece. Só contam os
        mestres da rede ligada (5 nós ou mais) do TravelData.
      - O voo é o do melhor par entre os 4 mestres mais perto de cada ponta. Só o mais perto ficava às vezes do
        lado errado: de Ironforge a Northshire, o anão voava a Darkshire e andava 1962 jd, e parar no Marshal
        Haggard, no caminho, saía mais barato que não parar (desvio negativo).
      - A pé, somam-se 200 jd por troca de zona e 200 por capital em que se entra ou de que se sai (portão,
        elevador).
      - Entre continentes, conta a ida ao cais do barco ou zepelim e a vinda do cais do outro lado; a viagem em
        si é a mesma por qualquer caminho. O cais não tem zona: a perna até ele não soma troca de zona nem capital.
        Sem barco ou zepelim que ligue os dois (da ilha de Zephras dos Skyborne a Mulgore), conta 1500 jd, não 0.
      - A rota de um guia sai de onde o perfil acabou o guia de antes na cadeia (a chegada). Sem ela, o voo
        posto no começo do guia saía de graça na conta.
      - O guia inicial sai de onde a raça nasce: o NPC da primeira quest dela. Sem isso, ir ao primeiro passo não
        custava nada: Dun Morogh 4-10 começava em Talin Keeneye, 358 jd a oeste de Sten Stoutarm, e voltava a ele.
      - É um modelo: o voo vai reto entre os dois mestres, sem a rede de rotas nem os segundos de cada uma do
        TravelData. Serve para comparar duas versões do mesmo guia, não para cronometrar.
    - **PASSA**: entrega pronta que a rota adia passando por quem a recebe. Vale quando:
      - parar lá custa até 300 jd;
      - depois a rota se afasta 400 jd ou mais;
      - e entregar ali encurta a rota em 50 jd ou mais. A conta é contra o que a visita custa onde está: a ida e
        a volta do vilarejo (os passos de só entregar ou só aceitar a até 150 jd do NPC).
      - Ou a rota passa no NPC (parar custa até 60 jd, ou um ponto da rota fica a até 60 jd dele) e depois sai do
        vilarejo (150 jd) antes de voltar a ele: basta, sem conta de ganho nem de afastamento. Em Stranglethorn, o
        jogador ficava no acampamento rebelde a 18 jd de Sergeant Yohwa com The Second Rebellion e Bad Medicine
        prontas, ia a Erlgadin, voltava para entregar e ia a Erlgadin de novo. Em Swamp of Sorrows, pegava Threat
        From the Sea com Tok'Kar, a 57 jd de Katar (parar custava 114 jd), e só a entregava depois de uma volta de
        3200 jd.
      - Cada passo por onde a rota passa assim é um lugar a tentar: com Krazek's Cookery pronta, a rota passa
        perto do Krazek no cais de Booty Bay e, cinco passos depois, no próprio Krazek. Do passo vale o ponto de
        menor desvio: com The Thandol Span pronta, o primeiro ponto de um passo de Wetlands passa a 54 jd de Rhag
        Garmason e o terceiro, a 2.
      - Um dos dois pontos tem de ficar na zona do NPC: a reta não vê a serra entre zonas, e Letter to Jin'Zil
        (Malaka'Jin, em Stonetalon) ia para entre a Crossroads e Thunder Bluff.
      - A quest que vem no diário de outro guia está pronta desde o primeiro ponto, se nenhum passo a faz:
        Calling in the Reserves, carta de Stonetalon, passava por Grish Longrunner no começo de Thousand
        Needles e só era entregue na volta, 1132 jd depois.
    - **FICA**: a PASSA que não dá para antecipar a nenhum desses lugares, com o porquê do lugar de menor desvio:
      - lá um perfil andaria mais, perderia uma entrega ou um aceite, pegaria quest antes do nível ou do
        pré-requisito, ou passaria de 18 quests no diário;
      - a rota volta lá depois (o ganho máximo, em jd, vai no porquê);
      - é o caminho de quest com tempo ou de escolta;
      - um passo entre lá e aqui depende dela, ou ela leva um aceite que pede uma entrega que fica entre lá e aqui;
      - a seguinte dela, aceita mais adiante no mesmo lugar, não pode ir junto;
      - o passo vizinho que só um perfil não simulado anda (o `only` de outra quest de classe) ficaria a mais de
        300 jd dela. Se os vizinhos dele ficam a até 400 jd dos dos simulados (o mesmo caminho), vale o desvio
        destes;
      - quem anda um passo com `only` que nenhum perfil simulado anda andaria mais de 300 jd a mais, que no guia
        de agora ou no de antes da passada (o Gorn de Badlands, entre os passos de Lotwil de quem fez a 713 fora
        do guia).
        - Quem anda: cada perfil da classe e da raça da condição que pode pegar as quests que ela pede ter ou ter
          feito, com os passos dele e os dela. O `level>=N` vale para todos: a simulação só conta o XP das quests,
          e o jogador vai à frente (291 dos 756 passos de `level` não são andados por perfil nenhum).
        - Mede como os perfis: com os voos que ele conhece, desde a chegada.
        - Olha os passos do trecho que muda e os de entre ele e o passo de antes e o de depois que todo perfil
          anda (o vizinho de quem o anda).
        - Em Dun Morogh, a cópia `not Mage` de Speak with Shoni levava o bruxo gnomo de nível 20, nos passos de
          Gakin's Summons, a andar 991 jd a mais; a pé, eram 19 a menos.
    - **ORDEM**: entrega antes de um passo que ainda faz a quest.
    - **SEMNPC**: accept/turnin de quest que o banco dá ou recebe num NPC ou objeto, sem uma linha `talk`,
      `click`, `use`, `collect`, `kill` ou `buy` antes dele no passo.
    - **LONGE**: NPC/objeto a mais de 60 jd do `|goto`, ou sem spawn na zona.
    - **ATOA**: passo só de ir (voo, viagem; não o `goto` de explorar ou de escolta) com ida e volta de mais de
      1500 jd.
    - **SEMMAPA**: `goto` em zona sem mapa de mundo.
    - Sai com 1 se houver algo além de FICA.
    - Mede cada mudança contra o guia como está. A passada final mede também contra o guia de antes dela (os 30
      jd somados); se só isso barra uma mudança, a auditoria a mostra como PASSA e sai com 1: o caso pede olho.
  - **Roteador.**
    - A entrega a objeto ganha o `click <objeto>##id` (o Control Console de The Samophlange).
    - O ponto de voo vai onde a rota de todos passa mais perto dele: o primeiro lugar com desvio até 100 jd acima
      do mínimo. O `only` de nível ou de quest conta como de todos; o de classe ou raça, não.
    - Se todo lugar de todos fica a mais de 1500 jd, o voo vai no passo de alguns que passa pelo mestre, com a
      condição dele. Sem medida de desvio, no primeiro passo de todos que passa lá, sem condição.
    - No primeiro passo do guia, de onde o jogador chega não se sabe: o desvio conta ida e volta. Contando só a
      ida, o de Searing Gorge (Grisha) ia no começo, a 153 jd de Kalaran, por onde o guia de antes acaba.
    - O roteador não sabe quem anda cada passo nem de onde o jogador chega; a passada final prova o lugar (abaixo).
    - Antes, o de Camp Taurajo ia no passo de uma quest só de Tauren, e o orc ia lá e voltava.
  - **Passada final do generate_all** (`route_audit.polir`): guia a guia, uma entrega de cada vez, auditando de
    novo depois de cada uma.
    - Primeiro a PASSA. Depois, com a mesma prova, a entrega que custa um desvio de até 1500 jd num ponto de antes
      e poupa mais que isso onde está (The Ashenvale Hunt, em Splintertree, antes de Ordanus, ali do lado).
    - A entrega vai para antes do ponto onde a rota passa. Se esse ponto é de um passo de objetivos com vários
      pontos, o passo se parte em dois, e o `talk` do NPC fica com a linha do ponto dele.
    - Vai a visita inteira: os passos de só entregar ou só aceitar do mesmo vilarejo; o aceite de quest com tempo
      ou escolta fica. A visita atravessa o passo de classe ou raça (`only X`), que os outros não andam — não o
      `only not X`, que quase todos andam —, mas começa e acaba num passo perto dela; o de estado de quest
      (`haveq`, `completed`, `level`) longe dali a quebra. Senão, a entrega e a seguinte no mesmo NPC, se
      só pede a entrega. A cópia que sobra sai.
    - A seguinte da cadeia, aceita mais adiante no mesmo lugar, vai junto; se não pode, a entrega fica (entregar
      Find the Lost Guards no corpo, sair e voltar ali só para aceitar Discover Rolf's Fate). A escolta e a quest
      com tempo, que o roteador aceita por último de propósito, ficam sem prender a entrega.
    - A carta (quest pronta ao aceitar) para alguém a até 400 jd de quem a dá vai com a entrega dela: o jogador
      não sai de Ratchet com The Missing Shipment pronta para Dizzywig, a 165 jd, nem leva Favorite Food de
      Borstan para longe de Migi, a 368 jd. A carta para outra zona vai só.
    - Não vai o aceite cujo pré-requisito (`preSingle`/`preGroup` ou `completed()`) é entregue entre lá e aqui.
    - Um passo entre lá e aqui que depende da entrega (cita a quest no accept/turnin, num `|q` ou no `only`)
      prende a entrega. Só o aceite da seguinte com `completed(q)` pode ficar depois dela; com `not completed(q)`
      ou `haveq(q)`, o jogo pularia o passo. O `##id` de NPC, objeto ou item não conta como citar.
    - Só vale se, andando o guia novo, nenhum perfil anda mais de 30 jd a mais — que o guia de agora e, somadas as
      mudanças, que o guia antes da passada —, perde uma entrega ou um aceite, pega quest antes do nível (o
      `reqLevel`, ou mais de 2 níveis acima dele: a regra do roteador) ou do pré-requisito (`preSingle`/`preGroup`),
      entrega antes de fazer o objetivo (ORDEM), para numa entrega sem ter a quest (o Guide.lua não pula esse passo)
      ou passa de 18 quests no diário (o `DIARIO` do roteador) — e algum encurta 50 jd ou mais, ou a rota passa no
      NPC.
    - Alguém tem de entregar no lugar novo: a cópia de uma cópia, que não muda nada, não vale (em Tirisfal, a
      `not Undead` de Fields of Grief se repetia sem fim).
    - Depois de cada mudança, tenta de novo o que antes não dava.
    - Se os que piorariam são todos de uma classe ou raça, e ela tem passo próprio no trecho ou logo depois da
      entrega, vai uma cópia `not <ela>`: na Barrens, o orc e o troll entregam Return to the Crossroads. a Zargh
      quando o voo de Orgrimmar chega à Crossroads, antes de ir a Seereth, e o ladino, que dali vai a Ratchet,
      na volta. A original fica para eles; quem fez a cópia acha a original feita (`IsQuestComplete`). Vale
      também para o perfil de fora da simulação: The Ashenvale Hunt vai para Splintertree com `not Warlock`,
      porque o bruxo no meio da cadeia de Dogran andaria mais. O vizinho que só quem não foi simulado anda é o
      de quem anda a cópia, não a original.
    - Nada entra entre o aceite e a entrega de quest com tempo (Apothecary Zamah), nem entre o aceite e o passo de
      uma escolta. "Within the time allowed" também é quest com tempo (The Rethban Gauntlet).
    - O passo `{fp}` sem condição vai, entre o lugar dele, o começo do guia e os lugares de antes de um passo cujo
      caminho passa a até 300 jd do mestre, ao primeiro onde cada perfil anda até 100 jd acima do lugar de menor
      rota somada, cada um desde a chegada. Aprender o voo cedo vale, e a conta não vê: pela menor soma, Omusa
      Thunderhorn ia para o passo 202 da Barrens 12-19, muito depois de a rota passar por ele no 130, a 42 jd.
      - Vai ao primeiro lugar que cabe nos 100 jd, encurte ou não. Em Duskwood 21-28 o jogador falava com Madame
        Eva, a 50 jd de Felicia Maline, 80 passos antes do voo. Em Wetlands 22-29 o roteador o punha no passo 2,
        onde um elfo andava 113 jd além do lugar de menor soma.
      - Nenhum perfil anda mais de 30 jd, perde nada ou passa de 18 quests no diário (como no `plano`), e o caminho
        que a simulação não cobre não alonga.
      - Não entra entre o aceite e a entrega de quest com tempo nem no caminho da escolta.
      - Em Teldrassil 48-55 o roteador punha o voo depois de Daryn, entre ele e Troyas, que só quem fez a 2944 anda
        (+146 jd para todos); em Stranglethorn 43-47 da Horda, a 4062 jd de ida e volta. Vem antes das entregas.
    - Depois do voo, os aceites: o passo de só pegar quest (falar com quem dá, ou juntar o item que a começa, e
      aceitar) vai ao lugar de menor rota somada entre os de um passo cujo caminho passa a até 300 jd de quem a dá,
      antes dele ou depois, até o primeiro passo que usa a quest. Só antes, se o objetivo dela está só na nota da
      entrega, que não diz onde ele se faz: Blademaster's Bonfires, em Mount Hyjal, ia para depois de Dae'gun, onde
      ficam as fogueiras.
      - A passada é gulosa, e a ordem pesa: roda duas vezes e fica com a de menor soma (no empate, a primeira).
        Na primeira, a volta inicial só leva aceites para antes, e o aceite cedo abre a entrega no caminho:
        Messenger to Stormwind, em Redridge, ia para o fim e levava a entrega a uma ida só a Stormwind; pega na
        primeira visita a Lakeshire, ela é entregue na compra do Merlot; os cinco aceites de Steamwheedle Port, em
        Tanaris, não ficam para uma segunda volta a Gadgetzan. Na segunda, os aceites vão para os dois lados desde a
        volta inicial, o que dá mais em Azshara da Horda.
      - Depois dos passos, os grupos: dois ou mais passos seguidos de só pegar quest ou aprender o voo, a até 150 jd
        do primeiro, vão juntos (o voo, só para antes). Mover um de cada vez não desfaz a visita: Madame Eva e o
        voo de Darkshire, em Duskwood, ficavam entre Raven Hill e Sven's Camp.
      - Aceites e entregas voltam pelo menos duas vezes e até 4, enquanto as entregas mudam: um abre o outro (The
        Bloodsail Buccaneers, em Stranglethorn 33-40, ficava pronta no caminho depois de um aceite levado antes).
      - Se o aceite deixa a quest pronta no vilarejo de quem a recebe (a rota passa a até 60 jd dele antes de se
        afastar 150 jd), a entrega vai junto, logo depois (Argent Dawn Commission, em Western Plaguelands); se ela
        não pode ir, o aceite fica (Threat From the Sea, em Swamp of Sorrows: entregar a Katar logo depois de
        Tok'Kar faria o guerreiro orc andar 68 jd a mais). A passagem mais adiante fica para as entregas: o crachá
        de Lieutenant Paval Reethe, em Dustwallow, é pego em Shady Rest e entregue na ida a Theramore.
      - O passo de `level>=` que nenhum perfil anda não vai para antes: a simulação não prova o nível dele, e mais
        cedo o jogador chega mais baixo. Nem sozinho, nem num grupo (o grupo vai sem ele), nem com uma entrega (a
        visita que vai junto com ela; a seguinte da cadeia, se é um deles, segura a entrega): em Stranglethorn 35-41
        da Horda, Excelsior e The Bloodsail Buccaneers subiam com as entregas de Booty Bay; em Hillsbrad 32-40, The
        Crown of Will com a de Undercity.
      - Só se a soma cai 50 jd e nenhum perfil anda mais de 30 jd acima da rota de antes da passada, perde nada,
        pega a quest antes do nível ou do pré-requisito, entrega antes do objetivo, para numa entrega sem a quest
        ou passa de 18 no diário, e o caminho que a simulação não cobre não alonga. A conta é contra a rota de
        antes da passada, não contra a de agora: a passada pode desfazer o que um aceite levado antes deu a um
        perfil, se dá mais aos outros.
      - Para antes, não passa da entrega de um pré-requisito (`preSingle`/`preGroup`, o `completed()` do `only`)
        nem de um passo que a cita: o jogo não a daria ali, ou pularia o passo. Para nenhum lado, passa do aceite
        de uma quest que exclui a dela ou que ela exclui (`exclusiveTo`, que no banco nem sempre vem dos dois
        lados), do `ding` da entrada (quem chega abaixo dele perde a quest de `only level>=`: Tanaris 41-48 punha
        cinco antes do `ding 40`) ou do último ponto do guia, de onde o próximo começa.
      - Na simulação, cada falta conta à parte (o nível do jogo, o do roteador, o pré-requisito): A Lost Master,
        em Darkshore, já vinha acima do nível, e isso escondia o pré-requisito que faltava antes.
      - A quest com tempo ou de escolta fica, e nada entra no caminho de uma.
      - Em Arathi Highlands 31-40, o jogador chega de Swamp of Sorrows em cima da Waterlogged Letter, e o guia o
        mandava a Refuge Pointe, a Stormwind e de volta ao sul para pegá-la; ela vai para o começo.
      - Na Barrens 12-19, Tribes at War vai para a passada por Camp Taurajo, e os aceites da Crossroads para a
        primeira visita. Centaur Bracers fica logo antes das braçadeiras: levada só para antes, ela ia ao começo e,
        depois que a ida à capital mudou, ficava 629 jd a oeste da Crossroads. Avenge My Village vai para a fala
        com Seereth Stonebreak, a 11 jd de Makaba; era uma ida de 1130 jd.
      - Em Winterspring, Luck Be With You ficava na segunda visita a Mau'ari depois que a entrega de A Little Luck
        foi para a primeira; a volta depois das entregas a leva junto. Em Stranglethorn 33-40, The Cook in the
        Cage volta para antes do complexo Kurzen.
      - Uma de cada vez, em até três voltas pelo guia; o que um perfil não anda pela classe ou pela raça não é
        andado de novo para ele.
    - A `rev` é recalculada.
    - A passada não refaz a cadeia de guias: cada um prova as mudanças com quem chega a ele como o de antes o
      deixava. Se ela mudasse como um perfil chega a um guia — o estado (quests, nível, voos) ou o ponto: uma
      entrega que passa de um `ding`, o último passo do guia de antes —, a prova daquele guia não valeria, e o
      gerador para antes de escrever.
  - **As versões de antes.**
    - A primeira (9f6d331) também antecipava no roteador, pela reta e sem simular: a rota de 826 pares guia ×
      perfil ficou mais longa (Felwood da Horda +3715 jd, com a entrega de Islen, na Barrens, entre Winterspring e
      Un'Goro).
    - A segunda (1f3f39e) já simulava, mas supunha todo voo conhecido: The Ashenvale Hunt ia para Splintertree com
      cópia `not Warrior`, por um voo que o jogador não tem. A rota de 70 pares ficou mais longa (Stonetalon +2773
      jd para o caçador tauren).
    - A terceira (b455642) levava o aceite de The Missing Shipment para a primeira passada por Ratchet sem a
      entrega, a 165 jd, e entregava Find the Lost Guards longe do aceite da seguinte, no mesmo corpo.
    - A quarta (f3ba29b) partia o passo de Riverglades entre o `talk` de Kor'gar e a compra dele, provava só o
      primeiro lugar por onde a rota passava (o jogador falava quatro vezes com o Krazek com Krazek's Cookery
      pronta), pedia 100 jd de ganho até no próprio NPC (The Missing Kor'kron, em Azshara), media a distância da
      carta pela entrega que ia, não por quem a dá (Favorite Food saía de perto de Migi), e contava a perna de
      barco ou zepelim como 0.
    - A quinta (79f1d7b) punha Letter to Jin'Zil entre a Crossroads e Thunder Bluff, pela reta que atravessa a
      serra; provava só o primeiro ponto de cada passo (The Thandol Span ficava com a rota a 2 jd de Rhag);
      não via a carta que vem de outro guia (Calling in the Reserves); voava só do mestre mais perto de cada
      ponta, e dois FICA de Elwynn eram artefato disso (um com desvio negativo); e media os 30 jd de tolerância
      só contra a última mudança, sem somar as do guia.
    - A sexta (0cbf899) pedia que a rota se afastasse 400 jd até quando passava no próprio NPC (em Stranglethorn,
      Sergeant Yohwa a 18 jd, com duas entregas prontas, e a rota ia a Erlgadin, a 345, e voltava); não andava
      as combinações do Forever (Undead Paladin passava por Shari Stilwell com Continue Your Training pronta e
      voltava 780 jd depois; o Dwarf Shaman passava por Thelsamar com Rat Catching pronta); e contava só a ida
      até o voo no primeiro passo (Searing Gorge: Kalaran → Grisha → Kalaran, 306 jd).
    - A sétima (09dbb7a) punha o voo no lugar de menor soma (Omusa no passo 202 da Barrens 12-19); media a pé, só
      contra a última mudança e só perto da entrega o caminho que a simulação não cobre (a cópia de Speak with
      Shoni); e não guardava o voo da quest com tempo nem da escolta.
    - A oitava (750d599) deixava o voo no lugar do roteador quando o primeiro lugar dos 100 jd não encurtava
      (Wetlands); escrevia os guias antes de provar a cadeia; tomava a Skyborne das duas facções por quem pode
      pegar uma quest; e não levava aceite nenhum para o caminho (a carta de Arathi).
    - A nona (faf83ef) só levava aceite para antes (Centaur Bracers ficava no começo da Barrens, longe das
      braçadeiras) e passava do `ding` da entrada (Tanaris 41-48). Não olhava os aceites de novo depois das
      entregas (Luck Be With You), começava o guia inicial de graça (Dun Morogh) e deixava o voo no lugar do
      roteador quando um lugar de antes cabia sem encurtar (Duskwood).
    - A décima (74dc86d) já na primeira volta levava aceite para depois (Messenger to Stormwind, em Redridge, foi
      para o fim; Steamwheedle Port, em Tanaris, e três aceites de Light's Hope ficavam para uma segunda visita),
      movia um passo de cada vez (Madame Eva e o voo, em Duskwood) e levava para depois o aceite com o objetivo só
      na nota da entrega (Blademaster's Bonfires).
    - A décima primeira (a3d6ca5) via a entrega no NPC só pelo desvio: Threat From the Sea, levada para Tok'Kar, a
      57 jd de Katar, ficava pronta durante uma volta de 3200 jd. Não tentava a cópia `not Rogue` de Return to
      the Crossroads. (o passo do ladino vem logo depois da entrega); e um grupo levava para antes passos de
      `level>=` que nenhum perfil anda.
    - A décima segunda (6bbca1d) ainda levava esses passos de `level>=` para antes com as entregas (Excelsior e
      The Bloodsail Buccaneers em Stranglethorn 35-41, The Crown of Will em Hillsbrad 32-40).
  - **Resultado** (90 guias de leveling, 31 perfis por facção mais os dos guias fora da cadeia; antes = aa53f9b, o
    commit anterior ao #151, e depois pela mesma auditoria final):
    - Antes: PASSA 177, SEMNPC 165, ATOA 1 e FICA 57. Depois: 0, 0, 0 e 51 FICA.
    - 1029 mudanças de aceite (contando cada volta) e 196 entregas antecipadas; 7 com cópia `not <classe ou raça>`:
      Zalazane em Durotar (o caçador volta a Sen'jin pelo Hunter's Path), Elmore's Task em Elwynn (o sacerdote),
      The Ashenvale Hunt em Stonetalon (o bruxo), Messenger to Stormwind em Redridge (o ladino, que pega Redridge
      Rendezvous na mesma ida a Stormwind, entrega a Solomon depois de Lucius), Return to the Crossroads. na
      Barrens (o ladino), Bingles' Missing Supplies em Loch Modan (o xamã) e The Hunter's Way em Mulgore (o
      caçador). Speak with Shoni, em Dun Morogh, fica: a cópia `not Mage` alongaria o caminho do bruxo gnomo.
    - Rota somada dos 2445 pares guia × perfil da cadeia (sem os guias fora dela), desde a chegada (no guia
      inicial, de onde a raça nasce): −7,26 milhões de jd (−6,30%). Nenhum par ficou mais longo; 2163 encurtaram
      mais de 100 jd.
    - Os que mais encurtaram, em média por perfil: Barrens 12-19 (−16384 jd), Western Plaguelands da Aliança
      (−15325), Redridge (−11823), Azshara da Horda (−10355) e Stonetalon (−10099).
    - As 51 FICA:
      - 31 em que um perfil andaria mais;
      - 6 em que um aceite que iria junto pede uma entrega que fica (Tears of the Lady e Feathers for Binding, em
        Zephras, com o aceite seguinte pedindo também a das heranças, que o jogador ainda junta; The Haunted
        Mills, em Tirisfal, com Speak with Sevren pedindo também Deaths in the Family, entregue mais adiante; Beached
        Sea Turtle, em Darkshore, com Beached Sea Creature pedindo também Fruit of the Sea);
      - 5 em que a rota volta lá depois;
      - 4 em que um perfil pegaria quest antes do nível ou do pré-requisito (Plagued Lands em Darkshore, Report to
        Orgnil em Durotar, Rot Hide Clues em Silverpine, Raptor Thieves na Barrens);
      - 1 cuja seguinte no mesmo lugar fica e leva a rota lá (The First and the Last, do ladino, em Alterac);
      - 2 no caminho de escolta ou de quest com tempo (Hamuul Runetotem, dentro da 853; Deliver the News);
      - 1 pelo vizinho não simulado (Cleansing Winds, em Mount Hyjal);
      - 1 em que um perfil perderia uma entrega ou um aceite (The Cliffspring River, o guerreiro elfo).
    - Harpy Lieutenants, do feedback, fica para o tauren: ele sai do norte para Camp Taurajo pegar Journey to the
      Crossroads, volta à Crossroads e entrega as duas juntas. Antecipar faria o tauren andar 104 jd a mais. O
      tauren chega de Mulgore passando por Camp Taurajo, mas o guia de antes acaba na Crossroads, e a simulação o
      faz chegar ali: pegar Journey na chegada fica para #152.
    - Southsea Freebooters vai, com a cadeia de The Missing Shipment, para a primeira passada por Ratchet.
    - A geração leva uns 40 min (a passada roda as duas ordens em cada guia) e é determinística (duas rodadas, os
      mesmos bytes). `guide_integrity`: 1255 ocorrências, todas LOW/MED.
  - **Fica para #152** (já era assim antes):
    - A Barrens começa mandando de volta à capital para quest que o guia anterior podia ter dado ali.
    - Call of Earth do Shaman vai na variante da outra raça.
    - O chifre do Chen's Empty Keg é uma ida ao sul só para ele.
    - Há aceites fora do caminho que a passada não leva: o que pede chegar de outro guia (Journey to the
      Crossroads do tauren) e o que o roteador segura pelo nível (Ishamuhale, na Barrens).
    - Ordem dentro de um vilarejo ou caverna: Sickening Lights, em Riverglades, sai da caverna e volta; o Pilot
      Bellowfiz, em Dun Morogh, vai e volta entre Kharanos e Steelgrill's Depot.
    - Na Barrens da Horda, o morto-vivo e o Skyborne não aprendem o voo da Crossroads (o roteador põe um `{fp}`
      por zona), e o de Ratchet não é passo de voo. O tauren passa por Omusa Thunderhorn ao pegar Journey to the
      Crossroads com Kirge, mas o `{fp}` dela é de todos e fica para a visita de todos a Camp Taurajo: só uma
      cópia por raça o poria ali.
    - Em Durotar 5-12, Benedict's Chest vem antes de matar Lieutenant Benedict, que deixa a chave dele.
    - A passada não move passo de objetivo (matar, juntar, explorar, comprar): com o aceite levado para antes, a
      rota pode passar pelo objetivo com a quest no diário e voltar lá depois (Down the Scarlet Path em Desolace,
      WANTED: Lieutenant Fangore em Redridge, Uldaman Reagent Run em Badlands, Caliph Scorpidsting em Tanaris);
      Noboru the Cudgel, em Swamp of Sorrows, e as compras do Dry Times (Darkshire antes de Goldshire), em Redridge,
      vão e voltam; em Swamp of Sorrows, levar para depois os objetivos entre Tok'Kar e Katar poupa 1525 jd.
    - Aceite e entrega juntos para outra visita: Harlo, em Winterspring da Aliança, fica para a segunda visita a
      Everlook. Em Alterac 60-60, Mapping the Way Forward vem depois da ida a Un'Goro.
    - A simulação estima o nível só pelo XP de quest, e o jogador real vem acima: 291 dos 756 passos de `level>=`
      nenhum perfil anda, e o que fica no caminho deles a auditoria não vê. Threat from Below, do caçador em
      Durotar 5-12, passa pronta por Orgnil, em Razor Hill, e é entregue 1107 jd depois; Keep An Eye Out, em
      Stranglethorn 43-47, fica para depois dos navios.
    - Deepmoss Spider Eggs, na Barrens 12-19, é uma ida a Ratchet só para Mebok Mizzyrix (5618 jd), e Stonetalon
      19-26 passa ali logo depois: entregar no guia seguinte pede mudar a cadeia.
    - A nota da entrega é o objetivo da quest: a de Return to the Crossroads. manda comprar o voo em Orgrimmar
      também ao ladino, que entrega vindo de Seereth.
  - **Fica para #152** (da regra de nível desta passada):
    - O passo de `level>=` que nenhum perfil anda não sobe, e quem chega acima do nível estimado paga a volta: em
      Hillsbrad 32-40, o morto-vivo já com 34 em Undercity sai de Varimathras para Faranell e Parqual e volta a
      Sharlindra (The Crown of Will), 250 a 325 jd a mais que antes da regra (dois ou três níveis acima), ainda
      menos que antes do #151; levar o passo para antes faria quem chega abaixo perdê-lo. Uma cópia do passo junto
      da visita daria os dois.

## Critérios de aceite

- validate_guides.py APROVADO (0 ocorrências), check_special.py 0 problemas, self-test do router ok (com as 29
  quests de bolsa nos guias).
- Toda raça chega ao 60 na simulação. Em relação ao antes: menos quest cinza e menos grind por facção.
- docs/rota-auditoria-2026-11.md com antes × depois; a suíte Lua inteira verde.
- `python3 tools/route_audit.py` sai com 0: nenhuma PASSA, SEMNPC, LONGE, ORDEM ou ATOA; cada FICA com o porquê
  (#151).
