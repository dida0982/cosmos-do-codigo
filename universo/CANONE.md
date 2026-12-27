# Cânone do universo

A memória da série. Atualize ao fechar cada episódio. É isto que permite conectar os assuntos passados aos novos.

## Regras fixas do universo

- Cada assunto é um planeta com vários temas. O jogador pilota uma nave no espaço, pousa, anda a pé até um portal e, dentro do tema, é parte do exemplo. A narração fala com ele ("você é essa mensagem", "vamos seguir").
- Cada conceito tem uma **cor fixa**, que vale em todos os episódios (veja a tabela abaixo).
- Um objeto usado para ensinar um conceito volta igual quando o conceito reaparece em outro mundo.

## Dicionário de cores e objetos

| Conceito | Cor | Objeto | Criado no episódio |
|----------|-----|--------|--------------------|
| Mensagem do cliente, resposta | Cor do planeta IA `#FF4D6D` | Esfera com anel | IA (em teste) |
| Dado cifrado, TLS | Verde `#45E08A` | Caixa com cadeado, portal | IA (em teste) |
| Pacotes, internet | Azul `#4CC9FF` | Cubos em órbita, túnel de anéis, roteadores | IA (em teste) |
| JSON, servidor | Ouro `#F2C14E` | Cubo com chaves | IA (em teste) |
| Vetor, embeddings | Violeta `#B388FF` | Barras de alturas diferentes | IA (em teste) |
| Trecho recuperado | Ouro `#F2C14E` | Ponto aceso com halo | IA (em teste) |
| Token | Cor do planeta IA `#FF4D6D` | Cápsulas em fila | IA (em teste) |
| Neurônio de rede oculta | Violeta `#B388FF` | Esfera ligada por linhas | IA (em teste) |
| Peso positivo e negativo | Azul `#4CC9FF` e laranja `#FF8A3D` | Linhas entre neurônios | IA (em teste) |
| Erro, sinal de volta | Laranja `#FF8A3D` | Esfera com anel, pulsos | IA (em teste) |
| Erro menor | Verde `#3DDC84` | Fundo do vale | IA (em teste) |

## Planetas concluídos

*(nenhum ainda: o Guilherme aprovou o tema do chatbot, mas o planeta IA tem outros temas previstos)*

### Planeta IA, tema: a viagem de uma mensagem por um chatbot (em teste)

- O que foi ensinado: TLS, pacotes e TCP, servidor Python com JSON, embeddings, banco vetorial, RAG, prompt, tokens e geração token a token, histórico em banco de dados, streaming.
- O jogador é: a mensagem do cliente, que se transforma até virar a resposta.
- Ativos reutilizáveis: celular, roteador, túnel de anéis, rack de servidor, banco de dados, chip com rede de neurônios.
- Pontes prontas para usar: Redes (TLS, pacotes, TCP), Python (FastAPI, bibliotecas de IA), Estrutura de Dados (busca por vizinhos próximos), Organização de Computadores (o chip).

### Planeta do livro, portal 1: o que é IA? (em teste)

- O que foi ensinado: as quatro abordagens da IA, o teste de Turing, ciência cognitiva, lógica, agente racional, as oito áreas de fundamentos, a história da IA até cerca de 2009, explosão combinatória.
- O jogador é: uma pergunta, que vira um agente com peças das oito áreas.
- Interação: levar frases às salas certas, sentir a explosão combinatória e responder a um quiz.
- "Lembra?": o sete da rede neural e o chip do chatbot voltam iguais.
- Ativos reutilizáveis: o agente com 8 peças, as quatro salas, o trilho do entusiasmo, a árvore de combinações.

### Planeta do livro, portal 2: agentes inteligentes (em teste)

- O que foi ensinado: agente, função e programa do agente, medida de desempenho, burlar a especificação, racionalidade, autonomia, PEAS, propriedades dos ambientes, os quatro tipos de agente, agentes com aprendizagem e as três representações.
- O jogador é: a percepção de uma luz de freio, que vira regra e sai como o comando "frear".
- Interação: preencher a tabela do aspirador, classificar o ambiente do táxi e responder a um quiz.
- "Lembra?": o agente do portal 1 e a rede neural.
- Ativos reutilizáveis: aspirador de dois quadrados, táxi, máquina que ganha peças, torre da tabela.
- Sementes plantadas: encontrar sequências de ações é o assunto dos portais de busca.

### Planeta do livro, portal 4: além da busca clássica (em teste)

