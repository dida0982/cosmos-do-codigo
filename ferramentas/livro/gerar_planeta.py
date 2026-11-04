"""Gera o arquivo do planeta do livro: um portal por capítulo, em espiral, na ordem do livro.

Uso, na raiz do projeto, depois de extrair_livro.py:
  uv run --no-project --python 3.11 python ferramentas/livro/gerar_planeta.py
Portais que já têm jornada no arquivo existente continuam ligados a ela.
"""
import json
import math
from pathlib import Path

RAIZ = Path(__file__).resolve().parents[2]
DESTINO = RAIZ / "godot/conteudo/planetas/livro-ia.json"
MAPA = RAIZ / "referencias/livro-ia/mapa.json"
CORES = {
    "I": "#d8a76a", "II": "#4cc9ff", "III": "#b388ff", "IV": "#45e08a",
    "V": "#ff8a3d", "VI": "#ff6fa8", "VII": "#f2e394",
}


def espiral(quantidade, passo):
    """Devolve (colatitude, azimute) em radianos. As voltas ficam a 0,62 rad umas das outras."""
    k = 0.62 / math.tau
    teta, fi = 0.62, 0.0
    pontos = []
    for _ in range(quantidade):
        pontos.append((teta, fi))
        d = passo / math.sqrt(k * k + max(math.sin(teta), 0.25) ** 2)
        teta += k * d
        fi += d
    return pontos


def principal():
    capitulos = json.loads(MAPA.read_text(encoding="utf-8"))
    baixo, alto = 0.3, 1.0
    for _ in range(40):
        passo = (baixo + alto) / 2
        if espiral(len(capitulos), passo)[-1][0] > 2.8:
            alto = passo
        else:
            baixo = passo
    pontos = espiral(len(capitulos), baixo)

    ligadas = {}
    if DESTINO.exists():
        for tema in json.loads(DESTINO.read_text(encoding="utf-8"))["temas"]:
            ligadas[tema["id"]] = tema["jornada"]

    temas = []
    for c, (teta, fi) in zip(capitulos, pontos):
        parte = c["parte"].split(":")[0].replace("PARTE ", "").strip()
        identificador = f"cap{c['numero']:02d}"
        temas.append({
            "id": identificador,
            "titulo": f"{c['numero']}. {c['titulo']}",
            "subtitulo": f"Parte {parte} do livro",
            "jornada": ligadas.get(identificador),
            "azimute": round(math.degrees(fi) % 360, 2),
            "distancia": round(teta, 3),
            "cor": CORES[parte],
        })
    planeta = {
        "planeta": 15,
        "livro": "Russell e Norvig, Inteligência Artificial, 3ª edição",
        "cenario": "livros",
        "trilha": True,
        "exige_todos": True,
        "saida": {"proximo": 14, "ponte": "O planeta da Inteligência Artificial mostra sistemas de hoje, que usam as ideias deste livro."},
        "temas": temas,
    }
    DESTINO.write_text(json.dumps(planeta, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    menor = min(
        math.acos(max(-1, min(1, math.cos(a[0]) * math.cos(b[0]) + math.sin(a[0]) * math.sin(b[0]) * math.cos(a[1] - b[1]))))
        for i, a in enumerate(pontos) for b in pontos[i + 1:]
    )
    print(f"{len(temas)} portais, menor distância {menor * 80:.0f} unidades, última colatitude {pontos[-1][0]:.2f}")


if __name__ == "__main__":
    principal()
