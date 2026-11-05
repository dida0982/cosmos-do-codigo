# Prompt para continuar o projeto

Cole o texto abaixo em uma sessão nova do Claude Code, aberta na pasta `cosmos-do-codigo`.

---

Vamos continuar o Cosmos do Código de onde paramos. Responda sempre em português do Brasil.

## Onde paramos

- O jogo é um jogo 3D educativo em Godot 4. Ele não é uma série de vídeos.
- O planeta do livro *Inteligência Artificial* (Russell e Norvig, 3ª edição do PDF) tem 4 de 27 portais prontos.
- Joguei o portal 4, "Além da busca clássica", e achei bons todos os desafios: montanha na névoa, botão de temperatura, plano com "e se" e mapa que se desenha ao andar.
- O último commit do portal é `0cd2e08`. Confira com `git log` e `git status` se o repositório está limpo. Se aparecer commit ou arquivo de outro agente, pare e me avise.

## O que fazer agora

Comece o **portal 5, "Busca competitiva"**, e pare antes da voz e do mundo:

1. Leia `CLAUDE.md` e os documentos que ele lista, principalmente `universo/MAPA.md`, `universo/CANONE.md`, `docs/BIBLIA_DO_FORMATO.md`, `docs/PLANETA_LIVRO_IA.md` e `docs/PESQUISA_JOGOS_EDUCATIVOS.md`.
2. Leia o capítulo 5 inteiro em `referencias/livro-ia/cap05.txt`, incluindo notas, exercícios e rodapés. O texto separa muitas palavras em linhas, então faça uma cópia compacta na pasta temporária da sessão, fora do repositório. O capítulo fica nas páginas 203 a 247 do PDF.
3. Confira com os dias de hoje o que o capítulo afirma, em fontes primárias sempre que der. O livro é de 2013, então jogos como xadrez e Go precisam de atenção especial. Confira também as contas e fique atento a erros de tradução do PDF, porque já achamos alguns.
4. Proponha o roteiro em `godot/conteudo/jornadas/livro-ia-05-busca-competitiva.json` e as fontes em `godot/conteudo/jornadas/livro-ia-05-busca-competitiva.fontes.md`, no formato do portal 4.
5. Atualize a situação em `docs/PLANETA_LIVRO_IA.md` e `universo/MAPA.md`, escreva o diário, faça o commit, envie ao GitHub e me mostre:
   - o que mudou até hoje;
   - como o portal fica;
   - o que fica de fora.
6. **Espere minha aprovação** antes de gerar a voz ou construir o mundo.

## O que o roteiro precisa ter

- **Algo novo e interativo.** Pedi isso para todo portal: ao menos uma mecânica que os anteriores não tinham, que seja o próprio conceito ensinado. Me diga qual é a novidade.
- **As regras da pesquisa:** tentar antes da explicação, prever antes de ver, dificuldade em degraus, dicas só quando o jogador empaca, e nada de pontos sem motivo.
- **Campos do motor:** `desafio`, `quiz`, `previsao` e `revisao`. A revisão precisa ligar o tema a um portal anterior.
- **Continuidade:** cumpra a semente deixada no fim do portal 4: "e se houver alguém tentando fazer você perder?". Inclua ao menos um "lembra?" com um objeto de um portal anterior, que volte igual.
- **O jogador:** a ideia inicial no plano é "uma posição de jogo". Pode propor outra, se for melhor.
- **Uma ideia para avaliar, não uma decisão:** jogar de verdade contra a IA. Por exemplo, o jogador faz o papel do minimax e da poda alfa-beta, ou enfrenta um adversário que usa esses algoritmos.

## Depois da aprovação

Siga o mesmo caminho do portal 4:

1. Gere a voz e acrescente termos novos em `ferramentas/voz/pronuncia.json`.
2. Simule os desafios antes de programar, para conferir se dá para resolvê-los e se ensinam o que devem.
3. Crie o mundo em `godot/planetas/livro/`, sobre a base `godot/nucleo/mundo_estacoes.gd`. O modelo mais recente é `godot/planetas/livro/mundo_alem_da_busca.gd`.
4. Registre o mundo em `MUNDOS`, em `godot/nucleo/principal.gd`, e ligue a jornada no item `cap05` de `godot/conteudo/planetas/livro-ia.json`.
5. Crie `_jogar_portal_5` em `godot/testes/teste_jogo.gd` e chame essa função em `_visitar_livro`.
6. Rode o teste e olhe as capturas uma a uma. Os problemas visuais do portal 4 só apareceram nelas.
7. Atualize o cânone, o mapa, o plano e o diário. Faça o commit, envie ao GitHub e me avise.

## Cuidados práticos neste computador

- **Teste:** o jogo inteiro leva mais de 10 minutos. Rode em segundo plano, com `-Limite 1000`, e guarde as capturas na pasta temporária da sessão.
- **`uv` e `ffmpeg`:** rode pelo PowerShell, depois de atualizar o PATH com os valores de User e Machine. O `uv` não existe no Bash.
- **Python:** o comando `python` no Bash não funciona e pode travar o terminal. Use `uv run --no-project --python 3.11 python` pelo PowerShell.
- **Commits:** faça pelo Bash, com `git commit -F - <<'EOF'`, porque aspas quebram no PowerShell. Termine a mensagem com a linha de coautoria indicada na sessão.
- **Jogo aberto:** não feche a janela. Eu aplico as mudanças com `F5`.

## O que eu avalio

O teste automático não mede a diversão nem a pronúncia: isso fica comigo. Quando terminar, me diga exatamente o que testar e o que não foi testado. Faça um assunto por vez, sem pular a minha aprovação do roteiro.
