# Bíblia do Formato

Como um planeta jogável do Cosmos do Código é feito.

> **Mudança de 04/11/2026:** o Guilherme definiu que o projeto é um jogo, não uma série de vídeos. O Branch Education continua como parâmetro de clareza e rigor, mas não de formato. As lições em [ANALISE_BRANCH.md](ANALISE_BRANCH.md) que falam de vídeo, duração e publicação valem só como referência.

## A regra central

**O jogador é parte do exemplo.** Ele não assiste à explicação: ele a atravessa, de um ponto a outro, até sair do outro lado.

Exemplo de referência: no tema do chatbot, no planeta IA, o jogador é a mensagem de um cliente. Ele sai do celular, é cifrado, vira pacotes, chega ao servidor Python, vira vetor, passa pelo banco vetorial e pelo RAG, vira prompt, vira tokens no modelo, é salvo no banco de dados e volta pela internet até aparecer como resposta na mesma tela.

## Os três níveis do jogo

| Nível | O que o jogador faz | Controle |
|-------|---------------------|----------|
| **Cosmos** | Pilota uma nave livremente entre os planetas, com música | `Shift` (acelerador), `↑` `↓` `←` `→` ou `W` `A` `S` `D`, `Tab`, `F`, `Enter` |
| **Superfície** | Pousa, anda a pé e escolhe um tema em um portal | `↑` `↓` `←` `→`, `Shift`, `Tab`, `F`, `Enter`, `Esc` |
| **Tema (jornada)** | Percorre a explicação de ponta a ponta, parando em cada estação | Segurar `→` avança, `←` volta, mouse olha em volta |

Um planeta é um assunto, e **cada planeta tem vários temas**. Ao terminar um tema, o jogador volta à superfície e pode escolher outro. Os temas ficam em `godot/conteudo/planetas/<planeta>.json`.

Um planeta conta como concluído quando todos os temas já construídos nele foram feitos. Um tema novo pode fazer o planeta voltar a ter algo pendente, e isso é esperado em um jogo que cresce com o tempo.

Com `"exige_todos": true` no JSON do planeta, ele só conta como concluído quando todos os temas previstos forem feitos. É o caso do planeta do livro, com 27 portais, a pedido do Guilherme.

## O que faz uma boa jornada

1. **Escolha o que o jogador é.** Precisa ser algo que de fato percorre o sistema: uma mensagem, um pacote, um processo, um elétron, uma instrução.
2. **A trajetória é real.** A ordem das estações segue o que acontece de verdade. Quando um detalhe varia entre sistemas, diga "neste exemplo".
3. **O jogador se transforma.** Se o dado muda de forma no sistema, o jogador muda também. A interface mostra "Você agora é: ...".
4. **Termina saindo do outro lado.** A última estação fecha o que a primeira abriu. Depois, o jogador volta à superfície do planeta. A ponte para o próximo planeta aparece ao decolar.
5. **Uma ideia por estação.** A narração apresenta só o que está na tela naquele momento.
6. **Mostrar antes de nomear.** Primeiro o objeto ou o movimento, depois o termo técnico.

## Estações

Cada estação tem, em `godot/conteudo/jornadas/<jornada>.json`: título, forma do jogador, "você agora é" e narração. No mundo, em `godot/planetas/<planeta>/`, ela tem os objetos 3D, a vista da câmera e o que acontece ao chegar.

- **Tamanho da narração:** de 2 a 4 frases, cerca de 15 segundos. O jogador pode seguir antes de terminar.
- **Leitura:** quem chega olha para a frente do caminho, então a direção `+x` da estação aparece à esquerda da tela. Ordem de leitura (antes e depois) precisa ir da esquerda para a direita **na tela**.
- **Legenda:** a narração completa aparece na tela. Mantenha o que importa acima dela.
- **Rótulos:** curtos e em português, com o termo em inglês quando é o nome usado no mercado.
- **Código na tela:** precisa ser válido e manter a indentação.
- **Exemplos fictícios:** loja, documentos e números precisam estar marcados como fictícios nas fontes.

## Continuidade

- Cada planeta tem uma cor fixa, definida em `godot/conteudo/planetas.json`. O céu interior usa essa cor.
- Um objeto usado para ensinar um conceito volta igual quando o conceito reaparece em outro planeta.
- A partir do segundo planeta, cada jornada tem ao menos um momento "lembra?". As pontes reais estão em [universo/MAPA.md](../universo/MAPA.md).
- Ao concluir um planeta, ele acende no Cosmos e suas pontes aparecem.

## Interação

**Padrão de todo tema novo**, aprovado pelo Guilherme em 04/11/2026: ao menos um desafio e um quiz no fim. O tema do chatbot é anterior a essa decisão e ainda não tem os dois.

