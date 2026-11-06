# 06/11/2026: assistente por texto e voz, tecla R e correções

Pedidos do Guilherme, na ordem:

1. As placas "x" e "y" ao lado do rei, na estação "Quantos irmãos?" do portal 8, estavam pequenas demais para ver.
2. Um chat em um canto da tela para tirar qualquer dúvida sobre o jogo. A pergunta pode ser por texto ou por voz, e a resposta vem em texto. O botão de voz lê a resposta. O melhor é dar para conversar por voz. Tudo só com ferramentas gratuitas.
3. Uma tecla para recomeçar o exercício que a pessoa está fazendo.
4. Com o jogo em português, apareciam textos em inglês ("passage 1", "Cutting the manual", "Options (O)").

## 1. Placas x e y do portal 8

A placa tem sempre 1024 pixels de largura, e a altura é escolhida por quem a cria. As placas "x" e "y" tinham 4 unidades de largura e 140 pixels de altura: viravam faixas de meia unidade de altura, com a letra minúscula. Agora são quadradas (5 de largura, 900 pixels de altura, letra de 560). Procurei placas com o mesmo problema nos outros mundos e não achei nenhuma.

Na mesma passada, a placa "Soma 0 e vai-um 1" do circuito (também no portal 8) cortava a lista de respostas achadas. Ela passou de 380 para 600 pixels de altura.

## 2. O assistente

### As ferramentas (todas gratuitas, rodando no próprio computador)

| Parte | Ferramenta | Licença |
|-------|-----------|---------|
| Responder | Qwen 2.5 7B pelo Ollama (já estava instalado, com o modelo baixado) | Apache 2.0 (modelo) e MIT (Ollama) |
| Buscar no conteúdo do jogo | paraphrase-multilingual-mpnet-base-v2, o mesmo do tema RAG | Apache 2.0 |
| Ouvir | faster-whisper com o modelo Whisper small, no processador | MIT |
| Falar | Kokoro, com as vozes do jogo (pm_alex e am_michael) | Apache 2.0 |

O computador tem uma RTX 2060 de 6 GB. O Qwen 7B ocupa cerca de 5 GB. Com a placa livre, ele responde em uns 3 segundos (28 palavras-pedaço por segundo). Com o teste automático e o jogo abertos ao mesmo tempo, a placa enche e o modelo trava. Por isso, o contexto ficou em 4.096 tokens, para gastar menos memória.

### Como funciona

- `ferramentas/assistente/servidor.py` é um servidor local em `http://127.0.0.1:8765`:
  - `/estado` diz se está pronto.
  - `/perguntar` recebe a pergunta, o idioma, o histórico e onde o jogador está, e devolve a resposta e as fontes.
  - `/ouvir` recebe o áudio do microfone e devolve o texto.
  - `/falar` recebe um texto e devolve o áudio.
- **É um RAG, como o tema do planeta IA.** A base tem as estações de todas as jornadas (narração, desafio, previsão, quiz e revisão), os temas de cada planeta e um manual do jogo escrito para o assistente: `manual_pt.md` e `manual_en.md`, com controles, opções, planetas e siglas. São 232 trechos em português e 230 em inglês. Os vetores ficam em `ferramentas/assistente/cache/`, fora do Git.
- A estação em que o jogador está sempre entra no pedido. Assim, "o que estou vendo aqui?" funciona.
- As instruções do modelo pedem respostas curtas, sem markdown (porque podem ser lidas em voz alta), sem inventar dados, teclas ou temas.
- `ferramentas/assistente/iniciar.bat` liga o servidor. **O jogo o chama sozinho** na primeira vez que o chat é aberto, em uma janela minimizada. Se o Ollama estiver desligado, o servidor o liga.
- No jogo, `godot/nucleo/assistente.gd`:
  - Botão "Assistente (F1)" acima de "Opções (O)". F1 abre e fecha, Esc fecha.
  - Painel à direita, que deixa a cena visível. O alto do painel diz em que pé o assistente está.
  - Campo de texto (Enter envia), botão "🎤 Falar", botão "Conversa por voz" e 🔊 em cada resposta, para ouvir. Clicar de novo no 🔊 para a voz.
  - O microfone grava pelo `AudioEffectCapture` e para sozinho depois de 1,3 segundo de silêncio. Precisou de `audio/driver/enable_input=true` no `project.godot`.
  - **Conversa por voz:** o assistente fala a resposta e volta a ouvir sozinho. Se ninguém falar em 8 segundos, a conversa desliga.
  - Com o chat aberto, as teclas não mexem no jogo e a narração pausa.
  - Funciona nos dois idiomas: pergunta, resposta e voz seguem a opção do menu.
  - No teste automático, o servidor não é ligado.

