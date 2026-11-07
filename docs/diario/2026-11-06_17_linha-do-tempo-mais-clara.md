# 06/11/2026: a linha do tempo do portal 1 (4ª edição) ficou mais clara

O Guilherme jogou o desafio da linha do tempo e ficou preso: apertava ↑ e só a ficha de 1943 aparecia. A regra estava certa, mas o jogo não dizia o que fazer depois. Era preciso levar essa ficha até a primeira posição (Enter pega, ← leva, Enter solta). Ele acabou entendendo ("a entendi"), mas outra pessoa poderia travar no mesmo ponto.

## Passo a passo

1. **Mundo** (`godot/planetas/livro4/mundo4_introducao.gd`):
   - quando o ↑ encontra uma ficha fora do lugar, o cursor pula para ela, e uma marca verde "vai aqui ↓" aparece sobre a posição certa;
   - o aviso diz o ano da ficha, onde ela vai e as teclas: "Enter pega, ← leva, Enter solta";
   - pegar a ficha mostra "leve com ← ou → e solte com Enter";
   - soltar a ficha no destino confirma na hora, e os anos das fichas já certas aparecem em verde;
   - uma ficha com o ano revelado, mas fora do lugar, mostra o ano em laranja.
2. **Narração** da parada "linha", em português e em inglês: agora explica que é preciso levar a ficha até a posição marcada. Só esse áudio foi refeito, a partir de uma cópia da jornada com apenas essa parada, e depois convertido para MP3.
3. **Inglês:** 5 textos novos em `ferramentas/idioma/en/livro4_01.json`. O aviso antigo foi removido. `traducao.py gerar` gerou 2468 entradas.
4. **Teste:** confere que o cursor pula para a ficha, que a marca aparece e que soltar a ficha no destino confirma.

## Resultado

- `testar_godot.ps1 -Livro4`: 0 falhas.
- A captura `q10_inicio` mostra o cursor sobre a ficha de 1943 e o "vai aqui" na primeira posição.
- Commit `fix: deixa claro o que fazer na linha do tempo do portal 1 da 4ª edição` e `git push origin main`.
