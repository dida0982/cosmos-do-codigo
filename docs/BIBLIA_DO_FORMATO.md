# Bíblia do Formato

Como um episódio do Cosmos do Código é feito, usando o Branch Education como parâmetro.

> **Base desta versão:** o site oficial, as legendas e cerca de 100 miniaturas do vídeo das CPUs. Detalhes em [ANALISE_BRANCH.md](ANALISE_BRANCH.md). Movimento de câmera e duração dos planos ainda não foram medidos. Refine este documento quando os exemplos do Guilherme chegarem em `referencias/`.

## O que define o padrão Branch Education

Informações do [site oficial](https://www.branch.education/):

1. **Engenharia em três dimensões:** a explicação acontece mostrando o objeto, e não falando sobre ele.
2. **Rigor técnico:** roteiro baseado em documentação, artigos e patentes, sem simplificar a ponto de ficar errado.
3. **Cores codificadas e hierarquia visual:** cada elemento tem cor e lugar pensados para a clareza.
4. **Vistas explodidas, trajetórias de elétrons e montagens:** o objeto se abre diante do espectador.
5. **Mudança de escala:** do objeto inteiro até o microscópico, com transições de câmera planejadas.
6. **Design de som:** efeitos que destacam movimentos, sinais e transições.
7. **Duração:** os três vídeos mais vistos que o site lista têm cerca de 28 minutos.

## O que é nosso, e não deles

- **O universo:** a viagem entre planetas é a marca da série.
- **A continuidade:** cada episódio retoma os anteriores.
- **O tema:** computação, em português.
- **Identidade própria:** não copiamos cenas, roteiros, modelos nem a aparência específica do canal.

## Expectativa realista

O Branch informa mais de **1.100 horas** por vídeo, com equipe, narrador humano, modelos feitos à mão e animação manual. Nós não vamos igualar isso no começo. Vamos trocar fotorrealismo e horas de modelagem por:

- **Clareza e precisão**, que não dependem de orçamento
- **Geometria procedural via código**, que combina com o assunto: chips, grades, árvores, pacotes
- **Episódios mais curtos no início** (5 a 10 minutos), crescendo conforme a biblioteca de ativos aumenta

## Etapas de um episódio

| # | Etapa | Quem conduz | Entrega |
|---|-------|-------------|---------|
| 1 | Pesquisa em fontes primárias | Claude | `fontes.md` |
| 2 | Roteiro com as pontes para o cânone | Claude, com aprovação do Guilherme | `roteiro.md` |
| 3 | Storyboard: cena a cena, com escala, câmera e transição | Claude, com aprovação do Guilherme | `storyboard.md` |
| 4 | Narração gerada e cronometrada | Claude | `audio/*.wav`, `tempos.json` |
| 5 | Ativos 3D em scripts | Claude | `cenas/*.py` |
| 6 | Animação sincronizada com os tempos do áudio | Claude | Prévia em baixa resolução |
| 7 | Revisão de precisão visual: cores, rótulos, velocidades | Claude e Guilherme | Lista de ajustes |
| 8 | Render final | Computador | Quadros PNG |
| 9 | Som e montagem | Claude, com ajustes finos no Kdenlive | `.mp4` |
| 10 | Atualização do cânone e do mapa | Claude | Commit |

## Três modos de cena

| Modo | Aparência | Serve para |
|------|-----------|------------|
| **Espaço** | Céu estrelado, planetas | Viagem, abertura, conexões entre mundos |
| **Interior** | O mundo dentro do planeta | A analogia central, que volta durante o episódio |
| **Laboratório** | Fundo limpo: claro para objetos, escuro para sinais | Diagramas, código, peças abertas |

## O mergulho no planeta

Pedido do Guilherme: o espectador **entra em cada planeta**, e as ilustrações do assunto se desenvolvem lá dentro. Isso é a marca da série.

- **Um take só:** a câmera voa até o planeta, atravessa a atmosfera e continua lá dentro, sem corte.
- **O planeta é oco:** por fora é o planeta do mapa. Por dentro, a mesma casca vira o céu do mundo interior.
- **A cor continua:** o céu e as nuvens usam a cor do planeta, então o espectador sabe em que mundo está.
- **Cada interior é único:** segue a ideia visual da tabela de [MAPA.md](../universo/MAPA.md).
- **Mostre o lugar primeiro:** ao entrar, a câmera olha o horizonte antes de descer para o que será explicado.
- **Na saída:** a câmera volta pela atmosfera para o espaço e segue para o próximo mundo.

Teste de referência: `ferramentas/blender/mergulho.py`.

## A analogia central

Cada episódio tem **uma única analogia principal**, que acontece dentro do planeta. Cada conceito vira um objeto físico. O espectador aprende o cenário uma vez, e o resto do vídeo só muda o que acontece nele. Depois de explicar a analogia, volte ao objeto real e mostre a correspondência.

## Descrição do vídeo

Toda publicação traz: capítulos, fontes, errata, créditos e aviso de que voz, roteiro e código de animação usam IA, com revisão humana. Nunca sugira vínculo com o Branch Education.

## Regras de cena

- **Uma ideia por vez.** A narração só apresenta o que está na tela naquele momento.
- **Mostrar antes de nomear.** Primeiro o espectador vê o funcionamento, depois recebe o termo técnico.
- **Rótulos curtos**, em português, com o termo em inglês entre parênteses quando for o nome usado no mercado.
- **Movimento de câmera com propósito:** aproximar para explicar, afastar para situar.
- **Câmera suave:** sempre com aceleração e desaceleração, sem cortes secos no meio de uma ideia.

## Estrutura do roteiro

1. **Chegada:** voo a partir do planeta anterior (a partir do EP02)
2. **Mergulho no planeta:** a câmera atravessa a atmosfera e entra no mundo interior
3. **Pergunta:** algo curioso do dia a dia
4. **Visão geral:** o objeto inteiro e suas partes
5. **Aprofundamento:** camada por camada, aumentando a escala
6. **"Lembra?":** ponte com um mundo já visitado (a partir do EP02)
7. **Exemplo completo:** o conceito funcionando do início ao fim
8. **Saída:** de volta ao espaço, com a semente do próximo mundo, sem prometer data

## Voz

Tom didático, ritmo calmo (meta inicial de 130 a 150 palavras por minuto), frases curtas e pausas entre as ideias. Escreva números e siglas como devem ser lidos. Consulte `ferramentas/voz/pronuncia.json`.
