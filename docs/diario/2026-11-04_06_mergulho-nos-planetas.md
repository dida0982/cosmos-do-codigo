# 04/11/2026: teste do mergulho nos planetas

O Guilherme pediu "um universo 3d onde eu va entrendo dentro de cada planeta e va desenvolvendo la dentro navas ilustracoes sobre os assuntos". Depois, pediu para abrir o projeto e testar na prática.

Entendi o pedido como vídeo, no padrão do Branch Education. Um universo em que ele mesmo controla o voo ainda é uma pergunta aberta para ele.

## Passo a passo

1. Li a Bíblia do Formato, a análise do Branch Education e `ferramentas/blender/prologo.py`. A Bíblia previa uma "superfície", mas não a entrada no planeta.
2. Escrevi a narração de teste em `episodios/00-teste-mergulho/narracao.txt`, usando o interior de Lógica de Programação (trilhos, se/senão e laço).
3. Gerei a voz com Kokoro `pm_alex`, de dentro de `ferramentas/voz`. Resultado: 36,9 s e 10 frases.

   ```powershell
   uv run --no-project --python 3.11 --with "kokoro>=0.9" --with soundfile --with numpy python gerar_voz.py ..\..\episodios\00-teste-mergulho\narracao.txt ..\..\renders\mergulho\narracao.wav
   ```

4. Em `prologo.py`, troquei a chamada final por `if __name__ == "__main__":`, para reaproveitar as funções sem renderizar o prólogo. Não renderizei o prólogo de novo depois dessa mudança.
5. Criei `ferramentas/blender/mergulho.py`: planeta oco, nuvens coladas na câmera para cobrir a travessia, chão, trilhos, trem, sinal e rótulos. Os tempos vêm das frases da narração.
6. Renderizei prévias com `--segundos`, em 640x360, e olhei os mosaicos.
7. Fiz o render completo e juntei com o áudio:

   ```powershell
   & $blender -b -P ferramentas/blender/mergulho.py -- --audio renders/mergulho/narracao.wav --tempos renders/mergulho/narracao.tempos.json --saida renders/mergulho/quadros
   ffmpeg -y -loglevel error -framerate 30 -i renders/mergulho/quadros/%04d.png -i renders/mergulho/narracao.wav -c:v libx264 -pix_fmt yuv420p -c:a aac -shortest renders/mergulho_teste.mp4
   ```

8. Extraí quadros do vídeo final para conferir, medi o áudio com `volumedetect` e abri o vídeo no Chrome.
9. Atualizei `docs/PEDIDO_ORIGINAL.md`, `docs/BIBLIA_DO_FORMATO.md` (seção "O mergulho no planeta") e `universo/MAPA.md`.

## Erros e correções

| Erro | Causa | Correção |
|------|-------|----------|
| O Bash recusou o primeiro comando de escrita (`unexpected EOF`) | Problema de aspas no comando | Criei o script com a ferramenta de escrita |
| A prévia terminou sem nenhum PNG na pasta | Caminho relativo: o Blender salvou em `C:\renders`, na raiz do disco | `Path(args.saida).resolve()` em `mergulho.py` |
| Primeiro mosaico: interior sem cara de planeta, trem cortado, luzes estouradas, rótulos ruins | Câmera olhando para baixo e emissão alta demais | Sol interno, silhuetas no horizonte, céu em degradê, lente de 26 mm, câmera mais baixa, menos emissão, rótulos reposicionados |
| A remoção de `C:\renders` foi bloqueada pela verificação de segurança | É uma pasta na raiz do disco | Não contornei o bloqueio. A remoção fica com o Guilherme |
| O bloqueio derrubou o comando inteiro, e os ajustes não entraram | Remoção e ajustes estavam no mesmo comando | Rodei os ajustes em separado. A pasta `previa2` saiu sem ajustes, e a boa é a `previa3` |
| `uv: command not found` no Bash | O `PATH` do Bash não inclui o uv | Rodei pelo PowerShell com o `PATH` atualizado |
| `ffmpeg` recusou `-vsync` | A opção não existe mais nesta versão | Usei `-fps_mode vfr` |

## Resultado

- `renders/mergulho_teste.mp4`: 36,9 s, 1280x720, 1.108 quadros, render de 685 s (cerca de 0,6 s por quadro). Volume máximo de -6,1 dB.
- O vídeo está aberto no Chrome e aguarda a avaliação do Guilherme.

## Limitações conhecidas

- A cena é um teste de formato, não um episódio. O roteiro não passou pela etapa de fontes.
- As cores de sim e não são provisórias e não entraram no cânone.
- Modelos simples: trem de caixas e blocos no horizonte.
- Não há design de som.
- `prologo.py` não usa caminho absoluto em `--saida`, então pode ter o mesmo problema de salvar na raiz do disco. Não alterei isso.
- Sobrou a pasta `C:\renders\mergulho\previa1`, com 16 PNGs de prévia gerados por engano. Ela está fora do projeto e pode ser apagada.
