"""Gera o planeta da 4ª edição do livro de IA: um portal por capítulo (28), em espiral, na ordem do livro.

O Guilherme tem o livro físico e manda fotos de cada capítulo. Os títulos abaixo são provisórios,
traduzidos do sumário original da 4ª edição (Russell e Norvig, 2020/2021). Os capítulos 1 a 3 já foram
conferidos com a foto do sumário da edição brasileira (LTC). Os outros são conferidos quando o capítulo chega.
A edição brasileira numera as partes com algarismos (Parte 1, Parte 2...).

Uso, na raiz do projeto:
  python ferramentas/livro/gerar_planeta_4.py
Portais que já têm jornada no arquivo existente continuam ligados a ela.
"""
import json
import math
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
from gerar_planeta import espiral  # noqa: E402

RAIZ = Path(__file__).resolve().parents[2]
DESTINO = RAIZ / "godot/conteudo/planetas/livro-ia-4.json"
CORES = {
    "I": "#7fd1c7", "II": "#4cc9ff", "III": "#b388ff", "IV": "#45e08a",
    "V": "#ff8a3d", "VI": "#ff6fa8", "VII": "#f2e394",
}
ROMANO = {"I": 1, "II": 2, "III": 3, "IV": 4, "V": 5, "VI": 6, "VII": 7}
# (número, título provisório, parte)
CAPITULOS = [
    (1, "Introdução", "I"),
    (2, "Agentes inteligentes", "I"),
    (3, "Resolução de problemas por meio de busca", "II"),
    (4, "Busca em ambientes complexos", "II"),
    (5, "Busca competitiva e jogos", "II"),
    (6, "Problemas de satisfação de restrições", "II"),
    (7, "Agentes lógicos", "III"),
    (8, "Lógica de primeira ordem", "III"),
    (9, "Inferência em lógica de primeira ordem", "III"),
    (10, "Representação de conhecimento", "III"),
    (11, "Planejamento automatizado", "III"),
    (12, "Quantificando a incerteza", "IV"),
    (13, "Raciocínio probabilístico", "IV"),
    (14, "Raciocínio probabilístico ao longo do tempo", "IV"),
    (15, "Programação probabilística", "IV"),
    (16, "Tomando decisões simples", "IV"),
    (17, "Tomando decisões complexas", "IV"),
    (18, "Decisões com vários agentes", "IV"),
    (19, "Aprendizado a partir de exemplos", "V"),
    (20, "Aprendizado de modelos probabilísticos", "V"),
    (21, "Aprendizado profundo", "V"),
    (22, "Aprendizado por reforço", "V"),
    (23, "Processamento de linguagem natural", "VI"),
    (24, "Aprendizado profundo para linguagem natural", "VI"),
    (25, "Visão computacional", "VI"),
    (26, "Robótica", "VI"),
    (27, "Filosofia, ética e segurança da IA", "VII"),
    (28, "O futuro da IA", "VII"),
]


def principal():
    baixo, alto = 0.3, 1.0
    for _ in range(40):
        passo = (baixo + alto) / 2
        if espiral(len(CAPITULOS), passo)[-1][0] > 2.8:
            alto = passo
        else:
            baixo = passo
    pontos = espiral(len(CAPITULOS), baixo)

    ligadas = {}
    if DESTINO.exists():
        for tema in json.loads(DESTINO.read_text(encoding="utf-8"))["temas"]:
            ligadas[tema["id"]] = tema["jornada"]

    temas = []
    for (numero, titulo, parte), (teta, fi) in zip(CAPITULOS, pontos):
        identificador = f"cap{numero:02d}"
        temas.append({
            "id": identificador,
            "titulo": f"{numero}. {titulo}",
            "subtitulo": f"Parte {ROMANO[parte]} da 4ª edição",
            "jornada": ligadas.get(identificador),
            "azimute": round(math.degrees(fi) % 360, 2),
            "distancia": round(teta, 3),
            "cor": CORES[parte],
        })
    planeta = {
        "planeta": 16,
        "livro": "Russell e Norvig, Inteligência Artificial, 4ª edição (livro físico do Guilherme)",
        "cenario": "livros",
        "trilha": True,
        "exige_todos": True,
        "saida": {"proximo": 15, "ponte": "A 3ª edição, no planeta vizinho, mostra como o mesmo livro era antes do aprendizado profundo."},
        "temas": temas,
    }
    DESTINO.write_text(json.dumps(planeta, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
    print(f"{len(temas)} portais em {DESTINO.name}")


if __name__ == "__main__":
    principal()
