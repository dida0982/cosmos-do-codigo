# Fontes: portal 18 (capítulo 18, Aprendendo a partir de exemplos)

Livro: Russell e Norvig, *Inteligência Artificial*, 3ª edição em português, capítulo 18 (páginas 805 a 885). O capítulo foi lido inteiro a partir do texto extraído do PDF (`referencias/livro-ia/cap18.txt`, fora do Git). A narração usa palavras próprias.

## Afirmações e fontes

| Afirmação no portal | Fonte |
|---|---|
| Três motivos para aprender: situações imprevistas, mudanças no tempo, não saber programar (reconhecer rostos) | Introdução do capítulo |
| Aprendizagem supervisionada, não supervisionada e por reforço, com os exemplos do táxi (ônibus, dias de trânsito, gorjeta) | Seção 18.1 |
| Hipótese, generalização, classificação e regressão; navalha de Ockham | Seção 18.2 |
| Restaurante: 10 atributos e 12 exemplos | Seção 18.3 e figura 18.3. A tabela foi conferida coluna por coluna |
| Árvores de decisão representam qualquer função booleana; com 10 atributos há 2^1024, cerca de 10^308, funções | Seção 18.3.2. 1024 × log₁₀ 2 = 308,25 |
| Entropia: moeda honesta 1 bit, moeda 99% cara cerca de 0,08 bit; Shannon e Weaver (1949) | Seção 18.3.4 |
| Ganho de Clientes = 0,541 bit; Tipo = 0 | Seção 18.3.4. Conferido em Python com as 12 noites: Clientes 0,541, Espera 0,208, Faminto 0,196, Preço 0,196, Tipo 0 |
| No ramo Cheio, a segunda pergunta | Figura 18.4(b) (o livro usa Faminto). Pela conta, Faminto, Preço, Reserva, Tipo e Espera empatam em 0,252 bit, e o desafio aceita qualquer um deles |
| Superadaptação com o dado (cor, peso, dedos cruzados); poda χ² | Seção 18.3.5 |
| Validação cruzada com k partes (5 ou 10); espiar o teste; perda (spam com perda 10 contra 1) | Seções 18.4 e 18.4.2 |
| Casas em Berkeley, julho de 2009: y = 0,232x + 246; mínimos quadrados de Gauss; descida pelo gradiente | Seção 18.6.1, figura 18.13 e notas bibliográficas |
| Terremotos contra explosões nucleares (Kebeasy et al., 1998); perceptron; regressão logística usada em medicina, crédito e saúde pública | Seções 18.6.3 e 18.6.4 |
| O perceptron aprende o E (vai-um), mas não o OU exclusivo (soma); revés das redes neurais nos anos 1960; camada escondida | Seções 18.7.2 e 18.7.3 |
| Retropropagação | Seção 18.7.4 |
| k vizinhos mais próximos; maldição da dimensionalidade: com k = 10 e N = 1.000.000, a vizinhança tem metade do lado em 17 dimensões | Seção 18.8.1. Conferido: (10/10⁶)^(1/17) = 0,508 |
| Máquinas de vetores de suporte, margem máxima, truque do kernel | Seção 18.9 |
| Cinco hipóteses com erro de 1 em 10 dão erro do grupo menor que 1 em 100; reforço (*boosting*) e ADABOOST; restaurante de 81% para 93% | Seção 18.10. Conferido: P(3 ou mais errarem) = 0,0086 |
| Dígitos do NIST, 60.000 exemplos: 3 vizinhos 2,4%; rede de uma camada escondida 1,6%; LeNet 0,9%; SVM virtual 0,56% | Seção 18.11.1 |
| Banko e Brill (2001): o pior algoritmo com 10 milhões de palavras supera o melhor com 1 milhão | Seção 18.11.2 e figura 18.37 |

## Conferido com os dias de hoje (07/11/2026)

- **ImageNet 2012:** a rede AlexNet (Krizhevsky, Sutskever e Hinton, NeurIPS 2012) venceu a competição ILSVRC 2012 com grande vantagem.
- **Prêmio Turing de 2018:** Yoshua Bengio, Geoffrey Hinton e Yann LeCun, pelo aprendizado profundo (ACM, anúncio de março de 2019). LeCun criou a LeNet.
- **Modelos de linguagem:** os grandes modelos atuais são treinados com trilhões de tokens. Por exemplo, o Llama 3 da Meta usou mais de 15 trilhões de tokens (Meta, 2024).

## Exemplos feitos para o jogo

- **O polinômio:** 7 pontos de treino e 7 de validação, gerados de uma reta (0,5x + 2) com ruído; semente 13 em numpy. Os coeficientes de cada grau, de 0 a 6, foram calculados com `numpy.polyfit` e gravados no mundo.
  - Erro quadrático médio no treino: 2,96; 1,47; 1,43; 1,36; 0,94; 0,72; 0,00.
  - Erro na validação: 2,21; 0,81; 0,97; 1,02; 2,25; 1,46; 12,77.
  - O menor erro na validação é o do grau 1.
- **A linha do perceptron:** gira de 15 em 15 graus e se move de 0,25 em 0,25. Com 45 graus e deslocamento 0,25, ela separa o E. Nenhuma linha separa o OU exclusivo.
