"""Assistente do Cosmos do Código: um servidor local que responde perguntas sobre o jogo.

Tudo roda no próprio computador e é gratuito:
- respostas: Qwen 2.5 7B (Apache 2.0) pelo Ollama (MIT);
- busca no conteúdo do jogo (RAG): paraphrase-multilingual-mpnet-base-v2 (Apache 2.0), o mesmo do tema RAG;
- ouvir: faster-whisper (MIT) com o modelo Whisper small (MIT);
- falar: Kokoro (Apache 2.0), pm_alex em português e am_michael em inglês, as vozes do jogo.

Rotas, em http://127.0.0.1:8765:
- GET  /estado                      -> {"pronto": bool, "llm": bool, "fase": str}
- POST /perguntar  JSON             -> {"resposta": str, "fontes": [str]}
      {"pergunta", "idioma": "pt"|"en", "jornada", "estacao", "historico": [{"papel", "texto"}]}
- POST /ouvir?taxa=44100&idioma=pt  corpo: PCM 16 bits mono -> {"texto": str}
- POST /falar      JSON {"texto", "idioma"} -> corpo: PCM 16 bits mono, 24000 Hz

Uso: ferramentas\\assistente\\iniciar.bat (o jogar.bat já chama).
"""

import hashlib
import json
import re
import subprocess
import sys
import threading
import time
import urllib.error
import urllib.request
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from urllib.parse import parse_qs, urlparse

import numpy as np

AQUI = Path(__file__).resolve().parent
RAIZ = AQUI.parent.parent
CONTEUDO = RAIZ / "godot" / "conteudo"
CACHE = AQUI / "cache"
PORTA = 8765
OLLAMA = "http://127.0.0.1:11434"
MODELO_LLM = "qwen2.5:7b"
MODELO_VETOR = "sentence-transformers/paraphrase-multilingual-mpnet-base-v2"
MODELO_OUVIR = "small"
VOZES = {"pt": ("p", "pm_alex", "pronuncia.json"), "en": ("a", "am_michael", "pronuncia_en.json")}
TRECHOS_NA_RESPOSTA = 5
CJK = re.compile(r"[　-〿぀-ヿ㐀-䶿一-鿿가-힯＀-￯]+")

estado = {"fase": "iniciando", "pronto": False}
trava_vetor = threading.Lock()
trava_ouvir = threading.Lock()
trava_falar = threading.Lock()


def log(*partes):
    print(time.strftime("%H:%M:%S"), *partes, flush=True)


# ---------- Base de conhecimento ----------

def _textos(valor):
    """Junta todos os textos de um valor JSON, em ordem."""
    if isinstance(valor, str):
        return [valor]
    if isinstance(valor, list):
        return [t for v in valor for t in _textos(v)]
    if isinstance(valor, dict):
        return [t for k, v in valor.items() if k not in ("id", "forma", "correta") for t in _textos(v)]
    return []


def _nomes_planetas():
    nomes = {}
    for arq in (CONTEUDO / "planetas").glob("*.json"):
        d = json.loads(arq.read_text(encoding="utf-8"))
        for tema in d.get("temas", []):
            if tema.get("jornada"):
                nomes[tema["jornada"]] = arq.stem
    return nomes


