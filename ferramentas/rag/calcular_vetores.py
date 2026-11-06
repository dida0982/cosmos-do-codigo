"""Calcula os vetores do tema RAG do planeta IA.

O manual e as perguntas são inventados para o exemplo. Os vetores são calculados de verdade
pelo modelo paraphrase-multilingual-mpnet-base-v2 (Apache 2.0) e gravados em
godot/conteudo/jornadas/ia-rag.vetores.json, junto com uma projeção 2D (componentes principais).

Uso, de dentro desta pasta:
uv run --no-project --python 3.11 --with sentence-transformers --with numpy python calcular_vetores.py
"""

import json
import sys
from pathlib import Path

import numpy as np
from sentence_transformers import SentenceTransformer

MODELO = "sentence-transformers/paraphrase-multilingual-mpnet-base-v2"

# O manual da loja, em parágrafos de duas frases. Inventado para o exemplo.
MANUAL = [
    ["Entregamos para todo o Brasil pelos Correios e por transportadoras.",
     "O prazo de entrega é de 3 a 10 dias úteis, conforme a região."],
    ["Aceitamos Pix, boleto e cartão de crédito em até 10 vezes sem juros.",
     "Pagamentos com Pix ganham 5% de desconto."],
    ["Você pode trocar qualquer produto, mesmo sem defeito, desde que esteja na embalagem original.",
     "O prazo é de até 30 dias após o recebimento."],
    ["Se preferir devolver o produto, o dinheiro volta pela mesma forma de pagamento.",
     "O reembolso aparece em até duas faturas do cartão."],
    ["O frete é grátis em compras acima de 200 reais.",
     "Abaixo desse valor, o frete é calculado no carrinho."],
    ["Todos os eletrônicos têm garantia de 12 meses contra defeitos de fabricação.",
     "Para acionar a garantia, envie a nota fiscal e uma foto do problema."],
    ["O atendimento funciona de segunda a sábado, das 8h às 20h.",
     "Fale conosco pelo chat do site ou pelo telefone."],
    ["Temos lojas em São Paulo, Brasília e Recife.",
     "Produtos comprados no site podem ser retirados em qualquer loja física."],
]
TROCA_NOVA = ["Você pode trocar qualquer produto, mesmo sem defeito, desde que esteja na embalagem original.",
              "O prazo é de até 60 dias após o recebimento."]
PERGUNTAS = [
    "Qual é o prazo para trocar um produto?",
    "Em quanto tempo meu pedido chega?",
    "Posso parcelar no cartão?",
    "Meu fone veio com defeito. Tem garantia?",
    "Vocês têm loja em Brasília?",
    "Vocês vendem bicicletas?",
]


def main() -> None:
    nome = sys.argv[1] if len(sys.argv) > 1 else MODELO
    modelo = SentenceTransformer(nome)
    trechos = [" ".join(p) for p in MANUAL]
    textos = trechos + [" ".join(TROCA_NOVA)] + PERGUNTAS
    v = modelo.encode(textos, normalize_embeddings=True)
    n = len(trechos)
    # Projeção 2D dos trechos e das perguntas pelos dois componentes principais dos trechos.
    base = v[:n]
    media = base.mean(axis=0)
    _, _, vt = np.linalg.svd(base - media, full_matrices=False)
    p2 = (v - media) @ vt[:2].T
    escala = np.abs(p2).max()
    p2 = p2 / escala
    sim = v[n + 1:] @ v[:n].T
    for i, q in enumerate(PERGUNTAS):
        ordem = np.argsort(-sim[i])
        print(q, [(int(j), round(float(sim[i][j]), 3)) for j in ordem[:4]])
    nova = v[n + 1:] @ v[n]
    print("troca nova contra perguntas:", [round(float(x), 3) for x in nova])
    saida = {
        "modelo": nome,
        "aviso": "Manual e perguntas inventados. Vetores calculados de verdade e normalizados.",
        "manual": MANUAL,
        "troca_nova": TROCA_NOVA,
        "perguntas": PERGUNTAS,
        "vetores_trechos": [[round(float(x), 5) for x in linha] for linha in v[:n]],
        "vetor_troca_nova": [round(float(x), 5) for x in v[n]],
        "vetores_perguntas": [[round(float(x), 5) for x in linha] for linha in v[n + 1:]],
        "mapa_trechos": [[round(float(a), 4), round(float(b), 4)] for a, b in p2[:n]],
        "mapa_troca_nova": [round(float(p2[n][0]), 4), round(float(p2[n][1]), 4)],
        "mapa_perguntas": [[round(float(a), 4), round(float(b), 4)] for a, b in p2[n + 1:]],
    }
    destino = Path(__file__).resolve().parents[2] / "godot" / "conteudo" / "jornadas" / "ia-rag.vetores.json"
    destino.write_text(json.dumps(saida, ensure_ascii=False, indent=1), encoding="utf-8")
    print("gravado em", destino)


if __name__ == "__main__":
    main()