- O que foi ensinado: busca local, paisagem de estados, subida de encosta, máximo local e global, cordilheira, platô, reinício aleatório, recozimento simulado (têmpera simulada no livro), busca em feixe, algoritmo genético, descida do gradiente em valores contínuos, pontos de sela, ações não determinísticas, plano de contingência, árvore E-OU, plano com laço, estado de crença, busca sem sensores, busca on-line, razão competitiva, ações sem volta e LRTA*.
- O jogador é: um estado que perde as certezas, uma por vez, e termina como a solução de um mundo incerto.
- Interação: subir na névoa, controlar a temperatura, montar um plano com "e se", explorar um labirinto que só se desenha ao andar, duas perguntas de previsão, um quiz e uma revisão.
- "Lembra?": o vale da rede neural, o aspirador do portal 2 e a A* do portal 3.
- Ativos reutilizáveis: montanha em colunas, terreno com temperatura, editor de planos, oito fantasmas, labirinto oculto, robô em Marte.
- Sementes plantadas: "e se houver alguém tentando fazer você perder?" abre o portal 5.

### Planeta IA, tema: RAG, a prova com consulta (em teste)

- O que foi ensinado: alucinação, prova com consulta, recuperar, aumentar e gerar, corte em trechos (tamanho certo), embeddings e o mapa do significado, banco vetorial, indexar antes da pergunta, busca pelo mais próximo (similaridade de cosseno), prompt com instruções, trechos e pergunta, "dizer que não sabe", "Lost in the Middle", citação da fonte, atualizar o conhecimento trocando os documentos, origem (DrQA 2017, REALM fevereiro de 2020, RAG de Lewis e colegas em maio de 2020, com DPR e BART), o teste dos 82 líderes, busca híbrida e reordenação.
- O jogador é: o trecho do manual que diz o prazo de troca, que vira vetor, é achado pela pergunta e termina como a fonte citada.
- Interação: escolher o tamanho do corte, marcar os 3 trechos mais próximos no mapa real, trocar o trecho de 30 por 60 dias, testar perguntas com notas calculadas ao vivo, uma previsão, um quiz e uma revisão.
- "Lembra?": a pergunta, o banco vetorial e o prompt do chatbot voltam iguais. A revisão liga aos pesos e ao vale do erro da rede neural.
- Ativos reutilizáveis: manual da loja inventado com 8 trechos e vetores reais (`ia-rag.vetores.json`, modelo paraphrase-multilingual-mpnet-base-v2), mapa do significado em 2D, estante de vetores, linha do tempo do RAG.

### Planeta do livro, 4ª edição, portal 2: o que é um agente, e em que mundo ele vive? (em teste)

- O que foi ensinado: agente, sensores e atuadores, sequência de percepções, função e programa do agente (a tabela que não cabe no universo), medida de desempenho e racionalidade, o risco de otimizar o objetivo errado quando a medida é difícil de escrever, ambiente de tarefa (PEAS), as sete dimensões dos ambientes (com conhecido ou desconhecido), os quatro tipos de agente, o agente que aprende (elemento de desempenho, crítico, elemento de aprendizado e gerador de problemas) e as representações atômica, fatorada e estruturada.
- O jogador é: um robô cortador de grama (também táxi robô).
- Interação:
  - escrever a medida de desempenho do cortador ligando regras, e ver o robô escolher o plano ao pé da letra (o bônus por terminar logo estraga tudo);
  - andar num labirinto com neblina e ligar o modelo do mundo para o robô lembrar o que viu;
  - escolher rotas para dois passageiros com utilidades diferentes (média contra chance de perder o voo);
  - três previsões, um quiz e uma revisão.
- "Lembra?": o rei Midas e o robô que pergunta (portal 1 da 4ª edição), a busca do portal 3 da 3ª edição.
- Feito a partir das fotos do resumo e do sumário.
- Ativos reutilizáveis: robô cortador com rodas, canteiro de flores, casa com lua, labirinto com neblina, três estradas até o aeroporto.
- Sementes plantadas: "e quando chegar ao objetivo exige pensar muitos passos à frente?" abre o portal 3 da 4ª edição.

### Planeta do livro, 4ª edição, portal 1: e se a máquina fizer exatamente o que pedimos? (em teste)

