# Fontes da jornada do chatbot (planeta IA)

Conferidas em 04/11/2026.

## Exemplos fictícios

A loja, a pergunta, a resposta, os trechos de documento e os números do vetor foram inventados para o exemplo. Eles não vêm de nenhum sistema real.

A jornada mostra **um** desenho comum de chatbot com RAG. Sistemas reais variam: a cifragem pode terminar em um proxy antes do Python, e o histórico pode ser lido e salvo em outros momentos.

## Afirmações e fontes

| Estação | Afirmação | Fonte | Como foi conferida |
|---------|-----------|-------|--------------------|
| TLS | TLS impede a leitura do conteúdo por quem intercepta | [RFC 8446](https://www.rfc-editor.org/rfc/rfc8446): "designed to prevent eavesdropping" | Trecho lido |
| Internet | TCP envia segmentos em datagramas IP e usa números de sequência para reordenar | [RFC 9293](https://www.rfc-editor.org/rfc/rfc9293), seções sobre segmentos e números de sequência | Índice e trechos sobre segmentos lidos. A frase sobre reordenar não foi localizada na busca: **revisar** |
| Servidor | FastAPI é um framework web para APIs em Python | [Documentação do FastAPI](https://fastapi.tiangolo.com/) | Trecho lido |
| Embeddings | Textos parecidos viram vetores próximos | [Mikolov et al., 2013](https://arxiv.org/abs/1301.3781) (palavras) | Só o título foi conferido. A extensão para trechos de texto é de conhecimento geral: **revisar** |
| RAG | Recuperar trechos e usá-los na geração | [Lewis et al., 2020](https://arxiv.org/abs/2005.11401) | Título e resumo lidos |
| Modelo | Gera um elemento por vez, usando o que já gerou | [Vaswani et al., 2017](https://arxiv.org/abs/1706.03762): "one element at a time", "auto-regressive" | Trecho lido |
| Volta | Respostas podem ser enviadas à medida que são geradas | [Documentação de streaming da Anthropic](https://docs.claude.com/en/docs/build-with-claude/streaming), [Server-sent events na MDN](https://developer.mozilla.org/en-US/docs/Web/API/Server-sent_events) | Só foi confirmado que as páginas abrem: **revisar** |
| Banco de dados | O modelo não guarda a conversa, e o histórico é reenviado a cada mensagem | Mesma documentação | Não conferida no texto, e alguns produtos têm memória própria: **revisar** |
