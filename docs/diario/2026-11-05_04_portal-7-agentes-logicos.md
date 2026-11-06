# 05/11/2026: portal 7, agentes lógicos

Feito sem pedir aprovação, como o Guilherme autorizou para todos os portais do livro.

## Passo a passo

1. Criei uma cópia compacta do capítulo 7 na pasta temporária: as 6.413 linhas viraram 675.
2. Li o capítulo inteiro: seções 7.1 a 7.8, notas, exercícios 7.1 a 7.27 e as 13 notas de rodapé. Guardei as anotações em `notas_cap07.md`, na pasta temporária.
3. Conferi com os dias de hoje, em buscas na web: data do Hunt the Wumpus, recorde de pior caso do 3-SAT, prova do limiar de satisfatibilidade para k grande e o problema dos ternos pitagóricos booleanos.
4. Simulei 200 mil cavernas (`wumpus21.py` e `wumpus21b.py`) para conferir os "21% de mundos injustos". O número do livro bate com a definição estreita (ouro em um poço ou cercado por poços: 21,1%). Contando todo ouro inalcançável, dá 26,4%.
5. Procurei por simulação (`caverna_cap07.py`) uma caverna própria em que o ouro se alcança só por salas provadas seguras. Escolhi poços em [1,3], [1,4] e [2,4], wumpus em [2,2] e ouro em [3,3]. Os fedores em [1,2] e [2,1] provam onde está o wumpus, como no exemplo do livro, mas em outra geometria.
6. Escrevi o roteiro em `godot/conteudo/jornadas/livro-ia-07-agentes-logicos.json` (18 paradas, três desafios, quatro previsões, quiz e revisão) e as fontes em `.fontes.md`.
7. Acrescentei à pronúncia: wumpus, DPLL, WALKSAT, SAT, NP-completo, Stephen Cook, Horn e terabytes. Esses termos foram no commit do portal 6.
8. Gerei a voz (18 arquivos) depois de o teste do portal 6 terminar, para não disputar processador com ele, e converti para MP3.
9. Criei o mundo em `godot/planetas/livro/mundo_agentes_logicos.gd`. A caverna faz verificação de modelos sobre a fronteira a cada passo. Registrei o mundo em `MUNDOS` e liguei a jornada no item `cap07`.
10. Criei `_jogar_portal_7` no teste. Ele confere as contas (3 mundos combinam, a resolução corta o par certo), tenta entrar em uma sala não provada (recusada), chega ao ouro sem nunca pisar em poço ou wumpus, tenta riscar um mundo que combina (recusado), risca os 5 que contradizem, tenta resolver duas cartas sem par (recusado) e chega à carta vazia.
11. Rodei o teste completo: 258 verificações, `FALHAS=0`. Olhei as capturas.
12. Corrigi o que as capturas mostraram e rodei o teste de novo.
13. Atualizei o cânone, o mapa e o plano. Fiz o commit e enviei ao GitHub.

## Erros

| Erro | Correção |
|------|----------|
| Uma lista tipada de salas recebia `null` (o wumpus fora da fronteira) | Usei uma lista sem tipo |
| Na caverna, "brisa fedor" passava da borda da sala | Uma percepção por linha, com letra menor |
| As cartas da resolução tinham letra pequena, e a fileira de cima ficava sob a caixa de dica | Três cartas por fileira, letra maior, fileiras mais baixas |
| A placa das pistas dos mundos ficou pequena | Placa maior |
| A cena do agente híbrido mostrava três salas possíveis para o wumpus, mas com fedor em [1,2] e [2,1] ele já está provado em [2,2] | A cena mostra o momento anterior: só [1,1] e [1,2] visitadas, e dois fantasmas, em [1,3] e [2,2] |

## Resultado

- **Primeiro teste:** 258 verificações e `FALHAS=0`. As capturas mostraram os problemas de desenho listados acima.
- **Segundo teste, depois das correções:** de novo 258 verificações e `FALHAS=0`. A caverna, as cartas e a cena do agente híbrido ficaram corretas.

## O que o Guilherme precisa avaliar

- A pronúncia de wumpus ("uâmpus"), DPLL, WALKSAT, SAT, Stephen Cook e Horn.
- Se a exploração da caverna fica clara e divertida: o jogador só entra onde já está provado, e o jogo explica cada recusa.
- Se as cartas da resolução ficam compreensíveis para quem nunca viu lógica.

## Limitações

- O teste automático não avalia a diversão nem a pronúncia.
- A caverna supõe que o wumpus não fica em uma sala com poço. Isso não muda nenhuma conclusão nesta caverna.
- A caverna não tem flecha nem a ação de sair.
