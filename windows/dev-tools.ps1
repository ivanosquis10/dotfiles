# Herramientas de desarrollo CLI
# Instala Scoop y paquetes esenciales para desarrollo.

param(
    [switch]$WhatIf
)

$packages = @(
    'git'
    'gh'
    'go'
    'oh-my-posh'
    'fzf'
    'fd'
    'ripgrep'
    'zoxide'
    'mise'
)

# Nota: node, python y pnpm se instalan via mise en windows/mise.ps1
# para mantenerlos como runtimes gestionados centralmente.

function Test-Command {
    param([string]$Name)
    return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

function Install-Scoop {
    if (Test-Command scoop) {
        Write-Host "Scoop ya está instalado."
        return
    }

    Write-Host "Instalando Scoop..."
    if ($WhatIf) {
        Write-Host "[WhatIf] Se ejecutaría: Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force"
        Write-Host "[WhatIf] Se ejecutaría: Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression"
        return
    }

    Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force
    Invoke-RestMethod -Uri https://get.scoop.sh | Invoke-Expression
}

function Install-Packages {
    if ($WhatIf) {
        Write-Host "[WhatIf] Se instalarían los paquetes: $($packages -join ', ')"
        return
    }

    foreach ($pkg in $packages) {
        if (Test-Command $pkg -or (scoop which $pkg -ErrorAction SilentlyContinue)) {
            Write-Host "  [skip] $pkg ya está disponible."
            continue
        }
        Write-Host "  [install] $pkg"
        scoop install $pkg
    }
}

Install-Scoop
Install-Packages

Write-Host ""
Write-Host "Herramientas de desarrollo instaladas. Reiniciá la terminal para asegurarte de que todo esté en PATH."
