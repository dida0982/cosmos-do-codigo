# Referências de formato

Coloque aqui os vídeos de exemplo. Esta pasta só tem este arquivo no Git: vídeos e quadros ficam fora do repositório, porque são material de terceiros usado apenas como referência.

Para analisar um vídeo, o Claude extrai quadros:

```bash
ffmpeg -i video.mp4 -vf "fps=1/10,scale=960:-1" quadros/%04d.jpg
```

Depois ele observa enquadramento, cores, ritmo, rótulos e transições, e registra as conclusões em `docs/BIBLIA_DO_FORMATO.md`.
