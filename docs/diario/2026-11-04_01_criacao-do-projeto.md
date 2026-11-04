# 04/11/2026: criação do projeto

## O que foi feito

1. Pesquisa de ferramentas gratuitas, vozes em português e do formato do Branch Education ([PESQUISA.md](../PESQUISA.md) e [ANALISE_BRANCH.md](../ANALISE_BRANCH.md)).
2. Instalação via `winget`: Blender 5.2.3 LTS, FFmpeg, uv, Kdenlive e Audacity. Extensão do VS Code: Blender Development.
3. Criação da base do projeto e do repositório privado `dida0982/cosmos-do-codigo`.
4. Teste de 4 motores de voz.
5. Teste completo: narração → cena 3D → vídeo em `renders/prologo_teste.mp4` (fora do Git).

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

A escolha final depende do ouvido do Guilherme. As amostras estão em `ferramentas/voz/amostras/` (fora do Git).

## Problemas encontrados

- **AppData redirecionado:** o app do Claude no Windows redireciona gravações em `AppData`. Por isso, Python e modelos ficam em `C:\Users\dida0\.cosmos-do-codigo\`, configurado em `.claude/settings.json`.
- **Chatterbox:** precisa de `setuptools<81`, senão a marca d'água falha ao iniciar.
- **Prévias salvaram o trabalho:** elas revelaram quadro vazio, câmera atravessando planeta e rótulos cortados antes do render final.

## Não testado

- Servidor MCP do Blender: configurado em `.mcp.json`, mas o add-on não foi instalado nem testado.
- Se o Chatterbox usou a GPU.
- Exportação para Three.js.
- Música e efeitos sonoros: o vídeo de teste só tem narração.