- O que foi ensinado: as quatro abordagens organizadas por duas perguntas, o modelo padrão (e seus nomes no controle, na estatística e na economia), a racionalidade limitada, o rei Midas e o alinhamento de valores (com a nota do livro sobre os botões de desfazer e pausar), a máquina de xadrez que leva o objetivo a sério demais, máquinas benéficas que não sabem ao certo o que queremos, o botão de desligar, os oito fundamentos, os ciclos de euforia e inverno, a virada da lógica para a probabilidade e das regras para os dados, o que mudou depois de 2020 (ChatGPT, os Nobel de 2024), riscos e benefícios e a lei europeia de IA.
- O jogador é: um robô recém-ligado (também moeda de ouro e ficha da linha do tempo).
- Interação: escolher quanto pensar antes de uma entrega, arrumar uma sala agindo quando tem certeza e perguntando quando tem dúvida, montar a linha do tempo da IA com os anos escondidos, três previsões, um quiz e uma revisão.
- "Lembra?": as quatro salas do portal 1 da 3ª edição, a utilidade esperada do portal 13 da 3ª edição, a lógica e a probabilidade dos portais 7 e 13 da 3ª edição, o chatbot do planeta da IA.
- Feito a partir das fotos do resumo e do sumário (o Guilherme não fotografou as páginas do capítulo).
- Ativos reutilizáveis: robô com olho de luz, gráfico de barras de tempo pensando e tempo de estrada, sala com lixeira e mesa, fichas da linha do tempo, tabuleiro de xadrez, botão de desligar.
- Sementes plantadas: "o que é um agente, e em que tipo de mundo ele vive?" abre o portal 2 da 4ª edição. O livro promete, e o portal repete, que os capítulos 16, 18 e 22 mostram o botão de desligar, os jogos de assistência e o aprendizado das preferências humanas.

### Planeta do livro, portal 19: conhecimento em aprendizagem (em teste)

- O que foi ensinado: hipótese como frase lógica, falso positivo e falso negativo, generalizar e especializar, melhor hipótese corrente, espaço de versões e os seus dois limites, ruído, aprendizagem baseada em explicação, custo de guardar regras, determinações e atributos relevantes, relações contra atributos, programação em lógica indutiva, FOIL, resolução inversa, predicados inventados, PROGOL, o robô Adam e o que mudou (AlphaFold, GPT-3).
- O jogador é: uma hipótese, uma moldura elástica que é esticada, cortada e testada.
- Interação: esticar e cortar um retângulo conforme os exemplos chegam, perguntar casas até sobrar uma hipótese, ligar o menor grupo de colunas (com uma coincidência que a sétima amostra desfaz), construir a regra do avô vendo 400 pares, duas previsões, um quiz e uma revisão.
- "Lembra?": o restaurante e a superadaptação do portal 18, a resolução do portal 7 e a lógica do portal 8.
- Ativos reutilizáveis: quadro com retângulo elástico, mapa de votos das hipóteses, tabela com colunas que ligam e desligam, família inventada de 20 pessoas, braço de robô, hélice.
- Correção do livro: a tabela de condutância tem duas determinações mínimas, e não uma.
- Sementes plantadas: "e se os dados tiverem ruído, e nenhuma hipótese for certeza?" abre o portal 20.

### Planeta do livro, portal 18: aprendendo a partir de exemplos (em teste)

- O que foi ensinado: por que aprender; aprendizagem supervisionada, não supervisionada e por reforço; hipótese, generalização, classificação e regressão; navalha de Ockham; o restaurante e as árvores de decisão; 2^1024 funções; entropia e ganho de informação (Clientes, 0,541 bit); superadaptação e poda; seleção de modelo e validação cruzada; espiar o teste; perda; regressão linear (casas em Berkeley), descida pelo gradiente, perceptron e regressão logística; o OU exclusivo e as camadas escondidas; retropropagação; vizinhos mais próximos e a maldição da dimensionalidade; vetores de suporte e o truque do kernel; comitês e reforço (boosting); os dígitos do NIST; mais dados contra algoritmo melhor (Banko e Brill); e o que mudou (ImageNet 2012, Prêmio Turing de 2018, modelos de linguagem).
- O jogador é: um exemplo de treino.
- Interação:
  - escolher a pergunta da raiz e do ramo Cheio pelo ganho de informação;
  - escolher o grau do polinômio pelo erro na validação (grau 1, contra o grau 6 que decora);
  - girar e mover a linha do perceptron, que separa o E mas não o OU exclusivo;
  - três previsões, um quiz e uma revisão.
- "Lembra?": a subida de encosta do portal 4, a iteração de valor do portal 17, o tema da rede neural do planeta da IA, a linha do tempo do planeta da 4ª edição.
- Ativos reutilizáveis: fichas das 12 noites, divisão por atributo, gráfico de polinômios com treino e validação, quatro pontos de dois bits com a linha do perceptron, rede de três camadas, barras dos dígitos.
- Sementes plantadas: "e se o agente já souber alguma coisa antes de aprender?" abre o portal 19.

### Planeta do livro, portal 17: tomada de decisões complexas (em teste)

