# 05/11/2026: portal 5, busca competitiva

O Guilherme aprovou o roteiro e depois aprovou de antemão todos os portais do livro até o fim. Ele pediu para escolher sempre a opção recomendada e seguir sem esperar por ele. A autorização ficou na memória do Claude (`livro-ia-aprovacao-ate-o-fim.md`) e em `universo/MAPA.md`.

## Passo a passo

1. A pedido do Guilherme, abri o jogo com `jogar.bat` (pelo PowerShell, com `Start-Process`). A janela "Cosmos do Código (DEBUG)" ficou aberta.
2. Li `mundo_estacoes.gd`, `jornada.gd`, o mundo do portal 4, `principal.gd`, `placa.gd`, `kit.gd`, o teste do portal 4 e as ferramentas de voz.
3. Vi que o Espaço já repete a narração. Por isso, a tesoura usa a tecla C. Troquei também "a IA joga com o O" por "com a bolinha", que a voz lê melhor.
4. Acrescentei 15 termos em `ferramentas/voz/pronuncia.json`: MAX, MIN, minimax, expectiminimax, alfa-beta, Claude Shannon, Kriegspiel, AlphaGo, Go, Lee Sedol, Pluribus, Diplomacy, Othello e X.
5. Gerei a voz pelo PowerShell, depois de atualizar o PATH:
   ```powershell
   cd ferramentas\voz
   uv run --no-project --python 3.11 --with "kokoro>=0.9" --with soundfile --with numpy python gerar_jornada.py ..\..\godot\conteudo\jornadas\livro-ia-05-busca-competitiva.json ..\..\godot\conteudo\audio\livro-ia-05-busca-competitiva
   ```
   As 17 paradas ficaram entre 20 e 42 segundos. Converti cada `.wav` para MP3 com `ffmpeg -i <estacao>.wav -codec:a libmp3lame -b:a 96k <estacao>.mp3` e apaguei os `.wav`.
6. Simulei os desafios em Python, na pasta temporária (`simular_revanche.py`). Resultados nas fontes:
   - a IA completa só permite empate;
   - a IA de profundidade 1 pode ser vencida com qualquer primeira jogada;
   - na tesoura, deixar o jogador escolher a ordem das folhas pode exigir as 9. Por isso, a ordem é fixa, da esquerda para a direita.
7. Criei o mundo em `godot/planetas/livro/mundo_busca_competitiva.gd`, sobre `MundoEstacoes`, com 17 cenas e quatro desafios: partida, minimax, tesoura e revanche.
8. Registrei o mundo em `MUNDOS` (`godot/nucleo/principal.gd`) e liguei a jornada no item `cap05` de `godot/conteudo/planetas/livro-ia.json`.
9. Conferi a compilação com `--headless --path godot --check-only --script res://planetas/livro/mundo_busca_competitiva.gd`.
10. Criei `_jogar_portal_5` em `godot/testes/teste_jogo.gd` e chamei em `_visitar_livro`. O teste perde de propósito, confere as dicas, empata, resolve o minimax, usa a tesoura com cortes errados e certos, vence a revanche e responde ao quiz e à revisão.
11. Rodei o teste completo em segundo plano, com `-Limite 1000`, e olhei as 30 capturas do portal 5 uma a uma.
12. Corrigi o que as capturas mostraram e rodei o teste de novo.
13. Atualizei o cânone, o mapa, o plano e as fontes. Fiz o commit e enviei ao GitHub.

## Erros

| Erro | Correção |
|------|----------|
| `Cannot infer the type of "valor"` ao compilar | Declarei o tipo `String` |
| `te_estado` era `Array[Array]`, mas recebia um `Array` comum | Tirei o tipo do vetor |
| A caixa de dica cobria a fileira de cima do tabuleiro | Desci o tabuleiro e diminuí as casas |
| Rótulos "Vez de MIN" e "Adversário: MIN" cobriam a árvore | Afastei os rótulos para a esquerda |
| Na árvore E-OU, rótulos se encostavam, e a placa OU = MAX era pequena | Mais espaço entre os níveis, rótulos menores e placa maior |
| No xadrez, as peças eram pequenas, os valores não apareciam e a torre branca sumia na casa clara | Peças maiores, com anel colorido, rótulo "Torre 5" e casas claras mais escuras |
| Na revanche, a dica sumia quando o tabuleiro se limpava | A dica agora fica na tela nas partidas seguintes |
| Nos dados, a árvore ficava atrás do comentário da previsão | Desci a árvore e subi as placas |
| Nas estradas, o ouro encostava no "?" e o título ficava atrás da pergunta | Os "?" foram para o meio dos ramos, e o título desceu |
| Placas e legendas encostavam no horizonte em três cenas | Subi as placas |
| O teste do chatbot falhou uma vez: "segurar a seta passa pelas 11 estações" (o jogador não parou na parada 4) | Não mexi nessa parte. Rodei o teste de novo para ver se a falha se repete (veja o resultado abaixo) |

## Resultado

- **Primeiro teste:** 197 verificações certas e 1 falha, a do chatbot ("o jogador não parou na parada 4"). Todas as verificações do portal 5 passaram.
- **Segundo teste, depois das correções:** 198 verificações e `FALHAS=0`. A falha do chatbot não se repetiu: foi intermitente, provavelmente da tecla simulada, com outra janela do Godot aberta ao mesmo tempo.
- **Ajuste final:** depois do segundo teste, passei os rótulos das peças de xadrez para o lado delas. Isso será conferido no teste do portal 6.
- **Pronúncia:** o commit já leva os termos do portal 6 (TWO, FOUR, TodosDiferentes, AC-3, Queensland, OR-Tools, Google, MiniZinc Challenge, Hubble, Y), porque o roteiro do portal 6 foi escrito enquanto o teste do portal 5 rodava.
- **Teste:** `godot/testes/teste_jogo.gd` já tem `_jogar_portal_6`, ainda sem ser chamada.

## O que o Guilherme precisa avaliar

- A pronúncia dos termos novos: minimax, alfa-beta, Kriegspiel, AlphaGo, Lee Sedol, Pluribus, Diplomacy, Othello e Claude Shannon.
- Se a revanche fica difícil demais. As dicas vêm depois de 1, 2 e 3 partidas sem vitória.
- Se a tesoura fica clara: Enter descobre a próxima folha e C corta o resto do caminho.
- Se perder para a IA na primeira partida é divertido ou frustrante.

## Limitações

- O teste automático não avalia a diversão nem a pronúncia.
- As peças de xadrez são formas simples, sem cavalo nem dama.
- A IA da revanche desempata pela primeira casa livre. Com outro desempate, as aberturas vencedoras mudariam.
