"""Gera a música do espaço: composição original do projeto, em estilo de jogos antigos.

Nenhuma melodia vem de jogo existente. A composição está aqui em texto, então pode ser ajustada.
Uso, de dentro de ferramentas/musica:
  uv run --no-project --python 3.11 --with numpy --with soundfile python gerar_musica.py saida.wav
Depois, converta para Ogg, que repete sem emenda:
  ffmpeg -y -i saida.wav -c:a libvorbis -q:a 5 ../../godot/conteudo/musica/espaco.ogg
"""
import sys

import numpy as np
import soundfile as sf

TAXA = 44100
BPM = 66
COLCHEIA = 60 / BPM / 2

F = [53, 57, 60, 64]
C = [48, 55, 60, 64]
Dm = [50, 57, 60, 65]
G = [55, 59, 62, 65]
Am = [45, 57, 60, 64]
Em = [52, 55, 59, 62]
ACORDES = [F, C, Dm, G, F, Am, Dm, G, Am, Em, F, C, Dm, Am, F, G]
ARPEJO = [0, 2, 1, 3, 2, 1, 3, 2]

# [colcheia em que começa, nota MIDI, duração em colcheias]
MELODIA = [
    [0, 81, 3], [3, 79, 1], [4, 76, 4],
    [8, 79, 2], [10, 76, 2], [12, 74, 4],
    [16, 77, 3], [19, 76, 1], [20, 74, 2], [22, 69, 2],
    [24, 71, 2], [26, 74, 2], [28, 79, 4],
    [32, 81, 2], [34, 84, 2], [36, 81, 2], [38, 79, 2],
    [40, 76, 4], [44, 79, 2], [46, 76, 2],
    [48, 74, 3], [51, 72, 1], [52, 69, 4],
    [56, 71, 4], [60, 74, 4],
    [64, 72, 3], [67, 76, 1], [68, 81, 4],
    [72, 79, 3], [75, 76, 1], [76, 71, 4],
    [80, 72, 2], [82, 77, 2], [84, 81, 2], [86, 84, 2],
    [88, 79, 6], [94, 76, 2],
    [96, 77, 2], [98, 76, 2], [100, 74, 4],
    [104, 72, 2], [106, 76, 2], [108, 69, 4],
    [112, 69, 2], [114, 72, 2], [116, 77, 4],
    [120, 74, 4], [124, 71, 2], [126, 74, 2],
]
TOTAL = len(ACORDES) * 8
AMOSTRAS = int(round(TOTAL * COLCHEIA * TAXA))


def frequencia(midi):
    return 440 * 2 ** ((midi - 69) / 12)


def onda(tipo, fase):
    """Formas com poucos harmônicos: soam como consoles antigos, sem agredir o ouvido."""
    if tipo == "seno":
        return np.sin(fase)
    if tipo == "triangulo":
        return sum(((-1) ** k) * np.sin((2 * k + 1) * fase) / (2 * k + 1) ** 2 for k in range(5)) * 8 / np.pi ** 2
    if tipo == "quadrada":
        return sum(np.sin((2 * k + 1) * fase) / (2 * k + 1) for k in range(4)) * 4 / np.pi
    raise ValueError(tipo)


def tocar(destino, inicio, midi, duracao, tipo, volume, vibrato=False):
    """Soma a nota em `destino`. O que passa do fim volta para o começo, e a repetição fica sem emenda."""
    cauda = 0.5
    n = int((duracao + cauda) * TAXA)
    t = np.arange(n) / TAXA
    freq = frequencia(midi)
    fase = 2 * np.pi * freq * t
    if vibrato and duracao > COLCHEIA * 1.5:
        rampa = np.clip((t - duracao * 0.45) / (duracao * 0.35), 0, 1)
        desvio = 0.0023 * rampa * np.sin(2 * np.pi * 5 * t)
        fase = 2 * np.pi * freq * np.cumsum(1 + desvio) / TAXA
    ataque = np.clip(t / min(0.03, duracao / 3), 0, 1)
    sustento = 0.55 + 0.45 * np.exp(-t / (duracao * 0.35))
    queda = np.where(t < duracao, 1.0, np.exp(-(t - duracao) / 0.12))
    sinal = onda(tipo, fase) * ataque * sustento * queda * volume
    indices = (int(inicio * TAXA) + np.arange(n)) % AMOSTRAS
    np.add.at(destino, indices, sinal)


def eco_circular(sinal, atraso, retorno, mistura):
    """Eco que também dá a volta na música, para não haver corte na repetição."""
    n = int(atraso * TAXA)
    saida = np.zeros_like(sinal)
    atual = sinal.copy()
    ganho = mistura
    for _ in range(6):
        atual = np.roll(atual, n)
        saida += atual * ganho
        ganho *= retorno
    return saida


def principal():
    seco = np.zeros(AMOSTRAS)
    com_eco = np.zeros(AMOSTRAS)
    for n in range(TOTAL):
        t = n * COLCHEIA
        compasso, dentro = divmod(n, 8)
        acorde = ACORDES[compasso]
        if dentro == 0:
            tocar(seco, t, acorde[0] - 12, COLCHEIA * 7, "triangulo", 0.17)
            for m in acorde[1:]:
                tocar(seco, t, m, COLCHEIA * 7.5, "seno", 0.028)
        tocar(com_eco, t, acorde[ARPEJO[dentro]] + 12, COLCHEIA * 1.2, "triangulo", 0.05)
    for inicio, midi, duracao in MELODIA:
        tocar(com_eco, inicio * COLCHEIA, midi, duracao * COLCHEIA, "quadrada", 0.038, vibrato=True)

    mistura = seco + com_eco + eco_circular(com_eco, COLCHEIA * 3, 0.34, 0.5)
    pico = np.abs(mistura).max()
    mistura = mistura / pico * 0.6
    sf.write(sys.argv[1], mistura, TAXA, subtype="PCM_16")
    print(f"{sys.argv[1]}: {AMOSTRAS / TAXA:.1f} s, pico original {pico:.3f}")


if __name__ == "__main__":
    principal()
