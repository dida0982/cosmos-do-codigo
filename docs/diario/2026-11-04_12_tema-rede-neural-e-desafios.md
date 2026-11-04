# 04/11/2026: tema da rede neural, desafio e quiz

O Guilherme aprovou o Godot, aprovou o roteiro da rede neural, pediu para testar interações e autorizou o envio do commit `b6642cf`.

## Passo a passo

1. Conferi que nenhum outro agente estava ativo e enviei o commit, com `git push origin main` (`e7874d8..b6642cf`).
2. Aposentei a versão web: parei o servidor local dela e removi com `git rm` a pasta `jogo/`, `jogar_versao_web.bat`, `testar_jogo.mjs` e as dependências de teste em Node. Tudo continua no histórico do Git.
3. Deixei `godot/conteudo/planetas.json` como fonte única dos planetas, removi `universo/planetas.json` e ajustei os scripts antigos do Blender.
4. Conferi nas fontes as afirmações que faltavam: época, pesos aleatórios e treino de modelos de linguagem. O registro está em `ia-rede-neural.fontes.md`.
5. Acrescentei ao roteiro aprovado o desafio e o quiz. Duas frases mudaram para isso: o fim da descida do gradiente ("Agora é com você...") e o fim da última estação ("Antes de sair, responda à pergunta na tela").
6. Gerei a voz das 10 estações, com `784` e `28` por extenso em `pronuncia.json`:

   ```powershell
   uv run --no-project --python 3.11 --with "kokoro>=0.9" --with soundfile --with numpy python gerar_jornada.py ..\..\godot\conteudo\jornadas\ia-rede-neural.json ..\..\godot\conteudo\audio\ia-rede-neural
   ```

7. Criei `godot/planetas/ia/mundo_rede_neural.gd` e movi o chip do modelo de linguagem para `godot/objetos_comuns/chip_rede.gd`, usado nos dois temas.
8. Ampliei o motor com `desafio` por estação e `quiz` por jornada, ambos definidos no JSON. Também passou a aceitar vistas de câmera em coordenadas do mundo.
9. Criei `ferramentas/musica/gerar_efeitos.py`, com os sons originais de acerto e erro.
10. Ampliei o teste para jogar os dois temas, rodei e revisei as capturas.
11. Atualizei a documentação e fiz o commit local. Não enviei este commit: a autorização foi para o anterior.

## Erros e correções

| Erro | Causa | Correção |
|------|-------|----------|
| Cenas misturadas: imagens do 7 por todo o caminho, placas de outras estações ao fundo | Tudo ficava visível ao mesmo tempo no mesmo espaço | Cada estação mostra só seus grupos, pela tabela `CENAS` |
| Vale quase branco | A luz estourava a cor | Material sem sombreamento, com as cores exatas |
| Dígitos 8 e 9 sob a legenda | Câmera alta demais | Câmera nivelada e mais afastada |
| Placa de código cortada | Texto largo demais | Fonte menor |
| WebFetch falhou no site do livro de Nielsen, por erro de certificado | O site responde com o certificado de outro domínio | Li com `curl` pela URL `http` |

## Resultado do teste

Todas as verificações passaram, nos dois temas. O teste cobre: desafio com seta errada e certa, quiz bloqueando a saída, resposta errada e resposta certa.

## Limitações

- **Ninguém jogou o desafio com as próprias mãos.** O teste não diz se ele é divertido.
- Não ouvi a nova narração nem os efeitos.
- O desafio é uma simplificação: um único peso em uma parábola, e a placa avisa isso.
- O planeta volta a ter tema pendente para quem o concluiu antes, como previsto na Bíblia.
- Só este tema tem desafio e quiz. O chatbot ficou como estava, até o Guilherme decidir.
