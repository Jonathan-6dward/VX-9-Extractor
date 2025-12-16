#!/bin/bash
# VX-9 Extractor - Script de Instalação Automática para Linux
# Este script instala todas as dependências e inicia a aplicação
# Com suporte para execução em ambientes sem senha sudo ou com prompt de senha

echo "==========================================="
echo "VX-9 Extractor - Instalação Automática"
echo "==========================================="

# Função para detectar distribuição Linux
detect_distro() {
    if [ -f /etc/os-release ]; then
        . /etc/os-release
        DISTRO=$NAME
        ID=$ID
    else
        echo "Não foi possível detectar a distribuição Linux"
        exit 1
    fi
}

# Função para instalar dependências baseadas na distribuição
install_dependencies() {
    echo "Detectando distribuição..."
    detect_distro
    echo "Distribuição detectada: $DISTRO"

    case $ID in
        ubuntu|debian|linuxmint|zorin)
            echo "Instalando dependências para Ubuntu/Debian/Zorin..."
            # Solicita senha sudo antecipadamente para evitar interrupções
            if sudo -v; then
                # Mantém as credenciais sudo ativas durante a instalação
                sudo -v
                (sudo -v; sleep 60; sudo -v) &  # Renova a credencial a cada minuto

                # Atualiza lista de pacotes
                echo "Atualizando lista de pacotes..."
                sudo apt update

                # Instala os pacotes necessários
                echo "Instalando pacotes necessários..."
                sudo apt install -y python3 python3-pip python3-tk tesseract-ocr tesseract-ocr-por

                # Mata o processo de renovação de credencial
                kill %1 2>/dev/null || true
            else
                echo "ERRO: Permissões sudo necessárias para instalar dependências"
                echo "Por favor, execute este script com um usuário que tenha permissões sudo."
                exit 1
            fi
            ;;
        centos|rhel|fedora)
            echo "Instalando dependências para CentOS/RHEL/Fedora..."
            if sudo -v; then
                # Mantém as credenciais sudo ativas
                sudo -v
                (sudo -v; sleep 60; sudo -v) &  # Renova a credencial a cada minuto

                if [ "$ID" = "fedora" ]; then
                    sudo dnf install -y python3 python3-pip tesseract tesseract-langpack-por
                else
                    sudo yum install -y python3 python3-pip tesseract tesseract-langpack-por
                fi

                # Mata o processo de renovação de credencial
                kill %1 2>/dev/null || true
            else
                echo "ERRO: Permissões sudo necessárias para instalar dependências"
                echo "Por favor, execute este script com um usuário que tenha permissões sudo."
                exit 1
            fi
            ;;
        arch|manjaro)
            echo "Instalando dependências para Arch/Manjaro..."
            if sudo -v; then
                # Mantém as credenciais sudo ativas
                sudo -v
                (sudo -v; sleep 60; sudo -v) &  # Renova a credencial a cada minuto

                sudo pacman -S --noconfirm python python-pip tesseract tesseract-data-por

                # Mata o processo de renovação de credencial
                kill %1 2>/dev/null || true
            else
                echo "ERRO: Permissões sudo necessárias para instalar dependências"
                echo "Por favor, execute este script com um usuário que tenha permissões sudo."
                exit 1
            fi
            ;;
        opensuse*)
            echo "Instalando dependências para openSUSE..."
            if sudo -v; then
                # Mantém as credenciais sudo ativas
                sudo -v
                (sudo -v; sleep 60; sudo -v) &  # Renova a credencial a cada minuto

                sudo zypper install -y python3 python3-pip tesseract-ocr tesseract-ocr-por

                # Mata o processo de renovação de credencial
                kill %1 2>/dev/null || true
            else
                echo "ERRO: Permissões sudo necessárias para instalar dependências"
                echo "Por favor, execute este script com um usuário que tenha permissões sudo."
                exit 1
            fi
            ;;
        *)
            echo "Distribuição não suportada automaticamente: $DISTRO"
            echo "Por favor, instale manualmente: python3, python3-pip, tesseract-ocr e pacotes de idioma português"
            echo "Distribuições suportadas: Ubuntu, Debian, Linux Mint, Zorin OS, CentOS, RHEL, Fedora, Arch, Manjaro, openSUSE"
            read -p "Pressione Enter para continuar ou Ctrl+C para cancelar"
            exit 1
            ;;
    esac
}

echo "1. Verificando dependências..."

# Verifica se o Python está instalado
if ! command -v python3 &> /dev/null; then
    echo "Python3 não encontrado. Instalando..."
    install_dependencies
else
    echo "Python3 encontrado: $(python3 --version)"
fi

# Verifica se o Tesseract está instalado
if ! command -v tesseract &> /dev/null; then
    echo "Tesseract não encontrado. Instalando..."
    install_dependencies
else
    echo "Tesseract encontrado: $(tesseract --version 2>/dev/null | head -n 1 || echo 'Versão não disponível')"
fi

# Verifica se o tkinter está disponível
if ! python3 -c "import tkinter" &> /dev/null; then
    echo "tkinter não encontrado. Instalando dependências do sistema..."
    install_dependencies
else
    echo "tkinter encontrado"
fi