- O que foi ensinado: problemas de decisão sequencial e o mundo 4 × 3 (escorregões de 80%, 10% e 10%; o plano fixo chega ao +1 em 33%), política e processo de decisão de Markov, risco contra recompensa (a volta longa em (3,1)), como o custo de viver muda a política, recompensas descontadas (desconto como juros), a equação de Bellman e as utilidades do livro (0,705 a 0,918), iteração de valor (a política fica ótima antes das utilidades), iteração de política, POMDPs e estados de crença, agente com rede de decisão dinâmica, teoria dos jogos (par ou ímpar e a estratégia mista de 7/12), dilema do prisioneiro, equilíbrio de Nash, jogo repetido e olho por olho, leilões (inglês e Vickrey), projeto de mecanismos (Alemanha 1999, tragédia dos bens comuns, VCG) e o que mudou (Libratus, Pluribus, Nobel de 2020).
- O jogador é: um robô no mundo 4 × 3 (também moeda e Alice).
- Interação:
  - mudar o custo de viver e ver a política mudar ao vivo (pular no −1, pegar o atalho, nunca sair);
  - rodar a iteração de valor rodada a rodada e parar quando as setas estiverem certas (rodada 12);
  - seis rodadas do dilema do prisioneiro contra o olho por olho, com no máximo 6 anos;
  - três previsões, um quiz e uma revisão.
- "Lembra?": a busca do portal 3, o expectiminimax do portal 5, o guarda e a filtragem do portal 15, as redes de decisão e a utilidade esperada do portal 16.
- Ativos reutilizáveis: tabuleiro 4 × 3 com setas e utilidades, árvore de decisões e chances, matriz do dilema do prisioneiro, barras de lances.
- Sementes plantadas: "e se o agente precisar aprender com exemplos?" abre o portal 18. Os processos de decisão de Markov voltam no capítulo 21 (aprendizado por reforço), como o livro promete.

### Planeta do livro, portal 16: tomada de decisões simples (em teste)

- O que foi ensinado: crer, querer e decidir; utilidade esperada e o princípio da utilidade máxima esperada; loterias e as seis restrições das preferências; a bomba de dinheiro (transitividade); von Neumann e Morgenstern; medir a utilidade com a loteria-padrão; micromorte e QALY; a utilidade do dinheiro (programa de TV, Bernoulli, aversão ao risco, equivalente de certeza e prêmio de seguro); a maldição do otimizador; paradoxos de Allais e Ellsberg, enquadramento e ancoragem; atributos múltiplos e dominância (estrita e estocástica); redes de decisão; valor da informação (a sondagem do petróleo); sistemas especialistas de decisão e análise de sensibilidade; e o que mudou (Kahneman, Thaler, QALY no NICE).
- O jogador é: uma decisão, como uma balança (também bilhete de loteria e moeda).
- Interação:
  - fazer um agente com preferências em círculo pagar três centavos;
  - o paradoxo de Allais, em que o jogo confere se existe uma utilidade para as duas escolhas;
  - descartar os locais de aeroporto dominados;
  - três previsões, um quiz e uma revisão.
- "Lembra?": o voo do portal 13, as redes bayesianas do portal 14, o guarda do portal 15.
- Ativos reutilizáveis: balança, bilhete, círculo de preferências, curva côncava do dinheiro, barras da maldição do otimizador, gráfico de dominância, rede de decisão com retângulo, elipses e losango, blocos de petróleo.
- Sementes plantadas: "e quando a decisão de hoje muda as decisões de amanhã?" abre o portal 17.

### Planeta do livro, portal 15: raciocínio probabilístico temporal (em teste)

- O que foi ensinado: estado escondido e evidência ao longo do tempo (o guarda no bunker e o guarda-chuva), modelos de transição e de sensor, suposição de Markov e processo estacionário, filtragem (0,818 e 0,883), previsão que converge para 0,5, suavização (0,818 → 0,883), Viterbi (chuva, chuva, sem chuva, chuva, chuva), modelos ocultos de Markov e a localização do robô, filtro de Kalman (média ponderada, 2,08) e o pássaro diante da árvore, redes bayesianas dinâmicas (160 contra um trilhão), falhas de sensor (transiente e persistente), filtragem de partículas, associação de dados e o que mudou (GPS, fala, robôs).
- O jogador é: a chuva lá fora (também o guarda, um pássaro e um robô).
- Interação:
  - dar palpites de chance de chuva em cinco manhãs e comparar com a filtragem;
  - montar a sequência mais provável dia a dia (Viterbi);
  - andar num corredor com portas e ver a nuvem de partículas encontrar o robô;
  - três previsões, um quiz e uma revisão.
- "Lembra?": as redes bayesianas e o sorteio de mundos do portal 14.
- Ativos reutilizáveis: guarda-chuva aberto e fechado, bunker, treliça de Viterbi, curvas em sino, corredor com portas e colunas de partículas, tela de radar.
- Sementes plantadas: "como decidir o que fazer, pesando o que se ganha e o que se perde?" abre o portal 16.

