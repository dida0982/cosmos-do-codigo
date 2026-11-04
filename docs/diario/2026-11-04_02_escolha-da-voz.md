# 04/11/2026: escolha da voz

O Guilherme escolheu o **Kokoro, voz `pm_alex`**, como narrador da série.

## O que mudou

- `ferramentas/voz/gerar_voz.py`: o motor padrão passou de `chatterbox` para `kokoro`. Os outros continuam disponíveis com `--motor`, só para comparação.
- `CLAUDE.md`: o comando de narração agora é o do Kokoro, e a voz não deve ser trocada sem o Guilherme pedir.
- `docs/PESQUISA.md` e `universo/MAPA.md`: decisão registrada e pendência removida.

## Teste

Rodado de dentro de `ferramentas/voz`, sem indicar o motor:

```bash
uv run --no-project --python 3.11 --with "kokoro>=0.9" --with soundfile --with numpy python gerar_voz.py ../../episodios/00-prologo/narracao.txt <saida.wav>
```

Resultado: 26,7 s e 6 frases, com o mesmo tamanho em bytes da amostra `amostras/kokoro_alex.wav` (1.280.444). O conteúdo dos dois arquivos não é idêntico byte a byte, e não comparei o áudio de outra forma.

O primeiro teste falhou porque o `uv` não estava no `PATH` desta sessão do app. Encontrei o caminho do executável na pasta de pacotes do WinGet e rodei o mesmo comando por ele.

## Publicação

1. `git add` nos cinco arquivos alterados e `git commit`: gerou o commit `284a132`.
2. Depois da autorização do Guilherme, `git push origin main`.
3. `git status --short --branch` confirmou que `main` ficou igual a `origin/main`.

## Limitação conhecida

No teste de transcrição, a pergunta final do prólogo saiu como afirmação. Os roteiros devem levar isso em conta, e cada pergunta importante precisa ser ouvida pelo Guilherme na revisão.
