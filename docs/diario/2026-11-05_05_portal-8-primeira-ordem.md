# 05/11/2026: portal 8, lógica de primeira ordem

Feito sem pedir aprovação, como o Guilherme autorizou para todos os portais do livro.

## Passo a passo

1. Criei uma cópia compacta do capítulo 8 na pasta temporária: as 4.819 linhas viraram 596.
2. Li o capítulo inteiro: seções 8.1 a 8.5, notas, exercícios 8.1 a 8.28 e as 11 notas de rodapé. Guardei as anotações em `notas_cap08.md`, na pasta temporária.
3. Conferi com os dias de hoje, em buscas na web: o reinado do rei João, o experimento de Loftus e Palmer, o estudo de Mitchell (2008), o uso de solucionadores de lógica na Amazon (Zelkova) e o provador Vampire (guardado para o portal 9).
4. Refiz as contas com `modelos_cap08.py`. Achei um problema no livro: o número de 137.506.194.466 modelos com até 6 objetos não segue a definição do próprio livro. Pela definição, são 2.474.741.076.546. O número do livro sai de contar só dois casos para as constantes.
5. Escrevi o roteiro em `godot/conteudo/jornadas/livro-ia-08-primeira-ordem.json` (18 paradas, dois desafios, duas previsões, quiz e revisão) e as fontes em `.fontes.md`.
6. Acrescentei à pronúncia: PernaEsquerda, guugu yimithirr, Goldbach e Amazon.
7. Gerei a voz (18 arquivos) e converti para MP3.
8. Criei o mundo em `godot/planetas/livro/mundo_primeira_ordem.gd`, registrei em `MUNDOS` e liguei a jornada no item `cap08`.
9. Criei `_jogar_portal_8` no teste. Ele confere as contas (3 respostas no somador, a regra com implica vale em todos e a com "e" falha na coroa), erra uma vez de propósito no "para todo", avalia as duas versões da regra, encontra as três entradas do somador e responde ao quiz e à revisão.
10. Rodei o teste completo e olhei as capturas.
11. Atualizei o cânone, o mapa e o plano. Fiz o commit e enviei ao GitHub.

## Erros

| Erro | Correção |
|------|----------|
| O livro diz que João reinou até 1215 | A narração corrige para 1216 e avisa |
| A conta de modelos do livro não segue a definição dele | A narração dá os dois números |

## Resultado

- **Teste completo:** 278 verificações e `FALHAS=0`.
- **Capturas:** o circuito e o "para todo" funcionaram. Ajustei três detalhes:
  - a marca "não vale" de Ricardo cobria o rótulo "irmãos";
  - os nomes Ricardo e João ficavam minúsculos;
  - o texto "OU exclusivo" passava da porta.

  Esses ajustes serão conferidos nas capturas do teste do portal 9.

## O que o Guilherme precisa avaliar

- A pronúncia de guugu yimithirr, Goldbach, Amazon e PernaEsquerda.
- Se o "para todo" visitando cada objeto deixa claro o erro de usar o "e".
- Se os fios do circuito que acendem ajudam a entender as portas.

## Limitações

- O teste automático não avalia a diversão nem a pronúncia.
- A família é inventada e tem poucos membros.