def montar_base():
    """Devolve {idioma: [{"texto", "fonte", "jornada", "estacao"}]}."""
    base = {"pt": [], "en": []}
    planeta_de = _nomes_planetas()
    nomes_planeta = {"ia": ("planeta Inteligência Artificial", "Artificial Intelligence planet"),
                     "livro-ia": ("planeta Livro de IA", "AI Book planet")}
    for idioma, pasta in (("pt", CONTEUDO / "jornadas"), ("en", CONTEUDO / "jornadas" / "en")):
        for arq in sorted(pasta.glob("*.json")):
            if arq.name.endswith(".vetores.json"):
                continue
            d = json.loads(arq.read_text(encoding="utf-8"))
            if "estacoes" not in d:
                continue
            jid = d.get("id", arq.stem)
            planeta = nomes_planeta.get(planeta_de.get(jid, ""), ("", ""))[0 if idioma == "pt" else 1]
            rotulo_tema = ("Tema" if idioma == "pt" else "Topic") + f" \"{d.get('titulo', jid)}\"" + (f", {planeta}" if planeta else "")
            for i, est in enumerate(d["estacoes"]):
                corpo = " ".join(_textos({k: v for k, v in est.items() if k != "titulo"}))
                rotulo = ("estação" if idioma == "pt" else "station") + f" {i + 1}: {est.get('titulo', '')}"
                base[idioma].append({"texto": f"{rotulo_tema}, {rotulo}. {corpo}", "fonte": f"{d.get('titulo', jid)}: {est.get('titulo', '')}",
                                     "jornada": jid, "estacao": i})
            for chave in ("quiz", "revisao"):
                if d.get(chave):
                    base[idioma].append({"texto": f"{rotulo_tema}, {chave}. " + " ".join(_textos(d[chave])),
                                         "fonte": f"{d.get('titulo', jid)}: {chave}", "jornada": jid, "estacao": -1})
    for arq in (CONTEUDO / "planetas").glob("*.json"):
        d = json.loads(arq.read_text(encoding="utf-8"))
        nome = nomes_planeta.get(arq.stem, (arq.stem, arq.stem))[0]
        linhas = [f"{t.get('titulo', '')} ({t.get('subtitulo', '')})" + ("" if t.get("jornada") else ", em breve") for t in d.get("temas", [])]
        base["pt"].append({"texto": f"Temas do {nome}: " + "; ".join(linhas) + ".", "fonte": nome, "jornada": "", "estacao": -1})
    for idioma in ("pt", "en"):
        texto = (AQUI / f"manual_{idioma}.md").read_text(encoding="utf-8")
        for bloco in re.split(r"^# ", texto, flags=re.M):
            if bloco.strip():
                titulo, _, corpo = bloco.partition("\n")
                base[idioma].append({"texto": f"{titulo.strip()}. {' '.join(corpo.split())}", "fonte": titulo.strip(), "jornada": "", "estacao": -1})
    return base


class Busca:
    def __init__(self):
        from sentence_transformers import SentenceTransformer
        self.modelo = SentenceTransformer(MODELO_VETOR)
        self.base = montar_base()
        self.vetores = {}
        CACHE.mkdir(exist_ok=True)
        for idioma, trechos in self.base.items():
            textos = [t["texto"] for t in trechos]
            chave = hashlib.sha1(("\n".join(textos) + MODELO_VETOR).encode("utf-8")).hexdigest()[:16]
            arq = CACHE / f"vetores_{idioma}_{chave}.npy"
            if arq.exists():
                self.vetores[idioma] = np.load(arq)
            else:
                v = self.modelo.encode(textos, normalize_embeddings=True, batch_size=32, show_progress_bar=False)
                np.save(arq, v)
                self.vetores[idioma] = v
            log(f"base {idioma}: {len(trechos)} trechos")

    def buscar(self, pergunta, idioma, jornada="", estacao=-1, k=TRECHOS_NA_RESPOSTA):
        with trava_vetor:
            q = self.modelo.encode([pergunta], normalize_embeddings=True)[0]
        trechos = self.base[idioma]
        notas = self.vetores[idioma] @ q
        ordem = list(np.argsort(-notas)[:k])
        # A estação em que o jogador está entra sempre: "o que é isso aqui?" depende dela.
        if jornada:
            for i, t in enumerate(trechos):
                if t["jornada"] == jornada and t["estacao"] == estacao and i not in ordem:
                    ordem.insert(0, i)
        return [trechos[i] for i in ordem]


# ---------- Modelo de linguagem (Ollama) ----------

