# 04/11/2026: abrir o projeto e o vídeo do prólogo

O Guilherme pediu para abrir o projeto para ver como ficou.

## Passo a passo

1. Atualizei o `PATH` da sessão com os valores de usuário e de máquina e confirmei com `Test-Path` que `renders/prologo_teste.mp4` existe.
2. Trouxe o VS Code para a pasta do projeto. O comando terminou com código 0 e a janela `README.md - cosmos-do-codigo - Visual Studio Code` apareceu em `Get-Process`:

   ```powershell
   code 'C:\Users\dida0\cosmos-do-codigo'
   ```

3. Tentei abrir o vídeo no aplicativo padrão do Windows:

   ```powershell
   Start-Process 'C:\Users\dida0\cosmos-do-codigo\renders\prologo_teste.mp4'
   ```

## Erro e correção

**Erro:** o vídeo não abriu em nenhum player. O Windows mostrou a janela `Selecionar um aplicativo` (`OpenWith`), o que indica que não há um aplicativo que abra `.mp4` direto neste PC.

**Correção:** abri o arquivo no Chrome, que toca H.264 e AAC:

```powershell
Start-Process 'C:\Program Files\Google\Chrome\Application\chrome.exe' 'file:///C:/Users/dida0/cosmos-do-codigo/renders/prologo_teste.mp4'
```

A janela `Selecionar um aplicativo` já não estava aberta quando verifiquei de novo. Não alterei nenhum aplicativo padrão do Windows.

## Resultado

- O VS Code está aberto na pasta do projeto.
- O Chrome mostra a janela `prologo_teste.mp4 - Google Chrome`. Isso confirma que o arquivo abriu, mas não que a imagem e o som estejam tocando bem: quem avalia é o Guilherme.
- Fiz o commit deste diário. Ele não foi enviado ao GitHub.
