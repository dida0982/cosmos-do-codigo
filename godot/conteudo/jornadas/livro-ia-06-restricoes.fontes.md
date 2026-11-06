# Fontes do portal 6: Problemas de satisfação de restrições (planeta do livro)

Conferidas em 05/11/2026.

## Base

Russell e Norvig, *Inteligência Artificial*, 3ª edição brasileira (2013), capítulo 6, páginas 248 a 282 do PDF. Li o capítulo inteiro: seções 6.1 a 6.6, notas bibliográficas e históricas, exercícios 6.1 a 6.17 e as cinco notas de rodapé. As equações e as figuras não vieram na extração de texto.

A narração é escrita com palavras próprias. O mapa, o Sudoku 4 por 4 e o tabuleiro das rainhas são desenhos novos. O Sudoku e o estado inicial das rainhas são exemplos próprios, gerados e conferidos por script.

## Conferência de hoje (05/11/2026)

| Afirmação do livro | Situação | O que foi feito |
|--------------------|----------|-----------------|
| Solucionadores PSR resolvem os Sudokus mais difíceis em menos de 0,1 s | Mantida como afirmação do livro | A narração diz "segundo o livro" |
| O Sudoku impresso tem uma única solução | Correta, com fato novo | Uma busca exaustiva mostrou que são precisas pelo menos 17 pistas para haver solução única ([McGuire, Tugemann e Civario, arXiv:1201.0749](https://arxiv.org/abs/1201.0749)). Os próprios autores dizem que é uma prova por computador, não uma prova matemática no papel. A narração diz "busca exaustiva em computador" |
| Conflitos mínimos reduziram de três semanas para cerca de 10 minutos a programação de uma semana do Hubble | Origem confirmada, número não | O método é de [Minton et al., 1992](https://ntrs.nasa.gov/citations/19930006097), da NASA Ames, aplicado ao Hubble. Só encontrei o número "três semanas para 10 minutos" em [fonte secundária](https://en.wikipedia.org/wiki/Min-conflicts_algorithm). A narração diz só "segundo o livro, ajudou a programar as observações do Hubble", sem os números |
| O Hubble é agendado como um PSR | Correta | O sistema SPIKE, do STScI, trata o agendamento como satisfação de restrições desde 1990 ([NASA NTRS](https://ntrs.nasa.gov/api/citations/19900012983/downloads/19900012983.pdf)). Não achei fonte atual sobre o uso hoje |
| Teorema das quatro cores: prova de Appel e Haken (1977) e prova formal de Gonthier (2008) | Correta, com datas detalhadas | A prova de Appel e Haken foi anunciada em 1976 e publicada em 1977. A prova formal em Coq, de Gonthier e Werner, foi concluída em 2005 e explicada no Notices of the AMS em 2008 ([Microsoft Research](https://www.microsoft.com/en-us/research/blog/theorem-proof-gains-acclaim/)). A narração diz 1976 e 2005 |
| O aprendizado de restrição é uma das técnicas mais importantes dos solucionadores modernos | Correta, e ficou ainda mais central | Os solucionadores SAT modernos se baseiam em aprendizado de cláusulas a partir de conflitos. O OR-Tools CP-SAT, do Google, ganhou ouro em quase todas as categorias do MiniZinc Challenge em 2018, 2020, 2022, 2024, 2025 e 2026 ([resultados de 2024](https://www.minizinc.org/challenge/2024/results), [de 2026](https://minizinc.org/challenge/2026/results)) |
| Não existe algoritmo para restrições não lineares sobre inteiros | Correta | É o décimo problema de Hilbert, resolvido negativamente por Matiyasevich em 1970. Fica fora da narração |
| Programação linear se resolve em tempo polinomial | Correta | Fica fora da narração |
| 3 milhões de rainhas em menos de um minuto (Sosič e Gu, 1994) | Correta | Já conferida no portal 4 |

## Erros na tradução e na extração do PDF

| No PDF | Correto |
|--------|---------|
| "o EixoF e o Eixo F podem assumir" | EixoF e EixoT |
| "TN e AS são forçados a ser azuis" e outros "AS" | AM (Austrália Meridional) |
| Exercícios 6.11 a 6.13: "CA-3" | AC-3 |
| Exercício 6.14 aponta a Figura 6.10 para o algoritmo | É a Figura 6.11 |
| "barras Hersey" | Hershey |
| "probema", "faizesse", "RETROCESSO-RECURSSIVO" | Erros de digitação |
| "nada bom" para *nogood* | Termo traduzido ao pé da letra. A narração fala em "guardar a combinação que não funciona" |
| "retorno" para *backjumping* | A narração fala em "voltar para o lugar certo" e "retorno inteligente" |

## Contas conferidas

Conferi com um script (`conferir_cap06.py`, fora do repositório) as contas abaixo.

| O que foi conferido | Resultado |
|---|---|
| Restrições do mapa | 9, como no livro |
| Graus | AM 5, T 0, os outros 2 ou 3, como no livro |
| Soluções com 2, 3 e 4 cores (exercício 6.1) | 0, 18 e 768 |
| 3^5 e 2^5 | 243 e 32: redução de 86,8%, "87%" |
| Árvore ingênua da Austrália: 7! × 3^7 | 11.022.480 folhas. Com comutatividade, 3^7 = 2.187 |
| Y = X², dígitos | X fica com {0, 1, 2, 3} e Y com {0, 1, 4, 9}, como no livro |
| atmost(10) com domínios {2, ..., 6} | Sobram {2, 3, 4}: saem 5 e 6, como no livro |
| Voos de 165 e 385 lugares, total 420 | [35, 165] e [255, 385], como no livro |
| TWO + TWO = FOUR | 7 soluções, por exemplo 734 + 734 = 1468 |
| 80 variáveis booleanas: 2^80 contra 4 × 2^20 | 1,2 × 10^24 contra 4.194.304 |
| Montagem do carro | Dá para terminar em 27 minutos, dentro dos 30 |

## O mapa

O livro usa sete regiões: Austrália Ocidental, Território do Norte, Queensland, Austrália Meridional, Nova Gales do Sul, Vitória e Tasmânia. O Território da Capital Australiana fica de fora, dentro de Nova Gales do Sul. A narração diz "sete regiões, como no livro", e o mapa do jogo é um desenho simplificado, não um mapa preciso.

## Como cada interação vai ensinar

| Novidade | Estação | O que é feito | Comportamento |
|---|---|---|---|
| Pintar o mapa (tentar antes) | `australia` | O jogador escolhe região e cor. Uma cor igual à de uma vizinha é recusada, e a fronteira acende em vermelho | Pode repintar à vontade. Passa com as 7 regiões pintadas |
| **Candidatos que somem** (nova) | `sudoku` | Sudoku 4 por 4 com 6 pistas. Cada casa mostra os candidatos que ainda sobram, e eles somem ao vivo quando um número é colocado | Só aceita um número que ainda é candidato. Depois de duas recusas, a casa com um candidato só se acende |
| Conflitos mínimos com as oito rainhas | `rainhas` | As mesmas rainhas do portal 4. Os números mostram quantas rainhas atacariam cada casa da coluna escolhida | Qualquer movimento é aceito. Passa com nenhuma rainha sob ataque |
| Pergunta de previsão | `regras`, `arco`, `ordem` | O jogador escolhe antes de ver | Nenhuma resposta bloqueia ou é punida |
| Revisão no quiz | `fim` | Liga os conflitos mínimos à subida de encosta do portal 4 | Igual ao quiz |

**"Lembra?":** as oito rainhas do portal 4 voltam iguais, agora como variáveis. A ponte é do próprio livro: a seção 6.4 aplica os conflitos mínimos às rainhas da Figura 4.3. A revisão liga os conflitos mínimos à subida de encosta.

## Simulações usadas no desenho do jogo

| O que foi simulado | Resultado |
|---|---|
| Sudoku 4 por 4 próprio: 2 0 0 3 / 0 3 0 0 / 0 0 3 0 / 0 2 0 1 | Uma única solução. Resolve-se só preenchendo casas com um candidato. No início, só uma casa tem um candidato |
| Grades 4 por 4 válidas | 288 |
| Rainhas: estado inicial próprio, linhas 1 1 2 6 3 7 2 4 | 3 pares em ataque. Dois movimentos de conflito mínimo levam a uma solução |
| Conflitos mínimos com coluna e empates ao acaso, a partir de um estado com 2 ataques, até 20 passos | 52,8% resolvidos: por isso, o jogo aceita qualquer movimento, e não só o de conflito mínimo |

## Simplificações

- O mapa da Austrália é um desenho simples de regiões ligadas, e não um mapa em escala.
- O Sudoku é de 4 por 4, com caixas de 2 por 2.
- A consistência de arco é mostrada só no exemplo de Y = X², sem desafio.
- A busca com retrocesso, a ordem das variáveis e o retorno inteligente são animados, sem desafio.

## O que fica de fora

- Domínios contínuos, programação linear e o agendamento do Hubble em detalhe.
- Consistência de arco generalizada, k-consistência forte, PC-2 e propagação de limites (os voos ficam só nas contas).
- Os "triplos nus" do Sudoku.
- Verificação à frente em detalhe, MAC e o cálculo dos conjuntos de conflito.
- Busca tabu e ponderação de restrições.
- Decomposição em árvore, largura de árvore e quebra de simetria.
