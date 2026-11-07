# Plano do planeta do livro de IA

Pedido do Guilherme em 04/11/2026: um planeta para o livro *Inteligência Artificial*, de Russell e Norvig (3ª edição brasileira, 1.324 páginas), com um portal por capítulo, no estilo da viagem de uma mensagem. Ele espera que leve meses, e a prioridade é fazer bem feito.

## Como trabalhar

1. **Um portal por vez**, na ordem do livro, ou na ordem que o Guilherme pedir.
2. **Ler o capítulo inteiro antes de propor o roteiro.** O texto extraído fica em `referencias/livro-ia/capNN.txt`, fora do Git.
3. **As seções do capítulo viram estações.** Elas estão em `referencias/livro-ia/mapa.json`.
4. **O Guilherme aprova o roteiro** antes da voz e do mundo.
5. **Cada portal segue a Bíblia:** o jogador é parte do exemplo, ao menos um desafio e um quiz no fim.
6. **Conferir na fonte original** o que for marcante, porque o livro tem data e pode ter imprecisões.

## Direitos autorais

O livro tem direitos autorais. Por isso:

- O PDF e o texto extraído **nunca entram no Git**.
- A narração usa palavras próprias, sem copiar trechos longos.
- Figuras do livro não entram no jogo. Tudo é redesenhado em 3D.
- Os títulos dos capítulos são usados para orientar e o livro é citado como fonte. Se o jogo for publicado, vale rever esse ponto.

## O livro tem data

Os exemplos vão até por volta de 2009. Modelos como o do chatbot vieram depois. Quando um capítulo estiver defasado, o portal deve dizer isso e fazer a ponte com o planeta IA.

## Edição do livro: decidido

**O Guilherme decidiu usar a edição do PDF, a 3ª, com 27 portais.** A condição é que cada portal seja **conferido com os dias de hoje**:

1. Para cada afirmação marcante do capítulo, verificar se ela continua correta hoje.
2. Se envelheceu, a narração diz o que mudou, com a fonte, e não repete o livro.
3. A seção "Conferência de hoje" nas fontes do portal registra o que foi verificado, a data e o que mudou.
4. A comparação abaixo com a 4ª edição serve de pista do que mudou. Seus 4 capítulos novos não viram portais próprios, mas podem aparecer como notas nos portais vizinhos, se o Guilherme quiser.