### Planeta do livro, portal 14: raciocínio probabilístico, redes bayesianas (em teste)

- O que foi ensinado: rede bayesiana (bolhas, setas sem ciclo, uma tabela por bolha), o alarme de Judea Pearl, construção na ordem das causas, compacidade (10 números contra 31; 960 contra mais de 1 bilhão), a ordem ruim (13 e 31), o OU ruidoso e a rede CPCS, a evidência se espalhando (28,4%, 37,4% e 0,3%), explicar pelo outro lado (irrigador e chuva), eliminação de variáveis e variáveis irrelevantes, poliárvores e o caso geral #P-difícil, amostragem de rejeição, Gibbs e cadeias de Markov de Monte Carlo, alternativas (fatores de certeza, lógica difusa, Dempster-Shafer) e o que mudou (Pearl com o Prêmio Turing, o clipe do Office 97, medicina).
- O jogador é: uma bolha numa rede (também gota e dado).
- Interação: montar a rede do alarme escolhendo os pais de cada bolha, ligar pistas e ver a chance de roubo mudar ao vivo, sortear mundos até a estimativa chegar a 0,3, duas previsões, um quiz e uma revisão.
- "Lembra?": o dentista e a tabela do portal 13, os problemas NP e o WalkSAT do portal 7, a têmpera simulada do portal 4.
- Ativos reutilizáveis: rede do alarme com tabelas, rede do irrigador, barra de chance ao vivo, quadro de sorteios, clipe de papel.
- Sementes plantadas: "e se as coisas mudarem com o tempo, e o agente precisar acompanhar?" abre o portal 15.

### Planeta do livro, portal 13: quantificando a incerteza (em teste)

- O que foi ensinado: problema da qualificação, preguiça e ignorância teórica e prática, probabilidade como estado de conhecimento, teoria da decisão (probabilidade mais utilidade, utilidade esperada máxima), mundos com peso, probabilidade condicional, axiomas de Kolmogorov, apostas de de Finetti, tabela conjunta e soma de mundos, normalização, independência, regra de Bayes, taxa de base (meningite e exame), independência condicional, Bayes ingênuo, wumpus com probabilidade e o que mudou (modelos de linguagem calculam chances de palavras).
- O jogador é: um dado ainda rolando (e uma ficha de aposta).
- Interação: montar as apostas que ganham em todos os mundos contra crenças incoerentes, marcar caixas da tabela do dentista para duas perguntas, mexer na parcela de doentes de uma multidão de 400 pessoas até o positivo valer mais que o engano, duas previsões (meningite e wumpus), um quiz e uma revisão.
- "Lembra?": os mundos possíveis e a caverna do portal 7, o chatbot do planeta IA e Tweety do portal 12 (revisão).
- Ativos reutilizáveis: grade dos 36 mundos de dois dados, tabela de 8 caixas, multidão 20 × 20, barras de chance, caverna 4 × 4 com probabilidades.
- Correções do livro: a meningite dá 1 em 714 (a tradução diz 1 em 5.000, de outra edição); a tradução diz que a probabilidade foi preferida dos anos 1970 a meados dos 80, quando o original diz o contrário.
- Sementes plantadas: "e se, em vez de uma tabela gigante, o agente desenhar quem causa o quê?" abre o portal 14.

### Planeta do livro, portal 12: representação de conhecimento (em teste)

- O que foi ensinado: ontologia e ontologia superior (objetos físicos embaixo de eventos generalizados), categorias e herança, taxonomias, disjunção, decomposição exaustiva e partição, parte de (transitiva), grupos e conjuntos, materiais e coisas, propriedades intrínsecas e extrínsecas, cálculo de eventos (fluentes, eventos, processos), relações de intervalo de Allen, objetos que mudam com o tempo (o presidente), lógica modal e mundos possíveis (Lois e o Super-Homem, opacidade referencial), redes semânticas e valor padrão, raciocínio não monotônico (Tweety, diamante de Nixon), sistemas de manutenção da verdade, o agente de compras (ofertas dominadas) e o que mudou (Wikidata, grafo do Google, GraphRAG, Cyc e Lenat).
- O jogador é: um fato em busca do seu lugar, que vira faca, relógio, balão de pensamento e carrinho de compras.
- Interação: descer a árvore de categorias com quatro coisas (um galho errado explica por que não serve), mover e esticar um intervalo até valerem três relações de Allen, ligar e desligar fatos e ver conclusões nascerem e caírem, três previsões, um quiz e uma revisão.
- "Lembra?": o para todo do portal 8, Bucareste do portal 3, as ações instantâneas do portal 10 e o RAG do planeta IA (GraphRAG). A revisão liga ao refinamento hierárquico do portal 11.
- Ativos reutilizáveis: árvore de categorias, discos concêntricos de parte de, manteiga e tamanduá cortados, banheira enchendo, linha do tempo de intervalos, mundos possíveis, rede semântica, painel de fatos e conclusões com motivos.
- Correções do livro: os segundos dados para 2001 e para 1995 estão no horário da Califórnia, não de Greenwich; a tradução põe sabor entre as propriedades extrínsecas.
- Sementes plantadas: "e se o agente não tiver certeza de nada, e precisar raciocinar com chances?" abre o portal 13.

