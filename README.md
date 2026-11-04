# 🌌 Cosmos do Código

Um jogo 3D em português sobre computação, feito só com ferramentas gratuitas. Você pilota uma nave entre planetas. Cada planeta é um assunto, e dentro dele você vira parte da explicação: no planeta da Inteligência Artificial, você é a mensagem que atravessa um chatbot de ponta a ponta.

## Como jogar

Clique duas vezes em `jogar.bat` (precisa do [Node.js](https://nodejs.org/)). O jogo abre no navegador e funciona sem internet. Ele fica disponível enquanto a janela minimizada "Cosmos do Codigo" estiver aberta.

| Onde | Teclas |
|------|--------|
| No espaço | `↑` acelera, `↓` freia, `←` `→` viram, `W` `S` sobem e descem, `Shift` é turbo, `Tab` troca o destino, `F` aponta para o destino, `Enter` entra no planeta |
| Dentro do planeta | Segure `→` para avançar, `←` volta, `Espaço` repete a narração, `M` liga e desliga o som, arraste o mouse para olhar, `Esc` sai |

## O que já existe

- O Cosmos com os 14 planetas, para pilotar
- Planeta **Inteligência Artificial**: a viagem de uma mensagem por um chatbot com RAG
- Os outros 13 planetas aparecem no mapa, mas ainda não têm jornada

## Documentos

- **O mapa com os 14 planetas:** [universo/MAPA.md](universo/MAPA.md)
- **Memória do universo:** [universo/CANONE.md](universo/CANONE.md)
- **Como um planeta é feito:** [docs/BIBLIA_DO_FORMATO.md](docs/BIBLIA_DO_FORMATO.md)
- **Pesquisa, ferramentas e licenças:** [docs/PESQUISA.md](docs/PESQUISA.md)

## Estrutura

```text
jogo/         o jogo: páginas, código, jornadas, áudio e o Three.js
universo/     mapa, cânone e dados dos planetas
ferramentas/  voz, testes automáticos e os scripts antigos do Blender
docs/         pesquisa, Bíblia e diário de trabalho
episodios/    testes da fase de vídeo, guardados como histórico
referencias/  vídeos de exemplo (fora do Git)
renders/      saída de vídeo da fase antiga (fora do Git)
```

Para criar um planeta novo, abra o Claude Code nesta pasta e digite `/novo-planeta Python`.
