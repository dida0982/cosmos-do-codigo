# 04/11/2026: planeta do livro só conclui no fim

O Guilherme disse que o portal 1 ficou bom, respondendo "1 - bom". Também confirmou que o planeta só deve contar como concluído depois dos 27 portais.

## Passo a passo

1. Acrescentei `exige_todos` em `godot/nucleo/principal.gd`, em `godot/conteudo/planetas/livro-ia.json` e em `ferramentas/livro/gerar_planeta.py`.
2. O teste agora confere que, com o portal 1 feito, o planeta ainda não está concluído.
3. Registrei a regra na Bíblia do Formato.
4. Rodei o teste completo.
5. Fiz o commit e enviei ao GitHub, como autorizado.

## Observações

- O planeta IA continua com a regra antiga: conta como concluído com os temas já construídos.
- Não reabri o jogo, para não fechar a partida do Guilherme. A mudança vale na próxima vez que ele abrir.
- O progresso salvo não muda. Se ele já tiver feito o portal 1, o planeta deixa de aparecer como concluído.
- Durante o teste, o Guilherme autorizou o portal 2 ("3 sim"). O registro dele fica no diário seguinte.
