# Revamp: o que o Polestar faz e o Lodestar ainda não (issue #89)

## Problema

O Polestar (fitzforge/polestar, GPL-3) cobre no dia a dia do leveling coisas que o Lodestar não faz: o objetivo não diz
quanto falta, uma quest com tempo não avisa, pular uma quest só pula o passo inteiro, abandonar uma quest por engano
deixa o guia parado sem dizer por quê, a janela fica na frente dentro da masmorra, não há atalho de teclado, e quem
quer ajudar a corrigir uma rota não tem como mandar onde está. A base do Lodestar segue melhor (rota pelo terreno,
planejador, horários, corrida, rede); o que falta é refino. As ideias vêm de lá; o código não: o Lodestar é MIT e nada
do Polestar é copiado.

## Comportamento

- **R1 Contador.** Objetivo ligado a quest (`|q id[/obj]`) mostra a contagem do jogo depois do texto: `3/8`; sem
  índice e com vários objetivos, `3/8 · 1/5`. `collect` sem quest e com conta mostra a bolsa: `2/5`. Feito, sem conta.
  A prévia "A seguir" mostra o mesmo. O objetivo fecha com a contagem, ou quando o jogo dá a quest como concluída no
  diário (`C_QuestLog.IsComplete`): a quest de evento, que o servidor conclui sem objetivo contável (os pylons de
  Un'Goro), anda ao clicar, sem esperar a entrega (#140).
- **R2 Tempo.** Quest com tempo mostra o que resta no objetivo (`4:59`, `1:02:03` acima de uma hora), atualizado a cada
  segundo. Aos 5 min e a 1 min um toast e um som, uma vez por quest e limite ("Avisos de quest com tempo", ligado).
- **R3 Falhada.** Quest falhada (escolta, tempo) mostra o objetivo apagado com "falhou: abandone e pegue de novo".
- **R4 Pular quest.** Clique direito numa linha de quest abre: Pular esta quest; Mostrar no diário (fora de combate);
  Abandonar (com a confirmação do próprio jogo). Pular tira a quest do guia **e as que dependem dela** (passos com
  `completed(id)` na condição, em cadeia), em todo guia, até desfazer. Um aviso no topo do passo diz o que saiu, com
  **Desfazer**, por 20 s. A quest pulada não é aceita pelo modo guloso; aceitá-la à mão desfaz o pulo dela.
- **R5 Abandonada.** Abandonar (sem entregar) uma quest que algum passo daqui para a frente ainda usa mostra no topo do
  passo: "Você abandonou [Quest]", com **Voltar por ela** (vai ao passo que a aceita, segurado como o Voltar) e
  **Pular** (R4). Some quando ela volta ao diário ou é pulada.
- **R6 Diário.** "Arrumar o diário" (menu ⋯, Configurações > Ferramentas, `/ls diario`) lista as quests do diário que o
  resto da rota não usa (o guia ativo do passo atual em diante, os guias seguintes da cadeia e as outras abas, do passo
  salvo em diante), cada uma com Abandonar, e à parte as concluídas que nenhum passo à frente entrega. Nada é abandonado
  sem o clique. Desde o #144 (specs/rota-diario) as duas listas viram três: vale fazer (com "Fazer a rota"),
  abandonar (com o motivo) e sem dados.
- **R7 Masmorra.** Ao entrar em masmorra, raide, campo de batalha ou arena, a janela do guia, a seta do guia e a
  automação saem; voltam ao sair ("Esconder em instâncias", ligado). Guia de masmorra ou sintonia ativo fica. `/ls`, o
  atalho ou o botão do minimapa reabrem lá dentro. Na primeira vez, um toast diz isso.
- **R8 Atalhos.** Bindings.xml, seção Lodestar: mostrar/esconder a janela, próximo, anterior, painel Viagem, usar o item
  da quest, arrumar o diário, relatório.
- **R9 Shift.** Com Shift apertado ao abrir o NPC, o vendedor ou o mestre de voo, o Lodestar não aceita, não entrega,
  não escolhe, não vende, não repara e não voa.
- **R10 Voo automático** (opcional, desligado). No mestre de voo, se a rota tem um voo a partir daqui e o nó está no
  mapa, voa para ele; Shift escolhe à mão.
- **R11 Melhoria.** Tooltip de item equipável e usável que é melhoria sobre o equipado: `▲ Melhoria +N%` (verde). Na
  escolha de recompensa, uma seta verde na melhor melhoria ("Dicas de equipamento", ligado).
- **R12 Relatório.** "Relatar um problema" (menu ⋯, Configurações > Ferramentas, `/ls report`): uma janela com texto
  pronto para copiar (versão, cliente, guia, passo e seus objetivos, mapa e coordenada, nível, classe, raça, facção,
  quests do passo no diário, outros addons ligados) e o endereço das issues. Nada sai sozinho. Leva também as quests
  que o guia pulou por o NPC não as dar (R15), com NPC, classe, raça e nível: o dado para corrigir a rota.
- **R15 NPC que não dá a quest** ("Pular passo indisponível", ligado). No NPC do passo, se ele não oferece nenhuma
  das quests a aceitar (e elas não estão no diário nem entregues), a quest sai do guia para o personagem (os passos
  de objetivo e entrega dela também) e o passo anda, com aviso no chat. Vale com o NPC listando outras quests (na
  conversa ou na saudação de várias quests) e com o NPC sem quest nenhuma (#142: o Knight of Mourning só dá a série
  dele ao paladino); neste último caso, se o NPC tem opção de conversa, não pula (a quest pode abrir nela). Quest de
  nível acima do jogador (`ns.questReq`) não pula: o NPC a esconde por isso; o chat diz o nível em que ela abre e o
  passo fica. Aceitar a quest à mão a devolve ao guia e, na mesma classe e raça de quem anotou, tira a anotação (o alt
  de outra classe que a aceita só confirma a restrição). A quest pulada fica anotada na conta para o
  relatório (R12), as 30 mais recentes primeiro.
- **R13 Avisar o grupo** (ligado desde #127; desliga nas Configurações — a linha "Lodestar - …" também divulga o addon).
  Em grupo (não raide, não instância de campo), uma linha no chat do grupo quando uma quest do diário fica pronta para
  entregar e quando um objetivo dela fecha. Formato (#131, `PartyTell.Line`): a estrela (`{rt1}`, a marca amarela),
  "Lodestar - ", o link da quest e o resto — "★ Lodestar - [Quest] pronta para entregar!" e "★ Lodestar - [Quest] 8/8
  Kobold Vermin slain" (o texto do objetivo como o jogo dá; acima de 255 bytes, o texto é cortado no fim sem partir
  letra). Se a quest fica pronta junto com o último objetivo, só a
  linha de pronta; quest já avisada pronta não volta a falar de objetivo; objetivo sem texto, com os dados do servidor
  chegando, é desconhecido e não conta. Uma vez por quest e por objetivo, no máximo 3 linhas por atualização do diário
  (o que não sai se perde, não se repete); nada no login, no /reload nem para o que já estava feito. O save antigo
  com o padrão desligado gravado passa a ligado uma vez só (`partyTellOn`).
- **R14 TomTom** (opcional, desligado). Sem o TomTom instalado: `TomTom:AddWaypoint(mapa, x, y, opções)` de outros
  addons e `/way [#mapa|zona] x y [nome]` viram o destino manual do Lodestar; `RemoveWaypoint` limpa. Com o TomTom,
  nada muda. (#117) O `/way` agora põe uma parada antes do destino (o `AddWaypoint` dos outros addons segue trocando o
  destino manual); `/way off` tira o manual e as paradas.

## Fora

Dados que o cliente não tem (busca de itens, raros, masmorra no lugar do grind, mapa sem névoa), gamepad, skins,
cliente desktop e guias de comunidade com compilador: ficam para outra rodada. Lembrete de montaria segue fora (o
Forever não diz em que nível ela vem; ver Milestones.lua).

## Critérios de aceite

- `tools/revamp-tests.lua` cobre R1 (contador), R2 (formato e avisos), R4 (dependentes, desfazer), R5 (passo de volta,
  uso à frente), R6 (o que a rota usa), R12 (texto) e R14 (`/way`).
- Toda a suíte existente segue verde; nenhuma chamada a global removido do cliente (tools/forever-guides.lua).
- Tudo novo em Configurações; o que fala com outras pessoas ou outros addons (R13, R14) e o voo automático nascem
  desligados.
- Textos em inglês e português; os outros idiomas caem no inglês.
