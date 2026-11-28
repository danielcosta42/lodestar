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
  cadeia que leva a ela. São 31, nas duas facções; a reputação, a Darkmoon e a Season of Discovery ficam de fora.
  - **De onde sai o conjunto (`Router.bolsas`):** os itens da classe Container com `questRewards` no banco corrigido.
    O `questiedb.py` põe essas bolsas no items.json, sem lista fixa.
  - **Filtros:** o `longe` (objetivo ou entrega noutro continente) e a passada final não tiram a quest de bolsa nem
    os pré-requisitos dela fora de classe. A dependente de um pré-requisito tirado vira `completed()`.
  - **Onde cai (`bolsa_na_cadeia`):** a quest vai com o guia do elo anterior quando ele é posterior na cadeia ou fica
    noutro continente. O título dos guias e as zonas que eles visitam saem da atribuição de antes, então nenhum
    arquivo muda de nome e a ordem dos guias fica a mesma.
  - **Masmorra (`gen_special.bolsas_de_masmorra`):** a cadeia que começa dentro de uma masmorra vai para o guia dela
    (The Platinum Discs em Uldaman).
  - **Resultado:** Cortello's Riddle no fim de Stranglethorn 43-50; a cadeia de Rakh'likh (The Demon Hunter → The
    Formation of Felbane → Azshara) a partir de Swamp of Sorrows; Making Do em Darkshore, que agora faz ida e volta
    de barco a Stormwind; o The Binding de bruxo da Horda em Thousand Needles.
  - **Verificação:** a demo do router (`bolsas_nos_guias`) confere que cada quest de bolsa tem `accept` e `turnin`
    num guia e que todo `completed()` do caminho é satisfeito por algum guia. Ela falha sem bolsas no items.json.

## Critérios de aceite

- validate_guides.py APROVADO (0 ocorrências), check_special.py 0 problemas, self-test do router ok (com as 31
  quests de bolsa nos guias).
- Toda raça chega ao 60 na simulação. Em relação ao antes: menos quest cinza e menos grind por facção.
- docs/rota-auditoria-2026-11.md com antes × depois; a suíte Lua inteira verde.
