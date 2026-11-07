# Fontes: 4ª edição, portal 2 (capítulo 2, Agentes Inteligentes)

## O que foi lido

- **Fotos do Guilherme** (06/11/2026), em `referencias/livro-ia-4/` (fora do Git):
  - `sumario_02.jpg`: o capítulo 2 tem as seções 2.1 Agentes e ambientes, 2.2 Bom comportamento: conceito de racionalidade, 2.3 Natureza dos ambientes, 2.4 Estrutura de agentes, Resumo e Notas bibliográficas e históricas (páginas 33 a 55). A Parte 2 se chama "Resolução de Problemas";
  - `cap02/resumo_1.jpg` e `cap02/resumo_2.jpg`: o **Resumo** inteiro do capítulo 2, com o começo das notas bibliográficas.
- Como no portal 1, o Guilherme fotografou o resumo, e não as páginas do capítulo. Os detalhes vêm da edição original em inglês (Russell e Norvig, *Artificial Intelligence: A Modern Approach*, 4th ed., Pearson, 2020/2021), capítulo 2.

## Afirmações e fontes

| Afirmação no portal | Fonte |
|---|---|
| Um agente percebe e age em um ambiente; sensores e atuadores | Resumo, 1º ponto; seção 2.1 |
| Função do agente: ação para cada sequência de percepções; o programa do agente implementa a função | Resumo, 1º e 6º pontos; seções 2.1 e 2.4 |
| A tabela da câmera de um táxi teria mais linhas que átomos no universo observável | AIMA 4ª ed., seção 2.4.1. Para uma hora de direção, o livro estima uma tabela com mais de 10^600.000.000.000 linhas, e lembra que o universo observável tem menos de 10^80 átomos |
| A medida de desempenho avalia a sequência de estados do ambiente, e não a opinião do agente | Resumo, 2º ponto; seção 2.2.1 |
| Agente racional: maximiza o valor esperado da medida de desempenho, dada a sequência de percepções | Resumo, 2º ponto |
| Racional não é onisciente ("não é adivinho") | AIMA, seção 2.2.2 (racionalidade não é onisciência) |
| Quando a medida é desconhecida ou difícil de especificar, há risco de otimizar o objetivo errado, e o projeto deve refletir a incerteza sobre o objetivo verdadeiro | Resumo, 5º ponto (novo na 4ª edição) |
| Ambiente de tarefa: medida de desempenho, ambiente, atuadores e sensores (PEAS); especificá-lo da maneira mais completa possível é sempre o primeiro passo | Resumo, 3º ponto; seção 2.3.1 |
| Sete dimensões, incluindo "conhecido ou desconhecido" | Resumo, 4º ponto; seção 2.3.2. Palavras cruzadas e táxi seguem a tabela da figura 2.6 |
| Os quatro tipos de agente e o aprendizado | Resumo, 7º e 8º pontos; seção 2.4 |
| Reativo simples em ambiente parcialmente observável: laços infinitos; sorteio ajuda a escapar | AIMA, seção 2.4.2 |
| Utilidade como "felicidade" esperada | Resumo, 2ª página ("tentam maximizar sua própria 'felicidade' esperada") |
| Agente que aprende: elemento de desempenho, crítico, elemento de aprendizado e gerador de problemas | AIMA, seção 2.4.6 |
| Representações atômica, fatorada e estruturada; mais expressiva é mais concisa, mas raciocinar e aprender fica mais difícil | AIMA, seção 2.4.7 (aparece na margem da foto `resumo_2.jpg`) |

## Exemplos inventados (marcados no jogo)

- **O cortador de grama:** quatro regras e cinco planos.
  - Grama: 110 m² com o canteiro de flores, ou 100 m² sem ele. São 20 flores, 3 horas de madrugada e um bônus de 30 por terminar em um dia.
  - O robô escolhe a maior nota. No empate, vale o primeiro plano da lista: ficar parado, depois os planos de madrugada, depois os de dia.
  - Só a combinação das regras 1, 2 e 3, sem o bônus, leva ao plano certo (cortar tudo menos as flores, só de dia). Todas as 16 combinações foram conferidas em Python.
- **As rotas até o aeroporto:**
  - Avenida: 20 min, com 10% de chance de mais 30 min. Média de 23 min; chega em até 30 min em 9 de cada 10 viagens.
  - Ponte: 25 min, sempre. Média de 25 min; chega a tempo sempre.
  - Atalho: 15 min, com 40% de chance de mais 30 min. Média de 27 min; chega a tempo em 6 de cada 10 viagens.
  - Ana (menor média) fica com a avenida. Bruno (não pode passar de 30 min) fica com a ponte.
- **O labirinto com neblina:** um mapa de 7 por 5 casas, feito para o jogo.
