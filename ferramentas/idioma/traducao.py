"""Tradução do jogo para o inglês.

Os textos do código (.gd) e dos dados dos planetas continuam em português. Este script:
  extrair   lista os textos de cada arquivo em ferramentas/idioma/pendentes/<arquivo>.json
            (só os que ainda não têm tradução em ferramentas/idioma/en/*.json)
  gerar     junta as traduções de ferramentas/idioma/en/*.json em godot/conteudo/idioma/en.po

Cada arquivo em en/ é um JSON {"texto em português": "text in English"}.
Textos que não aparecem na tela (nomes internos) podem ficar de fora: sem tradução, o jogo mostra o original.

Uso, de dentro desta pasta:
  uv run --no-project --python 3.11 python traducao.py extrair
  uv run --no-project --python 3.11 python traducao.py gerar
"""
import json
import re
import sys
from pathlib import Path

AQUI = Path(__file__).resolve().parent
RAIZ = AQUI.parents[1]
GODOT = RAIZ / "godot"
TEXTO = re.compile(r'"((?:[^"\\\n]|\\.)*)"')
CHAVES = {"t", "tam", "forte", "cor", "codigo", "altura", "centro", "borda", "no", "estacao", "inicio",
          "p", "e", "x", "y", "nome", "itens", "pos", "neg", "add", "del", "r", "fonte", "nota"}


def _desescapar(s: str) -> str:
    return s.encode("utf-8").decode("unicode_escape").encode("latin-1").decode("utf-8")


def textos_de_gd(caminho: Path) -> list[str]:
    achados = []
    for linha in caminho.read_text(encoding="utf-8").splitlines():
        codigo = linha.strip()
        if codigo.startswith("#") or codigo.startswith("##") or codigo.startswith("print"):
            continue
        for m in TEXTO.finditer(linha):
            bruto = m.group(1)
            fim = linha[m.end():m.end() + 2]
            if fim.startswith(":") or fim.startswith(" :"):
                continue
            try:
                s = _desescapar(bruto)
            except UnicodeDecodeError:
                s = bruto
            if s in CHAVES or not re.search(r"[A-Za-zÀ-ú]", s):
                continue
            if s.startswith(("res://", "user://", "#", "--")) or re.fullmatch(r"KEY_\w+|[a-z_]+\.[a-z]+", s):
                continue
            if s not in achados:
                achados.append(s)
    return achados


def textos_de_dados() -> list[str]:
    achados = []
    planetas = json.loads((GODOT / "conteudo" / "planetas.json").read_text(encoding="utf-8"))
    lista = planetas if isinstance(planetas, list) else planetas.get("planetas", [])
    for p in lista:
        for chave in ("nome", "descricao", "sistema"):
            if isinstance(p.get(chave), str):
                achados.append(p[chave])
    for arquivo in (GODOT / "conteudo" / "planetas").glob("*.json"):
        d = json.loads(arquivo.read_text(encoding="utf-8"))
        if "saida" in d and "ponte" in d["saida"]:
            achados.append(d["saida"]["ponte"])
        for t in d.get("temas", []):
            achados += [t.get("titulo", ""), t.get("subtitulo", "")]
    return [a for a in dict.fromkeys(achados) if a]


def traduzidos() -> dict:
    tudo = {}
    for arquivo in sorted((AQUI / "en").glob("*.json")):
        tudo.update(json.loads(arquivo.read_text(encoding="utf-8")))
    return tudo


def extrair() -> None:
    feitos = traduzidos()
    pasta = AQUI / "pendentes"
    pasta.mkdir(exist_ok=True)
    for velho in pasta.glob("*.json"):
        velho.unlink()
    grupos = {"dados": textos_de_dados()}
    for gd in sorted(GODOT.rglob("*.gd")):
        if "testes" in gd.parts or ".godot" in gd.parts:
            continue
        grupos[gd.stem] = textos_de_gd(gd)
    total = 0
    for nome, lista in grupos.items():
        falta = [s for s in lista if s not in feitos]
        if falta:
            (pasta / f"{nome}.json").write_text(json.dumps({s: "" for s in falta}, ensure_ascii=False, indent=1), encoding="utf-8")
            total += len(falta)
            print(f"{nome}: {len(falta)} sem tradução")
    print("total sem tradução:", total)


def _po(s: str) -> str:
    return '"' + s.replace("\\", "\\\\").replace('"', '\\"').replace("\n", "\\n") + '"'


def gerar() -> None:
    feitos = {k: v for k, v in traduzidos().items() if v}
    linhas = ['msgid ""', 'msgstr ""', '"Content-Type: text/plain; charset=UTF-8\\n"', '"Language: en\\n"', ""]
    for pt, en in feitos.items():
        linhas += [f"msgid {_po(pt)}", f"msgstr {_po(en)}", ""]
    destino = GODOT / "conteudo" / "idioma" / "en.po"
    destino.parent.mkdir(parents=True, exist_ok=True)
    destino.write_text("\n".join(linhas), encoding="utf-8")
    print(f"{destino}: {len(feitos)} traduções")


if __name__ == "__main__":
    {"extrair": extrair, "gerar": gerar}[sys.argv[1]]()
