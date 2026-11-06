# Fontes do portal 7: Agentes lógicos (planeta do livro)

Conferidas em 05/11/2026.

## Base

Russell e Norvig, *Inteligência Artificial*, 3ª edição brasileira (2013), capítulo 7, páginas 284 a 340 do PDF. Li o capítulo inteiro: seções 7.1 a 7.8, notas bibliográficas e históricas, exercícios 7.1 a 7.27 e as 13 notas de rodapé. As fórmulas e as figuras não vieram na extração de texto.

A narração é escrita com palavras próprias. A caverna do desafio é própria, diferente da Figura 7.2. Os oito mundos possíveis seguem o exemplo do texto do livro (nada em [1,1] e brisa em [2,1]), redesenhados. As cartas da resolução e as regras de Horn são exemplos próprios.

## Conferência de hoje (05/11/2026)

| Afirmação do livro | Situação | O que foi feito |
|--------------------|----------|-----------------|
| O mundo de wumpus foi inventado por Gregory Yob (1975), sobre um dodecaedro | Data imprecisa | O jogo é de 1973. Saiu na People's Computer Company e, em 1975, na Creative Computing. As salas ficavam nos vértices de um dodecaedro ([Wikipédia](https://en.wikipedia.org/wiki/Hunt_the_Wumpus)). A narração diz 1973 |
| Cerca de 21% dos mundos são injustos: ouro em um poço ou cercado por poços | Correta na definição estreita | Simulei 200 mil cavernas: ouro em um poço, 20,1%. Em um poço ou com todas as vizinhas em poço, 21,1%, como no livro. Ouro inalcançável sem pisar em poço, 26,4%. A narração dá os dois números e diz que o segundo é nosso |
| A conjectura do limiar de satisfatibilidade não foi provada | Mudou em parte | Ding, Sly e Sun provaram a conjectura para cláusulas longas o bastante (k grande): arXiv em 2014, publicado nos Annals of Mathematics em 2022 ([Annals](https://annals.math.princeton.edu/2022/196-1/p01)). Para k = 3, segue aberta. A narração diz isso |
| O recorde de pior caso para 3-SAT é O(1,324^n) (Iwama e Tamaki, 2004) | Superado | O PPSZ foi melhorado depois, por exemplo por Hansen, Kaplan, Zamir e Zwick, em 2019 ([artigo](https://people.csail.mit.edu/virgi/6.1420/papers/fasterksat.pdf)). Fica fora da narração |
| Solucionadores modernos lidam com milhões de variáveis e revolucionaram a verificação de hardware | Correta | A narração diz isso. Fato novo: em 2016, Heule, Kullmann e Marek resolveram o problema dos ternos pitagóricos booleanos. O conjunto {1, ..., 7824} pode ser dividido em duas cores sem terno pitagórico de uma cor só, e {1, ..., 7825} não pode. A prova tem quase 200 terabytes ([arXiv:1605.00723](https://arxiv.org/abs/1605.00723)) |
| SAT foi o primeiro problema provado NP-completo (Cook, 1971) | Correta | A narração diz isso |

## Erros na tradução e na extração do PDF

| No PDF | Correto |
|--------|---------|
| "problema de persistência" para *frame problem* | O nome usual em português é "problema do quadro". A própria nota 11 explica que vem dos quadros de um filme. A narração usa "problema do quadro" e avisa o nome do livro |
| "Escalar" para *Climb* | Sair da caverna. O jogo não usa essa ação |
| "Gande ∨ Burro" (exercício 7.10) | Grande |
| "de oura forma", "devidoa", "sí só", "1-FCN" | Erros de digitação (1-FCN é 1-FNC) |
| "R ⇒ (E ⇔ (C)" (exercício 7.14) | Parêntese sobrando |
| "BC α 2" | Falta o símbolo ⊭ (não tem como consequência), perdido na extração |

## Contas e simulações

| O que foi conferido | Resultado |
|---|---|
| Mundos com poços em [1,2], [2,2] e [3,1] | 8. Com nada em [1,1] e brisa em [2,1], sobram 3, e em todos [1,2] está sem poço, como no livro |
| Cavernas sorteadas em que o ouro se alcança só por salas provadas seguras | 896 de 20 mil sorteios atendiam aos critérios do jogo (ouro a 4 passos ou mais, com brisa e fedor no caminho) |
| Caverna do jogo | Poços em [1,3], [1,4] e [2,4], wumpus em [2,2] e ouro em [3,3]. Explorando só salas provadas seguras, o agente visita 6 salas e chega ao ouro. Os fedores em [1,2] e [2,1] provam que o wumpus está em [2,2] |

A inferência do jogo é verificação de modelos sobre a fronteira: as salas não visitadas vizinhas de salas visitadas. Para cada combinação de poços na fronteira e de lugar do wumpus (na fronteira ou fora dela), o jogo confere as percepções. Uma sala é segura se não tem poço nem wumpus em nenhum modelo que sobra. **Simplificação:** o jogo supõe que o wumpus não fica em uma sala com poço. Na caverna do jogo, isso não muda nenhuma conclusão.

## Como cada interação vai ensinar

| Novidade | Estação | O que é feito | Comportamento |
|---|---|---|---|
| **Provar antes de pisar** (nova) | `explorar` | O jogador anda com as setas. Só entra em salas provadas seguras. As marcas OK, P?, W?, P! e W! vêm da verificação de modelos | Uma sala não provada é recusada, com o motivo. Ninguém morre. Passa ao chegar ao ouro |
| Riscar mundos possíveis | `mundos` | 8 cartões de mundos. O jogador risca os que contradizem as pistas | Riscar um mundo que combina com as pistas é recusado, com o motivo. Passa quando sobram os 3 |
| **Cartas que se anulam** (nova) | `resolucao` | Cartas de cláusulas: há poço em [1,1], [2,2] ou [1,3]; não há poço em [1,1]; não há poço em [2,2]; e a suposição de que não há poço em [1,3]. O jogador junta pares | Duas cartas sem par que se anula são recusadas. Passa ao chegar à carta vazia |
| Pergunta de previsão | `caverna`, `consequencia`, `conectivos`, `walksat` | O jogador escolhe antes de ver | Nenhuma resposta bloqueia ou é punida |
| Revisão no quiz | `fim` | Liga a cláusula unitária à casa de um candidato só do Sudoku do portal 6 | Igual ao quiz |

**"Lembra?":** o Sudoku 4 por 4 do portal 6 volta igual na estação `dpll`, com a casa de um candidato só acesa. A árvore E-OU do portal 4 volta na estação `horn`. Os fantasmas do portal 4 voltam na estação `hibrido`, como o estado de crença sobre o wumpus. As pontes são do próprio livro: o DPLL é comparado ao retrocesso do capítulo 6, o grafo de Horn é chamado de grafo E-OU, e o estado de crença vem da seção 4.4.

## Simplificações

- A caverna não tem flecha nem a ação de sair.
- A resolução usa só quatro cartas, já em forma de cláusula.
- O encadeamento para a frente é mostrado com um exemplo próprio de regras sobre chuva.
- Os axiomas de estado sucessor, o SATPLAN e a estimação de estado são só narrados.

## O que fica de fora

- A conversão completa para forma normal conjuntiva e a prova de completude da resolução.
- O encadeamento para trás em detalhe.
- O problema da qualificação, os axiomas de precondição e de exclusão de ações do SATPLAN.
- A história da lógica, de Aristóteles a Robinson.
