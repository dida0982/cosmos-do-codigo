# Fontes do portal 3: Resolução de problemas por meio de busca (planeta do livro)

Conferidas em 04/11/2026.

## Base

Russell e Norvig, *Inteligência Artificial*, 3ª edição brasileira (2013), capítulo 3. Lidas as seções 3.1 a 3.7. As notas bibliográficas e os exercícios não foram lidos.

A narração é escrita com palavras próprias. O mapa será redesenhado em 3D com as cidades e distâncias que o exemplo precisa, sem copiar a figura.

## Conferência de hoje (04/11/2026)

| Afirmação do livro | Situação | O que foi feito |
|--------------------|----------|-----------------|
| A* continua sendo a base da busca informada | Correta | Conteúdo clássico. A prova de otimalidade vem do próprio capítulo |
| Busca em largura: 1 petabyte na profundidade 12 e 350 anos na 16 | Correta como cálculo, com suposições antigas | A conta usa um milhão de nós por segundo e 1.000 bytes por nó. A narração diz "no exemplo do livro" e que computadores mais rápidos ajudam pouco, porque o crescimento é exponencial |
| Sistemas de rota são extensões simples do exemplo da Romênia | **Incompleto para hoje** | [Bast et al., 2015](https://arxiv.org/abs/1504.05140): em redes rodoviárias, técnicas com pré-processamento dão rotas em milissegundos ou menos, em escala continental. Não afirmei o que um aplicativo específico usa |
| Heurísticas podem ser aprendidas com a experiência | Correta, e cresceu | [Agostinelli et al., 2019](https://doi.org/10.1038/s42256-019-0070-z): DeepCubeA aprende a resolver o cubo mágico, a partir do objetivo e sem conhecimento específico do domínio. Só li o resumo em uma [reprodução](https://neurosciencenews.com/deep-learning-rubiks-cube-14491), porque a página da Nature não abriu. **Confirmar o uso de heurística aprendida com busca no [preprint](https://www.arxiv.org/pdf/1805.07470) antes de gravar a voz** |

## Erro na tradução do livro

O PDF escreve LIFO como "last in, last out". O certo é "last in, first out": o último a entrar é o primeiro a sair. A narração usa a forma correta.

## Conta da busca A*

Conferi cada valor, com g somado pelas distâncias do livro e h da tabela de distâncias em linha reta.

| Passo | Expandido | Borda depois, com f = g + h |
|-------|-----------|-----------------------------|
| 1 | Arad | Sibiu 393, Timisoara 447, Zerind 449 |
| 2 | Sibiu | Rimnicu Vilcea 413, Fagaras 415, Timisoara 447, Zerind 449, Arad 646, Oradea 671 |
| 3 | Rimnicu Vilcea | Fagaras 415, Pitesti 417, Timisoara 447, Zerind 449, Craiova 526, Sibiu 553, Arad 646, Oradea 671 |
| 4 | Fagaras | Pitesti 417, Timisoara 447, Zerind 449, Bucareste 450, Craiova 526, Sibiu 553 e outros |
| 5 | Pitesti | Bucareste 418, Timisoara 447, Zerind 449, Craiova 526 e outros |
| 6 | Bucareste | Objetivo, com custo 418 |

A busca também expande Fagaras no passo 4, mesmo fora da rota final. O desafio precisa mostrar isso.

## Simplificações

- O desafio da A* mostra só os nós mais baixos da borda, para caber na tela.
- O quebra-cabeça do desafio começa a poucos movimentos da solução. Ele será gerado a partir do estado resolvido, para garantir que tenha solução.
- SMA*, RBFS e bancos de dados de padrões são apenas citados ou resumidos.
- A comparação da memória usa os números do próprio livro.
