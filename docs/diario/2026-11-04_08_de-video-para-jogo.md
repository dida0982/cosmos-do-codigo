# 04/11/2026: o projeto vira um jogo 3D

O Guilherme corrigiu o rumo: "nao quero simples videos. quiero como se fosse um jogo". Ele quer ser parte do exemplo e apertar a seta até sair do outro lado. No chatbot, seria a mensagem, passando por RAG, servidor Python e banco de dados. Depois sairia do planeta IA para o Python, até formar o próprio cosmos. Perguntado, respondeu "pilotar".

O pedido completo está em `docs/PEDIDO_ORIGINAL.md`.

## Passo a passo

1. Conferi as ferramentas instaladas: Node 22.16, npm, uv, ffmpeg. Vi que o `three` está na versão 0.187.0, com licença MIT.
2. Testei as URLs das fontes e li trechos delas. O que foi conferido e o que falta está em `jogo/jornadas/ia-chatbot.fontes.md`.
3. Baixei o Three.js em uma pasta temporária com `npm pack three@0.187.0` e copiei para `jogo/vendor/three` só o que o jogo usa.
4. Instalei `playwright-core` em `ferramentas/teste`.
5. Escrevi as 11 estações e a narração em `jogo/jornadas/ia-chatbot.json`.
6. Acrescentei termos em `ferramentas/voz/pronuncia.json`, protegi a chamada final de `gerar_voz.py` com `if __name__ == "__main__":` e criei `ferramentas/voz/gerar_jornada.py`.
7. Gerei a voz e converti para MP3 (11 arquivos, cerca de 1,9 MB):

   ```powershell
   uv run --no-project --python 3.11 --with "kokoro>=0.9" --with soundfile --with numpy python gerar_jornada.py ..\..\jogo\jornadas\ia-chatbot.json ..\..\jogo\audio\ia-chatbot
   ffmpeg -y -loglevel error -i <estacao>.wav -codec:a libmp3lame -b:a 96k <estacao>.mp3
   ```

8. Criei o jogo: `jogo/index.html`, `jogo/estilo.css`, `jogo/servidor.mjs`, `jogar.bat` e `jogo/src/` (`main.js`, `cosmos.js`, `jornada.js`, `util.js`, `mundos/ia_chatbot.js`).
9. Criei `ferramentas/teste/testar_jogo.mjs`, que aperta teclas reais no Chrome e tira capturas. Rodei as duas variantes, olhei os mosaicos e corrigi o que vi. Repeti até passar:

   ```powershell
   node testar_jogo.mjs <pasta>
   node testar_jogo.mjs <pasta> --so-estacoes
   ```

10. Corrigi a documentação para o novo formato: `CLAUDE.md`, `README.md`, `docs/BIBLIA_DO_FORMATO.md`, `docs/PEDIDO_ORIGINAL.md`, `docs/PESQUISA.md`, `docs/ANALISE_BRANCH.md`, `universo/MAPA.md`, `universo/CANONE.md`. Troquei o comando `/novo-episodio` por `/novo-planeta`.
11. Abri o jogo com `jogar.bat`.

## Erros e correções

| Erro | Causa | Correção |
|------|-------|----------|
| 404 no console a cada carregamento | Provavelmente o navegador pedindo o ícone da aba | `<link rel="icon" href="data:,">`. O erro sumiu |
| `Cannot read properties of undefined (reading 'distanceToSquared')` | O primeiro quadro podia ter tempo negativo, gerando posição inválida na curva | Limitei o tempo do quadro a valores de 0 a 0,05 s |
| Código Python sem indentação na tela | A quebra de linha descartava os espaços iniciais | `quebrarLinha` preserva o recuo |
| Placas de "antes" e "depois" invertidas | Quem olha pela frente do caminho vê `+x` à esquerda | Troquei os lados. A regra entrou na Bíblia |
| Nomes longos cortados e ofuscados | Título quebrava em linhas dentro de um canvas fixo, e o brilho era forte | Canvas sob medida, tamanho fixo na tela e brilho menor |
| Céu vermelho demais | Cor do horizonte muito forte | Céu e grade mais escuros |
| Títulos sob a barra superior e cena sob a legenda | Câmeras altas e próximas | Câmeras mais baixas, e legenda mais larga e baixa |
| Túnel tampava as paradas de internet | Anéis passavam pela estação | Sem túnel em volta dessas estações |
| O jogo começava já ao lado do planeta | Nave colocada muito perto | Agora ela começa a 138 unidades, e é preciso pilotar |
| `jogar.bat` podia abrir o navegador antes do servidor | Ordem dos comandos | Servidor primeiro, 1 segundo de espera, depois o navegador |

## Resultado do teste automático

Rodado na RTX 2060, com teclas reais:

- A nave chega ao planeta pilotando, e `Enter` entra
- Segurar a seta passa pelas 11 estações, na ordem, parando em cada uma
- A seta para a esquerda volta uma estação
- Ao sair, o planeta fica concluído, e o próximo destino é Python
- O progresso continua depois de recarregar
- Sem erros no navegador

## Limitações conhecidas

- O teste não avalia a sensação de jogar nem a pronúncia. Isso depende do Guilherme, e o planeta IA continua 🟨 até ele jogar.
- Só o planeta IA tem jornada. Os outros 13 aparecem no Cosmos como "ainda não construído".
- Sem efeitos sonoros e com visual simples, de geometria básica.
- Quatro afirmações da narração ainda estão marcadas como **revisar** nas fontes.
- Removi a entrada duplicada `node_modules/` do `.gitignore` ao preparar os commits.

## Sobre o Git nesta etapa

Enquanto eu terminava, o diário `2026-11-04_07_commits-e-envio-do-jogo.md` apareceu no projeto, escrito por outra sessão. Pelos processos em execução, é o Codex, no VS Code. Ele enviou os meus 3 commits ao GitHub e está enviando o projeto em lotes.

O outro agente concluiu os commits e pushes iniciados. O Guilherme pediu que este trabalho pendente tambem fosse commitado e enviado, em lotes.
