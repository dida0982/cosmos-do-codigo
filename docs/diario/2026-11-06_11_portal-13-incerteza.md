# 06/11/2026: portal 13 do livro, quantificando a incerteza

## Passo a passo

1. **Leitura:** capítulo 13 inteiro (PDF, páginas 565 a 598). Juntei as linhas num arquivo do rascunho (`cap13_junto.txt`), fora do Git.
2. **Contas conferidas em Python** (`contas_cap13.py`, no rascunho):
   - **Meningite:** 0,7 × 1/50.000 ÷ 0,01 = 0,0014, ou seja, 1 em 714. A tradução diz "um em 5.000", que é o resultado de outra edição, com outros números. O original da 3ª edição diz "menos de 1 em 700". A narração usa 1 em 714 e conta a diferença.
   - **Wumpus:** 31% nas pontas e 86% no meio, como no livro.
   - **Apostas de de Finetti:** das 8 combinações de lados, só uma ganha nos quatro mundos (a, b e não a ou b), a mesma da figura 13.2.
   - **Tabela do dentista:** 0,28 e 0,6, como no livro.
   - **Exame inventado** (90% de acerto e 9% de falso positivo): com 10% de doentes, o positivo passa de 50% (52,6%). Com 9%, fica em 49,7%.
3. **Um erro meu, corrigido antes da voz:** o roteiro dizia que uma tabela de 2^100 caixas teria "mais caixas que os átomos de muitos planetas" e "mais que o universo tem átomos". Pela conta, são cerca de 10^30 caixas, menos que os átomos da Terra (cerca de 10^50). Troquei por "um 1 seguido de 30 zeros".
4. **Erro da tradução:** "os métodos probabilísticos foram os preferidos em IA, desde a década de 1970 até a metade da década de 1980". O original diz que eles saíram de moda nesse período. Isso entrou na estação "O que mudou desde o livro".
5. **Roteiro:** `livro-ia-13-incerteza.json`, com 17 estações, 3 desafios, 2 previsões, quiz e revisão, já com `por_que`.
6. **Pronúncia:** Bayes, Kolmogorov, Finetti, Fermat e Thomas.
7. **Voz** em português e em inglês. **Mundo:** `mundo_incerteza.gd`, registrado e ligado ao portal `cap13`. **Inglês:** jornada e 160 textos da cena.
8. **A tecla Espaço** já ouve a narração de novo, então a conferência da tabela ficou no ↑.

## As mecânicas novas

1. **A aposta que não perde:** o jogador aposta contra um agente com crenças incoerentes (0,4, 0,3 e 0,8) e vê o ganho em cada um dos quatro mundos. Fechar uma aposta que perde em algum mundo mostra onde e quanto se perde.
2. **Somar mundos:** marcar as caixas da tabela do dentista para P(cárie ou dor de dente) e depois P(cárie | dor de dente). Na segunda pergunta, os mundos sem dor de dente ficam apagados. Conferir antes da hora diz qual mundo falta ou sobra.
3. **A multidão do exame:** 400 pessoas coloridas por doente ou saudável e por positivo ou negativo. ← e → mudam a parcela de doentes. O desafio é achar a menor parcela em que o positivo passa de 50%. Errar para menos ou para mais explica por quê.

## Resultado

Teste completo: resultado no fim deste diário.

- **Teste 21:** 455 ok e 0 falhas. Capturas conferidas:
  - `y08_ganha`: ganho nos quatro mundos (+11, +1, +1, +1);
  - `y09_condicional`: 0,120 ÷ 0,200 = 0,60;
  - `y12_dez`: 52,6% com 10% de doentes;
  - `y14`: 31%, 86% e 31% na caverna.
- **Ajustes depois do teste 21:**
  - a placa das apostas cortava a última linha (subiu e ganhou letra menor);
  - as caixas marcadas da tabela ficavam claras demais para ler (agora são verde-escuras);
  - a legenda do exame encostava na multidão.
