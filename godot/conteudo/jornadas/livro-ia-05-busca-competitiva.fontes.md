# Fontes do portal 5: Busca competitiva (planeta do livro)

Conferidas em 05/11/2026.

## Base

Russell e Norvig, *Inteligência Artificial*, 3ª edição brasileira (2013), capítulo 5, páginas 203 a 247 do PDF. Li o capítulo inteiro: seções 5.1 a 5.9, notas bibliográficas e históricas, exercícios 5.1 a 5.22 e as cinco notas de rodapé. As equações e as figuras não vieram na extração de texto.

A narração é escrita com palavras próprias. As árvores, os tabuleiros, os dados e as estradas são desenhos novos, sem copiar as figuras. A árvore do minimax e da poda usa números próprios, não os da Figura 5.2.

## Conferência de hoje (05/11/2026)

| Afirmação do livro | Situação | O que foi feito |
|--------------------|----------|-----------------|
| Os humanos mantêm vantagem no Go, com programas em nível amador avançado no tabuleiro completo | **Desatualizada** | O AlphaGo venceu Lee Sedol por 4 a 1, em março de 2016 ([Wikipédia](https://en.wikipedia.org/wiki/AlphaGo_versus_Lee_Sedol)). O método, de [Silver et al., Nature, 2016](https://www.nature.com/articles/nature16961), junta busca em árvore de Monte Carlo e redes neurais. A narração diz isso |
| Os humanos mantêm vantagem no pôquer | **Desatualizada** | O Libratus venceu profissionais no pôquer de dois jogadores em 2017, e o Pluribus, em mesas de seis, em 2019 ([Brown e Sandholm, Science, 2019](https://www.cmu.edu/news/stories/archives/2019/july/cmu-facebook-ai-beats-poker-pros.html)). A narração cita o Pluribus |
| Jogos com vários jogadores envolvem alianças (seção 5.2.2) | Correta, com caso atual | O Cicero teve mais que o dobro da pontuação média humana em 40 partidas de Diplomacy e ficou entre os 10% melhores ([Meta, Science, 2022](https://pubmed.ncbi.nlm.nih.gov/36413172/)) |
| Programas superaram os campeões de xadrez | Correta, e a distância cresceu | Não usei números de força atuais na narração. Registro: o [AlphaZero (Science, 2018)](https://deepmind.google/research/breakthroughs/alphazero/) aprendeu xadrez, shogi e Go só jogando contra si mesmo |
| O Deep Blue venceu Kasparov em um "jogo de exibição" | Imprecisa na tradução | Foi uma partida de seis jogos, em maio de 1997, com placar de 3,5 a 2,5 ([Britannica](https://www.britannica.com/print/article/155485)). A narração não cita o placar |
| O RYBKA venceu o mundial de xadrez de computadores em 2008 e 2009 | **Mudou depois do livro** | Em 2011, a ICGA anulou os títulos do Rybka de 2007 a 2010, por plágio dos programas Crafty e Fruit. A decisão foi contestada ([Chess.com](https://www.chess.com/news/view/rybka-disqualified-and-banned-from-world-computer-chess-championships)). Fica fora da narração |
| O maior Elo já registrado é 2.851, de Kasparov | **Desatualizada** | Carlsen chegou a 2.882 em maio de 2014 ([Wikipédia](https://en.wikipedia.org/wiki/Magnus_Carlsen)). Fica fora da narração |
| Finais de xadrez resolvidos com até 5 peças e alguns de 6; o mais longo exige 517 lances | **Desatualizada** | Os finais de 7 peças foram resolvidos em 2012, no supercomputador Lomonosov, com um mate em 549 lances ([Wikipédia, Solving chess](https://en.wikipedia.org/wiki/Solving_chess)). Os 517 lances são contados até a captura, e não até o mate. Os finais de 8 peças ainda estão incompletos ([ChessBase](https://en.chessbase.com/post/8-piece-endgame-tablebases-first-findings-and-interview)) |
| As damas foram resolvidas: com jogo perfeito, empate | Correta | [Schaeffer et al., Science, 2007](https://www.cs.mcgill.ca/~dprecup/courses/AI/Materials/checkers_is_solved.pdf) |
| Ninguém supera os computadores no Othello | Correta, e foi além | O Othello 8×8 foi resolvido de forma fraca em 2023: com jogo perfeito, empate ([Takizawa, arXiv:2310.19387](https://arxiv.org/abs/2310.19387)). O autor diz que o resultado fica "logo acima" do critério de solução fraca |
| A partir da seção 5.6: no Stratego, a observação é parcial | Correta, com caso atual | O DeepNash ficou entre os 3 melhores da plataforma Gravon em 2022, com 84% de vitórias ([DeepMind](https://deepmind.google/blog/mastering-stratego-the-classic-game-of-imperfect-information/)). Fica fora da narração |
| Programas de jogo superam os humanos (resumo 5.9) | Correta, mas com ressalva | Uma estratégia adversária venceu o KataGo, de nível sobre-humano, em mais de 97% das partidas, e é simples o bastante para um amador repetir ([Wang et al., ICML 2023](https://arxiv.org/abs/2211.00241)). A narração cita isso |
| O grafo do xadrez tem cerca de 10^40 nós distintos | Estimativa antiga | Uma estimativa de John Tromp dá cerca de 4,8 × 10^44 posições legais, mas encontrei só fóruns e o código dele, sem artigo revisado ([talkchess](https://talkchess.com/viewtopic.php?p=923949)). A narração usa só a árvore de 10^154 nós, que é conta do próprio livro |
| A primeira máquina de jogar foi construída por volta de 1890 por Torres y Quevedo | **Data errada** | O El Ajedrecista é de 1912 e jogava o final rei e torre contra rei ([History of Information](https://www.historyofinformation.com/detail.php?id=569)). Fica fora da narração |
| Zermelo publicou em 1912 | Imprecisa | O trabalho foi apresentado no congresso de 1912 e publicado em 1913. Fica fora da narração |

**Não conferido:** o bridge (o livro diz que os humanos ainda vencem). Por isso, a narração não fala de bridge.

## Erros na tradução e na extração do PDF

| No PDF | Correto | Como conferi |
|--------|---------|--------------|
| Figura 5.3: VALOR-MIN começa com v ← −∞ | v ← +∞ | Com −∞, o mínimo nunca muda. É o que o algoritmo exige |
| Figura 5.7: VALOR-MIN chama VALOR-MIN | Chama VALOR-MAX | Os jogadores se alternam |
| Figura 5.7: "se v ≤ a" | "se v ≤ α" | Letra trocada |
| Utilidade do xadrez: "+1, 0 ou ." | +1, 0 ou ½ | A fração sumiu na extração |
| "um cavalo ou um bispo pena 3" | vale 3 | Erro de digitação |
| Go "em nível proprietário" no tabuleiro 9×9 | nível profissional | Tradução errada de *professional* |
| "A Seção 6.5 explicou" (gamão) | Seção 5.5 | O assunto está na 5.5 |
| "Palavras cruzadas" (QUACKLE, Maven) | Scrabble | O exercício 5.4 usa o nome Scrabble. O jogo é de formar palavras com peças sorteadas |
| "em 200, resolveu o jogo de damas" | 2007 | Schaeffer et al., 2007 |
| "Ruflam Ponomariov", "Eigen Vladimirov" | Ruslan Ponomariov, Evgeny Vladimirov | Nomes dos enxadristas |
| "lances mortais" e "heurística de lance mortal" | No inglês, *killer moves* | O termo usual em português varia. A narração não usa o termo |

## Contas conferidas

Conferi com um script as contas abaixo.

| O que foi conferido | Resultado |
|---|---|
| 35^100 | 10^154,4, como no livro |
| 35^5 | 52.521.875, "cerca de 50 milhões" |
| Raiz de 35 | 5,9, "6 em vez de 35" |
| 9! | 362.880 |
| Partidas de jogo da velha | 255.168 |
| Valor do jogo da velha com jogo perfeito | Empate |
| Final RBCR: 462 × 62 × 61 × 2 | 3.494.568 |
| Mãos de bridge: C(26, 13) | 10.400.600 |
| Valor esperado 72%, 20%, 8% | 0,76 |
| Lançamentos distintos de dois dados | 21 |
| Figura 5.14, com erro normal nas folhas | Ramo esquerdo melhor em 71,3% (σ = 5) e 58,0% (σ = 2), como no livro |

As 462 posições dos dois reis valem quando se usa a simetria do tabuleiro. Sem ela, são 3.612.

## Como cada interação vai ensinar

| Novidade | Estação | O que é feito | Comportamento |
|---|---|---|---|
| **Adversário que responde** (nova) | `partida` | Jogo da velha contra um minimax completo. É a primeira vez que o mundo joga contra o jogador | Se perder, o tabuleiro se limpa. Passa com empate. Vencer é impossível, e a previsão anterior prepara isso |
| **Valor que sobe** (nova) | `minimax` | Árvore de 2 jogadas, com 3 caminhos e 9 folhas. O jogador escolhe o valor que sobe em cada nó | Escolha errada mostra por que o adversário não faria isso, sem punir |
| **Tesoura** (nova) | `tesoura` e `alfa-beta` | A mesma árvore, com folhas escondidas. O jogador descobre folhas e corta caminhos | Cortar um caminho que ainda pode mudar a escolha é recusado, com uma dica. Passa ao achar a resposta certa, com 7 folhas ou menos |
| **Revanche contra uma IA míope** (nova) | `revanche` | A mesma IA, com o mesmo minimax, mas com profundidade 1 e a função de avaliação do exercício 5.9 | Dicas em degraus depois de derrotas ou empates. Precisa vencer |
| Pergunta de previsão | `adversario`, `minimax`, `horizonte`, `dados`, `neblina` | O jogador escolhe antes de ver | Nenhuma resposta bloqueia ou é punida |
| Revisão no quiz | `fim` | Liga a função de avaliação à heurística do portal 3 | Igual ao quiz |

**"Lembra?":** a árvore E-OU do portal 4 volta igual na estação `e-ou`, com os nós OU virando MAX e os nós E virando MIN. A ponte é do próprio livro: "MAX no papel de OU e MIN equivalente a E". Os oito fantasmas do portal 4 voltam na estação `neblina`, para o estado de crença do Kriegspiel. O conjunto explorado do portal 3 volta como tabela de transposição, que o livro diz ser "idêntica à lista explorada". As redes neurais do planeta IA aparecem na estação `hoje`.

## Simulações usadas no desenho do jogo

São simulações minhas, feitas para ajustar os desafios. Não são dados do livro.

| O que foi simulado | Resultado |
|---|---|
| Árvore própria: caminhos com folhas (7, 11, 6), (3, 9, 10) e (9, 12, 4) | Minimax: 6, pelo primeiro caminho. Alfa-beta descobre 7 das 9 folhas |
| A mesma árvore, com o terceiro caminho na ordem (4, 9, 12) | Alfa-beta descobre só 5 folhas |
| Jogo da velha contra um minimax de profundidade limitada, com a avaliação do exercício 5.9 e desempate pela primeira casa | Profundidade 1: o jogador que começa pode vencer. Profundidade 2: não pode. Profundidade 3: pode. Profundidade 4 ou mais: não pode |
| Exemplo próprio dos dados: jogada 1 com (3, 3), jogada 2 com (1, 4) | Média 3 contra 2,5: jogada 1. Trocando 4 por 40: 3 contra 20,5, jogada 2 |

A profundidade não melhora a IA de forma regular: a de profundidade 3 pode ser vencida, e a de 2, não. Por isso, a revanche usa só a profundidade 1 e não promete que "enxergar mais sempre ajuda" em profundidades pequenas. O resultado depende da regra de desempate.

Simulação da revanche, com as regras do jogo (desempate pela primeira casa livre):

| O que foi simulado | Resultado |
|---|---|
| Cada uma das 9 primeiras jogadas, contra a IA de profundidade 1 | Todas podem levar à vitória |
| As mesmas 9, contra a IA completa | Nenhuma vence. O melhor é o empate |
| 3.000 partidas com jogadas ao acaso, contra a IA de profundidade 1 | 73 vitórias, 225 empates, 2.702 derrotas |
| 3.000 partidas com jogadas ao acaso, contra a IA completa | 0 vitórias, 583 empates, 2.417 derrotas |
| 3.000 partidas de um jogador que só ganha quando pode e bloqueia quando precisa, contra a profundidade 1 | 1.050 vitórias, 1.773 empates, 177 derrotas |
| Jogar sempre na primeira casa livre | Perde para as duas IAs. O teste automático usa isso para conferir as dicas |
| Uma vitória contra a profundidade 1 | X no canto de cima à esquerda, IA no centro. X no meio de baixo, IA no canto de cima à direita. X no canto de baixo à esquerda, com duas ameaças. X vence |

Como só uma em três partidas termina em vitória para quem joga com cuidado mas sem plano, as dicas vêm em degraus: depois da 1ª falha, "duas ameaças"; depois da 2ª, "comece por um canto"; da 3ª em diante, as casas que levam à vitória ficam verdes.

**Tesoura:** se o jogador pudesse escolher a ordem das folhas, começar pelo segundo ou pelo terceiro caminho poderia exigir as 9 folhas. Por isso, as folhas são descobertas da esquerda para a direita, como no livro, e a resposta com 7 folhas é sempre possível. Quem descobre as 9 vê a resposta certa, mas recomeça com uma dica.

O peão defendido da estação `horizonte` é um exemplo inventado, com uma posição simples a ser desenhada no mundo.

## Simplificações

- O jogo da velha substitui o xadrez nos desafios, porque cabe inteiro na tela e o minimax completo roda na hora.
- A árvore do minimax tem só 2 jogadas. A tela avisa que as árvores reais são enormes.
- A função de avaliação por peças é a mais simples do livro. Programas atuais usam avaliações muito mais ricas, inclusive redes neurais.
- O exemplo do horizonte com o peão mostra o problema da quiescência. O efeito de horizonte, que é diferente, é só narrado.

## O que fica de fora

- Jogos com vários jogadores e vetores de utilidade (5.2.2), exceto a menção ao Cicero.
- Extensões singulares, poda adiantada, PROBCUT, movimento nulo e poda de futilidades.
- Poda em nós de acaso e simulação de Monte Carlo no gamão (lançamento). A busca de Monte Carlo aparece só na estação `hoje`.
- O xeque-mate garantido e o probabilístico no Kriegspiel, e o equilíbrio da teoria dos jogos (fica para o capítulo 17).
- A seção 5.8: minimax com avaliações erradas, metarraciocínio e raciocínio orientado a objetivos.
- A história dos programas de jogos, com exceção do AlphaGo, do Pluribus, do Cicero e da estratégia contra o KataGo.
