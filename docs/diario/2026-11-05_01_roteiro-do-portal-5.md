# 05/11/2026: roteiro do portal 5

O Guilherme pediu para começar o portal 5, "Busca competitiva", e parar antes da voz e do mundo. O pedido está em `prompt/continuar-projeto.md`.

## Passo a passo

1. Conferi o repositório com `git status` e `git log --oneline -8`. Estava limpo, e o último commit era `df4a3cf`, do prompt para continuar, depois do `0cd2e08`, do portal 4. Nenhum commit ou arquivo de outro agente.
2. Li `universo/MAPA.md`, `universo/CANONE.md`, `docs/BIBLIA_DO_FORMATO.md`, `docs/PLANETA_LIVRO_IA.md`, `docs/PESQUISA_JOGOS_EDUCATIVOS.md`, o roteiro e as fontes do portal 4 e o diário do roteiro do portal 4.
3. Criei uma cópia compacta do capítulo 5 na pasta temporária da sessão, fora do repositório. Usei `awk` no Bash para juntar as linhas quebradas: uma linha só termina quando acaba em ponto, dois-pontos, interrogação ou exclamação. As 3.125 linhas viraram 411.
4. Li o capítulo inteiro: seções 5.1 a 5.9, notas bibliográficas e históricas, exercícios 5.1 a 5.22 e as cinco notas de rodapé.
5. Conferi com os dias de hoje, em buscas na web: AlphaGo, Pluribus e Libratus, Cicero, DeepNash, a estratégia que vence o KataGo, o Othello resolvido, as damas resolvidas, o Deep Blue, a anulação dos títulos do Rybka, o recorde de Carlsen, os finais de 7 peças, a data do El Ajedrecista e o número de posições do xadrez.
6. Escrevi o script `conferir_cap05.py` na pasta temporária e rodei pelo PowerShell, depois de atualizar o PATH:
   ```powershell
   $env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')
   uv run --no-project --python 3.11 python -I conferir_cap05.py
   ```
   Ele refez as contas do livro, simulou a Figura 5.14, contou as partidas do jogo da velha, testou se uma IA de visão curta pode ser vencida e conferiu a árvore própria do minimax e da poda.
7. Escrevi a proposta em `godot/conteudo/jornadas/livro-ia-05-busca-competitiva.json`, com 17 paradas, quatro desafios, cinco previsões, um quiz e uma revisão.
8. Escrevi as fontes em `godot/conteudo/jornadas/livro-ia-05-busca-competitiva.fontes.md`, com a conferência de hoje, os erros do texto, as contas e como cada interação vai funcionar.
9. Conferi que o jogo só lê jornadas ligadas a um planeta (`godot/nucleo/principal.gd`, linha 67). Como o `cap05` ainda não está ligado, o arquivo novo não muda o jogo. Validei o JSON com `ConvertFrom-Json`.
10. Atualizei a situação do portal 5 em `docs/PLANETA_LIVRO_IA.md` e o próximo passo em `universo/MAPA.md`, com `sed` no Bash.
11. Fiz o commit e enviei ao GitHub, como autorizado.

## Erros

| Erro | Correção |
|------|----------|
| Meu primeiro exemplo dos dados, com (2, 3) contra (1, 4), dava empate de médias | Troquei por (3, 3) contra (1, 4), que dá 3 contra 2,5, e 3 contra 20,5 com o 40 |
| O pseudocódigo do texto tem três erros (−∞ no VALOR-MIN, VALOR-MIN chamando a si mesmo, "a" no lugar de α) | Registrados nas fontes. O jogo não mostra o pseudocódigo |
| O texto diz que o Go está em "nível proprietário" no 9×9 | É "nível profissional". Registrado nas fontes |
| A busca sobre o bridge (NooK, 2022) não trouxe resultados | Não conferi o bridge. A narração não fala dele |
| A estimativa atual de posições do xadrez só aparece em fóruns | A narração não usa esse número |

## Resultado

- O roteiro aguarda a aprovação do Guilherme.
- A novidade proposta é um adversário que responde, em quatro mecânicas: partida contra a IA, valor que sobe pela árvore, tesoura da poda e revanche contra uma IA que enxerga pouco.

## Limitações

- O portal 5 ainda não existe no jogo.
- As equações e as figuras do capítulo não foram lidas, e não abri as imagens do livro.
- A revanche ainda precisa ser simulada com a regra de desempate que o jogo usar, para garantir que dá para vencer e escolher as dicas.
- Não li inteiros os artigos do AlphaGo, do Pluribus, do Cicero e da estratégia contra o KataGo: usei resumos e páginas oficiais.
