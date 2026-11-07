# Fontes: portal 17 (capítulo 17, Tomada de decisões complexas)

Livro: Russell e Norvig, *Inteligência Artificial*, 3ª edição em português, capítulo 17 (páginas 750 a 803). O capítulo foi lido inteiro a partir do texto extraído do PDF (`referencias/livro-ia/cap17.txt`, fora do Git). A narração usa palavras próprias.

## Afirmações e fontes

| Afirmação no portal | Fonte |
|---|---|
| Mundo 4 × 3, saídas +1 e −1, parede em (2,2), 80% / 10% / 10%, recompensa −0,04 | Seção 17.1 e figura 17.1 |
| O plano cima, cima, direita, direita, direita chega ao +1 com probabilidade 0,32776 | Seção 17.1. Conferido: 0,8⁵ + 0,1⁴ × 0,8 = 0,32776 |
| Política, processo de decisão de Markov, política ótima; em (3,1), a política é conservadora | Seção 17.1 e figura 17.2(a). Política conferida em Python por iteração de valor |
| Políticas para vários R(s): R ≤ −1,6284 vai para a saída mais próxima; −0,4278 ≤ R ≤ −0,0850 toma o atalho; −0,0221 < R < 0 não arrisca; R > 0 nunca sai | Figura 17.2(b). No jogo, os valores −2, −1, −0,5, −0,3, −0,1, −0,04, −0,01 e +0,1 foram conferidos em Python: −2 pula no −1, −1 a −0,1 toma o atalho em (3,1), +0,1 (com desconto 0,9) foge das saídas |
| Recompensas aditivas ou descontadas; fator de desconto como juros (1/γ − 1); desconto evita somas infinitas; políticas próprias | Seção 17.1.1. Com γ = 0,9, a taxa é 11,1% |
| Equação de Bellman (1957); programação dinâmica | Seção 17.2.1 e notas bibliográficas |
| Utilidades do mundo 4 × 3: 0,705 na partida, 0,918 ao lado do +1 | Figura 17.3. Conferido em Python: 0,705, 0,762, 0,812, 0,655, 0,868, 0,611, 0,660, 0,918 e 0,388 |
| A política fica ótima antes de as utilidades convergirem | Seção 17.2.3 e figura 17.6 (com γ = 0,9, a política é ótima na iteração 4). No jogo, com γ = 1 e começando de zero, a política fica ótima na rodada 12 (conferido em Python e no próprio jogo) |
| Iteração de política; equações lineares; iteração assíncrona; "quem não pretende se lançar no precipício" | Seção 17.3 |
| POMDPs, estado de crença, a ação ótima depende só da crença, ações de coleta de informação, PSPACE-difícil, poucas dezenas de estados já podem ser inviáveis | Seção 17.4 |
| Agente com rede de decisão dinâmica e busca à frente parecida com o expectiminimax | Seção 17.4.3 |
| Par ou ímpar: recompensas 2, 3 e 4; estratégia mista [7/12: um; 5/12: dois]; valor −1/12 para o par | Seção 17.5.1 |
| Dilema do prisioneiro: 0, 1, 5 e 10 anos; estratégia dominante; equilíbrio de Nash; ótimo de Pareto | Seção 17.5.1 |
| Jogo repetido, castigo perpétuo e olho por olho (*tit-for-tat*); com fim conhecido, a indução leva a testemunhar sempre | Seção 17.5.2 |
| Leilão inglês, oferta lacrada, leilão de Vickrey (segundo preço) e a verdade como estratégia dominante; buscadores com mais de um bilhão de leilões por dia | Seção 17.6.1 |
| Alemanha, 1999: lance de 18,18 milhões e regra dos 10% | Seção 17.6.1 |
| Tragédia dos bens comuns: 100 países, −104 contra −10; imposto sobre o carbono; Vickrey-Clarke-Groves | Seção 17.6.2 |

## Conferido com os dias de hoje (06/11/2026)

- **Pôquer:** o livro (2010) dizia que os programas ainda não chegavam ao nível dos mestres.
  - Em janeiro de 2017, o Libratus (Carnegie Mellon) venceu quatro profissionais de *heads-up no-limit Texas hold'em* (Brown e Sandholm, *Science*, 2018).
  - Em 2019, o Pluribus venceu profissionais em mesas de seis jogadores (Brown e Sandholm, *Science*, 2019).
- **Nobel de Economia de 2020:** Paul Milgrom e Robert Wilson, "por melhorias na teoria dos leilões e pela invenção de novos formatos de leilão" (nobelprize.org). Os formatos foram usados nos leilões de faixas de rádio.

## Exemplos feitos para o jogo

- **O jogo repetido:** seis rodadas contra Bob jogando olho por olho, com a meta de no máximo 6 anos.
  - Ficar calada em todas dá 6 anos.
  - Testemunhar só na última dá 5 anos, porque Bob não tem como revidar.
  - Qualquer traição antes disso passa de 6 anos.
- **Os lances do leilão** (Ana 100, Bia 80, Caio 60) são inventados para ilustrar o segundo preço.
- **A árvore de decisões e chances** e **os discos de crença** são ilustrações.
