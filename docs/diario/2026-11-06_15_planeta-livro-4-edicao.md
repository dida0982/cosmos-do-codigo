# 06/11/2026: o planeta da 4ª edição do livro

Pedido do Guilherme: "faça um novo planeta de edição 4 (eu tenho físico aqui). O cosmos vai ter as duas edições." Ele vai fotografar o capítulo 1 e o resumo do capítulo 1, que serão o primeiro portal. Depois, os outros capítulos, até os 28.

## Passo a passo

1. **Gerador:** `ferramentas/livro/gerar_planeta_4.py` usa a mesma espiral do planeta da 3ª edição (`espiral`, de `gerar_planeta.py`) e uma lista com os 28 capítulos da 4ª edição. Os títulos são **provisórios**, traduzidos do sumário original, e cada um é conferido com as fotos quando o capítulo chega.
2. **Planeta:** `godot/conteudo/planetas/livro-ia-4.json`, com 28 portais "em breve", cores por parte do livro, cenário de livros e trilha.
3. **Cosmos** (`planetas.json`): planeta 16, "Livro de IA, 4ª edição (Russell e Norvig)", verde-água, ligado aos planetas 14 e 15. O planeta 15 passou a se chamar "Livro de IA, 3ª edição". Como as posições dependem do número de planetas, todos se mexeram um pouco.
4. **Jogo:** planeta 16 registrado em `PLANETAS_JOGAVEIS`.
5. **Inglês:** os nomes dos dois planetas, os 28 títulos e as partes.
6. **Fotos:** a pasta `referencias/livro-ia-4/` (com `cap01/` já criada) entrou no `.gitignore`, como o material da 3ª edição.
7. **Teste:** confere que o planeta 16 tem 28 portais, que aparece no cosmos, que dá para pousar e que dá para decolar.
8. **Documentação:**
   - `docs/PLANETA_LIVRO_IA_4.md`: o fluxo das fotos até o portal pronto, a lista dos 28 portais e a regra de não repetir as mecânicas da 3ª edição;
   - o mapa (16 planetas) e o `CLAUDE.md`.

## Resultado

- Teste completo 25 (antes do portal 1): 495 ok, 0 falhas. A captura `livro4_superficie` mostra o planeta com os 28 portais "em breve".
- Commit e push junto com o portal 1 (diário `2026-11-06_16`).
