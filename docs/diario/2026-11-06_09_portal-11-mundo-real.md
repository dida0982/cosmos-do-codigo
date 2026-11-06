# 06/11/2026: portal 11 do livro, planejamento e ação no mundo real

O Guilherme saiu do computador e pediu para continuar o projeto sem pedir permissão, sempre pelo caminho recomendado e só com ferramentas gratuitas. Com a fila de pedidos vazia, segui para o próximo portal do livro.

## Passo a passo

1. **Leitura:** capítulo 11 inteiro (PDF, páginas 476 a 515), lido antes nesta sessão. Anotações em `notas_cap11.md`, no rascunho.
2. **Conferência com hoje** (fontes em `livro-ia-11-mundo-real.fontes.md`):
   - O ft10 tem 10 serviços com 10 tarefas cada. O livro diz 100 tarefas por serviço, o que está errado. O ótimo de 930 foi provado por Carlier e Pinson (1989), e hoje programas gratuitos o resolvem em segundos.
   - O SPIKE ainda é usado no Hubble, segundo o STScI.
   - Amazon: em julho de 2025, o robô de número um milhão e o DeepFleet, com 10% a menos de tempo de viagem. Esse número é estimativa da própria empresa e aparece marcado assim.
   - Boids: Reynolds, SIGGRAPH 1987. Uma versão do modelo animou os morcegos de *Batman, o retorno*.
3. **Simulação do escalonamento** (`sim_cap11.py`): testei as ordens possíveis das 6 tarefas, cada uma entrando o mais cedo possível. Os tempos totais possíveis são 115, 130 e 145 minutos. Começar pelo motor de 60 (o caminho crítico) dá 130. O ótimo é 115, como no livro.
4. **Roteiro:** `livro-ia-11-mundo-real.json`, com 15 estações, 3 desafios, 2 previsões, quiz e revisão. Quiz e revisão já trazem `por_que` em cada opção errada, e as respostas certas ficam nas posições 2 e 3.
5. **Pronúncia:** Fisher, Thompson, Carlier, Pinson, SPIKE, DeepFleet, Craig, Reynolds, Batman e NP.
6. **Voz em português:** 15 narrações com o `pm_alex`.
7. **Mundo:** `godot/planetas/livro/mundo_mundo_real.gd`, registrado em `MUNDOS` e ligado ao portal `cap11`.
8. **Inglês:** jornada traduzida (`jornadas/en/`), 180 textos da cena em `ferramentas/idioma/en/livro_11.json` e voz em inglês (`am_michael`).
9. **Teste:** `_jogar_portal_11` joga o portal inteiro. Ele erra de propósito em cada desafio e confere que o jogo explica o erro.

## As mecânicas novas

Cada portal precisa de uma interação nova (regra guardada na memória). O portal 11 trouxe três:

1. **Linha do tempo (Gantt):** o jogador escolhe a ordem das tarefas, e cada uma entra na faixa do seu recurso (guincho, estação de rodas, dois inspetores) o mais cedo possível. Backspace desfaz e R recomeça. Se passar de 115, o jogo explica por quê:
   - Com o motor de 60 primeiro: "O motor de 60 segurou o guincho, e o carro 1 ficou parado esperando."
   - Com as rodas fora de ordem: "As rodas do carro 1 ficaram prontas aos 30 minutos, mas esperaram na fila atrás das do carro 2."
   - Depois de duas tentativas, aparece uma dica.
2. **Refinamento hierárquico:** a ida de casa ao aeroporto (exemplo inventado, marcado na tela e na narração). Em cada ação de alto nível, um refinamento errado mostra a precondição que falta: carro na oficina, táxi caro demais, sem bicicleta, passagem não paga.
3. **Bando de boids:** 36 pássaros simulados ao vivo. As teclas 1, 2 e 3 ligam e desligam separação, alinhamento e coesão. Cada regra desligada mostra o que acontece, por exemplo "sem separação, os pássaros se amontoam". O desafio pede para desligar cada regra uma vez e terminar com o bando formado: alinhamento acima de 85% por 2 segundos.

Também há animações: a pintura que não cobre e é refeita (monitoramento) e os dois tenistas que batem e depois se dividem ("Minha!").

## Resultado

Teste completo: resultado no fim deste diário.

- **Teste 17:** 400 ok e 0 falhas. Mas as capturas mostraram letras pequenas nas placas estreitas, rótulos das barras curtas sobrepostos, o rótulo "meta: 115" escondido atrás da dica e cartas sobrepostas em "Por que escalonar é difícil".
- **Correções:**
  - Neste mundo, `_placa` aumenta a letra das placas estreitas na proporção 26/largura, para todas terem o mesmo tamanho de texto na tela.
  - Barras de menos de 30 minutos mostram o código e os minutos em duas linhas (R2, 15), com a legenda "R: rodas · I: inspeção".
  - "meta: 115" desceu para baixo do eixo.
  - As cartas ficaram mais baixas e com textos curtos.
- **Teste 18:** 400 ok e 0 falhas. Capturas conferidas:
  - `w04_130`: começar pelo motor de 60 dá 130 minutos, e o jogo explica por quê;
  - `w04_fim`: 115 minutos;
  - `w07_falha` e `w07_meio`: refinamento;
  - `w12_sem_separacao`, `w12_sem_coesao` e `w12_fim`: bando com 100% de alinhamento.
- Depois do teste 18, as cartas de "Por que escalonar é difícil" ganharam um pouco mais de espaço entre si. Só mudou a posição delas.
