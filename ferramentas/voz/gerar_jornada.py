"""Gera um áudio por estação de uma jornada do jogo, com a voz da série (Kokoro pm_alex).

Uso, de dentro de ferramentas/voz:
  uv run --no-project --python 3.11 --with "kokoro>=0.9" --with soundfile --with numpy python gerar_jornada.py ../../godot/conteudo/jornadas/ia-chatbot.json ../../godot/conteudo/audio/ia-chatbot
Para gerar só uma estação, acrescente o id dela como terceiro argumento.
Com --en, usa a voz em inglês (Kokoro am_michael) e a pronúncia de pronuncia_en.json.
Cria <saida>/<id da estação>.wav. Depois, converta para MP3 com o ffmpeg (veja CLAUDE.md).
"""
import json
import sys
from pathlib import Path

import numpy as np
import soundfile as sf
from gerar_voz import PAUSA_FRASE, aplicar_pronuncia, dividir, motor_kokoro


def principal():
    ingles = "--en" in sys.argv
    args = [a for a in sys.argv[1:] if a != "--en"]
    jornada = json.loads(Path(args[0]).read_text(encoding="utf-8"))
    saida = Path(args[1])
    saida.mkdir(parents=True, exist_ok=True)
    falar = motor_kokoro("am_michael", "a") if ingles else motor_kokoro()
    pronuncia = "pronuncia_en.json" if ingles else "pronuncia.json"
    somente = args[2] if len(args) > 2 else None
    for estacao in jornada["estacoes"]:
        if somente and estacao["id"] != somente:
            continue
        blocos, taxa = [], 24000
        for frase, _ in dividir(estacao["narracao"]):
            audio, taxa = falar(aplicar_pronuncia(frase, pronuncia))
            blocos += [audio, np.zeros(int(PAUSA_FRASE * taxa), dtype=audio.dtype)]
        destino = saida / f"{estacao['id']}.wav"
        juntos = np.concatenate(blocos)
        sf.write(destino, juntos, taxa, subtype="PCM_16")
        print(f"{destino}: {len(juntos) / taxa:.1f} s")


if __name__ == "__main__":
    principal()