- **Desafio:** uma estação pode ter `desafio` no JSON. As setas passam a mover o desafio, e o jogador só segue ao resolver. O mundo oferece `avancar_desafio(dt, direcao)`.
- **Quiz:** uma jornada pode ter `quiz` no JSON. Ele aparece na última estação e bloqueia a saída até a resposta certa. Errar não pune: mostra uma dica e deixa tentar de novo.
- **Novidade a cada tema (pedido do Guilherme, 04/11/2026):** cada tema novo traz ao menos uma mecânica interativa que os anteriores não tinham. As regras e as evidências estão em [PESQUISA_JOGOS_EDUCATIVOS.md](PESQUISA_JOGOS_EDUCATIVOS.md).
- **Previsão:** uma estação pode ter `previsao` no JSON, com `pergunta`, `opcoes` e `comentario`. Ela aparece ao chegar ou, se houver desafio, depois de resolvê-lo. O jogador só segue depois de responder, e nenhuma resposta é punida.
- **Revisão:** uma jornada com `quiz` pode ter `revisao`, no mesmo formato: uma segunda pergunta, que liga o tema a um portal anterior.
- **O desafio ensina:** a ação do jogador precisa ser o próprio conceito. No vale, ele faz a descida do gradiente com as próprias mãos.
- **Avise as simplificações** na tela e nas fontes.

## Uma cena por vez

Quando uma jornada acontece em um só espaço, cada estação mostra apenas os seus objetos. Na rede neural, isso é a tabela `CENAS`. Mundos novos do planeta do livro estendem `godot/nucleo/mundo_estacoes.gd`, que já faz isso.

## Música

A música é original, composta em `ferramentas/musica/gerar_musica.py` e salva em `godot/conteudo/musica/`. O estilo pode lembrar jogos antigos, mas **nenhuma melodia de jogo existente pode ser copiada**. Todas as músicas são calmas, lentas e relaxantes, a pedido do Guilherme. No espaço e na abertura, quatro faixas se revezam (`espaco`, `espaco2`, `espaco3` e `espaco4`). Na superfície dos planetas, duas faixas mais baixas (`superficie1` e `superficie2`). Cada faixa toca duas vezes e passa a vez à próxima, e cada lista volta de onde parou. **Dentro dos portais não há música**, para não competir com a narração. A tecla `M` liga e desliga o som.

## Etapas de um tema

| # | Etapa | Quem conduz | Entrega |
|---|-------|-------------|---------|
| 1 | Definir o que o jogador é e a trajetória | Claude, com aprovação do Guilherme | Lista de estações |
| 2 | Pesquisa em fontes primárias | Claude | `godot/conteudo/jornadas/<jornada>.fontes.md` |
| 3 | Narração de cada estação | Claude, com aprovação do Guilherme | `godot/conteudo/jornadas/<jornada>.json` |
| 4 | Voz com Kokoro `pm_alex` | Claude | `godot/conteudo/audio/<jornada>/*.mp3` |
| 5 | Mundo 3D, registro em `principal.gd` e no JSON do planeta | Claude | `godot/planetas/<planeta>/*.gd` |
| 6 | Teste automático e revisão das capturas | Claude | Lista de ajustes |
| 7 | Jogar e aprovar: sensação, voz e clareza | Guilherme | Ajustes finais |
| 8 | Atualização do cânone e do mapa | Claude | Commit |

## Voz

Tom didático, frases curtas e pausas entre as ideias. Escreva números e siglas como devem ser lidos. Consulte `ferramentas/voz/pronuncia.json`. A voz é o Kokoro `pm_alex`.

## Limites técnicos

- Geometria procedural via código, porque é gratuita e versionável. Modelos vindos de fora só com licença clara: veja [RECURSOS_3D.md](RECURSOS_3D.md).
- O jogo precisa rodar bem em uma RTX 2060. Prefira poucas luzes e use `MultiMesh` para objetos repetidos.
- GDScript, com tipos sempre que possível.
- O jogo funciona sem conexão.

## Visual (desde 27/12/2026)

- **Onde fica:** `godot/nucleo/visual.gd` tem o céu, os planetas, o terreno, as plantas e a nave. `godot/nucleo/relevo.gd` tem as montanhas e deixa plano o chão dos portais e das trilhas.
- **Cores de um planeta novo:** acrescente uma linha em `PALETAS`, em `visual.gd`. Sem ela, o jogo calcula uma paleta a partir da cor do planeta.
- **Regra das cores:** o céu contrasta com o chão, e as plantas contrastam com os dois. O espaço nunca é preto puro.
- **Dentro dos temas, o céu é escuro**, porque os textos e as placas precisam ser fáceis de ler.
- **Leve para o PC:** a nebulosa é calculada uma vez, as plantas longe da câmera não são desenhadas, e o jogo tem limite de 60 quadros por segundo.
- **Nada é copiado de outro jogo.** A direção de arte tem inspiração em capas de ficção científica e em No Man's Sky, mas formas, cores e código são próprios.
