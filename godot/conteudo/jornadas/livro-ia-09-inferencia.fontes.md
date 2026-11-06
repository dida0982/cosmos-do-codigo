# Fontes do portal 9: Inferência em lógica de primeira ordem (planeta do livro)

Conferidas em 06/11/2026.

## Base

Russell e Norvig, *Inteligência Artificial*, 3ª edição brasileira (2013), capítulo 9, páginas 384 a 435 do PDF. Li o capítulo inteiro: seções 9.1 a 9.6, o quadro sobre o teorema da incompletude, notas bibliográficas e históricas, exercícios 9.1 a 9.26 e as 6 notas de rodapé. As fórmulas e as figuras não vieram na extração de texto.

A narração é escrita com palavras próprias. O caso do Coronel West e a história do gato Atum são exemplos inventados do próprio livro, recontados. Os pares de unificação usam nomes próprios (Ana e Bia) no lugar dos do livro.

## Conferência de hoje (06/11/2026)

| Afirmação do livro | Situação | O que foi feito |
|--------------------|----------|-----------------|
| O VAMPIRE foi o provador mais bem-sucedido das competições de 2002 a 2008 | Continua no topo | No CASC-30, em 2025, o Vampire venceu as oito divisões, a primeira vez que um único provador fez isso ([TU Wien](https://www.tuwien.at/en/tu-wien/news/news-articles/news/riesenerfolg-fuer-vampire)) |
| Provadores encontram resultados que escaparam aos matemáticos | Correta, e ganhou um capítulo novo | O AlphaProof, do Google DeepMind, junto com o AlphaGeometry 2, resolveu 4 dos 6 problemas da IMO 2024 (28 de 42 pontos, nível de medalha de prata). As provas do AlphaProof foram escritas e verificadas em Lean. Os enunciados foram traduzidos para Lean por pessoas ([DeepMind](https://deepmind.google/discover/blog/ai-achieves-silver-medal-standard-solving-international-mathematical-olympiad-problems/)). O artigo saiu na Nature em 12/11/2025 ([Nature Asia](https://www.natureasia.com/en/info/press-releases/detail/9147)) |
| Robbins (1933); o EQP achou a prova em 10/10/1996, após oito dias | Correta | Fato histórico bem documentado (McCune, 1997, citado no livro) |
| Prolog foi criado por Colmerauer em 1972 | Correta | A narração diz "criada na França em 1972" |
| A consequência lógica em primeira ordem é semidecidível (Turing e Church, 1936) | Correta | A narração diz isso |
| Gödel mostrou o teorema da incompletude | Correta | O livro cita Gödel (1930) para a completude da lógica de primeira ordem. A incompletude foi publicada em 1931. A narração diz 1931 |

## Erros na tradução e na extração do PDF

| No PDF | Correto |
|--------|---------|
| "{ x / Elizabeth , x 17 / João }" | z17/João (a variável renomeada é z17) |
| Muitas fórmulas com "θ" trocado por "q" ou com "θ" no lugar de "y" | Erro de extração do símbolo |
| "10 mihões", "compleude", "nosssa", "s erá", "i dentificar", "lógi ca", "ca s o" | Erros de digitação |
| "Organhized", "Techonogy" | Organized, Technology |
| "Gelson (2008)" | Gelfond (2008), sobre programação por conjunto de respostas |

## Como cada interação vai ensinar

| Novidade | Estação | O que é feito | Comportamento |
|---|---|---|---|
| **Encaixar sentenças** (nova) | `unificar` | Quatro pares: Conhece(João, x) com Conhece(João, Ana); com Conhece(y, Bia); com Conhece(y, Mãe(y)); e com Conhece(x, Ana), que só se encaixa depois de renomear a variável. O jogador escolhe a substituição ou "não se encaixam" | Resposta errada mostra por quê. Passa ao resolver os quatro |
| **Prova de trás para a frente** (nova) | `tras` | Nove perguntas, da pergunta "quem é criminoso?" até os fatos. Para cada uma, o jogador escolhe o fato ou a regra que a prova, entre três opções. A árvore cresce como a árvore E-OU do portal 4 | Escolha errada mostra por que aquela regra ou fato não prova a pergunta. Passa ao provar todas |
| Pergunta de previsão | `instanciar`, `laco` | O jogador escolhe antes de ver | Nenhuma resposta bloqueia ou é punida |
| Revisão no quiz | `fim` | Liga a resolução com variáveis às cartas do portal 7 | Igual ao quiz |

**"Lembra?":** a árvore E-OU do portal 4 volta igual na estação `tras` (o livro diz que o encadeamento para trás é uma busca E-OU, Figura 4.11). O mapa da Austrália do portal 6 volta na estação `producao` (Figura 9.5: o PSR da Austrália como uma única cláusula definida). As cartas do portal 7 voltam nas estações `resolucao` e `gato`.

## Contas conferidas

| O que foi conferido | Resultado |
|---|---|
| Unificar Conhece(João, x) e Conhece(y, Mãe(y)) | {y/João, x/Mãe(João)} |
| Unificar Conhece(João, x) e Conhece(x, Ana) sem renomear | Falha: x não pode ser João e Ana ao mesmo tempo |
| Depois de renomear o segundo x para z | {z/João, x/Ana} |
| Encadeamento para a frente no caso do crime | 2 rodadas: 3 fatos novos na primeira e Criminoso(West) na segunda, como no livro |
| triângulo(3, 4, Z) | 1 ≤ Z ≤ 7 pela desigualdade triangular (o livro escreve "7 >= Z >= 1") |

## Simplificações

- A prova do desafio de trás para a frente segue a ordem da Figura 9.7 do livro, com o míssil chamado M1.
- O laço infinito do Prolog é mostrado como animação, sem rodar Prolog de verdade.
- A completude da resolução, o universo de Herbrand e os detalhes da prova ficam só citados.

## O que fica de fora

- Armazenamento, indexação e reticulado de subordinação.
- Conjuntos mágicos e bancos de dados dedutivos.
- Compilação de Prolog (WAM), paralelismo, completamento.
- Demodulação, paramodulação e unificação equacional (citados de passagem).
- Estratégias de resolução: preferência unitária, conjunto de apoio, resolução de entrada, subordinação.
