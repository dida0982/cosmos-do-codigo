# 🌌 Cosmos do Código

Um jogo 3D em português sobre computação, feito só com ferramentas gratuitas. Você pilota uma nave entre planetas, pousa, anda a pé e escolhe um tema. Dentro do tema, você vira parte da explicação: no planeta da Inteligência Artificial, você pode ser a mensagem que atravessa um chatbot de ponta a ponta.

## Como jogar

Clique duas vezes em `jogar.bat`. Ele precisa do [Godot 4](https://godotengine.org/), que pode ser instalado com `winget install --id GodotEngine.GodotEngine`.

| Onde | Teclas |
|------|--------|
| No espaço | `Shift` acelera (segurando, chega ao turbo; soltando, a nave para), `←` `→` ou `A` `D` viram, `↑` `↓` ou `W` `S` sobem e descem, `Tab` troca o destino, `F` aponta para o destino, `Enter` pousa, `M` liga e desliga o som, `O` abre as opções, com o volume da música. Em qualquer lugar, `F5` reinicia o jogo e carrega as novidades |
| Na superfície | `↑` anda, `↓` recua, `←` `→` viram, `Espaço` pula, `Shift` corre, `Tab` troca o destino, `F` olha para o destino, `Enter` entra no portal ou decola perto da nave, `Esc` decola |
| Dentro de um tema | Segure `→` para avançar, `←` volta, `Espaço` repete a narração, `M` liga e desliga o som, arraste o mouse para olhar, `Esc` sai do tema. Nos desafios, `←` e `→` movem o desafio. Nos quizzes, responda com `1`, `2` ou `3` |

## O que já existe

- O Cosmos com os 15 planetas, para pilotar, com músicas originais e calmas no espaço e na superfície dos planetas
- A superfície do planeta **Inteligência Artificial**, para andar a pé, com 5 portais
- Dois temas prontos: a viagem de uma mensagem por um chatbot com RAG e como uma rede neural aprende, com desafio e quiz. Os outros 3 são propostas, marcadas como "em breve"
- O planeta do livro de IA, com 27 portais, um por capítulo. Os portais ainda estão "em breve"
- Os outros 13 planetas aparecem no mapa, mas ainda não dá para pousar neles

## Documentos

- **O mapa com os 14 planetas:** [universo/MAPA.md](universo/MAPA.md)
- **Memória do universo:** [universo/CANONE.md](universo/CANONE.md)
- **Como um planeta é feito:** [docs/BIBLIA_DO_FORMATO.md](docs/BIBLIA_DO_FORMATO.md)
- **Pesquisa, ferramentas e licenças:** [docs/PESQUISA.md](docs/PESQUISA.md)
- **Modelos e texturas livres:** [docs/RECURSOS_3D.md](docs/RECURSOS_3D.md)

## Estrutura

```text
godot/        o jogo: código, mundos, testes e conteúdo (planetas, jornadas, áudio, música)
universo/     mapa e cânone
ferramentas/  voz, música e testes. Também guarda os scripts antigos do Blender
docs/         pesquisa, Bíblia, decisões e diário de trabalho
episodios/    testes da fase de vídeo, guardados como histórico
referencias/  vídeos de exemplo (fora do Git)
renders/      saída de vídeo da fase antiga (fora do Git)
```

Para criar um planeta ou um tema novo, abra o Claude Code nesta pasta e digite `/novo-planeta Python`.
