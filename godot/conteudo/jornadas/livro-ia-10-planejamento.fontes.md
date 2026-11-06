# Fontes do portal 10: Planejamento clássico (planeta do livro)

Conferidas em 06/11/2026.

## Base

Russell e Norvig, *Inteligência Artificial*, 3ª edição brasileira (2013), capítulo 10, páginas 436 a 475 do PDF. Li o capítulo inteiro: seções 10.1 a 10.6, notas bibliográficas e históricas, exercícios 10.1 a 10.16 e as 3 notas de rodapé. As fórmulas e as figuras não vieram na extração de texto.

A narração é escrita com palavras próprias. O pneu, a carga aérea, o bolo e o mundo dos blocos são exemplos do próprio livro, recontados.

## Conferência de hoje (06/11/2026)

| Afirmação do livro | Situação | O que foi feito |
|--------------------|----------|-----------------|
| Planejadores de ordem parcial geram planos para naves e robôs em Marte | Continua, e avançou | Desde 05/10/2023, o Perseverance usa um planejador a bordo (Onboard Planner) que agenda e executa as atividades do dia a partir de um plano enviado da Terra ([JPL, slides](https://ai.jpl.nasa.gov/public/documents/presentations/m2020-4-ground-software.pdf); [JPL, IEEE 2024](https://ai.jpl.nasa.gov/public/documents/papers/parjan-ieee2024-m2020.pdf); [JPL, ASTRA 2022](https://ai.jpl.nasa.gov/public/documents/papers/M2020-OBP-ASTRA-2022-Final.pdf)) |
| O Remote Agent comandou a Deep Space One | Correta | Experimento de 17 a 21 de maio de 1999, descrito pela NASA como a primeira vez que uma IA controlou uma nave ([JPL](https://www.jpl.nasa.gov/news/computer-program-assumes-spacecraft-command/); [resultados, JPL](https://ai.jpl.nasa.gov/public/documents/papers/rax-results-isairas99.pdf)). A narração diz "por alguns dias" |
| FF venceu a competição AIPS 2000; Fast Downward venceu em 2004; LAMA em 2008 | Correta | O Fast Downward virou a base de muitos planejadores e é o planejador de referência usado no estudo abaixo |
| Novidade fora do livro: modelos de linguagem planejando | Novo | No PlanBench, o o1-preview acertou 97,8% dos 600 problemas do mundo dos blocos, contra 62,6% do melhor modelo anterior. No "Mystery Blocksworld", com os nomes trocados por palavras sem sentido, caiu para 52,8%. Em problemas de 20 a 40 passos, caiu para cerca de 23,6%. O Fast Downward resolve todos ([Valmeekam, Stechly e Kambhampati, 2024](https://arxiv.org/html/2409.13373v1); [resumo](https://www.emergentmind.com/papers/2409.13373)) |

## Erros na tradução e na extração do PDF

| No PDF | Correto |
|--------|---------|
| "Problem Domain Description Language" (notas) e "Planning Domain Description Language" | Planning Domain Definition Language |
| "problema do pneu sobressalente da Seção 10.10" | Seção 10.1.2 |
| "RÁPIDO EM DIAGONAL DECRESCENTE" e "busca rápida decrescente" (Figura 10.11) | Fast Downward, nome de um planejador, traduzido por engano |
| "Sistemas Winning" | Sistemas vencedores |
| "Remot Agent" | Remote Agent |
| "Dendro", "excluão", "excluvidade", "s elecionadas", "remo​vermos" | Erros de digitação |
| "GRAFO-DE-PLANEJAMENT0" | O último caractere é um zero no lugar da letra O |
| "custo de nível de g 1" | g i |
| "Algoritmos de planejamento (2006)" | O livro de LaValle se chama *Planning Algorithms* e não tem essa tradução citada |
| "50^10 × 200^(50+10) ≈ 10^155 estados" | A conta repete um erro do original: com 50 aviões em 10 aeroportos e 200 cargas em 60 lugares (50 aviões e 10 aeroportos), são 10^50 × 60^200, cerca de 10^405 estados. A narração não usa esse número |

## Como cada interação vai ensinar

| Novidade | Estação | O que é feito | Comportamento |
|---|---|---|---|
| **Montar o plano e só depois executar** (nova) | `pneu` | O jogador escolhe ações entre quatro (remover o furado, remover o sobressalente, colocar o sobressalente, deixar a noite toda) e monta uma fila. Com ↑, o plano roda passo a passo | Se uma precondição falta, o plano para naquele passo e mostra qual fato faltou. Deixar a noite toda faz os pneus sumirem e explica por quê. Passa quando o pneu bom chega ao eixo |
| **Braço que move blocos** (nova) | `sussman` | Anomalia de Sussman: C sobre A, objetivo A sobre B sobre C. O jogador escolhe um bloco livre, pega e solta sobre outro bloco ou na mesa | Pegar um bloco com outro em cima é recusado, com o motivo (precondição Livre). Terminar com mais de 3 movimentos mostra a contagem e pede outra tentativa. Dicas só depois de 1 e de 2 tentativas longas. Passa com a torre em 3 movimentos |
| Pergunta de previsão | `frente`, `bolo` | O jogador escolhe antes de ver | Nenhuma resposta bloqueia ou é punida |
| Revisão no quiz | `fim` | Liga a busca para trás à unificação do portal 9 | Igual ao quiz |

**"Lembra?":** o quebra-cabeça de oito peças do portal 3 volta igual na estação `heuristica` (o livro deriva dele as heurísticas de peças fora do lugar e da distância de Manhattan, apagando precondições). O robô em Marte do portal 4 volta na estação `hoje`. A busca para trás reutiliza a unificação do portal 9, e a estação `estado` lembra o "o que não está escrito é falso" do Prolog.

## Contas conferidas

| O que foi conferido | Resultado |
|---|---|
| Planos do pneu | O mais curto tem 3 ações: remover o furado e remover o sobressalente (em qualquer ordem) e depois colocar o sobressalente. Qualquer plano com "deixar a noite toda" antes de colocar não chega ao objetivo |
| Anomalia de Sussman | O mínimo é 3 movimentos: C para a mesa, B sobre C, A sobre B. Começando por A sobre B, são 5 |
| Bolo | Ter e Comido aparecem juntos sem mutex só no nível 2, e o plano tem 2 ações: comer e assar |
| ISBN de 10 dígitos | 10^10 = dez bilhões de ações comprar |
| Carga aérea do livro | 20 cargas, carregar, voar e descarregar: 41 ações, com cerca de 2.000 opções por estado |

## Simplificações

- No pneu, cada ação já vem instanciada (sem variáveis) para caber no menu.
- O grafo do bolo mostra só os mutex principais, como a figura do livro.
- O cálculo de situações, o SATPLAN e a tradução para restrições são só citados.

## O que fica de fora

- Complexidade: PSPACE, PlanSAT e PlanSAT limitado (citados no texto, sem narração).
- Abstração de estados e bancos de dados de padrões.
- Prova de término do Graphplan e os "não-bons".
- Diagramas de decisão binária e programação inteira.
