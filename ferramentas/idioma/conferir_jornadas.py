"""Confere se cada jornada traduzida tem as mesmas estações, desafios, previsões e quiz da original.

Uso, de dentro desta pasta:
  uv run --no-project --python 3.11 python conferir_jornadas.py en
"""
import json
import sys
from pathlib import Path

JORNADAS = Path(__file__).resolve().parents[2] / "godot" / "conteudo" / "jornadas"


def estrutura(j: dict) -> list:
    partes = []
    for e in j["estacoes"]:
        partes.append((e["id"], e["forma"], "desafio" in e, len(e.get("previsao", {}).get("opcoes", []))))
    for chave in ("quiz", "revisao"):
        if chave in j:
            partes.append((chave, len(j[chave]["opcoes"]), j[chave]["correta"]))
    return partes


def main() -> None:
    idioma = sys.argv[1]
    problemas = 0
    for original in sorted(p for p in JORNADAS.glob("*.json") if not p.name.endswith(".vetores.json")):
        traduzida = JORNADAS / idioma / original.name
        if not traduzida.exists():
            print(f"FALTA {idioma}/{original.name}")
            problemas += 1
            continue
        a = estrutura(json.loads(original.read_text(encoding="utf-8")))
        b = estrutura(json.loads(traduzida.read_text(encoding="utf-8")))
        if a != b:
            print(f"DIFERENTE {original.name}")
            for x, y in zip(a, b):
                if x != y:
                    print("   ", x, "!=", y)
            problemas += 1
        else:
            print(f"ok {original.name}")
    print("problemas:", problemas)


if __name__ == "__main__":
    main()
