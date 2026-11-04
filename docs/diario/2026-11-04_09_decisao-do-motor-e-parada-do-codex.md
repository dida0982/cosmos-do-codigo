# 04/11/2026: decisão do motor e parada do Codex

O Guilherme pediu a melhor forma gratuita de continuar um jogo grande, "se precisar colocar no godot ou coisa parecida. vc que sabe". Durante o trabalho, pediu também: "code barrar o codex [...] deixa so vc mesmo mexer no projeto".

## Passo a passo: motor

1. Pesquisei Godot, Three.js, Unity e Unreal: licenças, web, C#, testes automáticos e controle de versão.
2. Instalei o Godot fora do repositório:

   ```powershell
   winget install --id GodotEngine.GodotEngine --exact --silent --accept-package-agreements --accept-source-agreements --disable-interactivity
   ```

   Versão instalada: 4.7.2. O `winget` não criou o comando `godot` no PATH, porque não tinha permissão de administrador. O executável fica em `%LOCALAPPDATA%\Microsoft\WinGet\Packages\GodotEngine.GodotEngine_*`.

3. Escrevi um projeto de teste descartável na pasta temporária da sessão. Ele não entrou no repositório.
4. Rodei o teste com a jornada real e olhei a captura final:

   ```powershell
   Godot_v4.7.2-stable_win64_console.exe --headless --path <teste> --import
   Godot_v4.7.2-stable_win64_console.exe --path <teste> --resolution 1280x720 -- <ia-chatbot.json> <pasta das fotos>
   ```

5. Registrei a decisão, os resultados e os limites em `docs/DECISAO_MOTOR.md`.

## Passo a passo: Codex

1. Antes de parar o Codex, conferi que não havia processo `git` em execução nem `.git/index.lock`, e que o repositório estava limpo e igual ao GitHub. O último commit dele era o `bb0bfdc`.
2. Encerrei só o processo do Codex da extensão do VS Code, com os filhos dele:

   ```powershell
   taskkill.exe /PID 10420 /T /F
   ```

3. Confirmei que nenhum processo `codex.exe`, `node_repl` ou `code-mode-host` ficou ativo.
4. Criei `AGENTS.md`, que instrui outros agentes a não alterar o repositório, e acrescentei a regra em `CLAUDE.md`.

Não desinstalei a extensão nem alterei configurações do VS Code. Também deixei rodando dois processos que não são do projeto: `codex-windows-sandbox-service` e o host do plugin do Chrome.

## Erros e correções

| Erro | Causa | Correção |
|------|-------|----------|
| O primeiro teste do Godot não avançava e passou de 240 s | O jogador começava "travado" à espera de soltar a tecla, e a tecla simulada nunca era solta | Corrigi o estado inicial e coloquei limite de 90 s |
| Risco de teste falso | Uma variável `_seta` faria o jogador andar sem a tecla | Removi, e o movimento passou a depender da tecla simulada |

## Resultado

- Decisão: migrar para o Godot 4 com GDScript. A migração ainda não começou e aguarda o Guilherme.
- O teste leu a jornada real, parou nas estações 1, 2 e 3 e salvou 4 capturas. Média de 55,5 quadros por segundo, pior quadro em 7,4, e 682 MB de memória de vídeo.
- A captura final caiu em um enquadramento ruim: prova que capturar funciona, não compara beleza.
- Fiz commit local deste registro. Não enviei ao GitHub.

## Limitação

O Codex pode voltar se o Guilherme abrir o painel dele e pedir algo, ou se a extensão reiniciar. O `AGENTS.md` é uma instrução, não um bloqueio. O bloqueio completo seria desativar a extensão no VS Code, e isso fica com ele.
