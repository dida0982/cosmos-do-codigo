# Pesquisa e decisões (04/11/2026)

> **Mudança:** o projeto virou um jogo em Godot. Veja [DECISAO_MOTOR.md](DECISAO_MOTOR.md). A seção "Decisão: jogo em Three.js", no fim, ficou como histórico. As seções sobre render e montagem de vídeo ficam como histórico. A parte de voz continua valendo.

## Dá para fazer de graça?

**Sim.** Todas as ferramentas do projeto são gratuitas. O próprio [Branch Education informa que anima no Blender](https://www.branch.education/), que é gratuito e de código aberto. O que o dinheiro compra lá é tempo de equipe: mais de 1.100 horas por vídeo. Aqui, o Claude escreve os roteiros e os scripts das cenas, e o seu computador faz o render.

## O que se sabe sobre o Branch Education

Fonte: [site oficial](https://www.branch.education/). Os números são do site, consultado em 04/11/2026.

- 65+ vídeos, 117,4 milhões de visualizações e 2,7 milhões de inscritos
- Vídeos mais vistos com cerca de 28 minutos
- Mais de 1.100 horas de trabalho por vídeo
- Etapas: pesquisa e roteiro → storyboard → modelagem 3D com gravação da narração → animação no Blender → revisão de precisão visual → design de som
- Política de IA: narração humana, modelos e animação feitos à mão. A IA é usada só como apoio de pesquisa, revisão ortográfica e troca de ideias

**Diferença importante:** nós usaremos IA em roteiro, código e voz, e isso é o oposto da política deles. É o que torna o projeto viável para uma pessoa, mas o resultado deve ser avaliado com honestidade: é um projeto inspirado no formato, não uma réplica da qualidade deles.

## Ferramentas escolhidas

| Função | Ferramenta | Por quê | Licença |
|--------|------------|---------|---------|
| 3D e animação | Blender 5.2 LTS | É o que o Branch usa, e tudo pode ser controlado por Python | GPL |
| Render de uso geral | EEVEE | Rápido em GPU | Incluso no Blender |
| Render de cenas especiais | Cycles com OptiX | Mais realista, porém bem mais lento | Incluso no Blender |
| Ponte Claude ↔ Blender | Scripts `bpy` e MCP for Blender | Scripts são reproduzíveis, e o MCP serve para ajustes ao vivo | Código aberto |
| Montagem automática | FFmpeg | Junta quadros, voz e música por comando | GPL/LGPL |
| Ajuste fino manual | Kdenlive | Editor gratuito para mexer à mão | GPL |
| Áudio | Audacity | Limpeza e gravação | GPL |
| Texturas e modelos | Poly Haven | [CC0](https://polyhaven.com/license) | CC0 |
| Modelos espaciais | [NASA 3D Resources](https://science.nasa.gov/3d-resources/) | Gratuitos. Logotipos e pessoas têm [restrições](https://www.nasa.gov/nasa-brand-center/images-and-media/) | Diretrizes da NASA |
| Música | Biblioteca de áudio do YouTube Studio | Baixar pelo próprio Studio e conferir a licença de cada faixa | Por faixa |

### Por que não Manim, Motion Canvas ou Remotion como base

Eles são ótimos para animação 2D via código, mas o padrão do Branch é 3D, com objetos que se abrem. Pela comparação pesquisada, o [Manim](https://beginnersinai.org/remotion-vs-motion-canvas-vs-manim/) é forte em matemática e pode entrar depois em trechos específicos. O [Remotion exige licença para uso em empresas](https://www.remotion.dev/docs/compare/motion-canvas), o que seria um risco caso a série vire um negócio.

## Voz em português

| Opção | Roda no PC? | Licença | Observação |
|-------|-------------|---------|------------|
| [Chatterbox Multilingual](https://github.com/resemble-ai/chatterbox) | Sim, GPU | MIT | Tem português e controle de expressividade. Clona voz por amostra. O áudio leva marca d'água neural |
| [Kokoro](https://huggingface.co/hexgrad/Kokoro-82M/blob/main/VOICES.md) | Sim | Apache 2.0 | Vozes pt-BR: `pf_dora`, `pm_alex`, `pm_santa`. Leve |
| [Piper](https://huggingface.co/rhasspy/piper-voices/tree/main/pt/pt_BR) | Sim, CPU | [Motor GPL, voz varia](https://pinggy.io/blog/best_open_source_self_hosted_text_to_speech_models/) | Vozes `cadu`, `edresson`, `faber`, `jeff`. Conferir a licença de cada voz |
| edge-tts | Não, usa a internet | [Zona cinzenta](https://learn.microsoft.com/en-us/answers/questions/5805156/please-clarify-the-conflicting-information-regardi) | A Microsoft só garante uso comercial explícito no plano pago do Azure. Evitar em vídeo monetizado |
| [F5-TTS pt-br](https://huggingface.co/firstpixel/F5-TTS-pt-br) | Sim, GPU | CC-BY-NC | Proibido uso comercial. Fora, se o canal for monetizado |
| XTTS v2 | Sim, GPU | [Não comercial](https://localaimaster.com/blog/best-local-tts-models) | Fora, pelo mesmo motivo |

O teste das quatro primeiras está em [docs/diario/2026-11-04_01_criacao-do-projeto.md](diario/2026-11-04_01_criacao-do-projeto.md). **Escolha do Guilherme (04/11/2026): Kokoro, voz `pm_alex`.**

## Blender + Claude Code

- [MCP for Blender](https://github.com/ahujasid/blender-mcp): execução de Python no Blender, integração com Poly Haven e telemetria desligada em `.mcp.json`
- **Segurança:** executa código sem restrições e tem socket sem autenticação. Manter só em `localhost` e ligar apenas quando for usar. Só um servidor por vez
- **Render automático:** `blender -b` com `-P script.py` roda sem abrir a interface

## Base dos 14 planetas

Referências para os roteiros, a confirmar em fontes primárias a cada episódio:

| Planeta | Ponto de partida |
|---------|------------------|
| Lógica de Programação | [CS2023, ACM/IEEE](https://csed.acm.org/knowledge-areas/), área de fundamentos de programação |
| Organização Estruturada de Computadores | *Organização Estruturada de Computadores*, Tanenbaum. O nome do planeta é o título do livro, organizado em níveis |
| Sistemas Operacionais | *Sistemas Operacionais Modernos*, Tanenbaum |
| Redes de Computadores | *Redes de Computadores*, Tanenbaum; *Redes de Computadores e a Internet*, Kurose e Ross; RFCs |
| Estrutura de Dados e Algoritmos | *Algoritmos: Teoria e Prática*, CLRS |
| Python | Documentação oficial em docs.python.org |
| Java | Java Language Specification e JVM Specification |
| HTML | WHATWG HTML Living Standard e MDN |
| CSS | Especificações do W3C e MDN |
| JS | Especificação ECMAScript e MDN |
| Código Limpo | *Código Limpo*, Robert C. Martin |
| Engenharia de Software | *Engenharia de Software*, Sommerville; SWEBOK |
| Inteligência Artificial | *Inteligência Artificial*, Russell e Norvig; *Deep Learning*, Goodfellow et al. |

O [CS2023](https://csed.acm.org/knowledge-areas/) tem 17 áreas de conhecimento e serve para checar se algo importante ficou de fora.

## Limitações desta pesquisa

- O YouTube não entrega o conteúdo dos vídeos às ferramentas de pesquisa. A descrição do estilo vem do site oficial e de resumos de terceiros. Os exemplos em `referencias/` vão corrigir isso.
- Muitas comparações de ferramentas vêm de blogs, e não encontramos comparação de qualidade focada em pt-BR. Por isso as vozes foram testadas aqui.
- Licenças mudam. Vale reconferir antes de monetizar. Isto não é aconselhamento jurídico.

## Decisão: jogo em Three.js

O Guilherme pediu um jogo, não vídeos, e escolheu pilotar.

| Item | Escolha | Por quê |
|------|---------|---------|
| Motor 3D | [Three.js](https://threejs.org/) 0.187.0, licença MIT | Gratuito, roda no navegador e é a mesma tecnologia das desmontagens interativas do Branch Education |
| Instalação | Copiado para `jogo/vendor/three`, só o necessário | Funciona sem internet e sem etapa de build |
| Servidor | `jogo/servidor.mjs`, sem dependências, só em `127.0.0.1` | Navegadores bloqueiam módulos JavaScript abertos direto de um arquivo |
| Teste | `playwright-core` com o Chrome instalado | Aperta teclas reais e captura a tela usando a GPU do computador |
| Voz | Kokoro `pm_alex`, em MP3 por estação | Mantém a voz escolhida, e o áudio fica no repositório porque o jogo precisa dele |

A engine Godot foi considerada apenas mentalmente, sem teste: exigiria instalar um editor e reconstruir o que já existe na web. Se o jogo crescer além do que o navegador aguenta, vale reavaliar.
