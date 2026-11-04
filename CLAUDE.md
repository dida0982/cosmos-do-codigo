# Cosmos do Código: instruções e contexto para o Claude

Responda sempre em **português do Brasil**. Tudo no projeto (roteiros, narração, textos na tela, documentação) é em português.

## O que é este projeto

Uma série de **animações explicativas 3D** sobre computação, no padrão do canal [Branch Education](https://www.youtube.com/@BranchEducation), feita **100% com ferramentas gratuitas**, narrada em português por voz sintética didática.

Tudo acontece dentro de **um universo**: cada assunto é um planeta, o espectador viaja de um mundo para o outro, e **cada episódio novo se conecta com os anteriores**.

O usuário é o Guilherme, brasileiro, programador (C#, .NET, Angular, PHP, Java, Azure, Django) e estudante de EAD no IESB. Ele escolhe um assunto por dia de trabalho e nós produzimos juntos. **Não é para fazer tudo de uma vez.**

## Antes de qualquer trabalho, leia

1. [universo/MAPA.md](universo/MAPA.md): os 14 planetas (nenhum pode ser esquecido) e o status de cada um
2. [universo/CANONE.md](universo/CANONE.md): o que já foi ensinado e as promessas abertas
3. [docs/BIBLIA_DO_FORMATO.md](docs/BIBLIA_DO_FORMATO.md): como um episódio é feito
4. [docs/ANALISE_BRANCH.md](docs/ANALISE_BRANCH.md): o que aprendemos com o Branch Education e as ideias para a série
   [docs/PESQUISA.md](docs/PESQUISA.md): decisões de ferramentas, licenças e fontes
5. [docs/PEDIDO_ORIGINAL.md](docs/PEDIDO_ORIGINAL.md): o pedido do Guilherme, nas palavras dele

## Regras do projeto

- **Continuidade é obrigatória.** A partir do 2º episódio, todo episódio chega voando do planeta anterior e tem ao menos um momento "lembra?" que reutiliza um visual de um episódio passado. Toda ponte vem de um conceito real, nunca forçado.
- **Atualize o cânone ao fechar um episódio:** `universo/CANONE.md` (o que foi ensinado, sementes) e o status em `universo/MAPA.md`.
- **Precisão acima de tudo.** Verifique afirmações técnicas em fontes primárias e liste as fontes em `episodios/<ep>/fontes.md`. Não invente dados.
- **Narração primeiro.** A duração do áudio define o tempo da animação. Nunca o contrário.
- **Veja o que você fez.** Antes de um render final, gere quadros de prévia e olhe as imagens com a ferramenta Read. Depois, peça a aprovação do Guilherme.
- **Só ativos livres.** Nada sem licença clara. Vídeos do Branch Education são apenas referência: nunca copie cenas, textos ou modelos, e nunca os coloque no repositório.
- **Pronúncia:** termos em inglês são corrigidos em `ferramentas/voz/pronuncia.json`.
- **Documentação:** cada sessão de trabalho gera `docs/diario/AAAA-MM-DD_NN_descricao.md` com o passo a passo, os comandos e o resultado.
- **Repositório privado:** `dida0982/cosmos-do-codigo`. Faça commit ao terminar cada etapa. Renders e modelos de voz ficam fora do Git (veja `.gitignore`).

## Comandos

```bash
# Narração. Rode de dentro de ferramentas/voz. A voz definitiva ainda será escolhida pelo Guilherme.
uv run --no-project --python 3.11 --with "kokoro>=0.9" --with soundfile --with numpy python gerar_voz.py <roteiro.txt> <saida.wav> --motor kokoro
# Chatterbox (GPU): --with chatterbox-tts --with "setuptools<81" --with soundfile --with numpy --index https://download.pytorch.org/whl/cu124 --index-strategy unsafe-best-match

# Render sem abrir a interface do Blender
# O executável fica em "C:\Program Files\Blender Foundation\Blender 5.2\blender.exe"
blender -b -P ferramentas/blender/prologo.py -- --audio <narracao.wav> --tempos <narracao.tempos.json> --saida <pasta>

# Juntar quadros e áudio
ffmpeg -framerate 30 -i <pasta>/%04d.png -i <narracao.wav> -c:v libx264 -pix_fmt yuv420p -c:a aac -shortest saida.mp4
```

Slash command do projeto: `/novo-episodio <planeta>`.

## Blender ao vivo (opcional)

`.mcp.json` registra o servidor `blender` (MCP for Blender). **Ainda não testado.** Na primeira vez, rode `uvx mcp-for-blender install-addon` e ative o add-on nas preferências. Para ele funcionar, no Blender: tecla `N` → aba **MCP for Blender** → **Start MCP Server**. O caminho principal continua sendo scripts `bpy`, porque são reproduzíveis e versionáveis. O MCP serve para ajustar e inspecionar cenas. Ele executa Python sem restrições, então só deve ser ligado quando for usado, sempre em `localhost`.

## Estado atual e próximo passo

Leia a seção "Estado atual" de [universo/MAPA.md](universo/MAPA.md). O Guilherme vai trazer vídeos de exemplo para `referencias/`: extraia quadros com ffmpeg, analise-os e refine a Bíblia do Formato com o que observar.
