<div align="center">

# 🌌 Cosmos do Código

### E se, em vez de ler sobre computação, você pudesse voar até ela?

![Tela de abertura do Cosmos do Código](docs/imagens/abertura.jpg)

**Um jogo 3D de exploração, em português e inglês, em que cada planeta é um assunto e cada portal é uma aula que se joga.**

Feito no Godot 4, só com ferramentas gratuitas · Em desenvolvimento

</div>

---

## 🚀 Pilote. Pouse. Vire parte da explicação.

Você tem uma nave e um universo de 16 planetas. Escolha um destino, atravesse nebulosas e campos de asteroides, pouse e siga a pé até um portal.

Lá dentro, ninguém dá aula para você. **Você é a aula.** Em um portal, você é a mensagem que atravessa um chatbot de ponta a ponta. Em outro, é um número correndo por uma rede neural, ou um robô perdido na neblina.

![A nave em alta velocidade, a caminho de um planeta](docs/imagens/voo.jpg)

## 🪐 Mundos que dão vontade de explorar

Cada planeta tem céu, relevo, plantas e cores próprias, com luas e planetas gigantes no horizonte.

| Inteligência Artificial | Livro de IA, 3ª edição | Livro de IA, 4ª edição |
|:---:|:---:|:---:|
| ![Planeta da Inteligência Artificial](docs/imagens/planeta-ia.jpg) | ![Planeta do livro de IA, 3ª edição](docs/imagens/planeta-livro-3.jpg) | ![Planeta do livro de IA, 4ª edição](docs/imagens/planeta-livro-4.jpg) |
| Neurônios luminosos entre montanhas vermelhas | Pilhas de livros gigantes em campos dourados | Campos verde-água sob um céu violeta |

## 🧠 Aprender jogando, de verdade

| | |
|:---:|:---:|
| ![Dentro de uma rede neural](docs/imagens/rede-neural.jpg) | ![Desafio da descida do gradiente](docs/imagens/desafio-gradiente.jpg) |
| **Entre em uma rede neural** e veja os pesos em ação | **Empurre o peso até o fundo do vale** e entenda a descida do gradiente |
| ![Dentro do servidor de um chatbot](docs/imagens/chatbot.jpg) | ![Busca gulosa no mapa](docs/imagens/busca.jpg) |
| **Seja a mensagem** que passa pelo servidor de um chatbot | **Corra pelo mapa** e descubra por que a rota óbvia pode enganar |
| ![Desafio da têmpera simulada](docs/imagens/tempera.jpg) | ![Pergunta no fim de um tema](docs/imagens/quiz.jpg) |
| **Controle a temperatura** e tire a bola do buraco errado | **Responda ao quiz** e saiba por que cada resposta errada está errada |

## ✨ O que já dá para jogar

- **24 portais prontos**, com 382 paradas narradas e 65 desafios
- **O livro *Inteligência Artificial*, de Russell e Norvig, virando jogo:** 19 de 27 capítulos da 3ª edição e 2 de 28 da 4ª
- **Três temas de IA moderna:** como um chatbot responde, como uma rede neural aprende e como funciona o RAG
- **Português e inglês**, com narração nos dois idiomas
- **Um assistente dentro do jogo** (`F1`): pergunte por texto ou voz, e ele responde com base nas lições. Tudo roda no seu computador
- **Seu progresso acende o universo:** cada planeta concluído brilha e se liga aos vizinhos

> O jogo ensina com palavras próprias e confere o conteúdo com os dias de hoje. Quando algo no livro envelheceu, ele avisa.

## 💡 Para quem é

- **Quem estuda computação** e quer ver a ideia funcionando antes de encarar a fórmula
- **Quem está lendo o Russell e Norvig** e quer revisar um capítulo jogando
- **Quem ensina** e precisa de um exemplo visual para abrir a aula
- **Quem é curioso** e quer entender o que acontece por trás de um chatbot

## 🎮 Como jogar

1. Instale o [Godot 4](https://godotengine.org/), que é gratuito: `winget install --id GodotEngine.GodotEngine`
2. Baixe este repositório
3. Clique duas vezes em `jogar.bat`

A primeira abertura demora mais, porque o Godot prepara os arquivos.

<details>
<summary><b>Controles</b></summary>

| Onde | Teclas |
|------|--------|
| **No espaço** | `Shift` acelera (segure para o turbo) · setas ou `W` `A` `S` `D` pilotam · `Tab` troca o destino · `F` aponta para ele · `Enter` pousa |
| **Na superfície** | `↑` anda · `↓` recua · `←` `→` viram · `Shift` corre · `Espaço` pula · `Tab` troca o destino · `F` olha para ele · `Enter` entra no portal · `Esc` decola |
| **Dentro de um tema** | Segure `→` para avançar · `←` volta · `Espaço` repete a narração · `R` recomeça o exercício · arraste o mouse para olhar · `1` `2` `3` respondem · `Esc` sai |
| **Em qualquer lugar** | `F1` assistente · `O` opções · `M` som · `F5` reinicia o jogo |

</details>

<details>
<summary><b>Assistente (opcional)</b></summary>

O assistente precisa do [uv](https://docs.astral.sh/uv/) e do [Ollama](https://ollama.com/), com o modelo Qwen 2.5 7B. O jogo liga o assistente sozinho quando você abre o chat. Sem ele, o resto do jogo funciona normalmente.

</details>

## 🗺️ O que vem por aí

O mapa tem 16 planetas. Três já recebem visitantes, e os outros 13 aparecem no espaço, à espera da vez: Lógica, Organização de Computadores, Sistemas Operacionais, Redes, Estrutura de Dados, Algoritmos, Python, Java, HTML, CSS, JS, Código Limpo e Engenharia de Software.

Próxima parada: o capítulo 20 da 3ª edição, *Aprendizagem de modelos probabilísticos*.

## 🛠️ Como é feito

| Parte | Ferramenta |
|-------|------------|
| Jogo | Godot 4.7 e GDScript |
| Céus, terreno, plantas, nave e planetas | Gerados por código e shaders próprios |
| Narração | Kokoro, voz sintética de código aberto |
| Assistente | Qwen 2.5 pelo Ollama, faster-whisper e Kokoro, tudo local |

```text
godot/        o jogo: código, mundos, conteúdo e testes
universo/     o mapa dos planetas e o que cada um já ensinou
ferramentas/  voz, música, idioma, assistente e testes
docs/         formato, pesquisa, decisões e diário de trabalho
```

**Para se aprofundar:** [mapa do universo](universo/MAPA.md) · [como um planeta é feito](docs/BIBLIA_DO_FORMATO.md) · [pesquisa e licenças](docs/PESQUISA.md)

---

<div align="center">

As imagens desta página são capturas do próprio jogo, sem retoque.

Criado por [Guilherme Barros](https://github.com/dida0982)

</div>
