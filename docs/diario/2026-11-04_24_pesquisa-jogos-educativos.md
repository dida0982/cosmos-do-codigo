# 04/11/2026: pesquisa sobre jogos educativos

O Guilherme jogou o portal 3 e disse que ficou muito bom. Ele pediu para sempre colocar coisas novas e interativas e para pesquisar esse tipo de jogo antes de começar o portal 4.

## Passo a passo

1. Registrei o pedido como regra: na memória do Claude e em `docs/BIBLIA_DO_FORMATO.md`.
2. Fiz buscas sobre eficácia de jogos educativos, integração entre conteúdo e mecânica, tentar antes de aprender, gamificação, desafio, explicações interativas, jogos de referência e materiais sobre busca local.
3. Abri as fontes principais que estavam acessíveis, para conferir os números.
4. Procurei no capítulo 4 as seções e os exemplos, sem ler o capítulo inteiro.
5. Escrevi `docs/PESQUISA_JOGOS_EDUCATIVOS.md`, com a força da evidência de cada achado, as regras e sete ideias para o portal 4.
6. Acrescentei o documento à lista de leitura do `CLAUDE.md`.
7. Fiz o commit e enviei ao GitHub, como autorizado.

## Erros e correções

| Erro | Correção |
|------|----------|
| Os sites de Sheffield Hallam, Nottingham e `ouci.dntb.gov.ua` bloquearam a leitura | Usei relatos e resumos, e o documento avisa quais artigos não li inteiros |
| O WebFetch não leu dois PDFs | Extraí o texto com `pypdf` |
| A saída do Python quebrou no Windows por causa da codificação, e `-I` ignorou `PYTHONIOENCODING` | O script passou a usar `sys.stdout.reconfigure(encoding="utf-8")` |
| `uv` não existe no Bash | Rodei pelo PowerShell, como já estava registrado |
| Um comando meu, malformado, travou o terminal antes de editar os arquivos | Parei o comando e fiz as edições com a ferramenta de edição |

## Limitações

- O capítulo 4 ainda não foi lido por inteiro. As ideias podem mudar no roteiro.
- Nada no jogo mudou nesta etapa, então não rodei o teste do jogo.
