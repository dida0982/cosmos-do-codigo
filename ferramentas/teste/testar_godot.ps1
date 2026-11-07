# Joga o Cosmos do Código no Godot com teclas simuladas e salva capturas de tela.
# Uso: powershell -File ferramentas/teste/testar_godot.ps1 -Pasta <capturas> [-Estacoes] [-Livro4] [-Limite 300]
# -Livro4 joga apenas o planeta da 4a edicao do livro, para conferir um portal novo em poucos minutos.
# -Livro3 entra direto no portal mais novo da 3a edicao.
# O som vai para um dispositivo vazio, então o teste não toca nada nas caixas de som.
param(
    [Parameter(Mandatory = $true)][string]$Pasta,
    [switch]$Estacoes,
    [switch]$Livro4,
    [switch]$Livro3,
    [int]$Limite = 300
)
$raiz = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$pacote = Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages" -Directory -Filter 'GodotEngine*' | Select-Object -First 1
$godot = (Get-ChildItem $pacote.FullName -Filter *console.exe -Recurse).FullName
$pastaAbs = [IO.Path]::GetFullPath($Pasta)
New-Item -ItemType Directory -Force $pastaAbs | Out-Null
$saida = Join-Path $pastaAbs 'saida.txt'
$erros = Join-Path $pastaAbs 'erros.txt'
$argumentos = @('--path', "`"$raiz\godot`"", '--audio-driver', 'Dummy', '--resolution', '1600x900', '--', "--teste=`"$pastaAbs`"")
if ($Estacoes) { $argumentos += @('--so-estacoes', '--jornada=ia-chatbot') }
if ($Livro4) { $argumentos += @('--so-livro4') }
if ($Livro3) { $argumentos += @('--so-livro3') }
& $godot --headless --path "$raiz\godot" --import *> $null
$p = Start-Process -FilePath $godot -ArgumentList $argumentos -RedirectStandardOutput $saida -RedirectStandardError $erros -PassThru -WindowStyle Hidden
# Com erro de compilacao o jogo nao termina sozinho: aborta em vez de esperar o limite.
$inicio = Get-Date
while (-not $p.WaitForExit(2000)) {
    if (Select-String -Path $saida, $erros -Pattern 'Parse Error' -Quiet) {
        Stop-Process -Id $p.Id -Force -Confirm:$false
        Write-Output 'FALHA erro de compilacao, teste abortado'
        Select-String -Path $saida, $erros -Pattern 'Parse Error' -Context 0, 1 | Select-Object -First 4 | ForEach-Object { $_.Line; $_.Context.PostContext }
        exit 1
    }
    if (((Get-Date) - $inicio).TotalSeconds -gt $Limite) {
        Stop-Process -Id $p.Id -Force -Confirm:$false
        Write-Output "TEMPO ESGOTADO depois de $Limite s"
        break
    }
}
Select-String -Path $saida -Pattern '^(ok   |FALHA|FALHAS=|tempo esgotado|não parou)|SCRIPT ERROR|Parse Error' | ForEach-Object { $_.Line }
Select-String -Path $saida, $erros -Pattern 'ERROR' -Context 0, 1 | Select-Object -First 16 | ForEach-Object { $_.Line; $_.Context.PostContext }
exit $p.ExitCode