def _pedir(caminho, dados=None, tempo=120):
    pedido = urllib.request.Request(OLLAMA + caminho, data=None if dados is None else json.dumps(dados).encode("utf-8"),
                                    headers={"Content-Type": "application/json"})
    with urllib.request.urlopen(pedido, timeout=tempo) as r:
        return json.loads(r.read().decode("utf-8"))


def garantir_ollama():
    try:
        nomes = [m["name"] for m in _pedir("/api/tags", tempo=3)["models"]]
    except (urllib.error.URLError, OSError):
        log("Ollama desligado: iniciando ollama serve")
        try:
            subprocess.Popen(["ollama", "serve"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL,
                             creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0))
        except FileNotFoundError:
            log("Ollama não encontrado. Instale com: winget install --id Ollama.Ollama")
            return False
        for _ in range(30):
            time.sleep(1)
            try:
                nomes = [m["name"] for m in _pedir("/api/tags", tempo=3)["models"]]
                break
            except (urllib.error.URLError, OSError):
                continue
        else:
            return False
    if MODELO_LLM not in nomes:
        log(f"baixando {MODELO_LLM} (cerca de 4,7 GB, só na primeira vez)")
        subprocess.run(["ollama", "pull", MODELO_LLM], check=False)
    return True


SISTEMA = {
    "pt": ("Você é o assistente do Cosmos do Código, um jogo 3D educativo sobre computação. "
           "Responda em português do Brasil, de forma curta (até 5 frases), clara e didática, como um bom professor. "
           "Use os trechos do jogo abaixo como fonte principal. Para dúvidas de computação e IA que os trechos não cobrem, "
           "explique com o que você sabe, sem inventar dados, números, datas ou nomes. Se não souber, diga que não sabe. "
           "Não invente teclas, telas ou temas do jogo que não estejam nos trechos. "
           "Escreva texto corrido, sem markdown, sem listas e sem emojis, porque a resposta pode ser lida em voz alta. "
           "Escreva só em português, sem nenhuma palavra em chinês ou em outra escrita."),
    "en": ("You are the assistant of Cosmos do Código, an educational 3D game about computing. "
           "Answer in English, briefly (up to 5 sentences), clearly and didactically, like a good teacher. "
           "Use the game excerpts below as your main source. For computing and AI questions the excerpts don't cover, "
           "explain with what you know, without making up data, numbers, dates or names. If you don't know, say so. "
           "Don't make up keys, screens or topics of the game that aren't in the excerpts. "
           "Write plain prose, no markdown, no lists and no emojis, because the answer may be read aloud. "
           "Write only in English, with no Chinese words or any other script."),
}


def responder(busca, dados):
    idioma = "en" if dados.get("idioma") == "en" else "pt"
    pergunta = str(dados.get("pergunta", "")).strip()[:1000]
    if not pergunta:
        return {"resposta": "", "fontes": []}
    trechos = busca.buscar(pergunta, idioma, str(dados.get("jornada", "")), int(dados.get("estacao", -1)))
    onde = ""
    if dados.get("jornada"):
        atual = next((t for t in trechos if t["jornada"] == dados["jornada"] and t["estacao"] == int(dados.get("estacao", -1))), None)
        if atual:
            onde = ("\n\nO jogador está agora em: " if idioma == "pt" else "\n\nThe player is now at: ") + atual["fonte"]
    elif dados.get("lugar"):
        onde = ("\n\nO jogador está agora: " if idioma == "pt" else "\n\nThe player is now: ") + str(dados["lugar"])
    contexto = "\n\n".join(f"[{i + 1}] {t['texto']}" for i, t in enumerate(trechos))
    mensagens = [{"role": "system", "content": SISTEMA[idioma] + ("\n\nTrechos do jogo:\n" if idioma == "pt" else "\n\nGame excerpts:\n") + contexto + onde}]
    for m in dados.get("historico", [])[-6:]:
        mensagens.append({"role": "assistant" if m.get("papel") == "assistente" else "user", "content": str(m.get("texto", ""))[:1500]})
    mensagens.append({"role": "user", "content": pergunta})
    texto = ""
    # O Qwen às vezes escapa para o chinês no meio da frase. Se acontecer, pede de novo, mais frio.
    for temperatura in (0.3, 0.1):
        r = _pedir("/api/chat", {"model": MODELO_LLM, "messages": mensagens, "stream": False, "keep_alive": "30m",
                                 "options": {"temperature": temperatura, "num_ctx": 4096, "num_predict": 400}}, tempo=180)
        texto = r["message"]["content"].strip()
        if not CJK.search(texto):
            break
        log("resposta com chinês, pedindo de novo")
    texto = CJK.sub("", texto)
    texto = re.sub(r"[*#`_]+", "", texto)
    fontes = []
    for t in trechos[:3]:
        if t["fonte"] not in fontes:
            fontes.append(t["fonte"])
    return {"resposta": texto, "fontes": fontes}


