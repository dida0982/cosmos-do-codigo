# 04/11/2026: portal 4, Além da busca clássica

O Guilherme aprovou o roteiro do portal 4.

## Passo a passo

1. Acrescentei a pronúncia de LRTA, Perseverance, NASA, 3D, on-line e E-OU, e gerei a voz das 16 paradas.
2. Antes de programar, simulei em Python o terreno da temperatura, o editor de planos e o labirinto. A primeira versão do terreno quase nunca funcionava, então a refiz. Os números estão nas fontes.
3. Criei `godot/planetas/livro/mundo_alem_da_busca.gd`, sobre a base `mundo_estacoes.gd`.
4. Acrescentei ao motor os campos `previsao` (`jornada.gd`, `principal.gd`, `hud.gd`) e `revisao` (`principal.gd`).
5. Registrei o mundo em `principal.gd` e liguei o portal em `godot/conteudo/planetas/livro-ia.json`.
6. Ampliei `godot/testes/teste_jogo.gd` para jogar o portal inteiro.
7. Rodei o teste três vezes, revisei as capturas, corrigi e rodei de novo.
8. Atualizei a Bíblia do formato, o plano do livro, o mapa e o cânone.
9. Fiz o commit e enviei ao GitHub, como autorizado.

## Comandos do teste

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ferramentas\teste\testar_godot.ps1 -Pasta <capturas> -Limite 1000
```

## Novidades no jogo

- **Montanha na névoa:** só aparecem o estado atual e os dois vizinhos.
- **Botão de temperatura:** roda o algoritmo do livro, com a temperatura controlada pelo jogador.
- **Plano com "e se":** editor de árvore, que aceita qualquer plano válido e recusa ações que repetem uma situação do ramo.
- **Mapa que se desenha:** o labirinto aparece onde o jogador passa e, no fim, o jogo mostra a razão competitiva.
- **Previsão e revisão:** perguntas antes de uma revelação e uma pergunta sobre um portal anterior. Valem para os próximos portais.

## Erros e correções

| Erro | Causa | Correção |
|------|-------|----------|
| O primeiro teste parou no limite de 580 s, antes do fim do portal | O jogo inteiro já leva mais de 10 minutos para ser testado | Rodei em segundo plano, com limite de 1.000 s |
| No terreno da temperatura, a bola quase nunca chegava ao buraco mais fundo | Terreno longo demais para a velocidade da bola | Terreno menor, com buracos mais rasos, conferido na simulação |
| Textos atrás do painel de dica na névoa, na temperatura e em Marte | Placas no alto da cena | Placas mais baixas |
| A pergunta de previsão cobria o jogador na montanha | Câmera perto demais | Câmera mais afastada e mirando mais alto |
| A névoa parecia uma fileira de holofotes | Poucas nuvens, muito opacas | Mais nuvens, maiores e mais transparentes |
| O chão do aspirador aparecia de lado | A câmera ficava na altura do chão | Mundos pequenos inclinados para a câmera |
| A bola da temperatura sumia atrás das colunas | Mesma profundidade das colunas | Bola à frente das colunas |
| O caminho do labirinto ficava quase branco | Brilho alto demais | Menos brilho, e o verde e o laranja agora se distinguem |
| Dois códigos com risco de erro: uma linha sem sentido nas paredes e uma comparação de dicionários | Erros meus, percebidos antes de rodar | Corrigidos na revisão do código |

## Resultado

- 160 verificações, `FALHAS=0`, 0 avisos de tempo esgotado.
- No desafio da temperatura, o teste precisou de 2 tentativas.
- O teste registrou 54 quadros por segundo no pior momento das últimas medições do jogo.
- Continua aparecendo o aviso técnico de memória ao fechar o jogo, já visto antes.

## Limitações

- Ninguém jogou o portal com as próprias mãos. Teste automático não avalia a diversão.
- Não ouvi a voz. LRTA, Perseverance, on-line, E-OU e 3D são os pontos mais arriscados.
- O teste percorre o labirinto pelo caminho mais curto, então só uma pessoa vai mostrar como é explorar de verdade.
- O teste resolve o plano só com a solução do livro. Outros planos válidos foram conferidos na simulação em Python, não dentro do jogo.
- Revi as capturas da versão anterior nas cenas que não mudaram desde então.
