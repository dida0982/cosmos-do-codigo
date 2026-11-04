# Fontes do portal 2: Agentes inteligentes (planeta do livro)

Conferidas em 04/11/2026.

## Base

Russell e Norvig, *Inteligência Artificial*, 3ª edição brasileira (2013), capítulo 2. Lidas as seções 2.1 a 2.4 e o resumo (2.5), até o ponto sobre aprendizado. As notas bibliográficas e os exercícios não foram lidos.

A narração é escrita com palavras próprias. As figuras do livro não entram no jogo.

## Conferência de hoje (04/11/2026)

| Afirmação do livro | Situação | O que foi feito |
|--------------------|----------|-----------------|
| Táxi totalmente automatizado está um pouco além da tecnologia | **Envelheceu** | [Blog da Waymo](https://waymo.com/blog/): corridas totalmente autônomas em cidades como Los Angeles e San Diego. A narração não cita um número de corridas, porque só achei os números em fontes secundárias |
| A vespa Sphex repete o ritual dezenas de vezes e não aprende | **Contestada** | [Keijzer, 2013](https://gwern.net/doc/philosophy/mind/2013-keijzer.pdf): segundo o resumo, os registros são mais variados, e a repetição sem fim não é o padrão. Li o resumo e trechos, não o artigo inteiro. A narração avisa |
| Medida de desempenho mal escolhida leva a comportamento ruim | Correta, e hoje tem nome | [DeepMind, 2020](https://deepmind.google/discover/blog/specification-gaming-the-flip-side-of-ai-ingenuity/): "specification gaming", com o exemplo do braço robótico e do bloco |
| Definição de agente: percebe e age | Continua válida | [Anthropic, 2024](https://www.anthropic.com/engineering/building-effective-agents) descreve agentes como modelos de linguagem que usam ferramentas com retorno do ambiente, em um ciclo |
| Menos de 10^80 átomos no universo observável | **Firme demais** | As estimativas variam de cerca de [10^78 a 10^82 (Universe Today)](https://www.universetoday.com/36302/atoms-in-the-universe/), e [um cálculo de observatório](https://people.cs.umass.edu/%7Eimmerman/stanford/universe.html) chega perto de 10^79. A narração diz "estima-se" e "algo em torno de". Não encontrei fonte da NASA nem artigo revisado |
| Tabela de xadrez com pelo menos 10^150 linhas | Estimativa do livro | Mantida. A conclusão não depende do valor exato |

## Simplificações

- A história começa no táxi, e o livro começa no aspirador. A ordem das ideias é a mesma.
- Duas regras do desafio do aspirador vêm da tabela do livro: se está sujo, aspirar; senão, mover para o outro quadrado.
- O desafio dos ambientes usa as propriedades do táxi na tabela do livro: parcialmente observável, multiagente, estocástico, sequencial, dinâmico e contínuo. "Conhecido ou desconhecido" fica de fora, como na tabela.
- A comparação entre crítico e função de perda é uma analogia didática minha, não uma afirmação do livro.
- O exemplo da luz de freio e o da pessoa atravessando a rua vêm do livro. O do avião foi trocado por "algo cai do céu".
