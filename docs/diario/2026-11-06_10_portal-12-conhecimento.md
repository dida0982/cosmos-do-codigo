# 06/11/2026: portal 12 do livro, representação de conhecimento

Segui o livro depois do portal 11, sem pedir aprovação, como o Guilherme autorizou.

## Passo a passo

1. **Leitura:** capítulo 12 inteiro (PDF, páginas 516 a 563), até os exercícios. O texto extraído vem com uma palavra por linha. Juntei as linhas em parágrafos num arquivo do rascunho (`cap12_junto.txt`), fora do Git, só para ler.
2. **Conferência com hoje** (fontes em `livro-ia-12-conhecimento.fontes.md`):
   - Wikidata: cerca de 117 milhões de itens em 2025. A narração diz "mais de 115 milhões".
   - Grafo do Google: 500 bilhões de fatos sobre 5 bilhões de entidades, segundo o próprio Google em 2020.
   - Cyc: Douglas Lenat morreu em agosto de 2023, e a Cycorp continua.
   - GraphRAG: projeto aberto da Microsoft, de 2024. Ele liga este portal ao tema RAG.
3. **Conta conferida em Python:** o livro diz que mede o tempo desde a meia-noite em Greenwich de 1900, mas os segundos que ele dá para 2001 (3187324800) caem às 8h em Greenwich, que é meia-noite na Califórnia. O certo seria 3187296000. O mesmo deslocamento aparece na data de 1995. Registrado como erro do livro.
4. **Erro da tradução:** "peso, sabor" entre as propriedades extrínsecas. Sabor é intrínseca, e o original diz peso, comprimento e forma.
5. **Roteiro:** `livro-ia-12-conhecimento.json`, com 16 estações, 3 desafios, 3 previsões, quiz e revisão, já com `por_que` nas opções erradas e as respostas certas nas posições 2 e 3.
6. **Pronúncia:** Peirce, Lenat, Wikidata, GraphRAG, Tweety, Lois, Lane, Clark, Kent, James, Allen, George, Washington, John, Adams, Cyc, Microsoft, Douglas, notebook, laptop, gigahertz e CD.
7. **Voz** em português (16 narrações) e em inglês.
8. **Mundo:** `godot/planetas/livro/mundo_conhecimento.gd`, registrado em `MUNDOS` e ligado ao portal `cap12`. Usa a mesma regra de letra do portal 11: placa estreita, letra maior.
9. **Inglês:** jornada traduzida e 230 textos da cena em `ferramentas/idioma/en/livro_12.json`.

## As mecânicas novas

1. **Descer a árvore:** quatro coisas (um tamanduá, um pedaço de manteiga, o voo de Shankar e o número 7) descem uma versão simplificada da ontologia superior do livro. A cada galho, a coisa herda uma propriedade, mostrada embaixo. Um galho errado não desce e explica por quê, por exemplo: "Cortado ao meio, um tamanduá não vira dois tamanduás. Então ele é uma coisa, não um material."
2. **Intervalos de Allen:** o intervalo A é fixo. O jogador move e estica o B até valerem Encontram, Durante e Sobrepõe. Conferir antes da hora mostra a comparação que falha, com os números.
3. **Conclusões que caem:** quatro fatos (Pássaro, Pinguim, Quacre, Republicano) ligam e desligam. As conclusões aparecem com o motivo, e as retiradas aparecem em vermelho, como num sistema de manutenção da verdade. Os passos são:
   - concluir que Tweety voa;
   - derrubar a conclusão acrescentando um fato. Desligar o fato não vale, e o jogo explica por quê;
   - ligar Quacre e Republicano e ver que nada se conclui (o diamante de Nixon).

## Resultado

Teste completo: resultado no fim deste diário.

- **Teste 19:** 429 ok e 0 falhas. Nas capturas, apareceram quatro problemas:
  - o nome da coisa encostava no anel da árvore;
  - as relações já feitas mostravam "falso" ao lado;
  - a placa de regras estava grande e cortada;
  - os rótulos da manteiga e do tamanduá se sobrepunham.

  Os quatro foram corrigidos.
- **Teste 20:** 429 ok e 0 falhas, com as correções visíveis nas capturas. A placa de regras ganhou ainda um pouco mais de altura.
- **Teste 21**, já com o portal 13: 455 ok e 0 falhas.
