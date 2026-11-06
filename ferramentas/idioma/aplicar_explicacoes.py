"""Aplica explicacoes_quiz.json às jornadas em português e em inglês.

Para cada quiz e revisão: põe a resposta certa na posição "certa_em", mantém as erradas na
ordem original e grava "por_que", uma explicação por opção ("" na certa).
Pode rodar mais de uma vez: ele identifica as opções pelo texto, não pela posição.

Uso: python ferramentas/idioma/aplicar_explicacoes.py
"""

import json
from pathlib import Path

AQUI = Path(__file__).resolve().parent
JORNADAS = AQUI.parent.parent / "godot" / "conteudo" / "jornadas"


def main():
    dados = json.loads((AQUI / "explicacoes_quiz.json").read_text(encoding="utf-8"))
    for chave, info in dados.items():
        if chave.startswith("_"):
            continue
        jornada, etapa = chave.split("/")
        pt = JORNADAS / f"{jornada}.json"
        en = JORNADAS / "en" / f"{jornada}.json"
        d_pt = json.loads(pt.read_text(encoding="utf-8"))
        q_pt = d_pt[etapa]
        # A ordem original fica guardada na primeira vez, para dar para rodar de novo.
        original = q_pt.get("_ordem_original", list(range(len(q_pt["opcoes"]))))
        for idioma, arq in (("pt", pt), ("en", en)):
            if not arq.exists():
                continue
            d = d_pt if idioma == "pt" else json.loads(arq.read_text(encoding="utf-8"))
            q = d[etapa]
            # Volta à ordem original antes de reordenar.
            atual = q["opcoes"]
            ordem = q.get("_ordem_original")
            if ordem:
                base = [None] * len(atual)
                for pos, idx in enumerate(ordem):
                    base[idx] = atual[pos]
                certa = ordem[q["correta"]]
            else:
                base = list(atual)
                certa = q["correta"]
            erradas = [i for i in range(len(base)) if i != certa]
            nova = erradas[:]
            nova.insert(info["certa_em"], certa)
            q["opcoes"] = [base[i] for i in nova]
            q["correta"] = info["certa_em"]
            q["por_que"] = ["" if i == certa else info[idioma][str(i)] for i in nova]
            q["_ordem_original"] = nova
            arq.write_text(json.dumps(d, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")
        print(f"{chave}: certa na opção {info['certa_em'] + 1}")
    _ = original


if __name__ == "__main__":
    main()
