# Fontes: portal 16 (capítulo 16, Tomada de decisões simples)

Livro: Russell e Norvig, *Inteligência Artificial*, 3ª edição em português, capítulo 16 (páginas 711 a 749). O capítulo foi lido inteiro a partir do texto extraído do PDF (`referencias/livro-ia/cap16.txt`, fora do Git). A narração usa palavras próprias.

## Afirmações e fontes

| Afirmação no portal | Fonte |
|---|---|
| Probabilidade (no que crer) + utilidade (o que querer) = decisão (o que fazer) | Resumo do capítulo, 1º ponto |
| Utilidade esperada e o princípio da utilidade máxima esperada; calcular as chances e as utilidades exige percepção, aprendizagem e inferência | Seção 16.1 |
| "Massa ou frango": cada ação é uma loteria; as seis restrições (ordenabilidade, transitividade, continuidade, substitutibilidade, monotonicidade, decomponibilidade) | Seção 16.2.1 |
| Bomba de dinheiro: preferências A > B > C > A tiram um centavo por troca | Seção 16.2.1 e figura 16.1(a). Os itens (bicicleta, patinete, skate) são do jogo |
| von Neumann e Morgenstern (1944): os axiomas garantem uma função utilidade e a regra da utilidade esperada; a escala é livre (transformação afim) | Seção 16.2.2 |
| Medir a utilidade com a loteria-padrão (melhor = 1, pior = 0) | Seção 16.3.1 |
| Micromorte; 370 km de carro ≈ 1 micromorte; cerca de 50 dólares por micromorte (preços de 2009); QALY; pacientes renais indiferentes entre 2 anos de diálise e 1 ano de saúde | Seção 16.3.1 |
| Programa de TV: 1 milhão contra cara ou coroa de 2,5 milhões; VME de 1,25 milhão; utilidades 5, 8 e 9 dão 7 contra 8 | Seção 16.3.2 |
| Bernoulli (1738): utilidade do dinheiro próxima do logaritmo | Seção 16.3.2 e notas bibliográficas |
| Equivalente de certeza de cerca de 400 dólares para uma aposta de 1.000 com 50%; prêmio de seguro | Seção 16.3.2 |
| Maldição do otimizador: decepção média de 0,85 desvio-padrão com k = 3 e cerca de 2 com k = 30; 9 de 10 contra 800 de 1.000 | Seção 16.3.3 e figura 16.3. Conferido por simulação em Python: 0,85, 1,53 e 2,04 para k = 3, 10 e 30 |
| Paradoxo de Allais (1953): A (80% de 4.000), B (3.000 certo), C (20% de 4.000), D (25% de 3.000); a maioria escolhe B e C; nenhuma utilidade explica as duas; efeito certeza (Kahneman e Tversky, 1979) | Seção 16.3.4 |
| Paradoxo de Ellsberg (aversão à ambiguidade); enquadramento (90% de sobrevivência é escolhido cerca de duas vezes mais que 10% de mortalidade); ancoragem (vinho de 200 e de 55); psicologia evolucionária e frequências | Seção 16.3.4 |
| Aeroporto: custo, ruído e segurança; dominância estrita e estocástica | Seções 16.4 e 16.4.1 |
| Redes de decisão: nós de acaso (elipses), de decisão (retângulos) e de utilidade (losangos); também chamadas de diagramas de influência; o algoritmo testa cada valor da decisão | Seção 16.5 e figura 16.6 |
| Petróleo: n blocos, um com petróleo de valor C, preço C/n; a sondagem do bloco 3 vale C/n | Seção 16.6.1. Conferido em Python com n = 10 |
| A informação só vale se puder mudar o plano; o valor esperado da informação nunca é negativo | Seções 16.6.2 e 16.6.3 |
| Sistemas especialistas: probabilidade contra importância (câncer de pulmão em 3º lugar); estreitamento da aorta em crianças (Lucas, 1996); análise de sensibilidade | Seção 16.7 |

## Conferido com os dias de hoje (06/11/2026)

- **Daniel Kahneman:** Nobel de Economia de 2002, por integrar a psicologia à ciência econômica, em especial no julgamento e na decisão sob incerteza (nobelprize.org). A teoria do prospecto é de Kahneman e Tversky (1979).
- **Richard Thaler:** Nobel de Economia de 2017, pelas contribuições à economia comportamental (nobelprize.org). É coautor, com Cass Sunstein, de *Nudge* (2008).
- **NICE (Reino Unido):** avalia tratamentos pelo custo por QALY ganho, com um limite de referência (NICE, *Health technology evaluations: the manual*, 2022). A narração não cita valores, porque o limite em libras foi revisto recentemente.

## Exemplos feitos para o jogo

- **Utilidade esperada:** a ação com 70%, 20% e 10% de chance e utilidades 10, 4 e 0 (7,8) é só ilustração, marcada como "números de exemplo".
- **Régua de utilidade:** o prêmio com utilidade 0,7 também é ilustração.
- **Locais do aeroporto:** os seis locais, custos e números de vizinhos são inventados. Os locais são S1 (3,0 bi; 40 mil), S2 (3,5; 20), S3 (4,2; 50), S4 (4,5; 15), S5 (3,6; 45) e S6 (5,0; 25). S3, S5 e S6 são dominados; S1, S2 e S4 formam a fronteira. Conferido em Python.
- **O carro usado** (exercício 16.17, que não entrou no jogo): conferi que, mesmo com o teste reprovando, comprar ainda compensa (92,5 contra 0). Por isso, ali o teste não vale nada. Pode servir para um portal futuro.
