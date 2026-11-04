# Fontes do tema "Como uma rede neural aprende" (planeta IA)

Conferidas em 04/11/2026.

## Simplificações e exemplos

- O palpite errado (três) e a imagem do sete são exemplos ilustrativos, não saída de uma rede real.
- O roteiro mostra uma rede simples, totalmente ligada, como a usada em livros introdutórios.
- O ajuste é mostrado com uma imagem para ficar visível. Na prática, ele costuma usar a média de um lote, e a estação da repetição diz isso.
- O vale é uma parábola com um único peso, o que a placa avisa. Uma rede real tem muitos pesos e uma superfície bem mais complicada.
- O quiz e o desafio do vale são a primeira experiência com interação, pedida pelo Guilherme.
- A imagem de 28 por 28 pixels segue o conjunto MNIST, mas a jornada não usa dados dele.

## Afirmações e fontes

| Estação | Afirmação | Fonte | Como foi conferida |
|---------|-----------|-------|--------------------|
| Imagem | Imagens de dígitos de 28 por 28 pixels, em tons de cinza | [Nielsen, cap. 1](http://neuralnetworksanddeeplearning.com/chap1.html) | Trecho lido |
| Pesos | O neurônio usa a soma ponderada das entradas | [Nielsen, cap. 1](http://neuralnetworksanddeeplearning.com/chap1.html) | Trecho lido |
| Perda, descida | Taxa de aprendizado e descida do gradiente | [Nielsen, cap. 1](http://neuralnetworksanddeeplearning.com/chap1.html) | Trecho lido |
| Repetição | Treino em pequenos lotes (mini-batches) | [Nielsen, cap. 1](http://neuralnetworksanddeeplearning.com/chap1.html) | Trecho lido: "epoch" e "mini-batch" |
| Retropropagação | Calcula os gradientes em relação aos pesos | [Nielsen, cap. 2](http://neuralnetworksanddeeplearning.com/chap2.html), [Rumelhart, Hinton e Williams, 1986](https://www.nature.com/articles/323533a0) | Nielsen: trecho lido. Nature: só o título |
| Acerto | Modelos de linguagem também são treinados ajustando parâmetros | [Vaswani et al., 2017](https://arxiv.org/abs/1706.03762): uso do otimizador Adam e 65 milhões de parâmetros no modelo base | Trechos lidos |
| Pesos | Pesos começam com valores aleatórios | [Nielsen, cap. 1](http://neuralnetworksanddeeplearning.com/chap1.html): "initialized randomly" | Trecho lido |
| Descida | Imagem de uma bola descendo um vale | [Nielsen, cap. 1](http://neuralnetworksanddeeplearning.com/chap1.html) | Trecho lido |
| Perda | 2,30 é o valor de −ln(0,1), um palpite de 10% na resposta certa. O 0,07 é ilustrativo | Cálculo próprio | Conferido |
