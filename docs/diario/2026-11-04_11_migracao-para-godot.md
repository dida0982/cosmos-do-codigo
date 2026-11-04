# 04/11/2026: migração para o Godot e pulo

O Guilherme aprovou a caminhada e a música, escolheu a rede neural como próximo tema e autorizou a migração e o envio de 2 commits. Depois, enviou recursos para o Godot e pediu: "quando apertar "espaço"no teclado. coloque o boneco para pular".

## Passo a passo

1. Conferi que nenhum outro agente estava ativo e enviei os commits:

   ```powershell
   git push origin main
   ```

   Resultado: `bb0bfdc..e7874d8`.

2. Criei `godot/` e copiei o conteúdo para `godot/conteudo/`: planetas, jornadas, fontes e áudios. A versão web em `jogo/` continua intacta.
3. Escrevi a música em `ferramentas/musica/gerar_musica.py`, com a mesma composição de `jogo/src/musica.js`. A diferença é que agora ela vira um arquivo, porque a síntese ao vivo era específica do navegador. Duração de 58,2 s, com o fim dando a volta no início:

   ```powershell
   uv run --no-project --python 3.11 --with numpy --with soundfile python gerar_musica.py <espaco.wav>
   ffmpeg -y -i <espaco.wav> -c:a libvorbis -q:a 5 ..\..\godot\conteudo\musica\espaco.ogg
   ```

4. Reescrevi o jogo em GDScript: `nucleo/` (kit, placa, cosmos, superfície, jornada, hud, principal) e `planetas/ia/mundo_chatbot.gd`.
5. Criei o teste `godot/testes/teste_jogo.gd`, com teclas simuladas e capturas, e o lançador `ferramentas/teste/testar_godot.ps1`:

   ```powershell
   powershell -NoProfile -ExecutionPolicy Bypass -File ferramentas\teste\testar_godot.ps1 -Pasta <capturas>
   powershell -NoProfile -ExecutionPolicy Bypass -File ferramentas\teste\testar_godot.ps1 -Pasta <capturas> -Estacoes
   ```

6. Acrescentei o pulo com `Espaço` na superfície.
7. `jogar.bat` agora abre o Godot. A versão anterior ficou em `jogar_versao_web.bat`.
8. Guardei os recursos enviados em `docs/RECURSOS_3D.md`. Não instalei nada e não baixei modelos.
9. Escrevi a proposta do tema da rede neural em `godot/conteudo/jornadas/ia-rede-neural.json`, com as fontes. Parei aí, porque a regra do projeto pede a aprovação do roteiro antes da voz e do mundo.
10. Atualizei a documentação e fiz o commit local. Não enviei este commit, porque a autorização era para os 2 anteriores.

## Erros e correções

| Erro | Causa | Correção |
|------|-------|----------|
| `Assigned value for constant "MUNDOS" isn't a constant expression` | Nome de classe global não é constante | `preload` do script |
| Teste travava em estações diferentes e parecia lento | Medi 60 quadros por segundo: minha hipótese de lentidão estava **errada**. A causa provável é a janela do teste ter pegado o foco enquanto o Guilherme digitava. Uma execução começou com a nave fora do lugar, o que combina com isso. Não foi comprovado | A janela do teste não aceita foco, e as teclas simuladas são reafirmadas a cada quadro. Depois disso, as execuções passaram sem travar |
| Legenda estreita, cobrindo a cena | `reset_size` encolhia o painel ancorado | Largura mínima no texto e altura recalculada |
| Títulos grandes, funil tampando a cena, chão claro | Valores copiados do Three.js, com luz diferente | Tamanhos e materiais ajustados |
| Avisos de memória ao fechar | Níveis fora da árvore não eram liberados | `_exit_tree` libera os níveis. Ainda aparece `1 ou 2 resources still in use`, sem efeito no jogo |

## Resultado do teste

26 verificações passaram em uma execução completa, com a RTX 2060. As capturas das 11 estações foram revisadas em mosaico. Média de 58 quadros por segundo, em 1600x900.

## Limitações

- O progresso da versão web não passa para o Godot. Ele fica em `user://progresso.json`.
- **Não ouvi a música nem a voz** nesta versão. O teste mede só o nível do som, com um dispositivo de áudio vazio.
- Não testei o jogo com a mão de uma pessoa: as teclas foram simuladas.
- Não exportei um executável final nem a versão web do Godot.
- Os dados dos planetas existem em dois lugares, `universo/planetas.json` e `godot/conteudo/planetas.json`, até a versão web ser aposentada.