O livro físico do Guilherme é da 4ª edição. Comparação dos sumários, com o da 4ª vindo do [site oficial do livro](https://aima.cs.berkeley.edu/contents.html) (edição americana). **Mesmo título não garante mesmo conteúdo:** o texto da 4ª não foi comparado.

| 4ª edição | Capítulo | Na 3ª edição |
|-----------|----------|--------------|
| 1 | Introdução, com a nova seção Riscos e benefícios | 1, sem essa seção |
| 2, 3 | Agentes inteligentes; Busca | 2, 3 |
| 4 | Busca em ambientes complexos | 4, Além da busca clássica |
| 5, 6 | Busca competitiva; Satisfação de restrições | 5, 6 |
| 7, 8, 9 | Agentes lógicos; Lógica de primeira ordem; Inferência | 7, 8, 9 |
| 10 | Representação de conhecimento | 12 |
| 11 | Planejamento automatizado | 10 e 11 |
| 12, 13, 14 | Incerteza; Raciocínio probabilístico; Raciocínio ao longo do tempo | 13, 14, 15 |
| **15** | **Programação probabilística** | **Novo** |
| 16, 17 | Decisões simples; Decisões complexas | 16, 17 |
| **18** | **Decisão com vários agentes** | **Novo** |
| 19, 20 | Aprendendo a partir de exemplos; Modelos probabilísticos | 18, 20 |
| **21** | **Aprendizado profundo** | **Novo** |
| 22 | Aprendizagem por reforço | 21 |
| 23 | Processamento de linguagem natural | 22 |
| **24** | **Aprendizado profundo para linguagem natural** | **Novo**, no lugar do 23 |
| 25, 26 | Visão computacional; Robótica | 24, 25 |
| 27 | Filosofia, ética e segurança da IA | 26, ampliado no título |
| 28 | O futuro da IA | 27 |

O capítulo 19 da 3ª, Conhecimento em aprendizagem, não aparece como capítulo na 4ª.

## Os 27 portais

"O jogador é" é só uma ideia inicial. **Os capítulos 1 a 11 já foram lidos**, e as demais ideias serão revistas ao ler cada capítulo.

| Portal | Capítulo | Parte | Páginas do PDF | O jogador é (ideia inicial) | Situação |
|--------|----------|-------|----------------|-----------------------------|----------|
| 1 | Introdução | I | 23-60 | A pergunta "o que é IA?", que vira um agente | Pronto para jogar |
| 2 | Agentes inteligentes | I | 61-94 | Uma percepção, que entra no agente e vira ação | Pronto para jogar |
| 3 | Resolução de problemas por meio de busca | II | 96-157 | Um nó da árvore de busca | Pronto para jogar |
| 4 | Além da busca clássica | II | 158-202 | Um estado subindo uma encosta | Pronto para jogar |
| 5 | Busca competitiva | II | 203-247 | Uma posição de jogo, que vira um valor subindo a árvore e sai como a jogada escolhida | Pronto para jogar |
| 6 | Problemas de satisfação de restrições | II | 248-282 | Uma variável sem valor, que termina com um valor que respeita todas as regras | Pronto para jogar |
| 7 | Agentes lógicos | III | 284-340 | Uma percepção que vira sentença, mundo possível e cláusula, até uma conclusão provada | Pronto para jogar |
| 8 | Lógica de primeira ordem | III | 341-383 | Um objeto sem nome, que termina descrito por nomes, relações e regras para todos | Pronto para jogar |
| 9 | Inferência em lógica de primeira ordem | III | 384-435 | Uma regra sendo aplicada | Pronto para jogar |
| 10 | Planejamento clássico | III | 436-475 | Uma ação dentro de um plano | Pronto para jogar |
| 11 | Planejamento e ação no mundo real | III | 476-515 | Um plano que encontra imprevistos | Pronto para jogar |
| 12 | Representação de conhecimento | III | 516-563 | Um fato em busca do seu lugar | Pronto para jogar |
| 13 | Quantificando a incerteza | IV | 565-598 | Uma crença com uma probabilidade | Pronto para jogar |
| 14 | Raciocínio probabilístico | IV | 599-659 | Uma evidência em uma rede bayesiana | Pronto para jogar |
| 15 | Raciocínio probabilístico temporal | IV | 660-710 | Um estado oculto ao longo do tempo | Pronto para jogar |
| 16 | Tomada de decisões simples | IV | 711-749 | Uma decisão com utilidade | Pronto para jogar |
| 17 | Tomada de decisões complexas | IV | 750-803 | Um agente em um processo de decisão | Pronto para jogar |
| 18 | Aprendendo a partir de exemplos | V | 805-885 | Um exemplo de treino | Pronto para jogar |
| 19 | Conhecimento em aprendizagem | V | 886-923 | Uma hipótese sendo refinada | A fazer |
| 20 | Aprendizagem de modelos probabilísticos | V | 924-955 | Um dado que atualiza um modelo | A fazer |
| 21 | Aprendizagem por reforço | V | 956-988 | Uma recompensa voltando pelos estados | A fazer |
| 22 | Processamento de linguagem natural | VI | 990-1021 | Uma palavra em um texto | A fazer |
| 23 | Linguagem natural para comunicação | VI | 1022-1065 | Uma frase sendo analisada | A fazer |
| 24 | Percepção | VI | 1066-1113 | Um raio de luz que vira imagem | A fazer |
| 25 | Robótica | VI | 1114-1170 | Um comando virando movimento | A fazer |
| 26 | Fundamentos filosóficos | VII | 1172-1198 | Uma objeção à IA | A fazer |
| 27 | IA, presente e futuro | VII | 1199-1208 | Um agente olhando para o futuro | A fazer |

As páginas de 1209 em diante (apêndices e referências) não têm portal.

## Como refazer a extração

```powershell
uv run --no-project --python 3.11 --with pypdf python ferramentas\livro\extrair_livro.py <livro.pdf> referencias\livro-ia
uv run --no-project --python 3.11 python ferramentas\livro\gerar_planeta.py
```
