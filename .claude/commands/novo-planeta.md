---
description: Inicia a produção de um planeta ou de um tema dentro de um planeta
argument-hint: <planeta ou tema>
---

Vamos construir: **$ARGUMENTS**

Um planeta tem vários temas. Cada tema é uma jornada em que o jogador é parte do exemplo.

1. Leia `universo/MAPA.md`, `universo/CANONE.md` e `docs/BIBLIA_DO_FORMATO.md`.
2. Confira se o assunto está no mapa. Marque-o como 🟨 Em produção.
3. Identifique no cânone o que já foi ensinado e quais pontes reais existem com esse planeta. Liste também as sementes abertas que ele pode cumprir.
4. Defina em qual planeta o tema fica, **o que o jogador é** e qual é a trajetória, de ponta a ponta. Pesquise em fontes primárias e registre tudo em `jogo/jornadas/<jornada>.fontes.md`.
5. Proponha as estações e a narração em `jogo/jornadas/<jornada>.json` e **pare para o Guilherme aprovar** antes de gerar voz ou construir o mundo.
6. Depois da aprovação, gere a voz, crie o mundo em `jogo/src/mundos/`, registre-o em `jogo/src/main.js` e ligue a jornada ao tema em `jogo/planetas/<planeta>.json`. Se o planeta ainda não tiver esse arquivo, crie-o e registre-o também.
7. Rode `ferramentas/teste/testar_jogo.mjs`, olhe as capturas e só então peça para o Guilherme jogar.
8. Ao fechar o planeta, atualize o cânone e o mapa, escreva o diário em `docs/diario/` e faça o commit.
