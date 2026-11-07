# Fontes: portal 15 (capítulo 15, Raciocínio probabilístico temporal)

Livro: Russell e Norvig, *Inteligência Artificial*, 3ª edição em português, capítulo 15 (páginas 660 a 710). O capítulo foi lido inteiro a partir do texto extraído do PDF (`referencias/livro-ia/cap15.txt`, fora do Git). A narração usa palavras próprias.

## Afirmações e fontes

| Afirmação no portal | Fonte |
|---|---|
| Mundo estático (conserto de carro) contra mundo que muda (paciente diabético) | Seção 15.1 |
| Guarda no bunker, diretor com ou sem guarda-chuva; transição 0,7 e 0,3; sensor 0,9 e 0,2 | Seção 15.1.1 e figura 15.2 |
| Suposição de Markov; processo estacionário | Seção 15.1.2 |
| Andrei Markov, 1913, cadeia de primeira ordem sobre as letras de *Eugênio Onêguin*, de Púchkin | Notas bibliográficas do capítulo 15. A narração fala em "vogais e consoantes", que é como Markov fez a contagem (Markov, 1913; Hayes, "First links in the Markov chain", *American Scientist*, 2013) |
| Filtragem, previsão, suavização e explicação mais provável, todas lineares no número de dias | Seção 15.2 e resumo |
| Filtragem: 0,818 no dia 1 e 0,883 no dia 2 | Seção 15.2.1. Os dias 3 a 5 (0,191, 0,731 e 0,867) foram calculados com as mesmas tabelas, em Python e no próprio jogo |
| A previsão converge para 0,5 (distribuição estacionária) | Seção 15.2.1. **Erro da tradução:** o exercício 15.2(b) diz que o ponto fixo é "0,05", mas a conta e o texto da seção 15.2.1 dão 0,5 |
| Suavização: o dia 1 sobe de 0,818 para 0,883 com o guarda-chuva do dia 2 | Seção 15.2.2 |
| Sequência mais provável para [sim, sim, não, sim, sim]: chuva, chuva, sem chuva, chuva, chuva | Seção 15.2.3 e figura 15.5. Conferido testando as 32 sequências em Python |
| Algoritmo de Viterbi (1967) | Seção 15.2.3 e notas bibliográficas |
| Localização com modelo oculto de Markov: 42 casas; erro de 20% por sensor dá 59% de leituras com algum erro; erro de até duas casas depois de 25 observações | Seção 15.3.2 e figura 15.8. 1 − 0,8⁴ = 0,59 |
| Filtro de Kalman: pássaro na mata, radar, Kepler; média ponderada; Kalman (1960) | Seção 15.4 e notas bibliográficas |
| Exemplo numérico: média 0 e σ0 = 1, σx = 2, σz = 1, z1 = 2,5 → nova média 2,08 e variância 0,83 | Figura 15.10. A conta é (5 × 2,5 + 1 × 0) / 6 |
| Filtro de Kalman nas missões Apollo | Notas bibliográficas do capítulo 15 |
| Pássaro indo para o tronco; filtro de Kalman de comutação | Seção 15.4.4 e figura 15.12 |
| Rede bayesiana dinâmica: 20 variáveis booleanas com 3 pais dão 160 números; o MOM tem 2^40, cerca de um trilhão | Seção 15.5 |
| Bateria: 20 leituras 5 e depois 0; o modelo de erro gaussiano acredita que a bateria acabou; modelo de falha transiente com 0,03; modelo de falha persistente com a variável "medidor quebrado" | Seção 15.5.1 e figuras 15.14 e 15.15 |
| Filtragem de partículas: propagar, pesar e reamostrar | Seção 15.5.3 e figura 15.17 |
| Associação de dados: (n!)^T formas, vizinho mais próximo, câmeras da Autoestrada 99 em Sacramento, a cerca de duas milhas (3 km) | Seção 15.6 e figura 15.20. Com 2 aviões e 5 voltas, (2!)^5 = 32 |

## Conferido com os dias de hoje (06/11/2026)

- **Filtro de Kalman:** continua a base da fusão de sensores em navegação (GPS com sensores de movimento em celulares, drones e carros). Fonte: Grewal e Andrews, *Kalman Filtering: Theory and Practice*, 4ª ed., Wiley, 2015.
- **Reconhecimento de fala:** os modelos ocultos de Markov com misturas gaussianas foram o padrão até cerca de 2010. A partir de 2012, redes neurais profundas substituíram partes do sistema (Hinton et al., "Deep Neural Networks for Acoustic Modeling in Speech Recognition", *IEEE Signal Processing Magazine*, 2012) e, depois, os sistemas de ponta a ponta tomaram o lugar. A narração diz "ao longo da década de 2010".
- **Filtragem de partículas na robótica:** a localização de Monte Carlo segue comum (Thrun, Burgard e Fox, *Probabilistic Robotics*, MIT Press, 2005).

## Exemplos feitos para o jogo

- **O corredor das partículas:** 14 casas em volta (a última encosta na primeira), portas nas casas 1, 2, 5 e 9, robô começando na casa 10 e 300 partículas.
  - O sensor do modelo acerta 90% das vezes, e a partícula anda certo 90% das vezes.
  - Em 30 simulações em Python, a nuvem chegou a 80% perto do robô em 5 ou 6 passos.
- **Os motivos de cada manhã** no desafio do guarda são explicações das contas. Com guarda-chuva, a chuva fica 0,9 / 0,2 = 4,5 vezes mais provável que o sol. Sem guarda-chuva, a razão é 0,1 / 0,8, ou seja, 8 vezes menos provável.
