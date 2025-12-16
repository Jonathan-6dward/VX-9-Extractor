@echo off
REM VX-9 Extractor - Atalho para Windows
REM Este arquivo facilita a execução do script PowerShell

echo ===========================================
echo VX-9 Extractor - Inicialização
echo ===========================================

REM Verifica se está rodando como administrador
net session >nul 2>&1
if %errorLevel% == 0 (
    echo Executando como administrador...
) else (
    echo AVISO: Execute este script como administrador para melhor funcionamento.
    pause
)

REM Executa o script PowerShell
powershell -ExecutionPolicy Bypass -File "setup_and_run_win.ps1"

pause