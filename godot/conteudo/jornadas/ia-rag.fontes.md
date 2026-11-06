# Fontes do tema RAG (planeta IA)

Conferidas em 06/11/2026.

## Fontes primárias

| Afirmação | Fonte |
|-----------|-------|
| O termo RAG nasceu no artigo "Retrieval-Augmented Generation for Knowledge-Intensive NLP Tasks", enviado ao arXiv em 22/05/2020, de Patrick Lewis e 11 coautores (Facebook AI Research, University College London e New York University), publicado no NeurIPS 2020 | [arXiv 2005.11401](https://arxiv.org/abs/2005.11401) |
| O sistema do artigo usa o DPR como buscador (dois codificadores BERT-base) e o BART-large, com 400 milhões de parâmetros, como gerador | Mesmo artigo, seções 2.2 e 2.3 |
| A Wikipédia de dezembro de 2018 foi cortada em trechos de 100 palavras, somando 21 milhões de documentos | Mesmo artigo, seção 3 |
| Teste dos líderes: 82 líderes mundiais que mudaram entre 2016 e 2018. Com o índice de 2016, acertou 70% dos líderes de 2016; com o de 2018, 68% dos de 2018. Com os índices trocados, 12% e 4% | Mesmo artigo, seção 4.5 |
| O artigo apresenta a troca do índice como forma de atualizar o conhecimento sem treinar de novo | Mesmo artigo, resumo e seção 4.5 |
| Lewis pediu desculpas pela sigla e disse que ninguém tinha tido uma ideia melhor de nome | [NVIDIA, "What Is Retrieval-Augmented Generation"](https://blogs.nvidia.com/blog/what-is-retrieval-augmented-generation/) |
| Em 2017, o DrQA, do Facebook AI Research, respondia perguntas buscando trechos na Wikipédia e lendo esses trechos | [Chen et al., "Reading Wikipedia to Answer Open-Domain Questions", ACL 2017](https://arxiv.org/abs/1704.00051) |
| Em fevereiro de 2020, o Google publicou o REALM, que treina o buscador junto com o modelo de linguagem | [Guu et al., arXiv 2002.08909](https://arxiv.org/abs/2002.08909) |
| Modelos aproveitam melhor a informação no começo e no fim de um contexto longo do que no meio | [Liu et al., "Lost in the Middle", arXiv 2307.03172 (2023), TACL 2024](https://arxiv.org/abs/2307.03172) |
| Sistemas atuais combinam busca por significado com busca por palavras exatas (BM25) e reordenação, o que reduz as falhas de busca | [Anthropic, "Introducing Contextual Retrieval" (2024)](https://www.anthropic.com/news/contextual-retrieval) |

## Exemplos fictícios

- A loja, o manual, os prazos (30 dias e depois 60 dias) e as perguntas são **inventados** para o exemplo. A narração avisa isso na primeira estação.
- As respostas finais da estação `pratica` são escritas por nós, como exemplo do que um modelo diria. A narração avisa isso.

## O que é calculado de verdade

- Os vetores do manual e das perguntas serão calculados **de verdade**, uma vez, por um modelo de embeddings gratuito e multilíngue (proposta: `paraphrase-multilingual-MiniLM-L12-v2`, licença Apache 2.0, pela biblioteca sentence-transformers). Eles ficam guardados em um arquivo JSON da jornada.
- O mapa 2D é uma projeção real desses vetores (análise de componentes principais), com o aviso de que foram achatados.
- Na estação `pratica`, o jogo calcula ao vivo a similaridade de cosseno entre a pergunta e cada trecho e ordena os trechos. Só a frase final da resposta é pré-escrita.

## Como cada interação vai ensinar

| Novidade | Estação | O que é feito | Comportamento |
|---|---|---|---|
| **Tesoura do manual** (nova) | `cortar` | Um controle de tamanho de corte (pequeno, médio, grande) redesenha os trechos do manual ao vivo | Com corte pequeno, "30 dias" fica separado de "trocas" e o aviso mostra isso. Com corte grande, a troca se mistura com entrega e pagamento. Passa no tamanho que deixa a regra inteira e sozinha |
| **Ser o banco vetorial** (nova) | `busca` | No mapa do significado, o jogador marca os 3 trechos mais próximos da pergunta | Um trecho com a palavra "prazo", mas sobre entrega, é a armadilha. Marcar um trecho errado mostra a distância dele. Passa com os 3 certos, e as notas de similaridade aparecem |
| **Trocar a estante** (nova) | `troca` | O jogador troca o trecho de 30 dias pelo de 60 e pergunta de novo | A resposta muda sem treino. Liga ao teste dos líderes do artigo |
| **RAG de verdade** (nova) | `pratica` | O jogador escolhe entre 6 perguntas. O jogo busca ao vivo e mostra os 3 trechos com nota, o prompt e a resposta | Uma pergunta não tem resposta no manual: o sistema diz que não sabe. Passa depois de 3 perguntas, incluindo essa |
| Previsão | `sem-rag` | O que o modelo faz sem o manual | Nenhuma resposta é punida |
| Quiz e revisão | `fim` | A revisão liga ao tema da rede neural (os pesos) | Igual aos outros temas |

**"Lembra?":** a mensagem e a pergunta do chatbot ("qual é o prazo para trocar um produto?"), o banco vetorial e o prompt do chatbot voltam iguais. Os pesos e o vale do erro voltam na revisão, ligando ao tema da rede neural. As cores seguem o cânone: vetor violeta, trecho recuperado ouro, token rosa.

## Simplificações

- O mapa mostra 2 dimensões. Os vetores reais têm 384.
- A busca usa força bruta (compara com todos os trechos). Bancos grandes usam busca aproximada, que só é citada.
- A geração não roda um modelo de linguagem dentro do jogo.

## O que fica de fora

- RAG-Sequence e RAG-Token, e o treino conjunto do buscador.
- Índices aproximados (HNSW), métricas de avaliação, RAG com agentes e grafos.
