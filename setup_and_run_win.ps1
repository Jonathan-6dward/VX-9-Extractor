# VX-9 Extractor - Script de Instalação Automática para Windows
# Este script instala todas as dependências e inicia a aplicação

Write-Host "===========================================" -ForegroundColor Green
Write-Host "VX-9 Extractor - Instalação Automática" -ForegroundColor Green
Write-Host "===========================================" -ForegroundColor Green

# Função para verificar se o Python está instalado
function Test-Python {
    try {
        $python_version = python --version 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "Python encontrado: $python_version" -ForegroundColor Green
            return $true
        } else {
            return $false
        }
    } catch {
        return $false
    }
}

# Função para verificar se o Tesseract está instalado
function Test-Tesseract {
    try {
        $tesseract_version = tesseract --version 2>&1
        if ($LASTEXITCODE -eq 0) {
            Write-Host "Tesseract encontrado" -ForegroundColor Green
            return $true
        } else {
            return $false
        }
    } catch {
        return $false
    }
}

# Função para instalar Python usando winget (mais moderno)
function Install-PythonWithWinget {
    Write-Host "Tentando instalar Python via winget..." -ForegroundColor Yellow
    try {
        $winget = Get-Command winget -ErrorAction Stop
        if ($winget) {
            Write-Host "Instalando Python via winget..." -ForegroundColor Green
            Start-Process winget -ArgumentList "install", "Python.Python.3", "-e", "--accept-package-agreements", "--accept-source-agreements", "-h" -Wait -NoNewWindow
            return $true
        }
    } catch {
        Write-Host "winget não disponível, tentando Chocolatey..." -ForegroundColor Yellow
    }
    return $false
}

# Função para instalar Tesseract usando winget
function Install-TesseractWithWinget {
    Write-Host "Tentando instalar Tesseract via winget..." -ForegroundColor Yellow
    try {
        $winget = Get-Command winget -ErrorAction Stop
        if ($winget) {
            Write-Host "Instalando Tesseract via winget..." -ForegroundColor Green
            Start-Process winget -ArgumentList "install", "Tesseract-OCR.Tesseract", "-e", "--accept-package-agreements", "--accept-source-agreements" -Wait -NoNewWindow
            return $true
        }
    } catch {
        Write-Host "winget não disponível, tentando Chocolatey..." -ForegroundColor Yellow
    }
    return $false
}

# Verifica se está rodando como administrador (necessário para algumas instalações)
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host "AVISO: Execute este script como administrador para instalações mais completas." -ForegroundColor Yellow
}

Write-Host "`n1. Verificando dependências..." -ForegroundColor Cyan

# Verifica Python
if (-not (Test-Python)) {
    Write-Host "Python não encontrado. Instalando Python..." -ForegroundColor Yellow

    # Tenta instalar via winget primeiro
    $pythonInstalled = Install-PythonWithWinget
    if (-not $pythonInstalled) {
        # Tenta instalar via Chocolatey
        $choco = Get-Command choco -ErrorAction SilentlyContinue
        if ($choco) {
            Write-Host "Instalando Python via Chocolatey..." -ForegroundColor Green
            choco install python -y
        } else {
            # Download e instalação manual do Python
            Write-Host "Baixando Python..." -ForegroundColor Green
            $pythonUrl = "https://www.python.org/ftp/python/3.11.6/python-3.11.6-amd64.exe"
            $pythonInstaller = "$env:TEMP\python-installer.exe"

            Invoke-WebRequest -Uri $pythonUrl -OutFile $pythonInstaller
            Start-Process -FilePath $pythonInstaller -Args "/quiet", "InstallAllUsers=1", "PrependPath=1" -Wait

            Remove-Item $pythonInstaller
        }
    }

    # Adiciona Python ao PATH se necessário
    $env:PATH = [System.Environment]::GetEnvironmentVariable("PATH","Machine") + ";" + [System.Environment]::GetEnvironmentVariable("PATH","User")

    # Espera um pouco para que o Python esteja disponível
    Start-Sleep -Seconds 3
}

# Verifica se o pip está disponível após a instalação
if (!(Get-Command python -ErrorAction SilentlyContinue)) {
    Write-Host "Python ainda não está disponível no PATH. Reiniciando o terminal pode ser necessário." -ForegroundColor Red
    Write-Host "Execute este script novamente após reiniciar o terminal ou reiniciar o computador." -ForegroundColor Red
    Read-Host "Pressione Enter para continuar"
    exit
}

# Verifica Tesseract
if (-not (Test-Tesseract)) {
    Write-Host "Tesseract não encontrado. Instalando..." -ForegroundColor Yellow

    # Tenta instalar via winget primeiro
    $tesseractInstalled = Install-TesseractWithWinget
    if (-not $tesseractInstalled) {
        # Tenta instalar via Chocolatey
        $choco = Get-Command choco -ErrorAction SilentlyContinue
        if ($choco) {
            Write-Host "Instalando Tesseract via Chocolatey..." -ForegroundColor Green
            choco install tesseract -y
        } else {
            # Download manual do Tesseract
            Write-Host "Tesseract não encontrado e não foi possível instalar automaticamente." -ForegroundColor Red
            Write-Host "Por favor, baixe e instale Tesseract manualmente de: https://github.com/UB-Mannheim/tesseract/wiki" -ForegroundColor Yellow
            Write-Host "Após instalar, reinicie este script." -ForegroundColor Yellow
            Read-Host "Pressione Enter para continuar"
            exit
        }
    }
}