### Planeta do livro, portal 11: planejamento e ação no mundo real (em teste)

- O que foi ensinado: ações com duração, escalonamento de oficina (job-shop), "planejar primeiro, escalonar depois", caminho crítico e folga, recursos reutilizáveis e consumíveis, por que o escalonamento com recursos é NP-difícil (ft10 de 1963, ótimo de 930 provado em 1989), planejamento hierárquico (ações de alto nível, refinamentos, ações simples), descrições do melhor e do pior caso, planos sem sensores e contingentes, replanejamento, monitoramento de ação, de plano e de objetivo, planejamento multiagente (tênis em dupla, convenção, comunicação, reconhecimento de plano), boids de Reynolds (separação, alinhamento e coesão) e o que mudou (SPIKE no Hubble, 1 milhão de robôs da Amazon e o DeepFleet).
- O jogador é: uma tarefa com relógio, que vira ação de alto nível, lata de tinta, jogador de tênis e pássaro do bando.
- Interação: escalonar os dois carros numa linha do tempo até 115 minutos (começar pelo caminho crítico dá 130), refinar a ida ao aeroporto vendo por que cada refinamento errado falha, ligar e desligar as regras do bando, duas previsões, um quiz e uma revisão.
- "Lembra?": o pneu do portal 10, os problemas NP do portal 7 e o ambiente multiagente do portal 2.
- Ativos reutilizáveis: linha do tempo de recursos (Gantt), guincho, estação de rodas, inspetores, cadeira e mesa, quadra de tênis, bando de boids, galpão com robôs.
- Correções do livro: o ft10 tem 10 tarefas por serviço (o livro diz 100); na figura 11.1, as ações de rodas aparecem com nome de motor.
- Sementes plantadas: "e como o agente organiza tudo o que sabe sobre o mundo, em categorias, objetos, eventos e tempo?" abre o portal 12.

### Planeta do livro, portal 10: planejamento clássico (em teste)

- O que foi ensinado: estado como conjunto de fatos e mundo fechado, esquema de ação com precondição e efeito (acrescenta e apaga), PDDL, problema do pneu, carga aérea, busca para a frente (ações demais: ISBN), busca para trás (ações relevantes, com unificação), heurísticas por relaxamento (ignorar precondições: as pistas do quebra-cabeça de oito peças; ignorar o que apaga: FF), grafo de planejamento, mutex, Graphplan, mundo dos blocos e anomalia de Sussman, SATPLAN, restrições, cálculo de situações, ordem parcial, Remote Agent (1999) e o que mudou (Fast Downward, planejador a bordo do Perseverance, modelos de linguagem no PlanBench).
- O jogador é: um plano vazio, que ganha ações até levar o mundo ao objetivo.
- Interação: montar o plano do pneu e só depois executar, mover blocos com um braço na anomalia de Sussman, duas previsões, um quiz e uma revisão.
- "Lembra?": o quebra-cabeça de oito peças do portal 3, o robô em Marte do portal 4, o Prolog e a unificação do portal 9.
- Ativos reutilizáveis: carro com pneus e eixo, braço com três blocos, grafo do bolo em níveis, linha do tempo do plano parcial.
- Correções do livro: a conta de 10^155 estados da carga aérea deveria dar cerca de 10^405; "Fast Downward" foi traduzido como "rápido em diagonal decrescente".
- Sementes plantadas: "e se as ações tiverem duração, gastarem recursos, ou o mundo não sair como previsto?" abre o portal 11.

### Planeta do livro, portal 9: inferência em lógica de primeira ordem (em teste)

