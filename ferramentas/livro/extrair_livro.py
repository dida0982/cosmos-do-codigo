"""Organiza o texto de um livro digital, capítulo por capítulo, para consulta local.

O texto do livro tem direitos autorais: ele fica em referencias/, que está fora do Git.
Uso:
  uv run --no-project --python 3.11 --with pypdf python extrair_livro.py <arquivo do livro> <pasta de saída>
Cria capNN.txt para cada capítulo e mapa.json com capítulos, seções e páginas.
"""
import json
import re
import sys
from pathlib import Path

from pypdf import PdfReader


def achatar(leitor, itens, nivel=0):
    for item in itens:
        if isinstance(item, list):
            yield from achatar(leitor, item, nivel + 1)
        else:
            try:
                pagina = leitor.get_destination_page_number(item)
            except Exception:
                pagina = None
            yield {"nivel": nivel, "titulo": " ".join(item.title.split()), "pagina": pagina}


def principal():
    leitor = PdfReader(sys.argv[1])
    saida = Path(sys.argv[2])
    saida.mkdir(parents=True, exist_ok=True)
    marcadores = [m for m in achatar(leitor, leitor.outline) if m["pagina"] is not None]

    capitulos = []
    parte = None
    for i, m in enumerate(marcadores):
        if m["nivel"] == 0 and m["titulo"].upper().startswith("PARTE"):
            parte = m["titulo"]
        achado = re.match(r"^(\d+)\.\s+(.*)", m["titulo"])
        if m["nivel"] == 1 and achado:
            fim = next((x["pagina"] for x in marcadores[i + 1:] if x["nivel"] <= 1), len(leitor.pages))
            secoes = []
            for x in marcadores[i + 1:]:
                if x["nivel"] <= 1:
                    break
                if x["nivel"] == 2:
                    secoes.append({"titulo": x["titulo"], "pagina": x["pagina"] + 1})
            capitulos.append({
                "numero": int(achado.group(1)), "titulo": achado.group(2), "parte": parte,
                "inicio": m["pagina"] + 1, "fim": fim, "secoes": secoes,
            })

    for c in capitulos:
        blocos = []
        for p in range(c["inicio"] - 1, c["fim"]):
            texto = leitor.pages[p].extract_text() or ""
            blocos.append(f"\n[[página {p + 1}]]\n{texto}")
        (saida / f"cap{c['numero']:02d}.txt").write_text("".join(blocos), encoding="utf-8")
    (saida / "mapa.json").write_text(json.dumps(capitulos, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"{len(capitulos)} capítulos extraídos")


if __name__ == "__main__":
    principal()
