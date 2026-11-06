"""Gera a narração a partir de um texto e salva os tempos de cada frase.

Uso:
  python gerar_voz.py roteiro.txt saida.wav
A voz da série é o Kokoro (pm_alex). Use --motor só para comparar com outra.
Cria também saida.tempos.json, usado para sincronizar a animação com a fala.
Pausas: uma linha em branco no texto vira uma pausa maior.
"""
import argparse
import asyncio
import json
import re
import subprocess
import sys
import tempfile
from pathlib import Path

import numpy as np
import soundfile as sf

AQUI = Path(__file__).parent
PAUSA_FRASE = 0.35
PAUSA_PARAGRAFO = 0.8


def aplicar_pronuncia(texto, arquivo="pronuncia.json"):
    if not (AQUI / arquivo).exists():
        return texto
    regras = json.loads((AQUI / arquivo).read_text(encoding="utf-8"))
    for termo in sorted(regras, key=len, reverse=True):
        texto = re.sub(rf"\b{re.escape(termo)}\b", regras[termo], texto)
    return texto


def dividir(texto):
    """Devolve (frase, pausa_depois)."""
    trechos = []
    for paragrafo in re.split(r"\n\s*\n", texto.strip()):
        frases = re.split(r"(?<=[.!?…])\s+", " ".join(paragrafo.split()))
        for i, frase in enumerate(frases):
            trechos.append((frase, PAUSA_PARAGRAFO if i == len(frases) - 1 else PAUSA_FRASE))
    return trechos


def motor_chatterbox():
    import torch
    from chatterbox.mtl_tts import ChatterboxMultilingualTTS

    modelo = ChatterboxMultilingualTTS.from_pretrained(device="cuda" if torch.cuda.is_available() else "cpu")

    def falar(frase):
        audio = modelo.generate(frase, language_id="pt", exaggeration=0.45, cfg_weight=0.5)
        return audio.squeeze().cpu().numpy(), modelo.sr
    return falar


def motor_kokoro(voz="pm_alex", lingua="p"):
    from kokoro import KPipeline

    pipeline = KPipeline(lang_code=lingua)

    def falar(frase):
        partes = [np.asarray(a) for _, _, a in pipeline(frase, voice=voz, speed=0.95)]
        return np.concatenate(partes), 24000
    return falar


def motor_piper(voz="pt_BR-faber-medium"):
    pasta = AQUI / "modelos" / "piper"
    pasta.mkdir(parents=True, exist_ok=True)
    if not (pasta / f"{voz}.onnx").exists():
        subprocess.run([sys.executable, "-m", "piper.download_voices", voz, "--download-dir", str(pasta)], check=True)

    def falar(frase):
        with tempfile.TemporaryDirectory() as tmp:
            arquivo = Path(tmp) / "f.wav"
            subprocess.run([sys.executable, "-m", "piper", "-m", voz, "--data-dir", str(pasta), "-f", str(arquivo)],
                           input=frase.encode("utf-8"), check=True, capture_output=True)
            audio, sr = sf.read(arquivo, dtype="float32")
        return audio, sr
    return falar


def motor_edge(voz="pt-BR-AntonioNeural"):
    import edge_tts

    def falar(frase):
        with tempfile.TemporaryDirectory() as tmp:
            arquivo = Path(tmp) / "f.mp3"
            asyncio.run(edge_tts.Communicate(frase, voz, rate="-5%").save(str(arquivo)))
            audio, sr = sf.read(arquivo, dtype="float32")
        return audio, sr
    return falar


MOTORES = {"chatterbox": motor_chatterbox, "kokoro": motor_kokoro, "piper": motor_piper, "edge": motor_edge}


def principal():
    p = argparse.ArgumentParser()
    p.add_argument("entrada")
    p.add_argument("saida")
    p.add_argument("--motor", choices=MOTORES, default="kokoro")
    args = p.parse_args()

    original = Path(args.entrada).read_text(encoding="utf-8")
    trechos_originais = dividir(original)
    falar = MOTORES[args.motor]()

    blocos, tempos, relogio, taxa = [], [], 0.0, None
    for frase, pausa in trechos_originais:
        audio, taxa = falar(aplicar_pronuncia(frase))
        duracao = len(audio) / taxa
        tempos.append({"texto": frase, "inicio": round(relogio, 3), "fim": round(relogio + duracao, 3)})
        blocos += [audio, np.zeros(int(pausa * taxa), dtype=audio.dtype)]
        relogio += duracao + pausa

    saida = Path(args.saida)
    saida.parent.mkdir(parents=True, exist_ok=True)
    sf.write(saida, np.concatenate(blocos), taxa, subtype="PCM_16")
    saida.with_suffix(".tempos.json").write_text(json.dumps(tempos, ensure_ascii=False, indent=2), encoding="utf-8")
    print(f"{saida}: {relogio:.1f} s, {len(tempos)} frases")


if __name__ == "__main__":
    principal()