# Verifica se o pip está instalado
if ! command -v pip3 &> /dev/null; then
    echo "pip3 não encontrado. Instalando..."
    if [ "$ID" = "ubuntu" ] || [ "$ID" = "debian" ] || [ "$ID" = "linuxmint" ] || [ "$ID" = "zorin" ]; then
        if sudo -v; then
            sudo apt install -y python3-pip
        else
            echo "ERRO: Permissões sudo necessárias para instalar pip3"
            exit 1
        fi
    elif [ "$ID" = "fedora" ]; then
        if sudo -v; then
            sudo dnf install -y python3-pip
        else
            echo "ERRO: Permissões sudo necessárias para instalar pip3"
            exit 1
        fi
    elif [ "$ID" = "centos" ] || [ "$ID" = "rhel" ]; then
        if sudo -v; then
            sudo yum install -y python3-pip
        else
            echo "ERRO: Permissões sudo necessárias para instalar pip3"
            exit 1
        fi
    elif [ "$ID" = "arch" ] || [ "$ID" = "manjaro" ]; then
        if sudo -v; then
            sudo pacman -S --noconfirm python-pip
        else
            echo "ERRO: Permissões sudo necessárias para instalar pip3"
            exit 1
        fi
    elif [ "$ID" = "opensuse-leap" ] || [ "$ID" = "opensuse-tumbleweed" ]; then
        if sudo -v; then
            sudo zypper install -y python3-pip
        else
            echo "ERRO: Permissões sudo necessárias para instalar pip3"
            exit 1
        fi
    fi
fi

# Atualiza pip
echo "2. Atualizando pip..."
if command -v pip3 &> /dev/null; then
    python3 -m pip install --user --break-system-packages --upgrade pip
else
    echo "AVISO: pip3 não está disponível, pulando atualização"
fi

# Verifica se está no diretório correto
if [ ! -f "requirements.txt" ]; then
    echo "AVISO: requirements.txt não encontrado. Verifique se está no diretório correto."
    exit 1
fi

# Instala dependências do Python
echo "3. Instalando dependências do Python..."
if command -v pip3 &> /dev/null; then
    # Primeiro instalamos/reinstalamos Pillow com funcionalidades completas
    if pip3 install --break-system-packages --upgrade Pillow; then
        echo "Pillow atualizado com sucesso!"
    else
        echo "Tentando atualizar Pillow com --user flag..."
        pip3 install --user --break-system-packages --upgrade Pillow
    fi

    # Depois instalamos as outras dependências
    if pip3 install --break-system-packages -r requirements.txt; then
        echo "Dependências instaladas com sucesso!"
    else
        echo "Erro ao instalar dependências. Tentando com --user flag..."
        if pip3 install --user --break-system-packages -r requirements.txt; then
            echo "Dependências instaladas com --user flag!"
            # Adiciona ao PATH se necessário
            export PATH="$HOME/.local/bin:$PATH"
        else
            echo "Falha ao instalar dependências. Verifique permissões e conexão de internet."
            exit 1
        fi
    fi
else
    echo "ERRO: pip3 não disponível, não é possível instalar dependências Python"
    exit 1
fi

# Pergunta ao usuário qual versão executar
echo ""
echo "4. Escolha a versão para executar:"
echo "   1) Aplicativo Desktop"
echo "   2) Servidor API"
echo "   3) Ambos"
echo ""
read -p "Digite sua escolha (1, 2 ou 3): " choice

case $choice in
    1)
        echo ""
        echo "Iniciando aplicativo desktop..."
        python3 carousel_text_extractor.py &
        echo "Aplicativo desktop iniciado!"
        ;;
    2)
        echo ""
        echo "Iniciando servidor API..."
        # Verifica se uvicorn está disponível
        if python3 -c "import uvicorn" 2>/dev/null; then
            uvicorn api:app --reload &
            echo "Servidor API iniciado em http://127.0.0.1:8000"
        else
            echo "Uvicorn não está instalado. Instalando..."
            pip3 install --user --break-system-packages uvicorn[standard] || pip3 install --break-system-packages uvicorn[standard]
            uvicorn api:app --reload &
            echo "Servidor API iniciado em http://127.0.0.1:8000"
        fi
        ;;
    3)
        echo ""
        echo "Iniciando aplicativo desktop e servidor API..."
        python3 carousel_text_extractor.py &
        # Verifica se uvicorn está disponível
        if python3 -c "import uvicorn" 2>/dev/null; then
            uvicorn api:app --reload &
        else
            echo "Uvicorn não está instalado. Instalando..."
            pip3 install --user --break-system-packages uvicorn[standard] || pip3 install --break-system-packages uvicorn[standard]
            uvicorn api:app --reload &
        fi
        echo "Ambos iniciados!"
        echo "Desktop aberto. Servidor API em http://127.0.0.1:8000"
        ;;
    *)
        echo "Opção inválida. Iniciando aplicativo desktop por padrão..."
        python3 carousel_text_extractor.py &
        ;;
esac

echo ""
echo "==========================================="
echo "VX-9 Extractor está rodando!"
echo "Para a API: acesse http://127.0.0.1:8000/docs"
echo "==========================================="

# Mantém o script aberto para ver os resultados
echo ""
read -p "Pressione Enter para fechar..."