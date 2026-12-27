# 27/12/2026: visual novo e README com prints

Pedidos do Guilherme, na ordem:

1. Atualizar o README e colocar prints reais, como uma propaganda do jogo.
2. Pesquisar No Man's Sky e deixar o gráfico do jogo igual, só com ferramentas gratuitas.

Como o gráfico mudaria os prints, o item 2 foi feito primeiro.

## 1. Pesquisa

- Artigos sobre a direção de arte (GamesBeat, Engadget, Push Square, 80.lv): capas de ficção científica dos anos 70, cores vivas, nada de espaço preto e plantas em contraste com o capim.
- Página do jogo na Steam: imagens e quadros de dois trailers. Não assisti aos vídeos inteiros.
- **O que foi aproveitado é a linguagem visual**: céu claro, planetas gigantes no horizonte, névoa, capim denso e nebulosas. Nenhum modelo, textura ou desenho de nave foi copiado.

## 2. O que mudou no jogo

| Arquivo | Mudança |
|---------|---------|
| `godot/nucleo/visual.gd` (novo) | Nebulosas, planetas com atmosfera e nuvens, anéis, asteroides, poeira que vira risco em alta velocidade, céu da superfície, terreno, capim, árvores, cristais e nave |
| `godot/nucleo/relevo.gd` (novo) | Montanhas e colinas. O chão fica plano na nave, nos portais e nas trilhas |
| `godot/nucleo/superficie.gd` | Usa o visual novo. O sol e os planetas do céu acompanham quem anda. Traje novo. A câmera não atravessa morros |
| `godot/nucleo/cosmos.gd` | Usa o visual novo. Os nomes dos planetas distantes somem, porque ficavam uns sobre os outros |
| `godot/nucleo/kit.gd` | Dentro dos temas: nebulosa escura, serras ao longe e grade mais discreta |
| `godot/nucleo/hud.gd`, `placa.gd` | Contorno nos textos e placas opacas, para ler sobre o céu claro |
| `godot/project.godot` | Limite de 60 quadros por segundo, para não forçar a placa de vídeo |

O raio da superfície passou de 80 para 120, e a velocidade subiu na mesma proporção. Os tempos de caminhada são os mesmos.

## 3. Erros e correções

- Rótulos do espaço deixavam um contorno preto ao sumir: o contorno agora some junto.
- Placas ficavam cinza no céu claro: fundo opaco e névoa mais longe.
- Morros, copas e capim tapavam o personagem: a câmera chega mais perto, e as folhas coladas nela somem.
- Céu dos temas de IA misturava vermelho e verde: agora puxa para o roxo e o azul.

## 4. Teste

Feito em um computador na nuvem, sem placa de vídeo, com Godot 4.7.2 no Linux e renderização por software (`--resolution 320x180`).

- Primeira tentativa do teste completo: falhou por tempo, porque a superfície rodava a 6 quadros por segundo.
- Segunda tentativa: em uma cópia do teste que só desenha a superfície na hora da foto. A cópia não foi para o repositório.
- Uma falha no portal 4 apareceu com os prints rodando ao mesmo tempo, quando faltou memória. Sozinho, o teste passou.
- **Teste `--so-livro4`:** 62 ok, 0 falhas.
- **Teste completo:** 654 ok, 0 falhas.
- Depois do teste completo, só mudou a cor do céu dos temas, conferida nas capturas.
- **Falta:** jogar no PC do Guilherme e ver os quadros por segundo e a temperatura da placa de vídeo.

## 5. README

- Reescrito como página de apresentação, com 11 capturas do jogo em `docs/imagens/` (1600x900, JPG).
- As capturas saíram do próprio jogo, por um script que coloca o personagem ou a nave em cada lugar.
- Números contados nos arquivos: 23 portais, 365 estações e 61 desafios.
- O README antigo ainda dizia que os portais do livro estavam "em breve".
- `docs/BIBLIA_DO_FORMATO.md` ganhou a seção "Visual".

## Resultado

- Commit `feat: visual novo do universo e README com prints` e `git push origin main`.