# ---------- Ouvir (Whisper) e falar (Kokoro) ----------

_ouvido = None
_vozes = {}


def ouvir(pcm, taxa, idioma):
    global _ouvido
    with trava_ouvir:
        if _ouvido is None:
            from faster_whisper import WhisperModel
            log("carregando o Whisper")
            _ouvido = WhisperModel(MODELO_OUVIR, device="cpu", compute_type="int8")
        audio = np.frombuffer(pcm, dtype=np.int16).astype(np.float32) / 32768.0
        if len(audio) < taxa * 0.3:
            return ""
        if taxa != 16000:
            n = int(len(audio) * 16000 / taxa)
            audio = np.interp(np.linspace(0, len(audio) - 1, n), np.arange(len(audio)), audio).astype(np.float32)
        partes, _ = _ouvido.transcribe(audio, language=idioma, beam_size=5, vad_filter=True)
        return " ".join(p.text.strip() for p in partes).strip()


def _pronuncia(texto, arquivo):
    caminho = RAIZ / "ferramentas" / "voz" / arquivo
    if not caminho.exists():
        return texto
    regras = json.loads(caminho.read_text(encoding="utf-8"))
    for termo in sorted(regras, key=len, reverse=True):
        texto = re.sub(rf"\b{re.escape(termo)}\b", regras[termo], texto)
    return texto


def falar(texto, idioma):
    lingua, voz, arquivo = VOZES["en" if idioma == "en" else "pt"]
    with trava_falar:
        if lingua not in _vozes:
            from kokoro import KPipeline
            log(f"carregando o Kokoro ({voz})")
            _vozes[lingua] = KPipeline(lang_code=lingua)
        texto = _pronuncia(re.sub(r"[*#`_]+", "", texto), arquivo)
        partes = []
        for frase in re.split(r"(?<=[.!?…])\s+", " ".join(texto.split())):
            if frase:
                partes += [np.asarray(a) for _, _, a in _vozes[lingua](frase, voice=voz, speed=0.95)]
                partes.append(np.zeros(int(24000 * 0.25), dtype=np.float32))
        if not partes:
            return b""
        audio = np.clip(np.concatenate(partes), -1, 1)
        return (audio * 32767).astype(np.int16).tobytes()


# ---------- Servidor ----------

busca = None


class ServidorUnico(ThreadingHTTPServer):
    """No Windows, o padrão deixa dois servidores abrirem a mesma porta, e o antigo continua respondendo.
    Aqui a porta é exclusiva: um segundo servidor falha ao abrir e avisa."""
    allow_reuse_address = False

    def server_bind(self):
        import socket
        if hasattr(socket, "SO_EXCLUSIVEADDRUSE"):
            self.socket.setsockopt(socket.SOL_SOCKET, socket.SO_EXCLUSIVEADDRUSE, 1)
        super().server_bind()


