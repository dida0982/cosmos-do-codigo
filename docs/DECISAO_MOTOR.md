# Decisão: qual motor usar no jogo grande (04/11/2026)

O Guilherme pediu a melhor forma gratuita de continuar um jogo grande, construído ao longo de muito tempo, e deixou a escolha do motor com o Claude.

## Decisão

**Migrar para o Godot 4, com GDScript, renderizador Forward+ e foco em Windows no computador.**

**Situação:** o Guilherme autorizou, e a migração foi feita em 04/11/2026 (`godot/`), usando GDScript. Ele aprovou jogando, e a versão em Three.js foi removida. Ela continua no histórico do Git.

## Comparação

| Critério | Godot 4 | Three.js (versão anterior) | Unity | Unreal |
|----------|---------|------------------|-------|--------|
| Custo | Grátis, sem royalties | Grátis | Grátis até US$ 200 mil por ano | 5% da receita de cada jogo acima de US$ 1 milhão |
| Risco de mudar a licença | Muito baixo: MIT e código aberto | Muito baixo: MIT | Já tentou cobrar por instalação em 2023 e cancelou | Termos da empresa |
| O que já vem pronto | Editor, cenas, física, áudio 3D, animação, interface, carregamento | Só o desenho 3D: o resto seríamos nós que escreveríamos | Tudo | Tudo |
| Visual | Bom: iluminação global e neblina volumétrica | Limitado pelo navegador | Muito bom | O melhor |
| Peso para um projeto solo | Leve | Levíssimo | Médio | Pesado |
| O Claude consegue editar e testar | Sim, **testado aqui**: texto, jogo por código e capturas | Sim, testado aqui | Não testado. Muita coisa fica em arquivos pouco legíveis | Não testado. Blueprints são binários |
| Sem internet, sem conta | Sim | Sim | Exige conta | Exige conta |

**Por que não continuar no Three.js:** é ótimo para o que temos hoje, mas é uma biblioteca de desenho. Em um jogo grande, escreveríamos à mão o editor, a física, o gerenciamento de memória, os menus e o salvamento. O tempo iria para o motor, e não para o conteúdo.

**Por que não Unreal ou Unity:** o projeto usa formas geradas por código, com visual estilizado, e não precisa do fotorrealismo do Unreal. Os dois também dependem dos termos de uma empresa, e este jogo pode durar anos.

## GDScript ou C#?

**GDScript**, embora o Guilherme já programe em C#:

- Projetos Godot 4 em C# **não exportam para a web**, segundo a documentação oficial. GDScript mantém essa porta aberta.
- Não exige a versão .NET do editor, e a linguagem é pensada para o próprio Godot.
- A sintaxe parece com Python, que é um dos planetas do jogo.

Se o Guilherme preferir C# e abrir mão da web, a troca precisa ser feita no início da migração.

## Web

O jogo continua podendo ter versão web, com limites: no Godot 4.7, a web só roda com o renderizador Compatibility, em WebGL 2. Não há iluminação global nem neblina volumétrica, então essa versão seria uma demonstração mais simples. A versão principal é para computador.

## Como construir para durar

1. **O conteúdo fica separado do motor.** Narração, estações e fontes continuam em JSON e Markdown, e o áudio em MP3. Se o motor mudar um dia, o conhecimento não se perde. Isso já existe e foi lido pelo Godot no teste.
2. **Um motor de jornada, muitos planetas.** Andar, parar, narrar, legendar e salvar ficam em um só lugar. Cada planeta é só uma pasta com o seu mundo:

   ```text
   godot/
     nucleo/            cosmos, jornada, jogador, interface, salvamento
     planetas/
       ia/              mundo, objetos e cenas do planeta
       python/
     objetos_comuns/    objetos que voltam em vários planetas
   jornadas/            JSON, fontes e áudio de cada jornada
   ```

3. **Carregar sob demanda.** Só o planeta atual fica na memória, então o jogo pode crescer sem pesar.
4. **Salvamento versionado desde o início**, para o progresso sobreviver às atualizações.
5. **Teste automático em cada planeta:** o mesmo método deste estudo, com teclas simuladas e capturas de tela.
6. **Git:** cenas e scripts em texto. `.godot/` fica fora do repositório, como manda a documentação. Arquivos binários grandes vão para o Git LFS quando aparecerem. A cota gratuita do GitHub para isso precisa ser conferida antes.
7. **Um planeta por vez.** Cada um só é dado como concluído depois de o Guilherme jogar.

## O que foi testado

Instalei o Godot 4.7.2 com `winget` e fiz um teste descartável, fora do repositório, na RTX 2060:

| Pergunta | Resultado |
|----------|-----------|
| O Godot lê a jornada real? | Sim, o JSON com as 11 estações |
| Tecla simulada move o jogador? | Sim, com parada nas estações 1, 2 e 3 |
| Capturas de tela pela GPU? | Sim, 4 imagens PNG sem erro |
| Roda sem o editor aberto, por linha de comando? | Sim, em 9 segundos, incluindo o carregamento |
| Fica estável com tudo ligado? | 55,5 quadros por segundo em média, com iluminação global, neblina volumétrica, sombras e 10 mil objetos. Usou 682 MB de memória de vídeo |

## O que este teste não prova

- **O visual não foi comparado.** A captura final caiu em um enquadramento ruim, então só mostra que a captura funciona.
- **Houve quedas.** O pior quadro ficou em 7,4 por segundo. A causa provável é a compilação de shaders, mas isso não foi medido. A média inclui o carregamento e pode estar limitada pela sincronia do monitor.
- A cena foi pequena: 3 das 11 estações e 40 chamadas de desenho. **Não mede um jogo grande.**
- Só testei em Windows, sem exportar um executável final e sem exportar para a web. GdUnit4 não foi testado.
- Unity e Unreal não foram instalados. As colunas deles vêm da pesquisa.
- Muitas comparações encontradas são de blogs. As informações de licença vêm das páginas oficiais. A novidade do wasm64 no Godot 4.7 veio de fonte secundária e não sustenta esta decisão.

## Quando rever esta decisão

- Se um planeta precisar de um visual que o Godot não entrega no PC do Guilherme
- Se o Godot passar a exportar C# para a web, e o Guilherme quiser usar C#
- Se o desempenho travar com vários planetas, mesmo carregando sob demanda

## Fontes

- [Licença do Godot](https://docs.godotengine.org/en/stable/about/complying_with_licenses.html)
- [Exportar para a web, no Godot](https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_web.html)
- [C# no Godot](https://docs.godotengine.org/en/stable/tutorials/scripting/c_sharp/index.html)
- [Controle de versão no Godot](https://docs.godotengine.org/en/stable/tutorials/best_practices/version_control_systems.html)
- [Licença do Unreal](https://www.unrealengine.com/license)
- [Unity Personal](https://unity.com/products/unity-personal)
- [Mudanças de preço da Unity](https://unity.com/pricing-updates)
- [Cancelamento da taxa por instalação da Unity (VGChartz)](https://www.vgchartz.com/article/462401/unity-cancels-runtime-fee/)
- [Godot 4.7 na web, fonte secundária (Cinevva)](https://app.cinevva.com/guides/unity-godot-playcanvas-web)
