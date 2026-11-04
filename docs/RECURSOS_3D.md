# Recursos 3D e referências

Lista separada pelo Guilherme em 04/11/2026. Serve de consulta. **Nada daqui foi baixado ainda**, e o jogo atual usa só formas geradas por código.

## Antes de usar um modelo

1. Confira a licença **do item**, na página dele. A licença de um site não vale para tudo que está lá.
2. CC0 não exige crédito. CC-BY exige crédito. Registre o crédito de todo modelo CC-BY.
3. Registre no repositório de onde veio cada arquivo, com a licença e a data.
4. Evite modelos com marcas ou produtos reais, a menos que a licença e a marca permitam.

## Onde baixar

| Site | Licença indicada | Bom para | Conferido em 04/11/2026 |
|------|------------------|----------|-------------------------|
| [Kenney](https://kenney.nl/support) | CC0 | Kits estilizados: móveis, sci-fi, computadores | Página cita CC0 |
| [Quaternius](https://quaternius.com/) | CC0 | Robôs, sci-fi, personagens | Página cita CC0 |
| [Poly Haven](https://polyhaven.com/license) | CC0 | Texturas e HDRIs de iluminação | Página cita CC0 |
| [ambientCG](https://ambientcg.com/license) | CC0 | Texturas PBR: metal, silício, placa | Página cita CC0 |
| [Poly Pizza](https://poly.pizza/) | CC0 ou CC-BY | Modelos leves, low-poly | Site abre. Licença por item |
| [Sketchfab](https://sketchfab.com/licenses) | Varia por item | Peças realistas: CPU, placa-mãe, GPU | Filtrar por CC0 ou CC-BY |
| [Mixamo](https://www.mixamo.com/) | Grátis, com conta Adobe | Personagem animado | Site abre. Termos **não** conferidos |
| Spline Community | Remixável, segundo a lista | Cenas 3D para web | **Não** conferido |

## Modelos que podem ser úteis

- **Hardware:** CPU, placa-mãe, RAM, GPU, SSD, HD, fonte, cooler
- **Microscópico:** transistor, die de silício, wafer
- **Redes e infraestrutura:** rack de servidor, roteador, cabo de rede
- **Periféricos:** teclado, monitor, computador retrô
- **Sistemas operacionais e IA:** Tux (Linux), robô, cérebro

## Ordem do mais baixo ao mais alto nível

Sugestão para organizar os temas de **Organização Estruturada de Computadores** e planetas vizinhos:

1. Elétrons e transistores: a chave liga e desliga
2. Portas lógicas: AND, OR e NOT com transistores
3. CPU: ULA, registradores, clock e o ciclo de buscar, decodificar e executar
4. Memória: registradores, cache, RAM e SSD
5. Placa-mãe: barramentos como estradas
6. Sistema operacional: kernel, processos e arquivos
7. Programação: código, compilador e instruções de máquina
8. Redes e internet: pacotes entre servidores
9. IA: neurônios artificiais, treino e GPU fazendo contas em paralelo

Alguns itens têm planeta próprio no [mapa](../universo/MAPA.md), então viram pontes em vez de temas repetidos.

## Referências para acertar o funcionamento

- [Visual 6502](http://www.visual6502.org/): simulação de um processador real, transistor por transistor
- [Nand2Tetris](https://www.nand2tetris.org/): constrói um computador do zero, a partir da porta NAND
- Wikimedia Commons: diagramas de arquitetura. A licença varia por arquivo
- Branch Education e Ben Eater: referência de explicação, **nunca** para copiar

## Recursos para o Godot

Segunda lista do Guilherme, de 04/11/2026. Veio de outra ferramenta, com links que não foram conferidos um a um. **Confira licença, preço e manutenção antes de instalar.**

### Ferramentas para o Claude

- **Coding-Solo/godot-mcp** (indicado como MIT): abre o editor, roda o jogo e lê erros. Alternativas: bradypp/godot-mcp e satelliteoflove/godot-mcp
- **GDAI MCP** (indicado como pago, US$ 19): captura telas e simula teclado. Hoje `ferramentas/teste/testar_godot.ps1` já faz isso de graça
- **Godot-Skills, GodotPrompter, godot-gdscript-patterns, godot-best-practices:** instruções para agentes
- **GUT:** testes automáticos em GDScript. Bom para a lógica de progresso
- **Godogen:** gera projetos inteiros, mas em C# e com chaves de API pagas, segundo a lista. Não serve para este projeto

### Visual

- **WorldEnvironment:** glow e tonemap ACES já estão em uso
- **Planetas:** Zylann/solar_system_demo (atmosferas e pouso), artigo de clayjohn sobre sistema solar procedural, 3D Planet Generator
- **Shaders:** godotshaders.com, GDQuest godot-shaders, GDQuest stylized sky
- **Listas:** awesome-godot, godot shader collection
- **Espaço:** Spacescape e skyboxeditor (céu), Solar System Scope (texturas de planetas)
- **Modelos:** Kenney Space Kit e Space Station Kit, Quaternius, Poly Pizza, awesome-cc0
- **Personagem:** Mixamo com AnimationPlayer. Os termos do Mixamo não foram conferidos
- **IAs que geram modelos:** Hunyuan3D, TRELLIS, Meshy e Tripo. Confira os direitos sobre o resultado de cada uma
- **Som:** sfxr.me, jfxr, Freesound (licença por arquivo)

### Referências para explicar

CNN Explainer, Transformer Explainer, TensorFlow Playground e Explorable Explanations. Servem de inspiração e não devem ser copiadas.

### Ideias para decidir com o Guilherme

Estas sugestões mudam o formato e **ainda não foram adotadas**:

- **Micro-interação em cada estação** (escolher, ordenar, arrastar), em vez de só segurar a seta
- **Quiz curto no fim de cada tema**, com som e partícula em acerto e erro
- **Crédito de cada ativo** em `godot/CREDITS.md`: esta deve ser adotada quando entrar o primeiro ativo externo
- **Cada estação como cena `.tscn`:** hoje as estações são criadas por código. Só vale mudar se o editor visual passar a ser usado

### Melhorias visuais candidatas

Atmosfera com Fresnel na borda dos planetas, céu com nebulosa, rastro de partículas no turbo e nave em modelo `.glb`.

