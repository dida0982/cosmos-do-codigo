# 27/12/2026: os livros do universo

O Guilherme mandou 16 fotos (15 capas e a mesa) e pediu para guardar no repositório as imagens, os nomes, os autores e os demais dados, e mostrar no README que cada planeta é um livro e cada portal é um capítulo.

## Passo a passo

1. Clone do repositório na nuvem com `git clone --depth 1` e leitura do `CLAUDE.md`, do mapa, do pedido original e dos diários do dia.
2. Conferido na API do GitHub que o repositório continua privado, porque as capas pertencem às editoras.
3. As 15 fotos das capas foram copiadas sem alteração para `docs/imagens/livros/fotos/`, com o nome do livro.
4. Um script em Python com OpenCV (`getPerspectiveTransform` e `warpPerspective`) recortou e endireitou cada capa em 600x840, em `docs/imagens/livros/`. A foto da mesa foi girada 90 graus.
5. Conferidas as 15 capas lado a lado: títulos e autores legíveis em todas.
6. Criado `docs/LIVROS.md`, com título, autores, editora, edição e planeta de cada livro. Os dados saíram das capas. O primeiro nome de Austin (Todd) não está na capa e foi completado.
7. README: seção nova com a regra, a foto da mesa e as 15 capas, frase de abertura e rodapé atualizados.
8. `universo/MAPA.md` e `docs/PEDIDO_ORIGINAL.md` atualizados com a regra e a mensagem dele.
9. Conferidos os links e as imagens dos arquivos alterados.

## Decisões

- "Vídeos 3D" foi tratado como animação 3D jogável, porque ele já corrigiu que o projeto é um jogo.
- As capas ficam só na documentação. A pasta do jogo (`godot/`) não mudou, então o teste do jogo não foi rodado.
- As fotos de capítulos continuam fora do Git. A exceção são as capas, a pedido dele.

## O que falta

- Fotos dos sumários, para listar os portais de 14 livros.
- Criar os planetas de SQL e de Algoritmos (Manzano e Oliveira).
- Decidir se HTML e CSS viram um planeta só, já que o livro é um só.

## Resultado

- Commit `docs: adiciona os livros do universo e atualiza o README` e `git push origin main`.