class Pedidos(BaseHTTPRequestHandler):
    def log_message(self, formato, *args):
        pass

    def _json(self, codigo, dados):
        corpo = json.dumps(dados, ensure_ascii=False).encode("utf-8")
        self.send_response(codigo)
        self.send_header("Content-Type", "application/json; charset=utf-8")
        self.send_header("Content-Length", str(len(corpo)))
        self.end_headers()
        self.wfile.write(corpo)

    def _corpo(self):
        return self.rfile.read(int(self.headers.get("Content-Length", 0)))

    def do_GET(self):
        if urlparse(self.path).path == "/estado":
            self._json(200, {"pronto": estado["pronto"], "llm": estado.get("llm", False), "fase": estado["fase"]})
        else:
            self._json(404, {"erro": "rota desconhecida"})

    def do_POST(self):
        url = urlparse(self.path)
        try:
            if not estado["pronto"]:
                self._json(503, {"erro": estado["fase"]})
            elif url.path == "/perguntar":
                dados = json.loads(self._corpo().decode("utf-8"))
                inicio = time.time()
                r = responder(busca, dados)
                log(f"pergunta ({time.time() - inicio:.1f} s): {dados.get('pergunta', '')[:80]}")
                self._json(200, r)
            elif url.path == "/ouvir":
                q = parse_qs(url.query)
                texto = ouvir(self._corpo(), int(q.get("taxa", ["44100"])[0]), q.get("idioma", ["pt"])[0])
                log(f"ouvi: {texto[:80]}")
                self._json(200, {"texto": texto})
            elif url.path == "/falar":
                dados = json.loads(self._corpo().decode("utf-8"))
                pcm = falar(str(dados.get("texto", ""))[:3000], dados.get("idioma", "pt"))
                self.send_response(200)
                self.send_header("Content-Type", "application/octet-stream")
                self.send_header("Content-Length", str(len(pcm)))
                self.end_headers()
                self.wfile.write(pcm)
            else:
                self._json(404, {"erro": "rota desconhecida"})
        except Exception as erro:  # o jogo mostra a mensagem em vez de travar
            log("erro:", repr(erro))
            self._json(500, {"erro": str(erro)})


def preparar():
    global busca
    estado["fase"] = "ligando o modelo de linguagem"
    estado["llm"] = garantir_ollama()
    estado["fase"] = "lendo o conteúdo do jogo"
    busca = Busca()
    if estado["llm"]:
        estado["fase"] = "aquecendo o modelo"
        try:
            _pedir("/api/generate", {"model": MODELO_LLM, "prompt": "Oi", "stream": False, "keep_alive": "30m",
                                     "options": {"num_predict": 1}}, tempo=180)
        except (urllib.error.URLError, OSError) as erro:
            log("aviso ao aquecer:", erro)
    estado["fase"] = "pronto" if estado["llm"] else "Ollama não encontrado"
    estado["pronto"] = estado["llm"]
    log("assistente:", estado["fase"])


def main():
    try:
        servidor = ServidorUnico(("127.0.0.1", PORTA), Pedidos)
    except OSError:
        log(f"a porta {PORTA} já está em uso: o assistente já deve estar aberto")
        return
    threading.Thread(target=preparar, daemon=True).start()
    log(f"assistente em http://127.0.0.1:{PORTA}")
    if "--teste" in sys.argv:
        threading.Thread(target=servidor.serve_forever, daemon=True).start()
        while not estado["pronto"] and estado["fase"] != "Ollama não encontrado":
            time.sleep(1)
        for p in sys.argv[sys.argv.index("--teste") + 1:]:
            print(json.dumps(responder(busca, {"pergunta": p, "idioma": "pt"}), ensure_ascii=False, indent=1))
        return
    servidor.serve_forever()


if __name__ == "__main__":
    main()
