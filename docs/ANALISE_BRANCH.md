# Análise do Branch Education (04/11/2026)

> O projeto virou um jogo depois desta análise. O que vale aqui é o método de explicar: analogia, escada de abstração, cor com função, rigor e errata. O que fala de duração, canal e receita fica como referência.

Tudo aqui vem de páginas públicas. O objetivo é aprender o método. Não copiamos cenas, textos, modelos ou o visual específico do canal.

## O que foi analisado

| Fonte | Situação | O que rendeu |
|-------|----------|--------------|
| [Site](https://branch.education/): as 11 páginas do sitemap | Lido, exceto a política de privacidade | Processo, visão, cursos, política de IA, Árvore do Conhecimento |
| [Canal no YouTube](https://www.youtube.com/@BranchEducation/about) | Lido, com lista de 51 vídeos | 2,77 mi de inscritos, 69 vídeos (contagem do YouTube), créditos |
| [Vídeo das CPUs](https://www.youtube.com/watch?v=16zrEPOsIcI) | Legendas, capítulos, descrição e cerca de 100 miniaturas | Estrutura, ritmo, linguagem visual |
| [Patreon](https://www.patreon.com/brancheducation) | Parcial | 511 membros pagos e 65 posts exclusivos |
| [Instagram](https://www.instagram.com/brancheducation/) | Parcial | Cerca de 75,2 mil seguidores, Reels a cada 1 a 3 semanas |
| [Acoroid Studio](https://www.acoroidstudio.com/case-studies/branch-education-3d-modeling-animation) (parceiro de modelagem) | Lido | Fluxo de modelagem e peso das cenas |
| [BlenderNation](https://www.blendernation.com/2018/09/28/video-what-is-sound-a-fundamental-understanding-of-sound/) (posts do fundador, 2018) | Lido | Como era o começo |
| [Podcast Inspiring Computing](https://www.inspiringcomputing.com/2107763/episodes/15238107-animating-engineering-with-teddy-the-mind-behind-branch-education) | Só as notas | 55 min de entrevista, sem transcrição disponível |
| GitHub | Verificado | **Nada oficial encontrado** (veja abaixo) |
| X, TikTok, Facebook, LinkedIn | **Bloqueados sem login** | Só confirmamos que os perfis existem. Nada foi analisado |

### GitHub

- A conta [BranchEducation](https://github.com/BranchEducation) não pertence ao canal: a própria bio diz que é um espaço reservado para o Teddy, e ela tem 0 repositórios.
- [mattvenn/branch-education-fma](https://github.com/mattvenn/branch-education-fma) é um circuito em Verilog que gera arquivos 3D por camada de um chip real. Pelo nome, parece ter relação com o canal, mas **nada confirma isso**. A técnica é útil de qualquer forma.

## As 10 lições mais importantes

### 1. Uma analogia que volta o vídeo inteiro

No vídeo das CPUs, um mesmo cenário sustenta quase 20 minutos: uma biblioteca e uma mesa onde um ajudante executa instruções. Cada parte do processador vira um objeto físico. O espectador aprende o cenário uma vez e depois só acompanha o que muda nele.

**Para nós:** cada planeta é esse cenário. É a nossa maior vantagem, pois a superfície do planeta **é** a analogia.

### 2. Escada de abstração

O vídeo mostra uma pilha de níveis, de aplicação até código de máquina, e a compara com a biologia, de organismo até DNA. É um jeito visual de dizer "onde estamos agora".

**Para nós:** o visual pode voltar em toda a série, e combina com os níveis do livro de Organização Estruturada de Computadores.

### 3. Fundo e cor têm função

Pelas miniaturas:

- **Fundo claro e neutro:** produto real, sem distração
- **Fundo escuro:** esquemas e sinais
- **Texturas reais de perto:** impacto, mudança de escala
- **Cor nos diagramas:** cada tipo de instrução ou bloco tem sua cor

**Para nós:** criar três "modos de cena" fixos: **espaço** (viagem), **superfície** (analogia) e **laboratório** (fundo limpo para diagrama).

### 4. Do objeto conhecido ao microscópico

O vídeo começa com aparelhos do dia a dia e desce: laptop, placa, chip, blocos internos. No fim, ele sobe de novo e aplica o conceito a um chip real.

### 5. Começar pela história, para comparar simples com complexo

Ele usa uma linha do tempo de computadores dos anos 80 para ensinar o básico em um chip simples, e só depois escala para o moderno.

### 6. Ritmo calmo

Cerca de **139 palavras por minuto** (5.072 palavras em 36 min 23 s, contando as legendas). Para o português, começaremos em 130 a 150 ppm e ajustaremos de ouvido.

- Episódio de 5 minutos: cerca de 700 palavras
- Episódio de 10 minutos: cerca de 1.400 palavras

### 7. Capítulos e descrição fazem parte do produto

A descrição traz capítulos, créditos por função, fontes e **errata**. O vídeo das CPUs admite publicamente um erro de porta lógica, mesmo com várias revisões.

**Para nós:** toda descrição terá capítulos, fontes e errata. Isso gera confiança.

### 8. Eles começaram pequenos e sozinhos

Em 2018, o fundador trabalhava nos fins de semana e renderizava enquanto dormia. Um vídeo levava de 3 a 5 semanas e ele dizia ainda estar aprendendo a estética. Medimos a duração na lista do canal:

| Grupo de vídeos | Duração mediana |
|-----------------|-----------------|
| 15 mais antigos | 8,6 min |
| 10 mais recentes | 28,9 min |

**Para nós:** começar com 5 a 10 minutos é o mesmo caminho que eles fizeram.

### 9. Mapa de conhecimento e desmontagem interativa

O site tem uma **Árvore do Conhecimento** com tópicos feitos e planejados, muito parecida com o nosso universo. As desmontagens 3D interativas usam **Three.js**, modelos **GLB com Draco** e um controle que abre a peça.

**Para nós:** o Blender exporta GLB, e o Three.js é gratuito. Dá para criar um site onde se **anda de verdade pelo universo**, clicando nos planetas. Isso atende literalmente ao "vou andando pelos universos".

### 10. A voz humana é parte da marca deles

O canal tem até um capítulo dizendo que tudo é feito por mãos humanas, e a política de IA proíbe voz sintética. Nós seguimos o caminho oposto, então precisamos:

- **Dizer claramente** nas descrições que voz e roteiro usam IA
- Compensar com precisão: fontes públicas, errata e sua revisão humana
- Nunca sugerir que somos do Branch ou aprovados por eles

## Números do canal

Medimos a mediana de visualizações por duração em 51 vídeos:

| Duração | Vídeos | Mediana de visualizações |
|---------|--------|--------------------------|
| Menos de 10 min | 22 | 521 mil |
| 10 a 20 min | 15 | 1,5 mi |
| 20 a 30 min | 9 | 5,4 mi |
| Mais de 30 min | 5 | 2,3 mi |

Isso é correlação, não causa: vídeos longos são mais recentes e chegam a um canal maior. **Não prove que vídeo longo dá mais audiência.** 36 dos 51 títulos começam com "How", o que indica que títulos em forma de pergunta são o padrão do canal.

## Como eles produzem

- **Equipe, pelos créditos:** direção de animação, animadores, pesquisa e roteiro, modelagem terceirizada, edição de imagem e miniaturas, narrador e estúdio de som
- **Ferramentas:** Blender (Eevee e Cycles, escolhidos por plano), Premiere e Reaper, segundo [a descrição do canal](https://www.youtube.com/@BranchEducation/about), citada em resultado de busca
- **Equivalentes gratuitos:** Kdenlive no lugar do Premiere, Audacity no lugar do Reaper
- **Modelagem:** compram o produto, desmontam, escaneiam e reconstroem. Cenas chegam a 2 a 3 GB
- **Receita:** Patreon de US$ 2,50 a US$ 50 por mês, PayPal, patrocínio no meio do vídeo, membros do canal e animação sob encomenda
- **Benefícios do Patreon:** crédito no vídeo, votação de temas, acesso antecipado, bastidores

## Ideias para o Cosmos do Código

| Ideia | Vem de | Quando |
|-------|--------|--------|
| Cada planeta é o cenário da analogia | Lição 1 | Desde o EP01 |
| Três modos de cena | Lição 3 | Desde o EP01 |
| Personagem-guia próprio, com visual nosso | Ajudante do vídeo das CPUs | Desde o EP01 |
| Escada de abstração recorrente | Lição 2 | Quando houver 2 ou mais planetas |
| Descrição com capítulos, fontes, errata e aviso de IA | Lição 7 | Desde o EP01 |
| Cortes verticais de 30 a 60 s | Instagram | Depois dos primeiros episódios |
| Circuitos reais gerados a partir de Verilog | Repositório de chip em 3D | Planeta Organização de Computadores |
| Site com o universo navegável em Three.js | Lição 9 | **Virou o projeto** (04/11/2026) |
| Você aparecer pedindo temas à comunidade | Patreon | Se o canal crescer |

## Limites desta análise

- Nenhum vídeo foi assistido de ponta a ponta. A análise visual usou cerca de 100 miniaturas de baixa resolução, a cada 10 segundos. **Não dá para medir duração de planos nem movimento de câmera.** Para isso, será preciso um vídeo de exemplo seu em `referencias/`.
- X, TikTok, Facebook e LinkedIn não abriram sem login.
- Só um vídeo foi analisado em detalhe.
