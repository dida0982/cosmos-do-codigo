# 06/11/2026: explicação de cada erro, respostas embaralhadas e commits no padrão novo

Pedidos do Guilherme:

1. "Quando a pessoa escolher a opção errada, coloque uma explicação de por que está errada."
2. "As respostas das perguntas quase sempre estão na opção um ou dois. Embaralhe melhor."
3. As mensagens de commit ficam em português, mas com o prefixo em inglês (`feat`, `fix`, `docs`...). Corrigir os commits antigos e seguir esse padrão daqui para a frente.

## 1. Commit e reescrita do histórico

1. Teste 15 completo: 371 ok e 1 falha de tradução, já corrigida (diário 06).
2. Commit de tudo o que foi testado, já no padrão novo: `feat: adiciona os portais 9 e 10, o tema RAG, o jogo em inglês e o assistente`.
3. Antes de reescrever, criei a marca `backup-antes-dos-prefixos`, com o histórico antigo.
4. Escrevi as 35 mensagens novas em `novos_titulos.json`, no rascunho da sessão. Três commits já estavam no padrão (`build(jogo)`, `feat(ferramentas)`, `feat(jogo)`), e a única mudança neles foi o acento de "transição".
5. `git filter-branch --msg-filter` trocou só a primeira linha de cada mensagem. Os corpos e os arquivos ficaram iguais.
6. `git diff backup-antes-dos-prefixos main` vazio: o conteúdo é idêntico.
7. `git push --force-with-lease origin main` e `git push origin backup-antes-dos-prefixos`. A marca de backup também ficou no GitHub, para dar para voltar se for preciso.
8. O padrão ficou guardado na memória do Claude, para valer nas próximas sessões.

## 2. Por que a opção está errada

### No quiz e na revisão

- Cada pergunta ganhou `por_que`: uma explicação para cada opção errada (e "" na certa). São 20 perguntas e 40 explicações, em português e em inglês.
- Ao errar, aparece "Ainda não.", a explicação daquela opção e "Tente outra opção.". A dica geral (`erro`) continua como reserva.
- As explicações ficam em `ferramentas/idioma/explicacoes_quiz.json`. O script `ferramentas/idioma/aplicar_explicacoes.py` as grava nas jornadas e, na mesma passada, muda a posição da resposta certa. Ele guarda a ordem original em `_ordem_original`, então pode rodar de novo sem bagunçar.

### Nos desafios dos mundos

Procurei os avisos de erro dos desafios. A maioria já explicava o motivo, por exemplo "Essa regra não conclui X: a conclusão dela é outra". Três só diziam "Ainda não":

| Desafio | Antes | Agora |
|---------|-------|-------|
| Salas do portal 1 | "Ainda não. Tente outra sala." | Diz do que trata a sala escolhida (por exemplo, "Pensar racionalmente: chegar a conclusões certas usando as regras da lógica"). |
| Tabela do aspirador, portal 2 | Uma pergunta genérica | Explica o caso: quadrado sujo (aspirar primeiro), quadrado já limpo (ir ao outro) ou lado errado (só há parede). |
| Borda da A*, portal 3 | "Procure o menor número da borda." | Compara os valores: "Timisoara tem f = 447, mas Sibiu tem f = 393, que é menor." |

## 3. Respostas embaralhadas

- **Quiz e revisão:** antes, das 20 respostas certas, 16 eram a opção 1 e 4 eram a opção 2. Agora são 5 na opção 1, 7 na opção 2 e 8 na opção 3. As jornadas em inglês receberam a mesma ordem.
- **Ambiente do táxi, portal 2:** as 6 respostas certas eram todas a segunda opção. Agora 3 são a primeira e 3 a segunda.
- **Outros desafios** (portal 2 e portal 9): já estavam espalhados entre as posições.
- **Teste automático:** respondia com teclas fixas (1 para a certa, 2 para a errada). Agora usa `_tecla_quiz(certa)`, que lê a posição da resposta na jornada.
- **Novas conferências no teste:**
  - a explicação da opção errada aparece;
  - cada opção errada tem a sua explicação;
  - a sala errada diz do que ela trata;
  - a ação errada do aspirador explica o porquê;
  - o nó errado da A* compara os valores de f.

## Resultado

Teste completo 16: resultado no fim deste diário.

Teste 16: 374 ok e 0 falhas. Nas capturas:
- `r10_quiz_errado`: a explicação da opção errada aparece em laranja, acima da pergunta, e a resposta certa agora é a opção 1.
- `en_rag_03`: a dica do corte saiu em inglês ("Cut into passages of 1 sentence.").
