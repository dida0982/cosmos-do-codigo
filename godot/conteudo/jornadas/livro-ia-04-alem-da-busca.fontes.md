# Fontes do portal 4: Além da busca clássica (planeta do livro)

Conferidas em 04/11/2026.

## Base

Russell e Norvig, *Inteligência Artificial*, 3ª edição brasileira (2013), capítulo 4. Li o capítulo inteiro: seções 4.1 a 4.6, notas bibliográficas, exercícios e notas de rodapé. As equações e o plano da Equação 4.3 não vieram na extração de texto.

A narração é escrita com palavras próprias. A montanha, o terreno, o labirinto e os mapas são desenhos novos, sem copiar as figuras.

## Conferência de hoje (04/11/2026)

| Afirmação do livro | Situação | O que foi feito |
|--------------------|----------|-----------------|
| O método se chama "têmpera simulada", e a têmpera serve para "temperar ou endurecer" | **Termo e explicação inadequados** | O nome usual em português é [recozimento simulado](https://pt.wikipedia.org/wiki/Simulated_annealing). O recozimento metalúrgico [serve para amolecer o metal](https://www.metalsupermarkets.com/difference-annealing-tempering/), com resfriamento lento. A narração usa "recozimento simulado", avisa o nome usado no livro e não diz que o processo endurece |
| A têmpera simulada foi usada no leiaute de chips nos anos 1980 | Correta, e continua relevante | [Cheng, Kahng et al., versão de 2026](https://arxiv.org/abs/2302.11014) usa o método como base de comparação no posicionamento de blocos em chips e avalia o AlphaChip contra ele. Esse confronto é [disputado](https://arxiv.org/html/2302.11014v3), então a narração diz apenas que o método segue como referência. Não encontrei fonte sobre o uso em ferramentas comerciais |
| Algoritmos genéticos servem para projetar antenas | Correta, com um caso real | [Hornby, Lohn e Linden, 2011](https://gpbib.cs.ucl.ac.uk/gp-html/Hornby_2011_EC.html): antena evoluída em computador, em três satélites da missão ST5, lançados em 22/03/2006. Os autores usaram algoritmos evolutivos, e a narração fala em "evolução em computador" |
| A busca local fica presa em máximos locais, inclusive em espaços contínuos | Correta, mas incompleta para redes grandes | [Dauphin et al., 2014](https://arxiv.org/abs/1406.2572) argumentam que, em alta dimensão, pontos de sela e platôs pesam mais que mínimos locais ruins. A narração atribui a ideia aos pesquisadores. Li só o resumo |
| O robô explorador é o exemplo canônico de busca on-line | Correta, com caso atual | [NASA](https://science.nasa.gov/resource/how-perseverance-drives-on-mars/): o Perseverance monta um mapa 3D a bordo e escolhe o trajeto, pensando enquanto dirige, e as pessoas definem as paradas. Não é exatamente o algoritmo do livro: a narração diz "essa ideia" |
| Três milhões de rainhas em menos de um minuto | Correta | Uma [nota de Sosič](https://www.dcc.fc.up.pt/~ines/aulas/1617/IA/Papers/p22-sosic.pdf) cita cerca de 55 segundos em um IBM RS 6000. Li esse trecho em resultados de busca, não o artigo inteiro |
| Algoritmos genéticos convergem mais devagar na maioria das comparações | Mantida como afirmação do livro | Não conferi se isso continua valendo hoje. A narração diz "nas comparações citadas no livro" |

## Erro na tradução do livro

- **Aspirador:** o PDF diz que, no estado 1, a sequência [Aspirar, Direita, Esquerda] chega ao estado 8. Rodei o modelo, e ela termina no estado 5, com sujeira à direita. A sequência que chega ao 8 é [Aspirar, Direita, Aspirar]. O jogo usa a forma correta.
- **Nome:** o PDF alterna entre "têmpera" e "têmpora simulada". Usamos "recozimento simulado".

## Contas conferidas

Conferi com um script o modelo do aspirador defeituoso e as contas abaixo.

| O que foi conferido | Resultado |
|---|---|
| Aspirar no estado 1 | {5, 7}, como no livro |
| Aspirar, Direita, Aspirar, com defeito | Termina em {6, 8}: às vezes falha |
| Sequências fixas de até 8 ações, com defeito | Nenhuma garante o objetivo, partindo do estado 1 |
| Aspirar; se estado 5, então Direita e Aspirar | Garante o objetivo |
| Direita, Aspirar, Esquerda, Aspirar, sem sensores | {2,4,6,8}, {4,8}, {3,7}, {7} |
| Estados de crença alcançáveis sem sensores | 12, como no livro |
| 8^8 estados | 16.777.216, cerca de 17 milhões |
| Reinício aleatório, sem passos laterais | Cerca de 7 tentativas e 22 passos |
| Reinício aleatório, com passos laterais | Cerca de 25 passos |

## Como cada interação ensina

| Novidade | Estação | O que é feito | Comportamento |
|---|---|---|---|
| Montanha na névoa | `nevoa` | Perfil de altura fixo. O jogador vê só o passo seguinte de cada lado | Pode descer e procurar outro pico. Por isso, a narração seguinte funciona para quem achar qualquer um dos picos |
| Botão de temperatura | `agitar` | O próprio algoritmo do livro, em um terreno discretizado. A temperatura é a do jogador, não um cronograma fixo | Se esfriar cedo demais e a bola ficar presa, basta esquentar de novo |
| Plano com "e se" | `defeito` e `plano` | Primeiro duas rodadas da sequência fixa, com a segunda sempre falhando para mostrar o problema. Depois, um editor de árvore: o jogador escolhe a ação, e o jogo abre os dois resultados | O editor aceita qualquer plano válido, como começar pela direita, e limita a profundidade |
| Mapa que se desenha | `labirinto` e `preco` | Labirinto próprio, fixo. Uma casa só aparece depois de visitada, com as paredes em volta. No fim, o labirinto inteiro aparece, e o jogo mostra a razão entre o caminho do jogador e o mais curto | Sem punição. A razão é só informação |
| Pergunta de previsão | `nevoa` e `defeito` | O jogador escolhe uma resposta antes da revelação | Nenhuma resposta bloqueia ou é punida |
| Revisão no quiz | `marte` | Depois do quiz do capítulo, uma pergunta que liga o portal 3 ao portal 4 | Igual ao quiz: errar mostra uma dica |

Os campos `previsao` e `revisao` foram criados no motor para este portal e valem para os próximos.

## Simulações usadas no desenho do jogo

São simulações minhas, feitas para ajustar os desafios. Não são dados do livro.

| O que foi simulado | Resultado |
|---|---|
| Subida de encosta em 1.000 tabuleiros de oito rainhas sorteados | 14,9% resolvidos, perto dos 14% do livro |
| Editor de planos: todos os caminhos possíveis, recusando ações que repetem uma situação do ramo | Nenhum beco sem ação disponível |
| Terreno da temperatura: chance de a bola parar no buraco mais fundo, em 400 rodadas por tempo de resfriamento, depois de aquecer ao máximo | Esfriar em 1 s: 17%. Em 3 s: 36%. Em 6 s: 54%. Em 10 s: 69%. Em 15 s: 76% |

No jogo, segurar ← leva 10 s para esfriar do máximo até zero. Por isso, o jogador pode precisar de mais de uma tentativa, e nada o pune por isso.

O exemplo do algoritmo genético é inventado. As notas são calculadas com as regras reais, e a mutação mostrada foi escolhida entre as que melhoram a nota. A tela avisa que ela também pode piorar.

## Simplificações

- A segunda rodada do plano fixo sempre falha, de propósito. No modelo, ela só **pode** falhar. A tela avisa isso.
- A paisagem de uma dimensão simplifica espaços com muito mais dimensões. A tela avisa isso.
- O problema dos aeroportos, o método de Newton-Raphson, a programação linear e a otimização convexa ficam de fora.
- O agente de busca em profundidade on-line e a busca incremental de estados de crença ficam de fora.
- A busca em feixe e o algoritmo genético são só mostrados, sem desafio.
- As oito rainhas e os oito fantasmas são demonstrações animadas, sem desafio.
- O LRTA* é apenas resumido.
