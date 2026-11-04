"""Gera os efeitos sonoros curtos dos desafios: originais, sintetizados aqui.

Uso, de dentro de ferramentas/musica:
  uv run --no-project --python 3.11 --with numpy --with soundfile python gerar_efeitos.py ../../godot/conteudo/efeitos
"""
import sys
from pathlib import Path

import numpy as np
import soundfile as sf

TAXA = 44100


def nota(midi, duracao, volume=0.3):
    t = np.arange(int(duracao * TAXA)) / TAXA
    f = 440 * 2 ** ((midi - 69) / 12)
    sinal = np.sin(2 * np.pi * f * t) + 0.3 * np.sin(2 * np.pi * f * 3 * t) / 3
    return sinal * np.minimum(t / 0.01, 1) * np.exp(-t / (duracao * 0.5)) * volume


def principal():
    pasta = Path(sys.argv[1])
    pasta.mkdir(parents=True, exist_ok=True)
    acerto = np.concatenate([nota(72, 0.11), nota(76, 0.11), nota(79, 0.11), nota(84, 0.42)])
    erro = np.concatenate([nota(55, 0.16, 0.25), nota(51, 0.34, 0.25)])
    sf.write(pasta / "acerto.wav", acerto, TAXA, subtype="PCM_16")
    sf.write(pasta / "erro.wav", erro, TAXA, subtype="PCM_16")
    print("efeitos gerados")


if __name__ == "__main__":
    principal()
