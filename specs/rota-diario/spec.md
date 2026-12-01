# Rota do diário

Issue: #144.

## Problema

Pedido em jogo: "implementa a funcionalidade de completar as quests que estão fora da rota mas estão paradas no quest
log, avisa pra abandonar as cinzas e que não valem a pena e faz a melhor rota pra completar as que valem".

O "Arrumar o diário" (revamp-polestar R6) já listava as quests do diário que a rota não usa e as concluídas que nenhum
passo à frente entrega, cada uma com Abandonar. Faltava dizer quais valem a pena e levar o jogador a fazê-las.

## Comportamento

- **Candidatas:** as duas listas do Arrumar o diário (`QuestLogTidy:Lists`): fora da rota e por fazer, e concluídas
  sem entrega à frente. A aba da rota do diário não conta como rota (as quests dela seguem candidatas; refazer a rota
  não as perde); com ela aberta, a rota é o guia de antes, do passo em que ficou.
- **Abandonar (motivo na linha)** — a concluída que só falta entregar não é cinza nem de grupo (o difícil já foi):
  quem decide é o valor.
  - *cinza* (`QuestState.IsGreyQuest`);
  - *falhou* (`C_QuestLog.IsFailed`);
  - *grupo* — elite, masmorra, raide ou grupo sugerido acima de 1 (`suggestedGroup`, `GetQuestTagInfo`);
  - *não compensa* — a XP por segundo do desvio (XP da quest ÷ o tempo que ela soma à rota) abaixo de 60% do ritmo
    de referência; a linha diz "~N min por X XP".
- **Sem dados:** objetivo aberto sem área de nascimento (SpawnAreas) que o diário case (`AreaGoals.LogIndex`), ou
  quest sem lugar de entrega (QuestEnders). Fica fora da rota, com Abandonar.
- **Vale fazer:** o resto, na ordem da rota, com "+XP · ~N min".
- **XP da quest:** `GetQuestLogRewardXP` (0 no nível máximo); sem a função, a estimativa `20·nível^1,5 + 60` (dobrada
  com objetivo). No nível máximo a XP não decide (sem corte por valor).
- **Ritmo de referência (XP/s):** o total da sessão do XPHud, com 1 h de sessão; antes disso, `UnitXPMax ÷ (0,25 +
  0,04·nível) h` (o nível 52 sobe em ~2,3 h).
- **Tempo:**
  - *objetivo:* 30 s de chegada mais, pelo que falta, 25 s por mob, 35 s por item, 15 s por objeto (90 s sem conta);
  - *viagem (núcleo, para ordenar):* no mesmo continente, o menor entre a pé (velocidade medida do Travel) e voo
    (`90 + d/30` s); noutro continente, 900 s. A navegação de cada passo é a do planejador de sempre.
- **A melhor rota (`LogRoute.Tour`):** começa no jogador e termina no ponto do passo atual do guia (a volta conta).
  Gulosa pelo mais perto (só a viagem), objetivo antes da entrega da mesma quest; depois melhora movendo um ponto de
  cada vez enquanto a soma cair (até 6 voltas). O objetivo vai à área de nascimento com mais pontos no continente do
  jogador (de outro, só sem nenhuma nele); a entrega, ao lugar mais perto do primeiro objetivo da quest (sem
  objetivo, do jogador).
- **Corte (`LogRoute.Plan`):** com a rota feita, a quest de menor XP/s abaixo do limite sai ("não compensa") e a rota
  se refaz (só a gulosa, rápida), até não sobrar nenhuma abaixo; a melhora roda uma vez, na rota final.
- **Sem a posição do jogador** (masmorra, tela de carregamento): as três listas saem só pela classificação, sem o
  tempo e sem "Fazer a rota".
- **Fazer a rota:** um guia dinâmico, `Diario/Quest Log` (a aba diz "Quests do diário"), com um passo por objetivo (`kill`/`collect`/`click`
  com `|q quest/objetivo` e `|goto` na área) e um por entrega (`turnin`). Abre como aba; o `next` é o guia de antes,
  então ao terminar volta a ele no passo em que estava (`ChainGuide`). O texto fica em `LodestarCharDB.logRoute` e o
  guia é registrado de novo no `_INIT` (a aba sobrevive ao /reload). Fazer a rota de novo troca o guia.
- **Arrumar o diário:** três seções — *Vale fazer* (com "Fazer a rota" e "~N min · +X XP": o desvio, o que a rota soma
  à ida direta ao ponto do guia), *Abandonar* e
  *Sem dados* —, cada linha com Abandonar. A conta refaz ao abrir e quando o diário muda.
- **Aviso:** 20 s depois de entrar no jogo e ao subir de nível, um toast "N quests do diário não compensam" quando
  há alguma para abandonar e a lista mudou desde o último aviso; o clique abre o Arrumar o diário. Configurações >
  Ferramentas, "Avisar quests para abandonar" (ligado).

## Testes

`tools/logroute-tests.lua` (lua5.1): tempo do objetivo, viagem, ordem com precedência (a entrega nunca antes do
objetivo), a melhora da ordem, o corte por valor, a classificação (cinza, falhou, grupo, sem dados) e o texto do
guia. `tools/ui-smoke.lua`: a janela com as três seções e o guia dinâmico abrindo e voltando.

## Critérios de aceite

1. Com uma quest cinza fora da rota, o toast avisa e o Arrumar o diário a lista em Abandonar ("cinza").
2. Duas quests fora da rota na zona: "Fazer a rota" abre a aba com os objetivos e as entregas na ordem; os passos
   andam sozinhos (objetivo pelo diário, entrega ao entregar).
3. No fim da aba, o guia de antes volta no passo em que estava.
4. Quest noutro continente com pouca XP fica em Abandonar ("não compensa").
