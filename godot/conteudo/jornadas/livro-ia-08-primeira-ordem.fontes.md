# Fontes do portal 8: Lógica de primeira ordem (planeta do livro)

Conferidas em 05/11/2026.

## Base

Russell e Norvig, *Inteligência Artificial*, 3ª edição brasileira (2013), capítulo 8, páginas 341 a 383. Li o capítulo inteiro: seções 8.1 a 8.5, notas bibliográficas e históricas, exercícios 8.1 a 8.28 e as 11 notas de rodapé. As fórmulas maiores e as figuras não foram analisadas.

A narração é escrita com palavras próprias. O mundo de Ricardo e João é o exemplo do livro, redesenhado. A família, o circuito em 3D e as cenas são desenhos novos.

## Conferência de hoje (05/11/2026)

| Afirmação do livro | Situação | O que foi feito |
|--------------------|----------|-----------------|
| O rei João governou de 1199 até 1215 | **Errada** | João reinou até morrer, em 18 ou 19 de outubro de 1216. Em 1215, ele assinou a Magna Carta ([Britannica](https://www.britannica.com/biography/John-king-of-England)). A narração corrige |
| Há 137.506.194.466 modelos com seis ou menos objetos (dois símbolos de constante e uma relação binária) | **Conta não bate com a definição do livro** | Pela definição do próprio livro, cada constante pode apontar para qualquer objeto: com n objetos, são n² × 2^(n²) modelos. A soma para n de 1 a 6 dá 2.474.741.076.546. O número do livro sai de contar só dois casos para as constantes (no mesmo objeto ou em objetos diferentes): 2 + soma de 2 × 2^(n²) para n de 2 a 6 = 137.506.194.466. A narração dá os dois números |
| Loftus e Palmer (1974): "contato" levou a 51 km/h; "colisão", a 66 km/h | Correta, com tradução imprecisa | Os números correspondem a 31,8 mph (*contacted*) e 40,8 mph (*smashed*). *Smashed* é mais forte que "colisão": a narração usa "se espatifaram" ([resumo do estudo](https://brainscape.com/flashcards/lofts-and-palmer-reconstruction-of-vehic-2287852/packs/4035153); fonte secundária, o artigo é Loftus e Palmer, *Journal of Verbal Learning and Verbal Behavior*, 1974) |
| Mitchell et al. (2008) previram, por imagem do cérebro, a palavra vista, com 77% de acerto | Correta | [ScienceDaily](https://www.sciencedaily.com/releases/2008/05/080529141354.htm). Fica fora da narração |
| A conjectura de Goldbach ainda não foi provada (exercício 8.20) | Continua aberta | A narração diz isso |
| Aplicações práticas da lógica de primeira ordem | Cresceram | A Amazon usa solucionadores de lógica (o sistema Zelkova, com solucionadores SMT) para conferir regras de acesso na nuvem. Na palestra principal do CAV 2022, relatou cerca de um bilhão de consultas por dia ([Amazon Science](https://amazon.science/blog/a-billion-smt-queries-a-day)) |

## Erros de tradução e de símbolos no texto consultado

| No texto | Correto |
|--------|---------|
| "Begriffschrift" | Begriffsschrift |
| "John ≠ Godofredo" | João ≠ Godofredo |
| Axioma 6: "se quaisquer de suas saídas for 1" | entradas |
| "colisão" para *smashed* | "espatifar", "arrebentar" |
| "Entreteanto", "não omposicionalidade", "comoa", "se refe re", "Godofrredo", "signais", "C ircuito", "biconditionais", "Grndchild" | Erros de digitação |
| "A Equação 8.4 na página 306" | Página da edição original, não da brasileira |

## Contas conferidas

Com o script `modelos_cap08.py`, fora do repositório:

| O que foi conferido | Resultado |
|---|---|
| Modelos com até 6 objetos, pela definição do livro | 2.474.741.076.546 |
| O número do livro | 137.506.194.466, que sai de contar só 2 casos para as constantes |
| Semântica de banco de dados com 2 objetos | 2^4 = 16, como no livro |
| Entradas do somador com soma 0 e vai-um 1 | 011, 101 e 110, como no livro |
| Interpretações de 2 constantes com 5 objetos | 5 × 5 = 25, como no livro |

## Como cada interação vai ensinar

| Novidade | Estação | O que é feito | Comportamento |
|---|---|---|---|
| **A regra visita cada objeto** (nova) | `para-todo` | A regra "para todo x, se x é rei, então x é pessoa" passa pelos 5 objetos, e o jogador diz se ela vale em cada um. Depois, a versão errada, com "e" | Resposta errada mostra o motivo e deixa tentar de novo. Passa ao terminar as duas versões |
| **Sinais pelo circuito** (nova) | `circuito` | Somador completo de um bit, com 2 portas OU exclusivo, 2 portas E e 1 porta OU. O jogador troca as entradas e vê os sinais passarem pelas portas | Cada combinação com soma 0 e vai-um 1 fica registrada. Passa ao encontrar as três |
| Pergunta de previsão | `pensamento`, `existe` | O jogador escolhe antes de ver | Nenhuma resposta bloqueia ou é punida |
| Revisão no quiz | `fim` | Liga a regra única de brisa à caverna do portal 7 | Igual ao quiz |

**"Lembra?":** a caverna do portal 7 volta igual na estação `caverna`, e as regras de brisa de cada sala se juntam em uma só. A ponte é do próprio livro (seção 8.3.4).

## Simplificações

- O modelo de Ricardo e João mostra só as relações citadas no texto.
- A família é inventada, com nomes próprios.
- O circuito tem só um bit. O somador de quatro bits do exercício 8.26 fica de fora.

## O que fica de fora

- Linguagem do pensamento em detalhe (Wanner, Boroditsky, Mitchell), além do experimento dos carros.
- Lógica de alta ordem, lógica temporal e lógica difusa (só citadas).
- Conjuntos e listas.
- O processo de engenharia de conhecimento passo a passo.
