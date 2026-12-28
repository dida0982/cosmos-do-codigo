# Cosmos do Código: instruções e contexto para o Claude

Responda sempre em **português do Brasil**. Tudo no projeto (roteiros, narração, textos na tela, documentação) é em português.

## O que é este projeto

Um **jogo 3D educativo** sobre computação, feito no **Godot 4** e **100% com ferramentas gratuitas**. **Não é uma série de vídeos.** Foi o Guilherme quem corrigiu isso, em 04/11/2026.

- **No espaço, o jogador pilota uma nave** entre os planetas. Cada planeta é um assunto.
- **Na superfície, o jogador pousa e anda a pé** até o portal do tema que quiser. **Um planeta tem vários temas.**
- **Dentro de um tema, o jogador é parte da explicação**, e o tema pode ter desafios e um quiz. No chatbot, ele é a mensagem: segura a seta, atravessa celular, internet, servidor Python, RAG, banco de dados e modelo, e sai do outro lado como a resposta. Depois, volta à superfície.
- **Cada planeta concluído acende** e liga suas pontes aos outros, até o jogador formar o próprio cosmos.
- A narração é em português, com voz sintética didática. O padrão de clareza e precisão é o do canal [Branch Education](https://www.youtube.com/@BranchEducation), mas o formato é jogo.

O usuário é o Guilherme, brasileiro, programador (C#, .NET, Angular, PHP, Java, Azure, Django) e estudante de EAD no IESB. Ele escolhe um assunto por dia de trabalho e nós produzimos juntos. **Não é para fazer tudo de uma vez.**

## Antes de qualquer trabalho, leia

1. [universo/MAPA.md](universo/MAPA.md): os planetas (nenhum pode ser esquecido) e o status de cada um
2. [universo/CANONE.md](universo/CANONE.md): o que já foi ensinado e as promessas abertas
3. [docs/BIBLIA_DO_FORMATO.md](docs/BIBLIA_DO_FORMATO.md): como um planeta jogável é feito
4. [docs/ANALISE_BRANCH.md](docs/ANALISE_BRANCH.md): o que aprendemos com o Branch Education e as ideias para a série
   [docs/PESQUISA.md](docs/PESQUISA.md): decisões de ferramentas, licenças e fontes
5. [docs/PEDIDO_ORIGINAL.md](docs/PEDIDO_ORIGINAL.md): o pedido do Guilherme, nas palavras dele
6. [docs/DECISAO_MOTOR.md](docs/DECISAO_MOTOR.md): por que vamos migrar para o Godot 4 e como construir para durar
7. [docs/RECURSOS_3D.md](docs/RECURSOS_3D.md): onde achar modelos e texturas livres, separados pelo Guilherme
8. [docs/PLANETA_LIVRO_IA.md](docs/PLANETA_LIVRO_IA.md): plano do planeta do livro (3ª edição), com um portal por capítulo
   [docs/PLANETA_LIVRO_IA_4.md](docs/PLANETA_LIVRO_IA_4.md): plano do planeta da 4ª edição, feito a partir de fotos do livro físico
9. [docs/PESQUISA_JOGOS_EDUCATIVOS.md](docs/PESQUISA_JOGOS_EDUCATIVOS.md): o que faz um jogo educativo funcionar e as regras para cada portal novo

## Regras do projeto

- **Só o Claude Code mexe neste projeto** (pedido do Guilherme, 04/11/2026). Dois agentes ao mesmo tempo dão conflito. Se aparecerem commits ou arquivos de outro agente, pare e avise antes de continuar.
- **Continuidade é obrigatória.** Todo planeta novo se liga aos anteriores: tem ao menos um momento "lembra?" que reutiliza um objeto de um planeta já feito. Toda ponte vem de um conceito real, nunca forçado.
- **Atualize o cânone ao fechar um planeta:** `universo/CANONE.md` (o que foi ensinado, sementes) e o status em `universo/MAPA.md`.
- **Precisão acima de tudo.** Verifique afirmações técnicas em fontes primárias e liste as fontes em `godot/conteudo/jornadas/<jornada>.fontes.md`. Não invente dados. Exemplos fictícios precisam estar marcados como tais.
- **O jogador controla o tempo.** A animação não depende da duração do áudio: cada estação fica parada até ele apertar a seta.
- **Jogue o que você fez.** Antes de mostrar ao Guilherme, rode `ferramentas/teste/testar_godot.ps1` e olhe as capturas com a ferramenta Read. Teste automático não avalia a sensação de jogar nem a pronúncia: isso é com ele.
- **Livro de IA, 4ª edição:** o Guilherme manda fotos de cada capítulo e do resumo. As fotos ficam em `referencias/livro-ia-4/` (fora do Git). Leia todas antes do roteiro, peça de novo as que faltarem ou estiverem ilegíveis, use palavras próprias e traga mecânicas diferentes das do portal equivalente da 3ª edição.
- **Livro de IA:** usamos a 3ª edição, por decisão do Guilherme. O material de consulta fica em `referencias/`, fora do Git, e a narração usa palavras próprias. Leia o capítulo inteiro antes de propor o roteiro do portal e **confira sempre se a informação continua correta hoje**, corrigindo a narração e registrando a fonte.
- **Só ativos livres.** Nada sem licença clara. Vídeos do Branch Education são apenas referência: nunca copie cenas, textos ou modelos, e nunca os coloque no repositório.
- **Pronúncia:** termos em inglês são corrigidos em `ferramentas/voz/pronuncia.json`.
- **Documentação (pedido do Guilherme):** tudo que for feito precisa deixar o passo a passo em `docs/diario/AAAA-MM-DD_NN_descricao.md`, inclusive ações pequenas como um commit ou um push. Registre a ordem dos passos, os comandos, os erros com as correções e o resultado. Um resumo não basta.
- **Repositório público (desde 27/12/2026):** `dida0982/cosmos-do-codigo`. Tudo que entra no Git pode ser lido por qualquer pessoa. Faça commit ao terminar cada etapa e envie ao GitHub com `git push origin main`, como o Guilherme autorizou em 04/11/2026. Renders e modelos de voz ficam fora do Git (veja `.gitignore`).

## Comandos

```powershell
# Jogar: clique duas vezes em jogar.bat. Com o jogo aberto, F5 reinicia e carrega o que mudou.

# Testar jogando, com teclas simuladas e capturas. Depois, olhe as imagens com a ferramenta Read.
powershell -NoProfile -ExecutionPolicy Bypass -File ferramentas\teste\testar_godot.ps1 -Pasta <capturas>
powershell -NoProfile -ExecutionPolicy Bypass -File ferramentas\teste\testar_godot.ps1 -Pasta <capturas> -Estacoes
# Só o planeta da 4ª edição do livro (uns 3 minutos), para conferir um portal novo antes do teste completo
powershell -NoProfile -ExecutionPolicy Bypass -File ferramentas\teste\testar_godot.ps1 -Pasta <capturas> -Livro4
# Entra direto no portal mais novo da 3ª edição (troque o tema no bloco --so-livro3 de teste_jogo.gd)
powershell -NoProfile -ExecutionPolicy Bypass -File ferramentas\teste\testar_godot.ps1 -Pasta <capturas> -Livro3

# Narração de um tema. Rode de dentro de ferramentas\voz. A voz é o Kokoro pm_alex, escolhida pelo Guilherme: não troque sem ele pedir.
uv run --no-project --python 3.11 --with "kokoro>=0.9" --with soundfile --with numpy python gerar_jornada.py ..\..\godot\conteudo\jornadas\<jornada>.json ..\..\godot\conteudo\audio\<jornada>
# Em inglês (--en), acrescente --exclude-newer 2026-11-08 depois de "uv run": a versão nova do torch quebrou uma dependência do Kokoro.
# Depois, converta cada .wav para MP3 e apague o .wav
ffmpeg -i <estacao>.wav -codec:a libmp3lame -b:a 96k <estacao>.mp3

# Música e efeitos: veja ferramentas\musica\gerar_musica.py e gerar_efeitos.py
```

O Godot foi instalado com `winget install --id GodotEngine.GodotEngine`. Ele fica em `%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_*`, sem o comando `godot` no PATH. Depois de criar arquivos novos, rode `--headless --path godot --import`, que o teste já faz.

Atalhos para abrir o jogo direto, depois de `--` na linha de comando: `--pousar=14` e `--jornada=ia-chatbot --estacao=3`.

Slash command do projeto: `/novo-planeta <planeta ou tema>`.

## Blender ao vivo (opcional)

`.mcp.json` registra o servidor `blender` (MCP for Blender). **Ainda não testado.** Na primeira vez, rode `uvx mcp-for-blender install-addon` e ative o add-on nas preferências. Para ele funcionar, no Blender: tecla `N` → aba **MCP for Blender** → **Start MCP Server**. O jogo não depende do Blender. Ele pode servir para modelar objetos e exportá-los em GLB, se o procedural não bastar. Ele executa Python sem restrições, então só deve ser ligado quando for usado, sempre em `localhost`.

## Estado atual e próximo passo

Leia a seção "Estado atual" de [universo/MAPA.md](universo/MAPA.md). Vídeos de exemplo em `referencias/` servem como referência de clareza e ritmo visual, não de formato.
