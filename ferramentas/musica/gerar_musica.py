"""Gera as músicas do jogo: composições originais do projeto, em estilo de jogos antigos.

Todas são calmas e lentas, a pedido do Guilherme (06/11/2026). Nenhuma melodia vem de jogo existente. As composições estão aqui em texto, então podem ser ajustadas.
- espaco, espaco2, espaco3, espaco4: tocam em sequência no espaço e na abertura.
- superficie1, superficie2: tocam em sequência na superfície dos planetas. Mais calmas e mais baixas.
Dentro dos portais não há música, para não competir com a narração.

Uso, de dentro de ferramentas/musica:
  uv run --no-project --python 3.11 --with numpy --with soundfile python gerar_musica.py <nome> saida.wav
  uv run --no-project --python 3.11 --with numpy --with soundfile python gerar_musica.py todas <pasta>
Depois, converta cada uma para Ogg:
  ffmpeg -y -i saida.wav -c:a libvorbis -q:a 5 ../../godot/conteudo/musica/<nome>.ogg
"""
import sys
from pathlib import Path

import numpy as np
import soundfile as sf

TAXA = 44100

# Acordes em notas MIDI: baixo e três vozes.
F = [53, 57, 60, 64]
C = [48, 55, 60, 64]
Dm = [50, 57, 60, 65]
G = [55, 59, 62, 65]
Am = [45, 57, 60, 64]
Em = [52, 55, 59, 62]
D = [50, 57, 62, 66]
Bm = [47, 54, 59, 62]
Gm = [55, 58, 62, 65]
Bb = [46, 58, 62, 65]
A = [45, 57, 61, 64]
E = [52, 56, 59, 64]
Cmaj7 = [48, 59, 64, 67]
Fmaj7 = [53, 60, 64, 69]

