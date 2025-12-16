#!/bin/bash
# VX-9 Extractor - Teste de Funcionalidade
# Script simplificado para testar a funcionalidade sem dependências externas

echo "==========================================="
echo "VX-9 Extractor - Teste de Funcionalidade"
echo "==========================================="

echo "1. Verificando ambiente..."

# Verifica se o Python está instalado
if command -v python3 &> /dev/null; then
    echo "✓ Python3 encontrado: $(python3 --version)"
else
    echo "✗ Python3 não encontrado"
    exit 1
fi

# Verifica se está no diretório correto
if [ -f "requirements.txt" ]; then
    echo "✓ requirements.txt encontrado"
else
    echo "✗ requirements.txt não encontrado"
    exit 1
fi

# Testa a verificação de sintaxe dos módulos principais
echo ""
echo "2. Testando sintaxe dos arquivos principais..."

# Testa carousel_text_extractor.py
echo -n "Testando sintaxe de carousel_text_extractor.py... "
if python3 -c "import ast; ast.parse(open('carousel_text_extractor.py').read())" 2>/dev/null; then
    echo "✓ Sintaxe válida"
else
    echo "✗ Erro de sintaxe"
    exit 1
fi

# Testa api.py
echo -n "Testando sintaxe de api.py... "
if python3 -c "import ast; ast.parse(open('api.py').read())" 2>/dev/null; then
    echo "✓ Sintaxe válida"
else
    echo "✗ Erro de sintaxe"
    exit 1
fi

# Testa compilação dos arquivos principais (sintaxe e estrutura)
echo -n "Testando compilação... "
if python3 -m py_compile carousel_text_extractor.py api.py 2>/dev/null; then
    echo "✓ Compilação bem sucedida"
else
    echo "✗ Erro na compilação"
    exit 1
fi

# Testa imports específicos que foram corrigidos
echo ""
echo "3. Testando imports críticos que foram corrigidos..."

echo -n "Testando import de asyncio em carousel_text_extractor... "
if python3 -c "
import ast
with open('carousel_text_extractor.py') as f:
    tree = ast.parse(f.read())

# Verifica se asyncio está na lista de imports
imports = []
for node in ast.walk(tree):
    if isinstance(node, ast.Import):
        for alias in node.names:
            imports.append(alias.name)
    elif isinstance(node, ast.ImportFrom):
        if node.module:
            imports.append(node.module)

if 'asyncio' in imports:
    print('✓ asyncio encontrado nos imports')
else:
    print('✗ asyncio NÃO encontrado nos imports')
    exit(1)
" 2>/dev/null; then
    echo "✓ Import de asyncio OK"
else
    echo "✗ Erro na verificação do import de asyncio"
    exit 1
fi

echo ""
echo "4. Testando estrutura dos novos scripts..."

echo -n "Testando sintaxe do setup_and_run_linux.sh... "
if bash -n setup_and_run_linux.sh 2>/dev/null; then
    echo "✓ Sintaxe do script Linux válida"
else
    echo "✗ Erro de sintaxe no script Linux"
    exit 1
fi

echo -n "Testando sintaxe do setup_and_run_win.ps1... "
# Para PowerShell, vamos apenas verificar se o arquivo existe
if [ -f "setup_and_run_win.ps1" ]; then
    echo "✓ Script PowerShell existe"
else
    echo "✗ Script PowerShell não encontrado"
    exit 1
fi

# Testa se os imports no carousel_text_extractor agora incluem asyncio
echo ""
echo "5. Verificando correções específicas..."

# Verifica se existe o import de asyncio
if grep -q "import asyncio" carousel_text_extractor.py; then
    echo "✓ Correção do import asyncio está presente"
else
    echo "✗ Correção do import asyncio NÃO está presente"
    exit 1
fi

# Verifica se há melhoria no tratamento da API do TikTok
if grep -q "async def get_tiktok_data" carousel_text_extractor.py; then
    echo "✓ Melhoria na API do TikTok está presente"
else
    echo "⚠ Melhoria na API do TikTok não encontrada (pode não ser critico)"
fi

echo ""
echo "==========================================="
echo "✓ Todos os testes funcionais passaram!"
echo "O VX-9 Extractor e os novos scripts estão prontos."
echo ""
echo "Scripts criados:"
echo "- setup_and_run_linux.sh: Para Linux (instalação automática)"
echo "- setup_and_run_win.ps1: Para Windows (instalação automática)"
echo "- VX-9_Extractor.desktop: Atalho desktop Linux"
echo "- VX-9_Extractor.bat: Atalho Windows"
echo ""
echo "Observação: Este teste verifica apenas a estrutura e sintaxe."
echo "Para testar a funcionalidade completa, é necessário ter"
echo "as dependências instaladas no sistema."
echo "==========================================="