# 04/11/2026: abrir o projeto para teste

O Guilherme pediu para abrir o projeto para testar.

## Passo a passo

1. Atualizei o `PATH` da sessão com os valores de usuário e de máquina, porque o app nem sempre enxerga os programas instalados.
2. Abri a pasta com o comando abaixo, que terminou com código 0:

   ```bash
   code "C:\Users\dida0\cosmos-do-codigo"
   ```

3. A primeira verificação, 4 segundos depois, não encontrou a janela. Na segunda, 6 segundos depois, `Get-Process` mostrou o título `Bem-vindo - cosmos-do-codigo - Visual Studio Code`.
4. Confirmei com `Test-Path` que `renders/prologo_teste.mp4` existe.
5. Fiz o commit deste diário. Ele não foi enviado ao GitHub.

## Resultado

O VS Code abriu na pasta do projeto. Não abri o painel do Claude nem testei se ele lê o contexto, porque esse é o teste do Guilherme.
