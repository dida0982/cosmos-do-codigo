@echo off
rem Abre o Cosmos do Codigo no Godot.
cd /d "%~dp0"
set "GODOT="
for /f "delims=" %%i in ('where /r "%LOCALAPPDATA%\Microsoft\WinGet\Packages" Godot_v*_win64.exe 2^>nul') do set "GODOT=%%i"
if not defined GODOT (
  echo Godot nao encontrado. Instale com: winget install --id GodotEngine.GodotEngine
  pause
  exit /b 1
)
if not exist "godot\.godot" "%GODOT%" --headless --path godot --import
start "" "%GODOT%" --path godot
