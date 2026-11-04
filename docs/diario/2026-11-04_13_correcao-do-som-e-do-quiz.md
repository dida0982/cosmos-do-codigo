# 04/11/2026: correção do som e do quiz

O Guilherme jogou e encontrou dois erros: "eu apertei m e mutou porem eu apertei m de novo e a vos nao voltou" e "pediu para eu responder uma pergunta na pela e eu fiquei preso la. nao consegui responder nada".

## Erros e causas

| Erro | Causa | Correção |
|------|-------|----------|
| O quiz não aparecia, e o jogador ficava preso | Em `jornada.gd`, o sinal `estacao_mudou` mostrava o quiz, e logo depois `desafio_mudou("")` apagava o painel | A limpeza agora vem antes de `estacao_mudou` |
| A voz não voltava depois do `M` | O `M` parava a narração, e nada a retomava | `alternar_som()`: desligar pausa, e ligar continua de onde parou. Se a estação mudou no meio, toca a voz da estação atual |

## Por que o teste não pegou

- O teste conferia `quiz_pendente`, que é o estado interno, e não o que estava na tela. Ele apertava `1` e `2` mesmo com o painel invisível.
- A captura `r09` do mosaico anterior já mostrava a última estação sem o quiz. **Eu olhei a imagem e não percebi.**
- O teste do `M` só cobria a música, no espaço.

Na revisão de capturas, passo a conferir cada estado esperado, e não só o aspecto geral.

## Passo a passo

1. Corrigi a ordem dos sinais em `godot/nucleo/jornada.gd`.
2. Criei `alternar_som()` e `narracao_pendente` em `godot/nucleo/principal.gd`.
3. As opções do quiz viraram botões clicáveis em `godot/nucleo/hud.gd`, e o teclado numérico também passou a responder.
4. Desci a placa do palpite para o quiz não cobri-la.
5. O teste agora confere o texto do painel na tela, a volta da voz, a voz depois de mudar de estação com o som desligado, o teclado numérico e o clique.
6. Rodei o teste e olhei as capturas da última estação, com o quiz visível antes e depois do erro.
7. Fiz o commit local. Não enviei ao GitHub, porque isso aguarda a autorização do Guilherme.

## Limitações

- O clique é simulado acionando o botão diretamente, não com um mouse de verdade.
- O teste confirma que a voz está tocando no jogo, com um dispositivo de áudio vazio. Não ouvi o som.
