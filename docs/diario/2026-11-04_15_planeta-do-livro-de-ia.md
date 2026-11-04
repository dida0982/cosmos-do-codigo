# 04/11/2026: planeta do livro de IA

O Guilherme pediu: "leia este livro inteiro e entenda ele. faça um planeta para ele no jogo", com um portal por tópico, "no mesmo estilo que nos fizemos a viagem de uma mensagem". Ele disse que deve levar meses.

## Passo a passo

1. A mensagem trouxe só a imagem do sumário, sem o PDF. Listei os PDFs de pastas comuns e os itens recentes do Windows, e encontrei o livro pelo atalho recente: `C:\Users\dida0\OneDrive\Área de Trabalho\livros\`. A busca listou nomes de arquivos pessoais dele, mas não abri nenhum deles.
2. Conferi o PDF: 1.324 páginas, com texto extraível e 27 capítulos.
3. Criei `ferramentas/livro/extrair_livro.py` e extraí o texto para `referencias/livro-ia/`, que está fora do Git:

   ```powershell
   uv run --no-project --python 3.11 --with pypdf python ferramentas\livro\extrair_livro.py <livro.pdf> referencias\livro-ia
   ```

4. Li o capítulo 1, seções 1.1 a 1.4 e a maior parte do resumo. Não li as notas nem os exercícios.
5. Criei `ferramentas/livro/gerar_planeta.py`, que gera `godot/conteudo/planetas/livro-ia.json` com 27 portais em espiral, na ordem do livro. A menor distância entre portais é de 44 unidades.
6. Acrescentei o planeta 15 em `godot/conteudo/planetas.json`.
7. Generalizei `superficie.gd`: `cenario` (neurônios ou livros), `trilha` entre portais e `cor` por tema. A lista de temas agora mostra uma janela de 9.
8. Escrevi a proposta de roteiro em `godot/conteudo/jornadas/livro-ia-01-introducao.json`, com as fontes, e parei antes da voz e do mundo, como manda a regra.
9. Escrevi o plano dos 27 portais em `docs/PLANETA_LIVRO_IA.md`.
10. Ampliei o teste para visitar o planeta, rodei e revisei as capturas.
11. Fiz o commit e enviei ao GitHub, como autorizado.

## Erros e correções

| Erro | Causa | Correção |
|------|-------|----------|
| Planeta sem tema pronto contaria como concluído | `planetas_concluidos` considerava "todos feitos" quando não havia nenhum | Agora exige ao menos um tema pronto |
| Parser do PowerShell recusou o primeiro comando de busca | Pipe depois de um `foreach` | Guardei o resultado em uma variável |
| O livro diz que o nome foi cunhado em 1956 | A proposta de Dartmouth é de 1955 | O roteiro usa a página de McCarthy, e a diferença está nas fontes |

## O que não foi feito

- **O livro não foi lido inteiro.** São cerca de 3,4 milhões de caracteres, mais do que cabe de uma vez no meu contexto. A decisão foi ler cada capítulo inteiro ao construir o portal dele, e isso está dito ao Guilherme.
- O portal 1 não tem voz nem mundo. Os 27 portais aparecem como "em breve".
- A coluna "o jogador é" do plano é uma ideia inicial.
- Algumas afirmações do roteiro ainda precisam ser conferidas na fonte original, antes de gravar a voz.
