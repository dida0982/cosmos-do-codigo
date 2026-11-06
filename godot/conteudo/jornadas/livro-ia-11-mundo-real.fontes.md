# Fontes do portal 11: planejamento e ação no mundo real

## Livro

Russell e Norvig, *Inteligência Artificial*, 3ª edição em português, capítulo 11 (páginas 476 a 515 do PDF). Lido inteiro antes do roteiro. A narração usa palavras próprias.

- 11.1 Tempo, escalonamento e recursos: os dois carros da figura 11.1 (motor 30 e 60, rodas 30 e 15, inspeção 10; um guincho, uma estação de rodas, dois inspetores, 500 porcas, 20 por jogo de rodas). O caminho crítico de 85 minutos, a folga de 15 e o ótimo de 115 com recursos.
- 11.2 Planejamento hierárquico: a conta dos músculos (cerca de 10³ músculos, 10 vezes por segundo, 10⁹ segundos de vida, em torno de 10¹³ ações), ações de alto nível, refinamentos, descrições otimista e pessimista do que se alcança.
- 11.3 Não determinismo: a cadeira e a mesa da mesma cor, os planos sem sensores e contingentes, o replanejamento e o monitoramento de ação, de plano e de objetivo.
- 11.4 Multiagente: o tênis em dupla, as convenções, a comunicação e o reconhecimento de plano. Os boids de Reynolds.

## Conferido em fontes de hoje

- **Os números do escalonamento** foram recalculados com uma simulação de todas as ordens possíveis (`sim_cap11.py`, no rascunho). Cada tarefa entra o mais cedo possível, respeitando o carro e a fila do recurso. Os tempos totais possíveis são 115, 130 e 145 minutos. Começar pelo motor de 60 minutos (o caminho crítico) dá no máximo 130.
- **ft10 de Fisher e Thompson (1963):** 10 serviços × 10 máquinas = 100 tarefas no total. O livro diz "10 processos de 100 ações cada", o que está errado: são 10 ações por serviço. O ótimo de 930 foi provado por Carlier e Pinson, *Management Science*, 1989. https://ideas.repec.org/a/inm/ormnsc/v35y1989i2p164-176.html
- **Hoje, em segundos:** OR-Tools (gratuito) e CP Optimizer resolvem o ft10 em poucos segundos. https://arxiv.org/pdf/1909.08247
- **SPIKE e o Hubble:** a página do STScI diz que o Spike é usado nas operações do Hubble, inclusive para o plano de longo prazo. https://www.stsci.edu/scientific-community/software/spike
- **Amazon:** em julho de 2025, a empresa anunciou o robô de número um milhão e o modelo DeepFleet, que coordena o trânsito dos robôs, com melhora estimada de 10% no tempo de viagem da frota. Os 10% são estimativa da própria empresa. https://www.tomshardware.com/tech-industry/amazon-just-deployed-its-one-millionth-robot-in-its-warehouses-and-theyll-soon-outnumber-humans-generative-ai-to-help-cut-robot-fleet-travel-time-by-10-percent
- **Boids:** Craig Reynolds, "Flocks, herds and schools: a distributed behavioral model", SIGGRAPH 1987. Uma versão do modelo foi usada nos morcegos de *Batman, o retorno* (1992). Reynolds recebeu um prêmio técnico da Academia em 1998. https://en.wikipedia.org/wiki/Craig_Reynolds_(computer_graphics)

## Erros da tradução do PDF notados

- Na figura 11.1, as ações de rodas aparecem com o nome de motor ("AdicionarMotor1, DURAÇÃO: 30, CONSUMO: PorcasDeRoda(20)").
- O mesmo recurso aparece como "GruaParaMotor" e "GuinchoParaMotor".
- "AplicarL e AplicarR" deveria ser AspirarL e AspirarR.
- "Reynold" é Reynolds.
- "permitindo provavelmente" traduz "provably" (comprovadamente).

## Exemplo inventado

- A viagem de casa ao aeroporto no desafio de refinamento (carro na oficina, 20 reais na carteira, preços do táxi e do ônibus) é inventada para o jogo e está marcada como tal na narração.