- O que foi ensinado: instanciação e proposicionalização, teorema de Herbrand, semidecidibilidade (Turing e Church), unificação e renomear variáveis, verificação de ocorrência, Modus Ponens generalizado, encadeamento para a frente e ponto fixo, sistemas de produção (XCON, rete), o mapa da Austrália como uma regra, encadeamento para trás como busca E-OU, Prolog (listas, mundo fechado, contas sem prova, ordem das regras e laço infinito), programação em lógica com restrições, resolução com unificação, skolemização, o gato Atum, completude da resolução, incompletude de Gödel, provadores no trabalho (Robbins e o EQP) e o que mudou (Vampire em 2025, AlphaProof em 2024).
- O jogador é: uma pergunta que desce pelas regras até os fatos e volta como a resposta "x é West".
- Interação: encaixar sentenças (unificação), provar de trás para a frente fazendo a árvore crescer, duas previsões, um quiz e uma revisão.
- "Lembra?": a árvore E-OU do portal 4, o mapa da Austrália do portal 6 e as cartas de resolução do portal 7.
- Ativos reutilizáveis: árvore de prova do caso West, placas de Prolog, laço sem fim animado, triângulo com restrições.
- Sementes plantadas: "e se o agente precisar decidir o que fazer, montando uma sequência de ações?" abre o portal 10.

### Planeta do livro, portal 8: lógica de primeira ordem (em teste)

- O que foi ensinado: limites da lógica proposicional e da língua natural (contexto, ambiguidade, língua e pensamento), compromissos ontológicos e epistemológicos, objetos, relações e funções, modelos e interpretações, constantes, predicados e funções, termos, quantificadores para todo e existe (e os pares com implica e com e), ordem dos quantificadores, igualdade, semântica de banco de dados, perguntas com variáveis e substituição, axiomas, definições e teoremas, axiomas de Peano, o wumpus em primeira ordem, engenharia de conhecimento e o circuito somador.
- O jogador é: um objeto sem nome, que termina descrito por nomes, relações e regras para todos.
- Interação: a regra "para todo" visitando cada objeto (com implica e com e), sinais passando pelo circuito somador, duas previsões, um quiz e uma revisão.
- "Lembra?": a caverna do portal 7, com as 16 regras de brisa virando uma só.
- Ativos reutilizáveis: modelo de Ricardo e João (pessoas, pernas, coroa), circuito somador com fios que acendem, cadeia de sucessores, família inventada.
- Correções do livro: João reinou até 1216; a conta de 137,5 bilhões de modelos não segue a definição do livro (são mais de 2 trilhões).
- Sementes plantadas: "como o computador prova sozinho, a partir de regras gerais?" abre o portal 9.

### Planeta do livro, portal 7: agentes lógicos (em teste)

- O que foi ensinado: agente baseado em conhecimento, base de conhecimento, informar e perguntar, inferência, mundo de wumpus, sintaxe e semântica, modelos, consequência lógica, verificação de modelos, correção e completude, lógica proposicional, conectivos e tabela-verdade, validade, satisfatibilidade, SAT e NP-completude, prova por contradição, resolução e cláusula vazia, cláusulas de Horn, encadeamento para a frente e para trás, DPLL, cláusula unitária, WALKSAT, limiar de satisfatibilidade, fluentes, problema do quadro, agente híbrido, estado de crença e o que mudou (ternos pitagóricos, limiar provado para k grande, wumpus de 1973).
- O jogador é: uma percepção, que vira sentença, mundo possível e cláusula, e termina como uma conclusão provada.
- Interação: explorar uma caverna entrando só em salas provadas seguras, riscar mundos que contradizem as pistas, combinar cartas de cláusulas até a carta vazia, quatro previsões, um quiz e uma revisão.
- "Lembra?": o Sudoku do portal 6 (casa de um candidato só = cláusula unitária), a árvore E-OU e os fantasmas do portal 4, a A* do portal 3 e os conflitos mínimos do portal 6.
- Ativos reutilizáveis: caverna do wumpus com inferência por modelos, cartões de mundos possíveis, cartas de resolução, grafo de regras de Horn.
- Sementes plantadas: "e se desse para dizer, de uma vez, para toda sala?" abre o portal 8.

### Planeta do livro, portal 6: problemas de satisfação de restrições (em teste)

- O que foi ensinado: estado fatorado, variáveis, domínios e restrições, solução, grafo de restrições, propagação de restrições, restrições unárias, binárias, globais (TodosDiferentes) e de preferência, consistência de arco (AC-3), consistência de caminho, Sudoku como PSR, busca com retrocesso, comutatividade, variável mais restrita, grau, valor menos restritivo, verificação à frente, retorno inteligente, aprendizado de restrições, conflitos mínimos, reparar escalas, estrutura do problema (subproblemas independentes, árvores, conjunto de corte) e o que mudou (solucionadores com aprendizado, OR-Tools, Sudoku de 17 pistas, prova formal das quatro cores).
- O jogador é: uma variável sem valor, que termina com um valor que respeita todas as regras.
- Interação: pintar a Austrália antes da explicação, um Sudoku 4 por 4 em que os candidatos somem ao vivo, conflitos mínimos com as oito rainhas, três previsões, um quiz e uma revisão.
- "Lembra?": as oito rainhas e o tabuleiro do portal 4 voltam iguais, agora como variáveis. A revisão liga os conflitos mínimos à subida de encosta.
- Ativos reutilizáveis: mapa da Austrália com bolinhas de domínio, grafo de restrições, Sudoku 4 por 4 com candidatos, tabuleiro das rainhas com números de conflito.
- Sementes plantadas: "e se as variáveis forem só verdadeiro ou falso, e as regras forem frases?" abre o portal 7.

