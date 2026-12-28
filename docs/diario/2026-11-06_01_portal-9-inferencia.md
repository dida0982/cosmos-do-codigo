# 06/11/2026: portal 9, inferência em lógica de primeira ordem

Feito sem pedir aprovação, como o Guilherme autorizou para todos os portais do livro.

## Passo a passo

1. Criei uma cópia compacta do capítulo 9 na pasta temporária e li o capítulo inteiro: seções 9.1 a 9.6, o quadro sobre a incompletude, notas, exercícios 9.1 a 9.26 e as 6 notas de rodapé.
2. Conferi com os dias de hoje, em buscas na web: o Vampire venceu as oito divisões do CASC-30 (2025), e o AlphaProof ajudou a resolver 4 dos 6 problemas da IMO 2024, com as provas conferidas pelo Lean (artigo na Nature em 12/11/2025).
3. Escrevi o roteiro em `godot/conteudo/jornadas/livro-ia-09-inferencia.json` (17 paradas, dois desafios, duas previsões, quiz e revisão) e as fontes em `.fontes.md`.
4. Acrescentei à pronúncia: Prolog, Herbrand, Church, Gödel, Modus Ponens, XCON, rete, Robbins, Boole, EQP, Vampire, AlphaProof e DeepMind.
5. Gerei a voz (17 arquivos) e converti para MP3.
6. Criei o mundo em `godot/planetas/livro/mundo_inferencia.gd`. Os desafios são encaixar sentenças (unificação, com um par que só se encaixa depois de renomear a variável) e a prova de trás para a frente, com 9 perguntas que fazem crescer uma árvore E-OU, como a do portal 4.
7. Registrei o mundo em `MUNDOS` e liguei a jornada ao item `cap09`.
8. Criei `_jogar_portal_9` no teste. Ele erra de propósito uma vez em cada desafio, responde às previsões, ao quiz e à revisão.
9. Rodei o teste completo e olhei as capturas.

## Erros

| Erro | Correção |
|------|----------|
| O teste procurava "renomeando" com r minúsculo, e o aviso começa com "Renomeando" | O teste procura "enomeando" |
| Na unificação, a placa do segundo termo cortava a segunda linha, e a das opções encostava no horizonte | Placas mais altas e mais acima |
| Na árvore de prova, o nome da raiz ficava atrás da caixa de dica, as arestas cruzavam os nomes e a letra das opções era pequena | A árvore desceu, as arestas começam e terminam fora dos nomes e a letra cresceu |
| Na estação "frente", as cartas se sobrepunham | A carta ganhou largura ajustável, e as fileiras foram espaçadas |
| Na estação Prolog, uma linha de código passava da placa. No "laço", as placas ficavam atrás da caixa da previsão | Letra menor no código, placas mais largas e mais baixas |
| O texto traz "x17/João" | O certo é z17/João (registrado nas fontes) |

## Resultado

- **Primeiro teste completo:** 298 verificações e 1 falha, que era do próprio teste (acima).
- **Segundo teste:** veja o diário `2026-11-06_04_tema-rag.md`, que roda tudo junto.

## O que o Guilherme precisa avaliar

- A pronúncia de Herbrand, Gödel, Prolog, Modus Ponens, Vampire e AlphaProof.
- Se os dois desafios são claros e divertidos.
