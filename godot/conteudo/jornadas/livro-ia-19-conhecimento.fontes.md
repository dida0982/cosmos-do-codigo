# Fontes: portal 19 (capítulo 19, Conhecimento em aprendizagem)

Livro: Russell e Norvig, *Inteligência Artificial*, 3ª edição em português, capítulo 19 (páginas 886 a 923 do PDF). O capítulo foi lido inteiro a partir do texto extraído (`referencias/livro-ia/cap19.txt`, fora do Git), com notas e exercícios. A narração usa palavras próprias.

## Afirmações e fontes

| Afirmação no portal | Fonte |
|---|---|
| Hipótese como frase lógica; falso negativo e falso positivo | Seção 19.1.1 |
| Melhor hipótese corrente: generalizar e especializar; John Stuart Mill (1843); custo de rever exemplos e de retroceder | Seção 19.1.2 |
| Espaço de versões; nunca é preciso rever exemplos antigos; limites mais geral e mais específico; analogia com o intervalo de 1 a 2 | Seção 19.1.3 |
| Meta-DENDRAL (Buchanan e Mitchell, 1978), com regras publicadas em periódico de química | Seção 19.1.3 |
| Com ruído, o espaço de versões entra em colapso | Seção 19.1.3 |
| Zog, o lagarto e o espeto; o viajante e Fernando; o estudante de medicina | Seções 19.2.1 e 19.2.2 |
| Aprendizagem baseada em explicação; derivada de X² em 136 passos, 99 sem saída; o agente não aprende um fato novo | Seções 19.2.2 e 19.3 |
| Regras demais podem deixar o programa lento; Minton (1988) | Seção 19.3.2 e notas bibliográficas |
| Determinações; 5 de 16 atributos | Seções 19.4 e 19.4.2 (figura 19.9). 2^16 = 65.536 e 2^5 = 32 |
| Tabela de condutância; achar o menor grupo é NP-completo | Seção 19.4.2 |
| Atributos não aprendem relações; regras legíveis | Seções 19.5 e 19.5.1 |
| FOIL (Quinlan, 1990); 12 pares positivos e 388 negativos em 400 | Seção 19.5.2 |
| Resolução inversa; predicado novo na definição de ancestral; Galileu e a aceleração | Seções 19.5.3 e 19.5.4 |
| PROGOL e a dobra das proteínas (Turcotte et al., 2001, *Journal of Molecular Biology*) | Seção 19.5.4 |

## Conferido com os dias de hoje (27/12/2026)

- **Robô cientista Adam:** King et al., "The Automation of Science", *Science* 324 (2009), páginas 85 a 89. O resumo diz que Adam gerou hipóteses sobre a levedura, testou-as com automação de laboratório, e que as conclusões foram confirmadas por experimentos manuais. <https://research.aber.ac.uk/en/publications/the-automation-of-science/>
- **Programação em lógica indutiva:** segue ativa. Cropper, Dumančić, Evans e Muggleton, "Inductive logic programming at 30", *Machine Learning* 111 (2022). <https://doi.org/10.1007/s10994-021-06089-1>
- **AlphaFold:** Nobel de Química de 2024, metade para David Baker (projeto de proteínas) e metade para Demis Hassabis e John Jumper (previsão da estrutura). <https://www.nobelprize.org/prizes/chemistry/2024/press-release/>
- **GPT-3:** Brown et al., "Language Models are Few-Shot Learners", 2020: tarefas novas a partir de poucos exemplos no texto, sem ajustar os pesos. <https://arxiv.org/abs/2005.14165>
- A frase "o conhecimento prévio agora mora nos pesos da rede" é uma interpretação nossa, para ligar o capítulo ao presente.

## Diferenças em relação ao livro

- **A tabela do cobre tem duas respostas mínimas.** O livro diz que a determinação mínima é material e temperatura, e cita massa, tamanho e temperatura como não mínima. Testamos os 16 grupos de colunas em Python: **tamanho e temperatura** também explica as seis medições, com duas colunas. O jogo mostra isso e traz uma sétima amostra, **inventada** (chumbo, massa 18, tamanho 3, 26 graus, 0,05), que desfaz a coincidência.
- **Predicado traduzido.** Na regra do avô, o texto em português usa "Pai" tanto para pai quanto para "pai ou mãe". A conta de 12 certos só fecha com "pai ou mãe" na segunda condição. O jogo usa os dois nomes.

## Exemplos feitos para o jogo

- **Esticar e cortar:** quadro de 8 por 6 e cinco exemplos inventados.
- **Espaço de versões:** retângulos em um quadro de 6 por 5. São 315, e 108 contêm a primeira casa. Escolhendo sempre a pergunta que mais divide, bastam 6: 108, 54, 27, 12, 6, 3, 1.
- **Família:** 20 pessoas com nomes inventados e a mesma forma da árvore do livro (figura 19.11). A conta é feita no próprio jogo:

| Regra | Certos | Errados |
|---|---|---|
| Vazia | 12 | 388 |
| X é mãe de Z | 0 | 120 |
| X é pai de Y | 0 | 13 |
| X é pai ou mãe de Z | 12 | 228 |
| X é pai de Z | 12 | 108 |
| X é pai de Z, e Z é casado com Y | 0 | 5 |
| X é pai de Z, e Z é mãe de Y | 8 | 0 |
| X é pai de Z, e Z é pai de Y | 4 | 0 |
| X é pai de Z, e Z é pai ou mãe de Y | 12 | 0 |
