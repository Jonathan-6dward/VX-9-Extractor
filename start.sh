#!/bin/bash
# Script para iniciar a aplicação de desktop Extrator de Texto

echo "Iniciando o Extrator de Texto de Carrosséis..."

# Check if virtual environment exists and activate it, otherwise run directly
if [ -d "venv" ] && [ -f "venv/bin/activate" ]; then
    echo "Ativando ambiente virtual..."
    source venv/bin/activate
fi

# Install dependencies if requirements are not installed
echo "Verificando dependências..."
python3 -c "import pytesseract" 2>/dev/null || {
    echo "Instalando dependências..."
    pip3 install -r requirements.txt
}

echo "Iniciando aplicação..."
python3 carousel_text_extractor.py
