# 04/11/2026: portal 2, Agentes inteligentes

O Guilherme aprovou o roteiro do portal 2.

## Passo a passo

1. Conferi os 10^80 átomos do universo. As estimativas variam de cerca de 10^78 a 10^82, então a frase "menos de 10 elevado a 80" do livro virou "algo em torno de". **Esta frase é diferente do roteiro aprovado.**
2. Acrescentei a pronúncia de Waymo, PEAS e GPS e gerei a voz das 15 paradas.
3. Criei `godot/nucleo/mundo_estacoes.gd`, base comum para os próximos mundos: caminho, câmeras, cenas por estação e placas. O portal 1 ainda não usa essa base. Fica como melhoria futura, para não mexer em um portal aprovado sem necessidade.
4. Criei `godot/planetas/livro/mundo_agentes.gd`. A ideia central é uma única máquina que ganha peças de um agente para o outro.
5. Ampliei o teste para jogar o portal 2 inteiro, com os dois desafios e o quiz.
6. Rodei o teste, revisei as capturas de todas as paradas, corrigi o que vi e rodei de novo.
7. Fiz o commit e enviei ao GitHub, como autorizado.

## Erros e correções

Na revisão das capturas, com todos os testes já passando:

| Erro | Correção |
|------|----------|
| Texto pequeno na tabela do aspirador e nas perguntas do ambiente | Câmera mais perto e letras maiores |
| A torre da tabela cobria o título | Torre mais à esquerda e título deslocado |
| Rótulos sobre a caixa "Sensores", nos agentes 2 e 3 | Caminhão e placa de direção em lugares livres |
| Nomes cortados e de tamanhos diferentes na parada das representações | Largura proporcional ao texto, e nomes fora das esferas |

## Limitações

- Ninguém jogou o portal com as próprias mãos.
- Não ouvi a voz. Repare em "Waymo", "PEAS" e "retropropagação".
- Modelos simples, de formas básicas.
- Sobre a vespa, li só o resumo e trechos do artigo de 2013.

## Erro de compilação no ajuste

Ao remover uma linha, sobrou um recuo a mais em `mundo_agentes.gd`. O jogo não abriu, e o teste esperou o limite de 500 s sem avisar. Encontrei a linha com `--check-only --script`, corrigi e mudei `ferramentas/teste/testar_godot.ps1` para abortar na hora quando houver "Parse Error". Depois disso, o teste completo passou: 101 verificações, sem falhas.

Não reabri o jogo, para não fechar a partida do Guilherme. A versão nova vale quando ele fechar e abrir de novo.
