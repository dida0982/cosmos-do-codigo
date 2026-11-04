# 04/11/2026: portal 1 do livro e conferência com os dias de hoje

O Guilherme decidiu: "vamos usar a edicao do pdf mesmo. ai vc vai sempre conferindo para mim se as informacoes estao corretas nos dias de hoje". Ele também aprovou o roteiro do portal 1.

## Passo a passo

1. Registrei a decisão e a nova regra em `docs/PLANETA_LIVRO_IA.md` e `CLAUDE.md`.
2. Conferi as afirmações marcantes do capítulo em fontes externas. O resultado está em `livro-ia-01-introducao.fontes.md`.
3. Mudei a narração onde o livro envelheceu. A principal mudança é no teste de Turing, que agora cita o estudo de Jones e Bergen de 2025. **Essa frase é diferente do roteiro que o Guilherme aprovou**, e ele foi avisado.
4. Acrescentei a pronúncia de nomes como Turing, McCulloch e Dartmouth, e gerei a voz das 16 paradas.
5. Criei `godot/planetas/livro/mundo_introducao.gd`: livro aberto, quatro salas, sala de Turing, mente, lógica, agente, oito pilares, trilho da história, árvore de combinações e exposição. Reutilizei o sete da rede neural e o chip do chatbot.
6. O motor passou a aceitar desafios por tecla (`tecla_desafio`), texto de instrução vindo do mundo (`texto_desafio`) e efeitos sonoros pedidos pelo mundo.
7. Ampliei o teste para jogar o portal inteiro, rodei e revisei as capturas de todas as paradas.
8. Fiz o commit e enviei ao GitHub, como autorizado.

## Erros e correções

Na revisão das capturas, com todos os testes já passando:

| Erro | Correção |
|------|----------|
| A frase do desafio das salas ficava atrás da legenda | A frase foi para o painel do alto da tela, e o teste passou a conferir esse texto |
| Placas pequenas demais para ler | Câmeras mais perto |
| Árvore da explosão virava uma barra brilhante | Menos níveis, pontos menores e menos brilho |
| Rótulos da história colidiam com placas | Reposicionei e removi os repetidos |
| O trilho cruzava a placa da explosão | Placa à direita e árvore à esquerda |
| O agente aparecia pequeno | Aumentei a escala em 1,5 |

## Limitações

- Ninguém jogou o portal com as próprias mãos.
- Não ouvi a voz. Os nomes estrangeiros são os mais arriscados.
- O visual é simples: robô, carro e peças são formas básicas.
- MYCIN, R1, Lisp e McCulloch e Pitts continuam sem segunda fonte.
- Com este portal feito, o planeta do livro conta como concluído, pela regra atual de "todos os temas prontos", mesmo com 26 portais em breve. Vale rever quando o Guilherme quiser.

## Erro no commit

O primeiro `git commit`, pelo PowerShell, não foi feito, e o comando seguiu sem avisar. A causa provável são as aspas na mensagem, e o erro estava escondido por `2>$null`. Percebi ao ver que o último commit continuava sendo o `0ec414c`. Refiz pelo Bash, com `git commit -F -`, e enviei: `dbbbfd5`.
