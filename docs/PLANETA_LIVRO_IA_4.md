# Planeta do livro de IA, 4ª edição

Pedido do Guilherme (06/11/2026): um planeta novo para a **4ª edição** de *Inteligência Artificial*, de Russell e Norvig, ao lado do planeta da 3ª edição. O cosmos passa a ter as duas edições. A 4ª edição tem **28 capítulos, então 28 portais**.

O Guilherme tem o **livro físico**. Em vez de um PDF, ele fotografa cada capítulo e o resumo do capítulo. Cada capítulo fotografado vira o próximo portal, na ordem do livro.

## Como cada portal é feito

1. **O Guilherme fotografa** as páginas do capítulo e o resumo do fim do capítulo, e as manda de um destes jeitos:
   - salvando em `referencias/livro-ia-4/capNN/` (por exemplo `referencias/livro-ia-4/cap01/`), com nomes em ordem (`01.jpg`, `02.jpg`...). **Essa pasta fica fora do Git**, como o PDF da 3ª edição;
   - ou colando as fotos direto na conversa.
2. **O Claude lê todas as fotos** e confere se alguma página falta ou está ilegível. Se estiver faltando ou ilegível, pede a foto de novo antes de seguir.
3. **O Claude anota o capítulo** num arquivo de rascunho, fora do Git: as ideias principais, os exemplos, os números e as figuras. O texto do livro não é copiado para o projeto, e a narração usa palavras próprias.
4. **O título do portal é conferido com a foto.** Os títulos atuais são provisórios, traduzidos do sumário original. Eles mudam em `ferramentas/livro/gerar_planeta_4.py`, e o planeta é gerado de novo.
5. **Daqui em diante, o fluxo é o de sempre** (`docs/BIBLIA_DO_FORMATO.md`):
   - conferir com os dias de hoje e anotar as fontes em `.fontes.md`;
   - roteiro com desafios, previsões, quiz com explicação de cada opção errada e revisão;
   - voz em português e em inglês, com as falas das perguntas;
   - mundo, teste com capturas, cânone, mapa, diário, commit e push.

## Para não repetir a 3ª edição

Muitos capítulos existem nas duas edições (busca, lógica, probabilidade). Os portais da 4ª edição:

- trazem **mecânicas novas**, diferentes das do portal equivalente da 3ª edição;
- destacam **o que a 4ª edição mudou ou acrescentou**. Por exemplo, aprendizado profundo, programação probabilística, decisões com vários agentes, ética e segurança e o futuro da IA são capítulos novos ou muito ampliados;
- usam momentos "lembra?" ligados ao portal equivalente da 3ª edição, quando fizer sentido;
- usam ids próprios: as jornadas se chamam `livro4-NN-<tema>` (por exemplo `livro4-01-introducao`), e os mundos ficam em `godot/planetas/livro4/`.

## Os 28 portais (títulos provisórios; 1 a 3 já conferidos com o sumário)

| Portal | Capítulo | Parte | Situação |
|--------|----------|-------|----------|
| 1 | Introdução | 1 | Pronto (feito a partir do resumo) |
| 2 | Agentes inteligentes | 1 | Pronto (feito a partir do resumo) |
| 3 | Resolução de problemas por meio de busca | 2 | Esperando as fotos |
| 4 | Busca em ambientes complexos | 2 | A fazer |
| 5 | Busca competitiva e jogos | 2 | A fazer |
| 6 | Problemas de satisfação de restrições | 2 | A fazer |
| 7 | Agentes lógicos | 3 | A fazer |
| 8 | Lógica de primeira ordem | 3 | A fazer |
| 9 | Inferência em lógica de primeira ordem | 3 | A fazer |
| 10 | Representação de conhecimento | 3 | A fazer |
| 11 | Planejamento automatizado | 3 | A fazer |
| 12 | Quantificando a incerteza | 4 | A fazer |
| 13 | Raciocínio probabilístico | 4 | A fazer |
| 14 | Raciocínio probabilístico ao longo do tempo | 4 | A fazer |
| 15 | Programação probabilística | 4 | A fazer |
| 16 | Tomando decisões simples | 4 | A fazer |
| 17 | Tomando decisões complexas | 4 | A fazer |
| 18 | Decisões com vários agentes | 4 | A fazer |
| 19 | Aprendizado a partir de exemplos | 5 | A fazer |
| 20 | Aprendizado de modelos probabilísticos | 5 | A fazer |
| 21 | Aprendizado profundo | 5 | A fazer |
| 22 | Aprendizado por reforço | 5 | A fazer |
| 23 | Processamento de linguagem natural | 6 | A fazer |
| 24 | Aprendizado profundo para linguagem natural | 6 | A fazer |
| 25 | Visão computacional | 6 | A fazer |
| 26 | Robótica | 6 | A fazer |
| 27 | Filosofia, ética e segurança da IA | 7 | A fazer |
| 28 | O futuro da IA | 7 | A fazer |

## No jogo

- Planeta 16, "Livro de IA, 4ª edição (Russell e Norvig)", cor verde-água, ao lado do planeta 15 (que passou a se chamar "Livro de IA, 3ª edição").
- A superfície usa o mesmo cenário de livros, com a trilha ligando os 28 portais em espiral.
- O planeta conta como concluído quando os 28 portais estiverem feitos.
- Arquivo do planeta: `godot/conteudo/planetas/livro-ia-4.json`, gerado por `ferramentas/livro/gerar_planeta_4.py`.
