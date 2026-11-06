@echo off
rem Liga o assistente do Cosmos do Codigo (servidor local na porta 8765).
rem O jogo chama este arquivo sozinho na primeira vez que o chat e aberto.
rem Precisa do uv (https://docs.astral.sh/uv/) e do Ollama (winget install --id Ollama.Ollama).
title Assistente do Cosmos do Codigo
cd /d "%~dp0"
set PYTHONIOENCODING=utf-8
uv run --no-project --python 3.11 --with sentence-transformers --with faster-whisper --with "kokoro>=0.9" --with soundfile --with numpy python servidor.py
if errorlevel 1 pause
