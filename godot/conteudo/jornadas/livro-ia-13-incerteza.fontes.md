# Fontes do portal 13: quantificando a incerteza

## Livro

Russell e Norvig, *Inteligência Artificial*, 3ª edição em português, capítulo 13 (páginas 565 a 598 do PDF). Lido inteiro antes do roteiro. A narração usa palavras próprias.

- 13.1 O táxi e o plano A90, o problema da qualificação, o dentista (preguiça, ignorância teórica e ignorância prática), a probabilidade como estado de conhecimento (0,8, depois 0,4, depois quase zero), a teoria da decisão e a utilidade esperada máxima.
- 13.2 Mundos possíveis com peso, os dois dados (36 mundos, soma 11 = 1/18), probabilidade condicional (pares dado que o primeiro deu 5; cárie 0,2 e cárie dado dor de dente 0,6), os axiomas de Kolmogorov e o argumento das apostas de de Finetti (figura 13.2).
- 13.3 A tabela conjunta de dor de dente, cárie e boticão (figura 13.3), soma de mundos, marginalização e normalização.
- 13.4 Independência: o tempo e os dentes (32 = 8 × 4), as moedas.
- 13.5 Regra de Bayes, a meningite, independência condicional e Bayes ingênuo.
- 13.6 O wumpus com probabilidade: 31% nas pontas e 86% no meio.
- Notas históricas: Pascal e Fermat (1654), Bayes (1763), Kolmogorov (1933) e de Finetti (1931).

## Contas conferidas (Python, no rascunho: `contas_cap13.py`)

- **Meningite:** P(m | s) = 0,7 × (1/50.000) / 0,01 = 0,0014, ou seja, 1 em 714. A tradução diz "um em 5.000", que é o resultado de outra edição do livro, com outros números (0,5 e 1/20). O original da 3ª edição diz "menos de 1 em 700". A narração usa 1 em 714 e avisa da diferença.
- **Wumpus:** com brisa em [1,2] e [2,1] e chance de poço de 0,2 por sala, a enumeração dos mundos da fronteira dá 0,310 para [1,3] e [3,1], e 0,862 para [2,2].
- **Apostas (figura 13.2):** com crenças 0,4 para a, 0,3 para b e 0,8 para a ou b, das 8 combinações de lados só uma ganha nos quatro mundos: apostar em a, em b e em não (a ou b). Os ganhos do apostador ficam em 11, 1, 1 e 1, o contrário dos pagamentos da figura.
- **Tabela do dentista:** a soma dá 1. P(cárie ou dor de dente) = 0,28. P(cárie) = 0,2. P(cárie | dor de dente) = 0,12 / 0,20 = 0,6.
- **Exame (exemplo inventado):** acerta 90% dos doentes e dá falso positivo em 9% dos saudáveis. A chance de estar doente dado o positivo passa de 50% com 10% de doentes (52,6%). Com 9%, fica em 49,7%.
- **Tamanho da tabela:** 2^100 ≈ 1,27 × 10^30, "um 1 seguido de 30 zeros". Uma primeira versão comparava isso com os átomos de planetas e do universo, e estava errada (a Terra tem cerca de 10^50 átomos). Foi corrigida antes de gravar a voz.

## Erros da tradução

- "os métodos probabilísticos para lidar com a incerteza foram os preferidos em IA, desde a década de 1970 até a metade da década de 1980": o original diz que eles saíram de moda (*fell out of favor*) nesse período. A narração conta isso.
- "1 em 5.000" na meningite, como explicado acima.
- "DorDeDent e", "Seção 13.17" (no lugar de 13.4) e "0,81 6– n" (no lugar de 0,8^(16−n)) são falhas de digitação ou de extração.

## Exemplos

- O dentista, os dados, a meningite, as apostas e o wumpus são do livro.
- O exame com 90% de acerto e 9% de falso positivo é inventado, e isso está dito na narração.