### Planeta do livro, portal 5: busca competitiva (em teste)

- O que foi ensinado: jogo como problema de busca, MAX e MIN, soma zero, árvore de jogo, estratégia contra um adversário, minimax, poda alfa-beta, ordenação de jogadas, tabela de transposição, função de avaliação, corte da busca, quiescência, efeito de horizonte, tabelas de abertura e de finais, jogos resolvidos, nós de acaso e expectiminimax, escala da avaliação com acaso, observação parcial (Kriegspiel), média sobre clarividência e o que mudou desde o livro (AlphaGo, Pluribus, Cicero, a estratégia contra o KataGo).
- O jogador é: uma posição de jogo, que vira um valor subindo a árvore e sai como a jogada escolhida.
- Interação: a primeira IA que joga contra o jogador (jogo da velha com minimax completo), levar os valores até o topo da árvore, a tesoura da poda alfa-beta, a revanche contra uma IA que enxerga 1 jogada, cinco previsões, um quiz e uma revisão.
- "Lembra?": a árvore E-OU do portal 4 (OU vira MAX, E vira MIN), os oito fantasmas do portal 4, o conjunto explorado do portal 3 e as redes neurais do planeta IA.
- Ativos reutilizáveis: tabuleiro de jogo da velha com IA, árvore de minimax com tesoura, peças de xadrez simples com valor, dados, estradas do ouro e do ônibus.
- Sementes plantadas: "e se o problema for obedecer a muitas regras ao mesmo tempo?" abre o portal 6.

### Planeta do livro, portal 3: busca (em teste)

- O que foi ensinado: formulação de problemas, abstração, árvore de busca, borda, conjunto explorado, critérios de comparação, busca em largura, de custo uniforme, em profundidade, aprofundamento iterativo, bidirecional, heurística, gulosa, A*, admissibilidade, heurísticas relaxadas e aprendidas.
- O jogador é: um nó de busca que vai de Arad a Bucareste e termina como a solução.
- Interação: agir como a A*, resolver um quebra-cabeça de oito peças e responder a um quiz.
- "Lembra?": o táxi e o aspirador do portal 2.
- Ativos reutilizáveis: mapa da Romênia, árvore binária animada, quebra-cabeça de oito peças, cubo mágico.
- Sementes plantadas: "e se o mapa estiver errado?" abre o portal 4.

### Planeta IA, tema: como uma rede neural aprende (em teste)

- O que foi ensinado: pixels como números, neurônios, pesos, camadas, palpite, função de perda, retropropagação, descida do gradiente, taxa de aprendizado, lotes e épocas.
- O jogador é: a imagem de um 7 escrito à mão, que vira números, palpite e erro, e depois atravessa a rede já treinada.
- Interação: levar um peso ao fundo do vale do erro e responder a um quiz.
- "Lembra?": o chip do modelo de linguagem do tema do chatbot volta igual.
- Ativos reutilizáveis: imagem do 7, camada de 784 neurônios, barras de saída, vale do erro.
- Pontes prontas para usar: Algoritmos (descida do gradiente), Organização de Computadores (GPUs fazendo as contas), Python (bibliotecas de IA).

Modelo:

```markdown
### Planeta X: nome da jornada
- O que foi ensinado: ...
- O jogador é: ...
- Ativos reutilizáveis: ...
- Sementes plantadas: "... voltaremos a isso no planeta Y"
```

## Sementes abertas

- Portal 19 do livro: "e se os dados tiverem ruído, e nenhuma hipótese for certeza?" abre o portal 20.
- Portal 17 do livro: os processos de decisão de Markov voltam no capítulo 21 (aprendizado por reforço).
- Portal 2 da 4ª edição: "e quando chegar ao objetivo exige pensar muitos passos à frente?" abre o portal 3 da 4ª edição.
- Portal 1 da 4ª edição: os capítulos 16 (o botão de desligar), 18 (jogos de assistência) e 22 (aprender as preferências humanas) foram prometidos.

Promessas feitas ao jogador e ainda não cumpridas:

*(nenhuma ainda)*
