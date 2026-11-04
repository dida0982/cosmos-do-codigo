@echo off
rem Abre o Cosmos do Codigo no navegador. O jogo fica disponivel enquanto a janela "Cosmos do Codigo" estiver aberta.
cd /d "%~dp0"
start "Cosmos do Codigo" /min node jogo\servidor.mjs
timeout /t 1 /nobreak >nul
start "" "http://127.0.0.1:8321/jogo/"
