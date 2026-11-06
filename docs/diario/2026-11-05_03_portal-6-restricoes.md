# 05/11/2026: portal 6, problemas de satisfação de restrições

Feito sem pedir aprovação, como o Guilherme autorizou para todos os portais do livro. Quando havia opções, escolhi a que eu recomendaria.

## Passo a passo

1. Criei uma cópia compacta do capítulo 6 na pasta temporária, com o mesmo `awk` do portal 5: as 3.531 linhas viraram 339.
2. Li o capítulo inteiro: seções 6.1 a 6.6, notas, exercícios 6.1 a 6.17 e as cinco notas de rodapé. Guardei as anotações em `notas_cap06.md`, na pasta temporária.
3. Conferi com os dias de hoje, em buscas na web: Sudoku de 17 pistas, prova formal das quatro cores, OR-Tools no MiniZinc Challenge, SPIKE no Hubble e conflitos mínimos de Minton.
4. Refiz as contas do capítulo com `conferir_cap06.py` (fora do repositório). Todas bateram, inclusive as 18 colorações com 3 cores e as 7 soluções de TWO + TWO = FOUR.
5. Gerei por busca um Sudoku 4 por 4 próprio, com 6 pistas, solução única e resolvível só por propagação (`buscar_cap06.py`). A primeira tentativa, escrita à mão, não tinha solução.
6. Procurei um estado das oito rainhas em que dois movimentos de conflito mínimo levassem a uma solução (`rainhas_cap06.py`). O primeiro critério, exigir que qualquer escolha funcionasse, não achou nenhum estado. Afrouxei para "existe um caminho de dois passos".
7. Escrevi o roteiro em `godot/conteudo/jornadas/livro-ia-06-restricoes.json` (17 paradas, três desafios, três previsões, quiz e revisão) e as fontes em `.fontes.md`.
8. Acrescentei à pronúncia: TWO, FOUR, TodosDiferentes, AC-3, Queensland, OR-Tools, Google, MiniZinc Challenge, Hubble e Y. Esses termos foram no commit do portal 5.
9. Gerei a voz (17 arquivos, de 25 a 35 segundos) e converti para MP3.
10. Criei o mundo em `godot/planetas/livro/mundo_restricoes.gd`, registrei em `MUNDOS` e liguei a jornada no item `cap06`.
11. Criei `_jogar_portal_6` no teste. Ele pinta uma vizinha com a mesma cor (recusada), completa o mapa, erra duas vezes no Sudoku para ver a dica, resolve pela casa com um candidato, move as rainhas pelos conflitos mínimos e responde ao quiz e à revisão.
12. Rodei o teste completo: 228 verificações, `FALHAS=0`. Olhei as capturas uma a uma.
13. Corrigi o que as capturas mostraram e rodei o teste de novo.
14. Atualizei o cânone, o mapa e o plano. Fiz o commit e enviei ao GitHub.

## Erros

| Erro | Correção |
|------|----------|
| O Sudoku escrito à mão não tinha solução | Gerei o Sudoku por busca, com solução única conferida |
| A busca das rainhas com critério rígido não achou estado | Critério mais simples, e o jogo aceita qualquer movimento |
| Os nomes das regiões tinham tamanhos muito diferentes (Q e V enormes) | Altura fixa para todas as letras |
| As cores pintadas ficavam claras demais | Menos brilho no material |
| A Tasmânia encostava no horizonte | Subi os mapas |
| Na consistência de arco, os números sumiam dentro das esferas | Números acima do X e abaixo do Y |
| No grafo, os nomes sumiam dentro das esferas | Nomes acima das esferas |
| A fileira de cima do Sudoku e do tabuleiro das rainhas ficava sob a caixa de dica | Desci e diminuí as grades |
| A placa das 80 variáveis ficou pequena | Placa maior |

## Resultado

- **Primeiro teste:** 228 verificações e `FALHAS=0`. As capturas mostraram os problemas de desenho listados acima.
- **Segundo teste, depois das correções:** de novo 228 verificações e `FALHAS=0`. As capturas do mapa, da consistência de arco, do Sudoku e das rainhas ficaram legíveis.
- **Pronúncia:** o commit leva também os termos do portal 7 (wumpus, DPLL, WALKSAT, SAT, NP-completo, Stephen Cook, Horn, terabytes), porque o roteiro dele foi escrito enquanto este teste rodava.

## O que o Guilherme precisa avaliar

- A pronúncia de TWO, FOUR, AC-3, Queensland, OR-Tools, MiniZinc Challenge e Hubble.
- Se pintar a Austrália com as setas fica claro: ← e → escolhem a região, ↑ e ↓ trocam a cor, Enter pinta e Backspace apaga.
- Se os candidatos do Sudoku, que somem ao vivo, deixam clara a ideia de propagação.

## Limitações

- O teste automático não avalia a diversão nem a pronúncia.
- O mapa da Austrália é um desenho simples, não um mapa em escala.