# Atualiza pip
Write-Host "`n2. Atualizando pip..." -ForegroundColor Cyan
try {
    python -m pip install --upgrade pip
    Write-Host "pip atualizado com sucesso!" -ForegroundColor Green
} catch {
    Write-Host "Erro ao atualizar pip: $_" -ForegroundColor Yellow
    Write-Host "Continuando..." -ForegroundColor Yellow
}

# Verifica se está no diretório correto
$requirementsFile = Get-ChildItem -Path . -Filter "requirements.txt" -Name
if (-not $requirementsFile) {
    Write-Host "AVISO: requirements.txt não encontrado. Verifique se está no diretório correto." -ForegroundColor Red
    Read-Host "Pressione Enter para continuar"
    exit
}

# Instala dependências do Python
Write-Host "`n3. Instalando dependências do Python..." -ForegroundColor Cyan
try {
    # Primeiro tenta instalar o pip se ainda não estiver funcionando
    if (!(Get-Command pip -ErrorAction SilentlyContinue)) {
        python -m ensurepip --upgrade
    }

    Write-Host "Executando: pip install -r requirements.txt" -ForegroundColor Cyan
    pip install -r requirements.txt

    # Verifica se houve erros
    if ($LASTEXITCODE -ne 0) {
        Write-Host "Tentando instalar dependências com --user flag..." -ForegroundColor Yellow
        pip install --user -r requirements.txt
        if ($LASTEXITCODE -ne 0) {
            Write-Host "Erro ao instalar dependências. Tentando instalar individualmente..." -ForegroundColor Red
            # Tenta instalar uvicorn separadamente se não estiver instalado
            pip install --user uvicorn[standard]
        }
    }

    Write-Host "Dependências instaladas com sucesso!" -ForegroundColor Green
} catch {
    Write-Host "Erro ao instalar dependências: $_" -ForegroundColor Red
    # Tenta uma abordagem alternativa
    Write-Host "Tentando instalar dependências individualmente..." -ForegroundColor Yellow
    $requirements = Get-Content "requirements.txt"
    foreach ($req in $requirements) {
        if ($req.Trim() -ne "") {
            Write-Host "Instalando: $req" -ForegroundColor Cyan
            try {
                pip install --user $req.Trim()
            } catch {
                Write-Host "Falha ao instalar: $req" -ForegroundColor Yellow
            }
        }
    }
    Write-Host "Tentativa de instalação alternativa concluída." -ForegroundColor Yellow
}

Write-Host "`n4. Iniciando aplicação VX-9 Extractor..." -ForegroundColor Cyan

# Pergunta ao usuário qual versão executar
Write-Host "`nEscolha a versão para executar:" -ForegroundColor Yellow
Write-Host "1) Aplicativo Desktop" -ForegroundColor White
Write-Host "2) Servidor API" -ForegroundColor White
Write-Host "3) Ambos" -ForegroundColor White

$choice = Read-Host "`nDigite sua escolha (1, 2 ou 3)"

switch ($choice) {
    "1" {
        Write-Host "`nIniciando aplicativo desktop..." -ForegroundColor Green
        Start-Process -FilePath "python" -ArgumentList "carousel_text_extractor.py"
        Write-Host "Aplicativo desktop iniciado!" -ForegroundColor Green
    }
    "2" {
        Write-Host "`nIniciando servidor API..." -ForegroundColor Green
        # Verifica se uvicorn está disponível
        $uvicornAvailable = python -c "import uvicorn" 2>$null
        if ($?) {
            Start-Process -FilePath "powershell" -ArgumentList "-Command", "uvicorn api:app --reload"
            Write-Host "Servidor API iniciado em http://127.0.0.1:8000" -ForegroundColor Green
        } else {
            Write-Host "Instalando uvicorn..." -ForegroundColor Yellow
            pip install --user uvicorn[standard]
            Start-Process -FilePath "powershell" -ArgumentList "-Command", "uvicorn api:app --reload"
            Write-Host "Servidor API iniciado em http://127.0.0.1:8000" -ForegroundColor Green
        }
    }
    "3" {
        Write-Host "`nIniciando aplicativo desktop e servidor API..." -ForegroundColor Green
        Start-Process -FilePath "python" -ArgumentList "carousel_text_extractor.py"
        # Verifica se uvicorn está disponível
        $uvicornAvailable = python -c "import uvicorn" 2>$null
        if ($?) {
            Start-Process -FilePath "powershell" -ArgumentList "-Command", "uvicorn api:app --reload"
        } else {
            Write-Host "Instalando uvicorn..." -ForegroundColor Yellow
            pip install --user uvicorn[standard]
            Start-Process -FilePath "powershell" -ArgumentList "-Command", "uvicorn api:app --reload"
        }
        Write-Host "Ambos iniciados!" -ForegroundColor Green
        Write-Host "Desktop aberto. Servidor API em http://127.0.0.1:8000" -ForegroundColor Green
    }
    default {
        Write-Host "Opção inválida. Iniciando aplicativo desktop por padrão..." -ForegroundColor Yellow
        Start-Process -FilePath "python" -ArgumentList "carousel_text_extractor.py"
    }
}

Write-Host "`n===========================================" -ForegroundColor Green
Write-Host "VX-9 Extractor está rodando!" -ForegroundColor Green
Write-Host "Para a API: acesse http://127.0.0.1:8000/docs" -ForegroundColor Green
Write-Host "===========================================" -ForegroundColor Green

Write-Host "`nPressione qualquer tecla para fechar..." -ForegroundColor Cyan
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")