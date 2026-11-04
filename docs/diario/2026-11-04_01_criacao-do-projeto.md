# 04/11/2026: criação do projeto

## Passo a passo

Reconstruído em 04/11/2026 a partir do histórico da sessão, depois que o Guilherme pediu o passo a passo de tudo.

### 1. Conferir o computador

Verifiquei com `Get-Command` quais programas já existiam (`git`, `gh`, `code`, `python`, `ffmpeg`, `blender`, `winget`, `uv` e outros) e olhei o hardware: RTX 2060 de 6 GB, Ryzen 5 5500, 32 GB de RAM e 393 GB livres.

### 2. Pesquisar

Pesquisei ferramentas gratuitas, vozes em português e o formato do Branch Education. O resultado está em [PESQUISA.md](../PESQUISA.md).

### 3. Instalar os programas

Rodei `winget install --id <programa> -e --silent` para cada programa, aceitando os termos de instalação como parte do pedido de baixar tudo:

- `astral-sh.uv`
- `Gyan.FFmpeg`
- `BlenderFoundation.Blender` (5.2.3 LTS)
- `KDE.Kdenlive`
- `Audacity.Audacity`

Também instalei a extensão Blender Development no VS Code.

### 4. Criar a base do projeto

Criei `C:\Users\dida0\cosmos-do-codigo` com `CLAUDE.md`, `README.md`, o pedido original, o mapa dos 14 planetas, o cânone, a Bíblia do Formato, o comando `/novo-episodio`, o script de voz e as configurações do projeto.

### 5. Criar o repositório

Confirmei com `gh repo view` que o nome estava livre. Depois, rodei `git init -b main`, `git add -A`, fiz o commit e criei o repositório privado com `gh repo create`.

### 6. Gerar as amostras de voz

1. Escrevi a narração de teste em `episodios/00-prologo/narracao.txt`.
2. Gerei uma amostra com cada motor usando `gerar_voz.py`: Kokoro, Chatterbox, Piper e edge-tts.
3. Transcrevi as amostras com Whisper para ver quais palavras saíram erradas.

### 7. Criar a cena e revisar as prévias

1. Escrevi a cena em `ferramentas/blender/prologo.py`.
2. Renderizei mosaicos de quadros de prévia e olhei as imagens.
3. Corrigi os problemas listados abaixo e renderizei de novo, várias vezes.

### 8. Analisar o Branch Education

Coletei a lista de vídeos do canal e as legendas do vídeo das CPUs, calculei as palavras por minuto e montei mosaicos com cerca de 100 miniaturas públicas do vídeo. Também abri o site, o Instagram e o Patreon, e procurei um GitHub oficial. O resultado está em [ANALISE_BRANCH.md](../ANALISE_BRANCH.md).

### 9. Renderizar o vídeo de teste

Rodei os comandos da seção abaixo para gerar `renders/prologo_teste.mp4`, que fica fora do Git. Conferi o quadro de 9 s depois de tirar as sombras, porque elas pareciam crateras nos planetas.

### 10. Publicar e abrir o VS Code

1. Fiz os commits e o push para o GitHub.
2. Abri a pasta do projeto no VS Code.
3. Disparei o link `vscode://anthropic.claude-code/open?prompt=...` para preencher a primeira mensagem. Não confirmei se o painel abriu com o texto.

## Comandos principais

```bash
winget install --id BlenderFoundation.Blender -e
gh repo create cosmos-do-codigo --private --source . --remote origin --push
uv run --no-project --python 3.11 --with "kokoro>=0.9" --with soundfile --with numpy python gerar_voz.py episodios/00-prologo/narracao.txt saida.wav --motor kokoro
blender -b -P ferramentas/blender/prologo.py -- --audio saida.wav --tempos saida.tempos.json --saida renders/prologo_quadros
ffmpeg -framerate 30 -i renders/prologo_quadros/%04d.png -i saida.wav -c:v libx264 -crf 18 -pix_fmt yuv420p -c:a aac -shortest renders/prologo_teste.mp4
```

## Resultados medidos

**Render do teste (EEVEE, 1280x720, 30 fps, cena simples, RTX 2060):** 801 quadros em 6,9 min, ou 0,52 s por quadro. Cenas reais serão mais pesadas, então isso é um piso, não uma previsão.

**Vozes.** A checagem foi feita transcrevendo o áudio com Whisper, o que mede só se dá para entender, não se a voz é agradável:

| Voz | Duração | Problema na transcrição |
|-----|---------|-------------------------|
| Kokoro `pm_alex` | 26,7 s | Nenhuma palavra errada. A pergunta final saiu como afirmação |
| Chatterbox `pt` | 25,7 s | "da lógica" virou "se a gente dá lógico" |
| edge-tts Antonio | 30,5 s | "Cosmos" virou "Cósmoles" (pode ser erro do transcritor) |
| Piper `faber` | 21,8 s | "segredo" virou "seguido" |

As amostras estão em `ferramentas/voz/amostras/` (fora do Git). A escolha da voz está em [2026-11-04_02_escolha-da-voz.md](2026-11-04_02_escolha-da-voz.md).

## Problemas encontrados e correções

| Problema | Causa | Correção |
|----------|-------|----------|
| uv falhou com "Missing expected target directory" | O app do Claude no Windows redireciona gravações em `AppData` | Python e modelos foram para `C:\Users\dida0\.cosmos-do-codigo\`, configurado em `.claude/settings.json`. Também removi a junction quebrada |
| Blender deu `KeyError "W"` | A entrada W só existe depois de escolher o ruído 4D | Definir `noise_dimensions="4D"` antes de usar a entrada |
| Quadro vazio, câmera atravessando planeta, rótulos cortados e planetas escuros | Foram revelados pelas prévias, antes do render final | Paradas nos planetas citados, trajeto em arco por cima, rótulos animados e uma luz presa à câmera |
| Sombras pareciam crateras | Um planeta projetava sombra no outro | `use_shadow = False` nas duas luzes |
| Script quebrado por uma troca de texto minha | Um `Replace` com "XX" alterou o que não devia | Corrigido com Edit |
| Chatterbox deu `NoneType` na marca d'água | Incompatibilidade com versões novas do `setuptools` | Usar `setuptools<81` |
| Surgiu o arquivo `ferramentas/voz/0.9` | O `cmd` entendeu `<` e `>=` como redirecionamento | Removido com `git rm`. Tinha 3.588 bytes, e eu o havia chamado de vazio por engano |
| `Remove-Item` foi bloqueado pela trava de segurança | Apagar arquivos exige cuidado nesta sessão | Gravei os novos quadros em outras pastas, sem apagar nada |

## Não testado

- Servidor MCP do Blender: configurado em `.mcp.json`, mas o add-on não foi instalado nem testado.
- Se o Chatterbox usou a GPU.
- Exportação para Three.js.
- Música e efeitos sonoros: o vídeo de teste só tem narração.
