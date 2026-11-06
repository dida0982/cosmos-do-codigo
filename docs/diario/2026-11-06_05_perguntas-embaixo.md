# 06/11/2026: perguntas embaixo, depois da voz

## O problema

O Guilherme mandou uma captura do portal 6. A previsão "qual região você decide agora?" cobria o mapa da Austrália, justamente o que ela perguntava. Ele pediu uma pesquisa sobre como outros jogos resolvem isso e a melhor solução.

## A pesquisa

- **Jogos de diálogo:** muitos põem o texto e as escolhas no terço de baixo da tela, com listas de 2 a 4 opções ([estudo de caso de UI de diálogo](https://tommartin.myblog.arts.ac.uk/?p=168), [guia de UI de diálogo](https://www.abratabia.com/game-ui-design/dialogue-ui.php)). O Disco Elysium pôs o diálogo numa coluna à direita para deixar a cena livre ([80.lv](https://80.lv/articles/disco-elysium-working-on-ui-design)).
- **Desenvolvedores:** um fórum alerta que o jogador pode escolher uma opção sem querer, quando a mesma tecla serve para avançar ([Adventure Creator](https://adventurecreator.org/forum/discussion/comment/36297/)).
- **Aprendizagem multimídia (Mayer):** imagem e narração devem andar juntas, e texto demais na tela junto com a narração atrapalha ([Cambridge Handbook of Multimedia Learning](https://www.cambridge.org/core/services/aop-cambridge-core/content/view/CD5B7AE1279A9AB81F8EEBB53DBEC86E)).

Nas nossas estações, a animação fica do horizonte para cima, e a faixa de baixo é chão vazio.

## A solução

1. **Lugar:** previsão, quiz, revisão e os comentários depois da resposta aparecem no painel de baixo (`painel_pergunta`, em `godot/nucleo/hud.gd`), no lugar da legenda, com as opções lado a lado. A caixa do alto ficou só para as instruções curtas dos desafios.
2. **Momento:** a pergunta fica guardada (`pergunta_adiada`, em `godot/nucleo/principal.gd`) até a voz terminar. Enquanto isso, um aviso acima da legenda diz: "Uma pergunta aparece quando a voz terminar. Enter: ver agora". Com o som desligado, a pergunta aparece na hora.
3. **Sem resposta às cegas:** os números não respondem a uma pergunta que ainda não apareceu.

## Teste

- O teste automático desliga a espera (`perguntas_esperam_voz = false`), para não ouvir cada narração inteira.
- Na previsão do tema RAG, ele liga a espera e confere quatro coisas: a pergunta espera a voz, o aviso aparece, um número apertado antes não responde e o Enter mostra a pergunta embaixo.
- `texto_da_dica` e `clicar_opcao` passaram a ler também o painel de baixo.

## Resultado

Registrado no fim do diário `2026-11-06_04_tema-rag.md`, com o teste completo.
