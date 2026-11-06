# What Cosmos do Código is

Cosmos do Código is an educational 3D game about computing, made in Godot 4 with free tools only. In space, the player flies a ship between planets. Each planet is a subject. On the surface, the player lands and walks to the portal of the topic they want. Inside a topic, the player becomes part of the explanation, with narration, challenges, predictions and a quiz. Each completed planet lights up and connects its bridges to the others.

# The planets

There are 15 planets: Programming Logic, Structured Computer Organization, Operating Systems, Computer Networks, Data Structures, Algorithms, Python, Java, HTML, CSS, JS, Clean Code, Software Engineering, Artificial Intelligence (the red planet) and the AI Book (Russell and Norvig, the color of old paper). Right now the playable ones are the Artificial Intelligence planet, with the chatbot, neural network and RAG topics, and the AI Book planet, with one portal per chapter of Russell and Norvig's Artificial Intelligence, 3rd edition. The other planets are still being made.

# Ship controls, in space

Shift accelerates; hold it longer for turbo. The ← and → arrows or A and D turn the ship. The ↑ and ↓ arrows or W and S go up and down. Tab changes the destination. F points the ship at the destination. Enter lands on the planet when you are close. M turns sound on and off. O opens the options. F5 restarts the game.

# Controls on a planet's surface

↑ walks, ↓ steps back, ← and → turn. Space jumps. Shift runs. Tab changes the destination, and F looks at it. Enter goes into the portal when you are close to it. Esc takes off back to space.

# Controls inside a topic

Hold → to move to the next station; ← goes back. Space plays the narration again. R restarts the current station's exercise from scratch. Dragging the mouse turns the camera. Esc leaves the topic and goes back to the surface. In challenges, the hint at the top of the screen says which keys to use. Questions appear at the bottom, where the subtitles are, after the voice finishes speaking; answer by clicking or with keys 1, 2, 3. Enter shows the question before the voice finishes.

# Options

The O key opens the options menu. There you can change the volume, turn the music on and off, and switch the language between Portuguese and English. In English, the game's texts and voice are in English.

# The assistant

F1 or the "Assistant (F1)" button, in the bottom-right corner, opens the assistant, this chat. You can ask by typing or with the microphone. The speaker button reads the answer aloud. In conversation mode, the assistant speaks the answer and starts listening again by itself. The assistant runs on your own computer: the Qwen 2.5 model through Ollama, Whisper to listen and Kokoro to speak. It looks for answers in the game's narrations, like the RAG that the AI planet teaches.

# Acronyms used in the game

AI: artificial intelligence. RAG: Retrieval-Augmented Generation; the model looks up passages from documents before answering. LLM: Large Language Model. GPT: Generative Pre-trained Transformer. HTTP and HTTPS: the web's protocols; the S marks the encrypted version with TLS. TCP: the protocol that delivers internet packets in order. JSON: a text format for exchanging data. PEAS: performance, environment, actuators and sensors, the description of an agent. DPLL: a satisfiability algorithm that tries values with backtracking. SAT: the satisfiability problem in logic. PDDL: a language for describing planning problems. IDA* and LRTA*: variations of A* search. NP: the class of problems whose solution is easy to check.
