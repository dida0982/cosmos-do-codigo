"""Gera a voz das perguntas de uma jornada: previsões, quiz e revisão, com as opções, e as respostas certas.

Pedido do Guilherme (06/11/2026): a voz lê as perguntas e, quando a pessoa acerta, lê a resposta.
Arquivos criados em <saida>/ (depois, converta para MP3 como as narrações):
  <estação>__pergunta.wav    a pergunta da previsão, com as opções
  <estação>__comentario.wav  o comentário depois da previsão
  quiz__pergunta.wav, quiz__acerto.wav, revisao__pergunta.wav, revisao__acerto.wav

Uso, de dentro de ferramentas/voz:
  uv run --no-project --python 3.11 --with "kokoro>=0.9" --with soundfile --with numpy python gerar_perguntas.py <jornada.json> <saida> [--en]
"""
import json
import re
import sys
from pathlib import Path

import numpy as np
import soundfile as sf
from gerar_voz import PAUSA_FRASE, aplicar_pronuncia, dividir, motor_kokoro


def sem_setas(texto):
    """Tira as frases de instrução com setas, como "Segure → para continuar", que não fazem sentido faladas."""
    frases = re.split(r"(?<=[.!?])\s+", texto.strip())
    return " ".join(f for f in frases if "→" not in f and "←" not in f).strip()


def com_opcoes(pergunta, opcoes, ingles):
    rotulo = "Option" if ingles else "Opção"
    partes = [pergunta.strip()]
    for i, o in enumerate(opcoes):
        o = o.strip().rstrip(".")
        partes.append(f"{rotulo} {i + 1}: {o}.")
    return " ".join(partes)


def falas(jornada, ingles):
    r = {}
    for e in jornada["estacoes"]:
        p = e.get("previsao")
        if p:
            r[f"{e['id']}__pergunta"] = com_opcoes(p["pergunta"], p["opcoes"], ingles)
            r[f"{e['id']}__comentario"] = sem_setas(p["comentario"])
    for etapa in ("quiz", "revisao"):
        q = jornada.get(etapa)
        if q:
            r[f"{etapa}__pergunta"] = com_opcoes(q["pergunta"], q["opcoes"], ingles)
            r[f"{etapa}__acerto"] = sem_setas(q["acerto"])
    return r


def principal():
    ingles = "--en" in sys.argv
    args = [a for a in sys.argv[1:] if a != "--en"]
    jornada = json.loads(Path(args[0]).read_text(encoding="utf-8"))
    saida = Path(args[1])
    saida.mkdir(parents=True, exist_ok=True)
    falar = motor_kokoro("am_michael", "a") if ingles else motor_kokoro()
    pronuncia = "pronuncia_en.json" if ingles else "pronuncia.json"
    for nome, texto in falas(jornada, ingles).items():
        if not texto:
            continue
        blocos, taxa = [], 24000
        for frase, _ in dividir(texto):
            audio, taxa = falar(aplicar_pronuncia(frase, pronuncia))
            blocos += [audio, np.zeros(int(PAUSA_FRASE * taxa), dtype=audio.dtype)]
        destino = saida / f"{nome}.wav"
        juntos = np.concatenate(blocos)
        sf.write(destino, juntos, taxa, subtype="PCM_16")
        print(f"{destino}: {len(juntos) / taxa:.1f} s")


if __name__ == "__main__":
    principal()
