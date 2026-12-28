# 27/12/2026: revisão das anotações para o repositório público

O repositório passou a ser público, e o Guilherme divulgou o link no LinkedIn. Ele pediu para revisar as anotações sobre o material de consulta do livro de IA.

## Passo a passo

1. Atualização do clone com `git fetch origin main` e `git merge --ff-only origin/main`.
2. Busca por chaves, senhas e arquivos sensíveis com `git grep` e `git ls-files`: nada encontrado.
3. Busca, com `git grep`, pelos trechos que descreviam o formato do material de consulta da 3ª edição.
4. Um script em Python simplificou esses trechos em 36 arquivos: `CLAUDE.md`, `docs/`, `prompt/`, as fontes das jornadas e os comentários de `ferramentas/livro/extrair_livro.py`.
5. `CLAUDE.md` agora avisa que o repositório é público.
6. Conferência do resultado com `git diff` e `python3 -m py_compile ferramentas/livro/extrair_livro.py`.

## Decisões

- Edição, capítulo e páginas continuam citados em cada arquivo de fontes.
- As regras não mudaram: o material de consulta fica em `referencias/`, fora do Git, e a narração usa palavras próprias.
- O histórico do Git não foi reescrito. As versões antigas dos textos continuam acessíveis nele.
- Nenhum arquivo do jogo mudou, então o teste do jogo não foi rodado.

## Resultado

- Commit `docs: revisa as anotações para o repositório público` e `git push origin main`.
