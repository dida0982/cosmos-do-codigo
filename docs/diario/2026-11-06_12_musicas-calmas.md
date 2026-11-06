# 06/11/2026: mais músicas, todas calmas, no espaço e nos planetas

Pedidos do Guilherme:

1. "Coloque mais músicas no menu inicial e coloque músicas dentro do planeta também. Só não precisa colocar dentro do portal."
2. Logo depois: "coloque somente músicas calmas, tranquilas e relaxantes."

## Passo a passo

1. **Gerador:** `ferramentas/musica/gerar_musica.py` passou a guardar várias composições num dicionário (`COMPOSICOES`), cada uma com andamento, acordes, arpejo, melodia e timbre. A primeira música (`espaco`) ficou igual, e o arquivo dela não foi refeito. `python gerar_musica.py todas <pasta>` gera todas as outras.
2. **Cinco composições novas, todas originais:**

   | Faixa | Onde | Tom | Andamento | Duração |
   |-------|------|-----|-----------|---------|
   | Nebulosa (`espaco2`) | espaço e abertura | lá menor | 60 | 64 s |
   | Órbita (`espaco3`) | espaço e abertura | ré maior | 60 | 64 s |
   | Estrela distante (`espaco4`) | espaço e abertura | mi menor | 56 | 69 s |
   | Passos (`superficie1`) | superfície | dó maior | 62 | 62 s |
   | Clareira (`superficie2`) | superfície | sol maior | 58 | 66 s |

3. **Calmas:** a primeira versão tinha andamentos de 70 a 92 e uma melodia em onda quadrada. Com o segundo pedido, todas ficaram entre 56 e 62 batidas por minuto, só com timbres suaves (seno e triângulo) e com o arpejo mais baixo.
4. **Ogg:** `ffmpeg -c:a libvorbis -q:a 5` para `godot/conteudo/musica/`.
5. **Jogo** (`principal.gd`):
   - **Na abertura e no espaço:** as 4 faixas do espaço. A abertura antes não tinha música.
   - **Na superfície:** as 2 faixas da superfície, 4 dB mais baixas.
   - **Dentro dos temas:** nada toca.
   - Cada faixa toca duas vezes e passa a vez à próxima.
   - Ao trocar de lugar, a música some aos poucos e a outra lista entra.
   - Cada lista volta de onde parou.
   - O menu de opções agora diz "Música (espaço e planetas)".
6. **Teste:**
   - A conferência "a música para ao pousar" virou "ao pousar, entra a música calma da superfície", e "fechado o menu, a superfície volta a ficar sem música" virou "a música da superfície continua".
   - Novas conferências: a música toca na abertura, a faixa passa a vez depois de duas voltas, não há música dentro do tema e a música do espaço volta ao decolar.
7. **Documentação:** a Bíblia do formato (seção Música) e o README.

## Resultado

Teste completo: resultado no fim deste diário.

Teste 22: 458 ok e 0 falhas. Passaram as conferências novas:
- a música calma do espaço já toca na abertura;
- a faixa passa a vez depois de duas voltas;
- ao pousar, entra a música da superfície;
- a música da superfície continua com o menu fechado;
- dentro do tema não toca música;
- a música do espaço volta ao decolar.