# Cada composição: andamento, acordes (um por compasso de 8 colcheias), padrão do arpejo,
# melodia em [colcheia em que começa, nota MIDI, duração em colcheias] e o timbre de cada parte.
COMPOSICOES = {
    # A primeira música do jogo, de 04/11/2026. Não mudar: o arquivo espaco.ogg já existe.
    "espaco": {
        "bpm": 66,
        "acordes": [F, C, Dm, G, F, Am, Dm, G, Am, Em, F, C, Dm, Am, F, G],
        "arpejo": [0, 2, 1, 3, 2, 1, 3, 2],
        "melodia": [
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
        ],
        "timbre_melodia": "quadrada", "volume_melodia": 0.038, "volume_arpejo": 0.05, "volume": 0.6,
    },
    # Nebulosa: lá menor, devagar, com a melodia em notas longas.
    "espaco2": {
        "bpm": 60,
        "acordes": [Am, F, C, G, Am, F, Em, Em, Dm, Am, F, C, Dm, F, E, E],
        "arpejo": [0, 1, 2, 3, 2, 1, 2, 3],
        "melodia": [
            [0, 76, 4], [4, 72, 2], [6, 74, 2],
            [8, 77, 6], [14, 76, 2],
            [16, 79, 4], [20, 76, 4],
            [24, 74, 6], [30, 71, 2],
            [32, 72, 3], [35, 74, 1], [36, 76, 4],
            [40, 77, 2], [42, 76, 2], [44, 72, 4],
            [48, 71, 8],
            [56, 76, 2], [58, 79, 2], [60, 83, 4],
            [64, 81, 4], [68, 77, 2], [70, 74, 2],
            [72, 76, 6], [78, 72, 2],
            [80, 77, 3], [83, 76, 1], [84, 72, 4],
            [88, 76, 4], [92, 79, 4],
            [96, 77, 4], [100, 74, 2], [102, 77, 2],
            [104, 81, 4], [108, 79, 2], [110, 77, 2],
            [112, 76, 6], [118, 80, 2],
            [120, 76, 8],
        ],
        "timbre_melodia": "triangulo", "volume_melodia": 0.06, "volume_arpejo": 0.035, "volume": 0.6,
    },
    # Órbita: ré maior, calma.
    "espaco3": {
        "bpm": 60,
        "acordes": [D, Bm, G, A, D, Bm, Em, A, G, D, Em, Bm, G, A, D, A],
        "arpejo": [0, 2, 3, 2, 1, 2, 3, 1],
        "melodia": [
            [0, 78, 2], [2, 81, 2], [4, 78, 2], [6, 74, 2],
            [8, 76, 4], [12, 74, 2], [14, 71, 2],
            [16, 74, 3], [19, 76, 1], [20, 79, 4],
            [24, 81, 6], [30, 78, 2],
            [32, 78, 2], [34, 81, 2], [36, 86, 4],
            [40, 83, 4], [44, 81, 2], [46, 78, 2],
            [48, 79, 3], [51, 78, 1], [52, 76, 4],
            [56, 73, 6], [62, 76, 2],
            [64, 79, 4], [68, 78, 2], [70, 76, 2],
            [72, 74, 4], [76, 78, 4],
            [80, 76, 2], [82, 79, 2], [84, 83, 4],
            [88, 81, 3], [91, 79, 1], [92, 78, 4],
            [96, 79, 2], [98, 83, 2], [100, 86, 4],
            [104, 85, 4], [108, 81, 4],
            [112, 78, 6], [118, 76, 2],
            [120, 73, 4], [124, 76, 4],
        ],
        "timbre_melodia": "triangulo", "volume_melodia": 0.055, "volume_arpejo": 0.035, "volume": 0.6,
    },
    # Estrela distante: mi menor, bem lenta, quase só acordes.
    "espaco4": {
        "bpm": 56,
        "acordes": [Em, Cmaj7, G, D, Em, Cmaj7, Am, Bm, Cmaj7, G, Am, Em, Cmaj7, D, Em, Em],
        "arpejo": [0, 1, 3, 2, 3, 1, 2, 3],
        "melodia": [
            [0, 79, 6], [6, 78, 2],
            [8, 76, 8],
            [16, 74, 4], [20, 79, 4],
            [24, 81, 8],
            [32, 83, 6], [38, 81, 2],
            [40, 79, 8],
            [48, 76, 4], [52, 81, 4],
            [56, 78, 8],
            [64, 76, 4], [68, 79, 4],
            [72, 83, 6], [78, 86, 2],
            [80, 84, 8],
            [88, 83, 4], [92, 79, 4],
            [96, 76, 6], [102, 79, 2],
            [104, 78, 8],
            [112, 76, 4], [116, 74, 4],
            [120, 71, 8],
        ],
        "timbre_melodia": "triangulo", "volume_melodia": 0.055, "volume_arpejo": 0.04, "volume": 0.6,
    },
    # Passos: dó maior, leve e calma, para andar pela superfície.
    "superficie1": {
        "bpm": 62,
        "acordes": [C, Am, F, G, C, Am, Dm, G, F, C, Dm, G, Fmaj7, Em, Dm, G],
        "arpejo": [0, 2, 3, 2, 0, 2, 3, 2],
        "melodia": [
            [0, 72, 1], [1, 76, 1], [2, 79, 2], [4, 76, 2], [6, 72, 2],
            [8, 72, 2], [10, 74, 2], [12, 76, 4],
            [16, 77, 2], [18, 76, 2], [20, 74, 2], [22, 72, 2],
            [24, 74, 6],
            [32, 72, 1], [33, 76, 1], [34, 79, 2], [36, 81, 2], [38, 79, 2],
            [40, 76, 4], [44, 72, 4],
            [48, 74, 2], [50, 77, 2], [52, 76, 2], [54, 74, 2],
            [56, 71, 6],
            [64, 69, 2], [66, 72, 2], [68, 77, 4],
            [72, 76, 2], [74, 74, 2], [76, 72, 4],
            [80, 74, 2], [82, 77, 2], [84, 81, 4],
            [88, 79, 6],
            [96, 81, 2], [98, 79, 2], [100, 76, 4],
            [104, 79, 2], [106, 76, 2], [108, 71, 4],
            [112, 74, 2], [114, 72, 2], [116, 69, 4],
            [120, 71, 4], [124, 74, 4],
        ],
        "timbre_melodia": "seno", "volume_melodia": 0.07, "volume_arpejo": 0.03, "volume": 0.5,
    },
    # Clareira: sol maior, tranquila.
    "superficie2": {
        "bpm": 58,
        "acordes": [G, Em, C, D, G, Em, Am, D, C, G, Am, Em, C, D, G, D],
        "arpejo": [0, 3, 2, 1, 2, 3, 2, 1],
        "melodia": [
            [0, 79, 2], [2, 83, 2], [4, 81, 4],
            [8, 79, 2], [10, 76, 2], [12, 74, 4],
            [16, 76, 2], [18, 79, 2], [20, 84, 4],
            [24, 81, 6], [30, 78, 2],
            [32, 79, 4], [36, 83, 4],
            [40, 86, 2], [42, 83, 2], [44, 79, 4],
            [48, 81, 3], [51, 79, 1], [52, 76, 4],
            [56, 78, 6],
            [64, 76, 2], [66, 79, 2], [68, 84, 4],
            [72, 83, 4], [76, 79, 4],
            [80, 81, 2], [82, 79, 2], [84, 76, 4],
            [88, 79, 6], [94, 76, 2],
            [96, 76, 2], [98, 79, 2], [100, 84, 4],
            [104, 81, 2], [106, 78, 2], [108, 74, 4],
            [112, 79, 4], [116, 83, 4],
            [120, 81, 4], [124, 78, 4],
        ],
        "timbre_melodia": "seno", "volume_melodia": 0.07, "volume_arpejo": 0.03, "volume": 0.5,
    },
}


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


