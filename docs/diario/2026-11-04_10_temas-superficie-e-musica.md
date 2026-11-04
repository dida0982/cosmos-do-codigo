# 04/11/2026: superfície do planeta, temas e música

O Guilherme aprovou a jornada do chatbot ("ficou exelente") e explicou que ela é só uma das ilustrações do planeta IA. Ele quer pousar, andar pelo planeta e escolher outros temas no mesmo formato. Depois, pediu "uma musiquinha relxante estilo zelda e gams antigos" no voo da nave, e enviou uma lista de recursos 3D.

Fiz tudo na versão em Three.js, para ele testar logo, porque a migração para o Godot ainda aguarda a autorização dele. Os dados dos planetas e dos temas ficam em JSON e servem também para o Godot.

## Passo a passo

1. Criei `jogo/planetas/ia.json`, com a lista de temas: o chatbot e 4 propostas minhas, marcadas como "em breve". A ponte para o Python saiu da jornada e foi para este arquivo.
2. Criei `jogo/src/superficie.js`: planeta esférico para andar, personagem animado, nave pousada, portais, caminhos de luz e neurônios luminosos.
3. Alterei `jogo/src/main.js`: agora há três níveis (Cosmos, superfície e tema). Ao terminar um tema, o jogador volta à superfície.
4. Mudei o salvamento para guardar temas, em `cosmos-do-codigo.progresso`, com número de versão. Quem já tinha concluído o planeta IA na chave antiga fica com o chatbot concluído.
5. Mudei a última frase da narração do chatbot, que falava em voltar ao espaço. Regravei só essa estação, com um novo argumento em `gerar_jornada.py`:

   ```powershell
   uv run --no-project --python 3.11 --with "kokoro>=0.9" --with soundfile --with numpy python gerar_jornada.py ..\..\jogo\jornadas\ia-chatbot.json ..\..\jogo\audio\ia-chatbot fim
   ffmpeg -y -loglevel error -i fim.wav -codec:a libmp3lame -b:a 96k fim.mp3
   ```

6. Criei `jogo/src/musica.js`: composição original de 16 compassos, a 66 batidas por minuto, tocada por sintetizador, sem arquivo de áudio. Não usei nenhuma melodia de jogo existente, porque a regra do projeto é só usar ativos livres. A música toca só no espaço, some ao pousar e volta ao decolar. A tecla `M` agora vale nos três níveis.
7. Ampliei `ferramentas/teste/testar_jogo.mjs` para cobrir pouso, caminhada, portal, tema em breve, volta à nave, decolagem e música.
8. Rodei o teste e olhei as capturas:

   ```powershell
   node testar_jogo.mjs <pasta das capturas>
   ```

9. Conferi os sites da lista do Guilherme e guardei tudo em `docs/RECURSOS_3D.md`. Não baixei nenhum modelo.
10. Atualizei `CLAUDE.md`, `README.md`, a Bíblia, o pedido original, o mapa, o cânone e `/novo-planeta`.
11. Fiz o commit local. Não enviei ao GitHub, porque isso aguarda a autorização dele.

## Erros e correções

| Erro | Causa | Correção |
|------|-------|----------|
| Ao voltar de um tema, a tela ficava quase branca | O personagem nascia tão perto do portal que a câmera ficava dentro dele | O ponto de volta passou de 0,12 para 0,27 radiano do portal |
| Portal "em breve" parecia aceso | O centro do desenho era branco | Tons apagados nos temas que ainda não existem |

## Resultado do teste

Passaram todas as 23 verificações, na RTX 2060 e com teclas reais. Entre elas:

- Pousa, anda até o portal, entra no tema e volta à superfície com o tema concluído
- Um tema em breve avisa e não abre
- Volta a pé até a nave, decola, e o próximo destino é Python
- O progresso continua depois de recarregar
- A música soa no espaço com nível máximo de 0,232, sem saturar. Ela para com `M`, para ao pousar e volta ao decolar

## Limitações

- **Não ouvi a música.** O teste mede que há som e que ele não satura, mas não diz se é bonita ou relaxante. Isso é com o Guilherme.
- Os 4 temas novos são só portais. Não têm narração nem mundo.
- A superfície funciona só no planeta IA, com neurônios fixos para todos os planetas. Outros planetas vão precisar de cenário próprio.
- Não há colisão com portais e neurônios: o personagem os atravessa.
- A superfície ainda não tem música nem narração.
