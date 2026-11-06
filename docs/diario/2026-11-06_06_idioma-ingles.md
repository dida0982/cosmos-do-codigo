# 06/11/2026: o jogo em inglês

Pedido do Guilherme: no menu de opções, uma opção para mudar o idioma para o inglês. Em inglês, os textos e a voz ficam em inglês. Voltando para o português, tudo volta.

## Como funciona

1. **`godot/nucleo/idioma.gd`** guarda o idioma atual e carrega a tradução de `godot/conteudo/idioma/en.po`. Nesse arquivo, cada texto do código em português tem a versão em inglês.
   - Os Labels, Label3D e placas do Godot se traduzem sozinhos pelo texto exato.
   - Os textos montados com `%` (como "Movimentos: 3") são reconhecidos por moldes (`Idioma.traduzir`). O molde "Movimentos: %d" vira "Moves: %d", e os pedaços de texto dentro dele também são traduzidos. Textos de várias linhas são traduzidos linha por linha.
   - A placa (`placa.gd`) e as dicas e perguntas do HUD usam `Idioma.traduzir`.
2. **As narrações** em inglês ficam em `godot/conteudo/jornadas/en/<jornada>.json`, com a mesma estrutura da original. Sem tradução, o jogo usa a de português.
3. **A voz em inglês** fica em `godot/conteudo/audio/<jornada>/en/`. Sem gravação, toca a de português.
4. **O menu de opções** (`menu_opcoes.gd`) ganhou "Idioma / Language", com os dois idiomas lado a lado. Troca-se por clique ou com ↑ ↓.
   - Dentro de um tema, a troca reabre o tema na mesma estação, já traduzido.
   - A escolha fica salva em `user://opcoes.json`.
   - O teste automático sempre começa em português.
5. **Nas estações com a resposta palavra por palavra** (chatbot e RAG), cada idioma tem a sua lista de palavras. Traduzir palavra solta daria uma frase estranha.

## Ferramentas

- `ferramentas/idioma/traducao.py extrair` lista os textos sem tradução de cada arquivo em `ferramentas/idioma/pendentes/`.
- `ferramentas/idioma/traducao.py gerar` junta as traduções de `ferramentas/idioma/en/*.json` no `en.po`.
- `ferramentas/idioma/conferir_jornadas.py en` confere se cada jornada traduzida tem as mesmas estações, desafios, previsões e quiz da original.
- `ferramentas/voz/gerar_jornada.py ... --en` gera a voz em inglês com o Kokoro `am_michael`, uma voz masculina americana, a mais parecida com a `pm_alex`. A pronúncia em inglês fica em `ferramentas/voz/pronuncia_en.json`.

## Passo a passo

1. Criei `idioma.gd`, liguei ao `principal.gd` (carregar as jornadas, salvar a opção e trocar o idioma) e ao menu.
2. Passei os textos montados do núcleo por `Idioma.t` (contagens, avisos e "Você agora é").
3. Rodei a extração: 2.096 textos, contando nomes internos que não aparecem na tela.
4. Traduzi as 13 jornadas (planeta IA e portais 1 a 10) e os textos das cenas, em `ferramentas/idioma/en/`. O `en.po` ficou com 1.556 traduções.
5. Conferi as jornadas: todas com a mesma estrutura das originais.
6. Testei a voz em inglês com uma frase (11,9 segundos, sem erro).

## Escolhas de tradução

- Os títulos dos capítulos usam os títulos originais da 3ª edição em inglês (por exemplo, "Adversarial search").
- Nomes do livro original: Richard e John (portal 8), Jack e Tuna no caso do gato (portal 9), Colonel West e Nono.
- O experimento de Loftus e Palmer usa os números originais em milhas por hora (31,8 e 40,8).
- O exemplo de ambiguidade "bomba" virou "bat" (animal ou taco de beisebol).
- O manual do RAG e os vetores continuam em português, e a narração em inglês avisa isso. As notas da busca são as mesmas.

## Resultado

O teste em inglês (`_testar_ingles`) troca o idioma pelo menu, confere a tradução carregada, as jornadas em inglês, os moldes, a narração em inglês, a previsão e a dica do desafio em inglês, e volta ao português. Resultado no fim deste diário.

## O que o Guilherme precisa avaliar

- A voz em inglês (`am_michael`). Se preferir outra, é só pedir.
- A qualidade da tradução.
- Alguma tela que tenha ficado em português.

## Resultado dos testes

- **Voz em inglês:** gerada para as 13 jornadas (cerca de 200 narrações) com o Kokoro `am_michael`, em segundo plano.
- **Teste 13:** 87 falhas. O teste todo rodou em inglês: para conferir que a nave não anda com o menu aberto, ele apertava ↑, que no menu agora troca o idioma. Corrigido: o teste usa o Shift, o acelerador.
- **Correções vistas nas capturas do teste 13:**
  - "trecho %d", "Soma: %d" e "Vai-um: %d" ficavam em português no modo inglês. Agora passam por `Idioma.t`.
  - Linhas com marca no começo ("▶ Médio: 2 frases") não eram traduzidas. Agora a marca fica, e o resto é traduzido.
- **O Guilherme viu inglês com o jogo em português.** Quando falta tradução, o Godot usa a de reserva, que por padrão é o inglês. Agora a reserva é o português (`locale/fallback="pt"`), e o teste confere isso. Detalhes no diário 07.
- **Teste 15:** 371 ok e 1 falha. A dica do corte ("Corte em trechos de 1 frase.") não era traduzida: o molde exigia pelo menos um caractere em cada `%s`, e em "frase%s" o pedaço fica vazio no singular. O molde passou a aceitar pedaço vazio.