def tocar(destino, inicio, midi, duracao, tipo, volume, colcheia, vibrato=False):
    """Soma a nota em `destino`. O que passa do fim volta para o começo, e a repetição fica sem emenda."""
    total = len(destino)
    cauda = 0.5
    n = int((duracao + cauda) * TAXA)
    t = np.arange(n) / TAXA
    freq = frequencia(midi)
    fase = 2 * np.pi * freq * t
    if vibrato and duracao > colcheia * 1.5:
        rampa = np.clip((t - duracao * 0.45) / (duracao * 0.35), 0, 1)
        desvio = 0.0023 * rampa * np.sin(2 * np.pi * 5 * t)
        fase = 2 * np.pi * freq * np.cumsum(1 + desvio) / TAXA
    ataque = np.clip(t / min(0.03, duracao / 3), 0, 1)
    sustento = 0.55 + 0.45 * np.exp(-t / (duracao * 0.35))
    queda = np.where(t < duracao, 1.0, np.exp(-(t - duracao) / 0.12))
    sinal = onda(tipo, fase) * ataque * sustento * queda * volume
    indices = (int(inicio * TAXA) + np.arange(n)) % total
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


def gerar(nome, saida):
    c = COMPOSICOES[nome]
    colcheia = 60 / c["bpm"] / 2
    acordes = c["acordes"]
    total = len(acordes) * 8
    amostras = int(round(total * colcheia * TAXA))
    seco = np.zeros(amostras)
    com_eco = np.zeros(amostras)
    melodia = np.zeros(amostras)
    # A primeira música tinha eco forte em tudo. Nas outras, o eco longo soava como uma segunda música
    # tocando junto (pedido do Guilherme, 06/11/2026): a melodia fica sem eco e o arpejo tem só um eco leve.
    eco_forte = nome == "espaco"
    for n in range(total):
        t = n * colcheia
        compasso, dentro = divmod(n, 8)
        acorde = acordes[compasso]
        if dentro == 0:
            tocar(seco, t, acorde[0] - 12, colcheia * 7, "triangulo", 0.17, colcheia)
            for m in acorde[1:]:
                tocar(seco, t, m, colcheia * 7.5, "seno", 0.028, colcheia)
        tocar(com_eco, t, acorde[c["arpejo"][dentro]] + 12, colcheia * 1.2, "triangulo", c["volume_arpejo"], colcheia)
    for inicio, midi, duracao in c["melodia"]:
        tocar(com_eco if eco_forte else melodia, inicio * colcheia, midi, duracao * colcheia, c["timbre_melodia"], c["volume_melodia"], colcheia, vibrato=True)

    if eco_forte:
        mistura = seco + com_eco + eco_circular(com_eco, colcheia * 3, 0.34, 0.5)
    else:
        mistura = seco + com_eco + melodia + eco_circular(com_eco, colcheia * 2, 0.2, 0.22)
    pico = np.abs(mistura).max()
    mistura = mistura / pico * c["volume"]
    sf.write(saida, mistura, TAXA, subtype="PCM_16")
    print(f"{saida}: {amostras / TAXA:.1f} s, pico original {pico:.3f}")


if __name__ == "__main__":
    if sys.argv[1] == "todas":
        pasta = Path(sys.argv[2])
        pasta.mkdir(parents=True, exist_ok=True)
        for nome in COMPOSICOES:
            if nome != "espaco":
                gerar(nome, str(pasta / f"{nome}.wav"))
    else:
        gerar(sys.argv[1], sys.argv[2])
