# 06/11/2026: correções pedidas pelo Guilherme (tesoura, Sudoku e nave)

O Guilherme jogou e encontrou três problemas.

## 1. A tesoura do portal 5 não deixava escolher a folha

**Problema:** só o Enter funcionava, sempre descobrindo a próxima folha da esquerda para a direita, e nada na tela mostrava qual seria a próxima. Ele achou que o jogo tinha travado.

**Correção** em `godot/planetas/livro/mundo_busca_competitiva.gd`:

1. Criei uma moldura amarela com uma seta ▼ (`_te_cursor`) sobre a folha escolhida.
2. `te_sel` guarda a folha escolhida. ← e → andam entre as folhas ainda escondidas do caminho atual (`_te_proxima`).
3. Enter descobre a folha escolhida. C ou ↓ corta o resto do caminho, e agora corta só as folhas ainda escondidas.
4. Atualizei o texto da dica, a instrução do desafio no JSON e a mensagem de quando se descobrem folhas demais.

Com isso, o jogador também pode escolher a ordem das folhas, o que mostra a ordenação de jogadas ensinada no portal. Para vencer, continua valendo descobrir no máximo 7 folhas. O teste automático antigo continua válido, porque a moldura começa na folha mais à esquerda.

## 2. O Enter não funcionava no Sudoku do portal 6

**Problema:** o desafio só aceitava as teclas de 1 a 4. Quem tentava o Enter ficava preso.

**Correção** em `godot/planetas/livro/mundo_restricoes.gd`:

1. Simulei o Sudoku em Python (`sim_sudoku.py`, na pasta temporária): ele se resolve inteiro só com casas de um candidato, em 10 passos.
2. O Enter preenche a casa escolhida quando ela tem um candidato só. Se tiver vários, o aviso mostra quais são e pede para procurar uma casa com um só. Depois de duas tentativas, a casa certa acende em verde.
3. As teclas de 1 a 4 continuam funcionando.
4. Atualizei o texto da dica e a instrução no JSON.
5. No teste, o Enter numa casa com dois candidatos precisa explicar e não preencher, e metade das casas passa a ser preenchida com Enter.

## 3. Controles da nave

**Pedido:** o Shift vira o acelerador, e as setas fazem o mesmo que W, A, S e D.

**Correção** em `godot/nucleo/cosmos.gd`:

- Shift acelera. Segurando por mais de 1 segundo, a velocidade sobe até o turbo (`tempo_acelerando`). Soltando, a nave desacelera até parar.
- ← → (ou A D) viram. ↑ ↓ (ou W S) sobem e descem.
- A nave não tem mais ré.

Também atualizei o texto de ajuda (`godot/nucleo/hud.gd`), o `README.md` e `docs/BIBLIA_DO_FORMATO.md`. No teste, os voos da nave passaram a usar Shift no lugar de ↑. A caminhada na superfície não mudou.

## Verificação

- Os arquivos compilam (`--check-only`).
- O teste completo roda junto com o do tema RAG: veja `2026-11-06_04_tema-rag.md`.
