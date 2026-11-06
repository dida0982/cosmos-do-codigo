# Mapa do Universo

## Os 15 planetas

| # | Planeta | Sistema | Como o mundo é (ideia visual) | Conecta com | Status |
|---|---------|---------|-------------------------------|-------------|--------|
| 1 | Lógica de Programação | Fundamentos | Trilhos que se bifurcam a cada "se/senão" e voltam em círculos a cada laço | 2, 5, 6, 7 | ⬜ A fazer |
| 2 | Organização Estruturada de Computadores | Fundamentos | Planeta-chip: continentes são circuitos, rios são elétrons, e cada camada do solo é um nível da máquina | 1, 3, 5, 8, 14 | ⬜ A fazer |
| 3 | Sistemas Operacionais | Infraestrutura | Metrópole com torre de controle: processos são trens que disputam trilhos e memória | 2, 4, 5, 8, 11 | ⬜ A fazer |
| 4 | Redes de Computadores | Infraestrutura | Anéis de cabos e satélites, com pacotes viajando em camadas | 3, 9, 11 | ⬜ A fazer |
| 5 | Estrutura de Dados | Ciência da Computação | Planeta-armazém: prateleiras, árvores e tabelas gigantes | 1, 2, 6, 7, 9, 11 | ⬜ A fazer |
| 6 | Algoritmos | Ciência da Computação | Labirintos que se reorganizam, com exploradores competindo pela rota mais curta | 1, 5, 10, 14 | ⬜ A fazer |
| 7 | Python | Linguagens | Selva viva e acolhedora, com ferramentas prontas em cada clareira | 1, 5, 12, 14 | ⬜ A fazer |
| 8 | Java | Linguagens | Fábrica-ilha onde tudo é classe, e a JVM é a máquina que roda em qualquer mundo | 2, 3, 12, 13 | ⬜ A fazer |
| 9 | HTML | Web | Mundo de andaimes: esqueletos de páginas que formam árvores | 4, 5, 10, 11 | ⬜ A fazer |
| 10 | CSS | Web | O mesmo mundo recebendo cor, luz e forma em cascata | 6, 9, 11 | ⬜ A fazer |
| 11 | JS | Web | Mundo elétrico: raios dão vida às estruturas, em um laço de eventos | 3, 4, 5, 9, 10 | ⬜ A fazer |
| 12 | Código Limpo | O Ofício | Jardim bem cuidado ao lado de uma selva de código abandonada | 7, 8, 13 | ⬜ A fazer |
| 13 | Engenharia de Software | O Ofício | Estaleiro orbital: equipes, requisitos, testes e entregas construindo naves | 8, 12 | ⬜ A fazer |
| 14 | Inteligência Artificial | Fronteira | Planeta de neurônios luminosos que aprende e muda de forma | 2, 5, 6, 7 | 🟨 Superfície e 3 de 6 temas prontos (chatbot, rede neural, RAG) |
| 15 | Livro de IA (Russell e Norvig) | Fronteira | Planeta cor de papel antigo, com pilhas de livros gigantes e uma trilha que liga 27 portais, um por capítulo | 1, 6, 14 | 🟨 Superfície pronta, 14 de 27 portais |

Status: ⬜ A fazer · 🟨 Em produção · ✅ Concluído

A ordem da tabela é só organização. **O Guilherme escolhe o assunto de cada dia.**

## As pontes entre os mundos

Conexões reais entre os conceitos, usadas nos momentos "lembra?":

| De | Para | A ponte |
|----|------|---------|
| Lógica | Organização de Computadores | Um "se" acaba virando portas lógicas feitas de transistores |
| Organização de Computadores | Estrutura de Dados | Vetores são rápidos porque ficam em memória contígua e aproveitam a cache |
| Organização de Computadores | Sistemas Operacionais | Interrupções e modo privilegiado são a base do controle do SO |
| Organização de Computadores | Java | A JVM é uma máquina virtual: mais um nível acima do hardware |
| Organização de Computadores | IA | GPUs fazem contas com matrizes em paralelo |
| Sistemas Operacionais | Redes | Sockets são a porta entre o programa, o sistema e a rede |
| Sistemas Operacionais | Estrutura de Dados | O escalonador usa filas, e o sistema de arquivos costuma usar árvores |
| Redes | HTML | Uma página chega ao navegador por HTTP, em pacotes |
| Estrutura de Dados | Algoritmos | A estrutura escolhida define o custo do algoritmo |
| Estrutura de Dados | Python | A `list` é um vetor dinâmico, e o `dict` é uma tabela hash |
| Estrutura de Dados | HTML | O DOM é uma árvore |
| Algoritmos | IA | Treinar uma rede é otimização: descer o gradiente passo a passo |
| HTML | CSS | Seletores percorrem a árvore que o HTML construiu |
| HTML | JS | O JS altera o DOM ao vivo |
| JS | Sistemas Operacionais e Estrutura de Dados | O event loop consome filas de tarefas |
| Python | IA | As principais bibliotecas de IA são usadas a partir do Python |
| Código Limpo | Engenharia de Software | Código legível reduz o custo de manutenção do sistema |
| Java | Engenharia de Software | Padrões de projeto e testes em sistemas grandes |

## Estado atual

- **04/11/2026:** o projeto virou um **jogo 3D** no **Godot 4**, por decisão do Guilherme. Ele aprovou jogando, e a versão em Three.js foi removida. Os testes em vídeo ficaram como histórico.
- **Pronto:** o Cosmos com os 14 planetas para pilotar e música original; a superfície do planeta IA para andar e pular, com 6 portais; o tema do chatbot, com 11 estações; o tema da rede neural, com 10 estações, desafio e quiz; e o tema RAG, com 15 estações, 4 desafios, previsão, quiz e revisão.
- **Temas do planeta IA:** os outros 3 (visão, treino de modelos de linguagem, agentes) são propostas do Claude, marcadas como "em breve". O Guilherme pode trocá-las em `godot/conteudo/planetas/ia.json`.
- **Motor:** Godot 4 com GDScript (veja [docs/DECISAO_MOTOR.md](../docs/DECISAO_MOTOR.md)).
- **Voz:** Kokoro `pm_alex`, escolhida pelo Guilherme em 04/11/2026.
- **Planeta do livro:** pedido do Guilherme, com um portal por capítulo, ao longo de meses. Plano em [docs/PLANETA_LIVRO_IA.md](../docs/PLANETA_LIVRO_IA.md).
- **05/11/2026:** o Guilherme aprovou de antemão todos os portais do livro até o fim, sempre com a opção recomendada. O Claude segue um portal por vez, sem esperar aprovação.
- **06/11/2026:** portais 9 e 10 do livro prontos. O Guilherme pediu e ganhou o tema RAG no planeta IA (6º portal). Correções pedidas por ele: a tesoura do portal 5, o Enter no Sudoku do portal 6 e os controles da nave (Shift acelera; as setas fazem o mesmo que W, A, S e D). Ele também dispensou os pedidos de aprovação: é só fazer.
- **06/11/2026, à tarde:** o jogo ganhou inglês (opções), o assistente por texto e voz (F1, local e gratuito), a tecla R para recomeçar o exercício e a explicação de cada resposta errada. Portal 11 pronto.
- **Próximo passo:** portal 15, Raciocínio probabilístico ao longo do tempo (capítulo 15). Os portais 5 a 14 estão prontos para jogar.
- **Pendente:** levar o desafio e o quiz ao tema do chatbot.
