# 06/11/2026: a voz lê as perguntas e as respostas certas

Pedido do Guilherme: "coloque a voz para ler as perguntas e as respostas também quando a pessoa acertar".

## Passo a passo

1. **Gerador novo:** `ferramentas/voz/gerar_perguntas.py`. Para cada jornada, ele grava:
   - `<estação>__pergunta`: a pergunta da previsão, seguida das opções ("Opção 1: ...", ou "Option 1: ..." em inglês);
   - `<estação>__comentario`: o comentário que aparece depois de responder a previsão;
   - `quiz__pergunta`, `quiz__acerto`, `revisao__pergunta` e `revisao__acerto`.

   As frases com setas ("Segure → para continuar") ficam fora da fala, porque só fazem sentido na tela.
2. **Voz:** a mesma das narrações, `pm_alex` em português e `am_michael` em inglês, para as 15 jornadas. Depois, a conversão para MP3, como nas narrações.
3. **Jogo** (`principal.gd`):
   - Quando a pergunta aparece, a voz lê a pergunta e as opções.
   - Ao responder a previsão, a voz lê o comentário.
   - Ao acertar o quiz, a voz lê a resposta e, em seguida, a pergunta da revisão. Ao acertar a revisão, lê a resposta.
   - As falas tocam em fila, no mesmo canal da narração. Mudar de estação limpa a fila.
   - Com o som desligado (M), nada toca. Fala sem gravação é pulada.
   - Em inglês, usa a gravação em inglês e, se faltar, a de português.
   - A resposta errada não é lida em voz alta, só aparece escrita, como o pedido diz "quando a pessoa acertar".
4. **Teste:** no portal 13, o teste confere a voz da pergunta da previsão, do comentário, da pergunta do quiz e da resposta certa. O estado do jogo ganhou o campo `fala`, com o arquivo que a voz está tocando.

## Resultado

Teste completo: resultado no fim deste diário.

- **Teste 23:** 462 ok e 0 falhas, com as quatro conferências novas da voz. Gravadas 154 falas de perguntas e respostas (77 em cada idioma).
- Depois do teste, a placa das apostas do portal 13 ganhou mais altura, porque ainda cortava a última linha. Só mudou o tamanho dela.