### Testes do servidor, fora do jogo

1. A primeira tentativa travou por 3 minutos e deu `TimeoutError`. O log do Ollama mostrou que o modelo nem começava. A placa estava com 5,8 de 6 GB ocupados pelo teste 13 e pelo jogo aberto. Depois do teste, a mesma pergunta levou 3 segundos.
2. Perguntas de teste:
   - "Como eu acelero a nave?": Shift, e segurando liga o turbo. Certo, com fonte "Controles da nave".
   - "Como funciona a poda alfa-beta?": certo, com fonte no portal 5.
   - "O que é RAG e de onde ele surgiu?": a origem veio certa (Lewis e colegas, 2020), mas o modelo **inventou a sigla** ("Recover, Augment, Generate"). Corrigi acrescentando ao manual uma seção de siglas, com Retrieval-Augmented Generation e outras usadas no jogo.
3. Voz de ida e volta: o Kokoro falou "Como eu faço para pousar no planeta da inteligência artificial?" (4,3 s de áudio, gerados em 13,9 s na primeira vez, já contando a carga do modelo). O Whisper devolveu a frase exata em 4,3 s.

## 3. Tecla R: recomeçar o exercício

- Dentro de um tema, **R recomeça do zero o exercício da estação atual**. O tema é aberto de novo na mesma estação. Os desafios já feitos nas outras estações continuam valendo, e só o desta estação volta a contar como não feito.
- Na estação sem exercício, R avisa que não há o que recomeçar.
- A torre de blocos do portal 10 já usava R para recomeçar, com a mensagem própria. Para ela, os mundos ganharam `tecla_propria(tecla)`: quem devolve true fica com a tecla.
- A ajuda de baixo ganhou "R recomeçar o exercício", nos dois idiomas.

## 4. Inglês aparecendo no português

- **Causa:** quando falta uma tradução para o idioma atual, o Godot usa a de reserva (`internationalization/locale/fallback`), que por padrão é o inglês. O português não tem arquivo de tradução próprio, porque os textos do código já são em português. Então, com o `en.po` carregado, todo Label do jogo caía no inglês.
- **Por que o teste 13 não pegou:** ele rodou todo em inglês por outro motivo. Para conferir que a nave não anda com o menu aberto, o teste apertava ↑, e no menu ↑ agora troca o idioma. O teste passou a usar o Shift (o acelerador), e deu 87 falhas de texto nessa rodada.
- **Correção:**
  - `locale/fallback="pt"` no `project.godot`.
  - `Idioma.t` devolve o próprio texto em português.
  - O teste confere que, em português, "Opções (O)" e "Você agora é: %s" não mudam.
- **Outros textos que ficavam em português no modo inglês:**
  - "trecho %d", "Soma: %d" e "Vai-um: %d", em rótulos 3D montados com números, agora passam por `Idioma.t`.
  - As linhas com marca no começo ("▶ Médio: 2 frases", "✓ ...") agora são traduzidas sem a marca, e a marca volta na frente.

## Resultado

Teste completo: resultado no fim deste diário.

Teste 15: 371 ok e 1 falha, de tradução, registrada no diário 06. Passaram as conferências novas:
- R recomeça o exercício na mesma estação, e o desafio volta a valer.
- F1 abre e fecha o assistente.
- Com o assistente aberto, as teclas não mexem no jogo.
- Em português, nenhum texto cai no inglês.

## Correção do assistente, à tarde

- **O erro 500 da manhã tinha outra causa.** Um servidor antigo continuava vivo (o `TaskStop` encerrou o `uv`, mas não o Python filho). No Windows, o `ThreadingHTTPServer` usa `SO_REUSEADDR`, que deixa dois processos abrirem a mesma porta, e o antigo continuava respondendo, sem o portal 11 na base. Agora a porta é exclusiva (`SO_EXCLUSIVEADDRUSE`): um segundo servidor falha ao abrir e avisa.
- **Caracteres chineses no meio da resposta.** Isso é comum no Qwen. Na pergunta "O que significa RAG?", ele escreveu "RAG é o缩写...". Agora:
  - as instruções pedem só português (ou só inglês);
  - se aparecer escrita chinesa, japonesa ou coreana, o servidor pede de novo com temperatura 0,1;
  - se ainda sobrar, ele apaga esses caracteres.
- **Teste de novo, com a placa de vídeo livre:**
  - "o que estou vendo aqui?" na linha do tempo do portal 11: resposta certa sobre a linha do tempo, com a estação como primeira fonte, em 4,5 s;
  - "What does the R key do?": certa, em inglês, em 2,2 s;
  - "O que significa RAG?": Retrieval-Augmented Generation, sem chinês, em 6,1 s.
