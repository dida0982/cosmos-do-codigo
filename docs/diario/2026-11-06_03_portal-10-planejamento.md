# 06/11/2026: portal 10, planejamento clássico

Feito sem pedir aprovação, como o Guilherme autorizou para todos os portais do livro.

## Passo a passo

1. Criei uma cópia compacta do capítulo 10 (as 4.154 linhas viraram 395) e li o capítulo inteiro: seções 10.1 a 10.6, notas, exercícios 10.1 a 10.16 e as 3 notas de rodapé.
2. Conferi com os dias de hoje, em buscas na web:
   - o PlanBench (2024): o o1 acertou 97,8% do mundo dos blocos, caiu para 52,8% com os nomes trocados e para cerca de 23,6% em planos de 20 a 40 passos, enquanto o Fast Downward resolve todos;
   - o planejador a bordo do Perseverance, em uso desde 05/10/2023;
   - o Remote Agent na Deep Space 1, em maio de 1999.
3. Simulei os desafios em Python (`sim_cap10.py`, na pasta temporária):
   - no pneu, só existem 2 planos válidos de até 4 ações, ambos com 3;
   - na anomalia de Sussman, o mínimo é 3 movimentos.
4. Escrevi o roteiro em `godot/conteudo/jornadas/livro-ia-10-planejamento.json` (16 paradas, dois desafios, duas previsões, quiz e revisão) e as fontes em `.fontes.md`.
5. Acrescentei à pronúncia: PDDL, ISBN, FF, Graphplan, SATPLAN, Sussman, Fast Downward, Remote Agent, Deep Space, mutex e o1.
6. Gerei a voz (16 arquivos) e converti para MP3.
7. Criei o mundo em `godot/planetas/livro/mundo_planejamento.gd`, com dois desafios:
   - **Montar o plano e só depois executar:** o jogador monta a fila de ações da troca de pneu e aperta ↑. O plano para no passo cuja precondição falta e mostra o que faltou. "Deixar a noite toda" faz os pneus sumirem.
   - **Braço que move blocos:** na anomalia de Sussman, pegar um bloco com outro em cima é recusado, com a precondição Livre. Uma torre com mais de 3 movimentos pede outra tentativa, com dicas.
8. O quebra-cabeça de oito peças do portal 3 volta igual na estação das heurísticas, e o robô em Marte do portal 4 volta na estação "hoje".
9. Registrei o mundo em `MUNDOS`, liguei a jornada ao item `cap10` e criei `_jogar_portal_10` no teste. O teste erra de propósito no pneu e monta a torre primeiro em 5 movimentos e depois em 3.

## Erros

| Erro | Correção |
|------|----------|
| `_titulo` com os argumentos de cor e posição trocados | Corrigida a ordem |
| "Cannot infer the type of y" | Declarei `var y: float` |
| O livro diz que existem cerca de 10^155 estados no problema de carga aérea | A conta repete um erro do original: são cerca de 10^405. A narração não usa esse número (registrado nas fontes) |
| O texto traduz o nome do planejador Fast Downward como "rápido em diagonal decrescente" | Registrado nas fontes |

## Resultado

O teste completo roda junto com o do tema RAG: veja `2026-11-06_04_tema-rag.md`.

## O que o Guilherme precisa avaliar

- A pronúncia de PDDL, Graphplan, Sussman, Fast Downward e Remote Agent.
- Se montar o plano antes de executar fica claro e divertido.
