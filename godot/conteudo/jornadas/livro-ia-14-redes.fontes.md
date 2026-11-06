# Fontes do portal 14: raciocínio probabilístico (redes bayesianas)

## Livro

Russell e Norvig, *Inteligência Artificial*, 3ª edição em português, capítulo 14 (páginas 599 a 659 do PDF). Lido inteiro antes do roteiro. A narração usa palavras próprias.

- 14.1 Rede bayesiana (bolhas, setas sem ciclo, uma tabela por bolha). O dentista e o alarme de Judea Pearl (Roubo, Terremoto, Alarme, JoãoLiga, MariaLiga).
- 14.2 Semântica, construção na ordem causal, compacidade (30 bolhas com 5 pais: 960 números contra mais de um bilhão), a ordem ruim (13 e 31 números) e a cobertura de Markov.
- 14.3 OU ruidoso (resfriado, gripe e malária; inibições 0,6, 0,2 e 0,1) e a rede CPCS (448 nós, 8.254 números em vez de 133.931.430).
- 14.4 Inferência exata, eliminação de variáveis, variáveis irrelevantes, poliárvores e o caso geral #P-difícil.
- 14.5 Amostragem direta, de rejeição (rede do irrigador), ponderação e Gibbs (cadeias de Markov de Monte Carlo).
- 14.7 Fatores de certeza (MYCIN), Dempster-Shafer (moeda do mágico) e lógica difusa.

## Contas conferidas (Python, no rascunho: `contas_cap14.py`)

Com as tabelas do livro (roubo 0,001; terremoto 0,002; alarme 0,95, 0,94, 0,29 e 0,001; João 0,90 e 0,05; Maria 0,70 e 0,01):

- P(Roubo | João e Maria ligaram) = 0,284, como no livro.
- P(Roubo | alarme) = 0,374. P(Roubo | alarme e terremoto) = 0,0033.
- Irrigador: P(Chuva | irrigador) = 0,3, como no livro. P(Chuva | grama molhada) = 0,708. P(Chuva | grama molhada e irrigador) = 0,32.
- Contagem de números: a ordem causal dá 1 + 1 + 4 + 2 + 2 = 10. A ordem Maria, João, Alarme, Roubo, Terremoto dá 1 + 2 + 4 + 2 + 4 = 13. A ordem ruim do livro dá 31.
- Amostragem de rejeição: com 10.000 mundos sorteados, cerca de 3.000 têm o irrigador ligado, e a estimativa fica perto de 0,3.

## Conferido em fontes de hoje

- **Judea Pearl:** Prêmio Turing de 2011, anunciado em março de 2012, "pelas contribuições fundamentais à inteligência artificial com o desenvolvimento de um cálculo para o raciocínio probabilístico e causal". https://en.wikipedia.org/wiki/Judea_Pearl
- **Clipe do Office 97:** o projeto Lumière, da Microsoft Research, começou em 1993 e usava modelos bayesianos para inferir o que a pessoa queria fazer. Um derivado dele saiu como o Assistente do Office 97. https://arxiv.org/pdf/1301.7385
- **Medicina hoje:** artigos recentes (2022 e 2023) descrevem redes bayesianas muito usadas no apoio ao diagnóstico, por incorporarem o conhecimento médico e expressarem a incerteza. A narração diz só que elas "seguem em uso no diagnóstico médico". https://www.frontiersin.org/journals/artificial-intelligence/articles/10.3389/frai.2022.727486/pdf

## Erros da tradução notados

- "largura de rárvore" (treewidth), "SALTO, V.O. 537" no meio do algoritmo de Gibbs e "Honest (C 1)" sem tradução.
- O capítulo 14 confirma o erro do capítulo 13: aqui a tradução diz certo que "as abordagens probabilísticas perderam a preferência no período entre 1975 e 1988".

## Exemplos

- O alarme, o irrigador, a febre e a lógica difusa são do livro. Os números das tabelas são os da figura 14.2 e da figura 14.12.
