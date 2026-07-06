# Dotfiles installer — Windows
# Entry point. Ejecuta todos los pasos de instalación en orden.
# NO instala nada por defecto si no se ejecuta manualmente.
#
# Uso:
#   .\install.ps1
#   .\install.ps1 -WhatIf   # para ver qué haría sin tocar nada

param(
    [switch]$WhatIf
)

$ErrorActionPreference = 'Stop'

$scriptsDir = Join-Path $PSScriptRoot 'windows'

Write-Host ""
Write-Host "====================================="
Write-Host "  Dotfiles installer (Windows)"
Write-Host "====================================="
Write-Host ""

function Invoke-Step {
    param(
        [int]$Number,
        [int]$Total,
        [string]$Label,
        [string]$Script
    )

    Write-Host ""
    Write-Host "[$Number/$Total] $Label"
    if ($WhatIf) {
        & $Script -WhatIf
    } else {
        & $Script
    }
}

Invoke-Step -Number 1 -Total 6 -Label 'Verificando pre-requisitos...' -Script (Join-Path $scriptsDir 'prereq.ps1')
Invoke-Step -Number 2 -Total 6 -Label 'Instalando aplicaciones con winget...' -Script (Join-Path $scriptsDir 'apps.ps1')
Invoke-Step -Number 3 -Total 6 -Label 'Instalando herramientas de desarrollo...' -Script (Join-Path $scriptsDir 'dev-tools.ps1')
Invoke-Step -Number 4 -Total 6 -Label 'Configurando runtimes con mise...' -Script (Join-Path $scriptsDir 'mise.ps1')
Invoke-Step -Number 5 -Total 6 -Label 'Instalando herramientas de IA...' -Script (Join-Path $scriptsDir 'ai-tools.ps1')
Invoke-Step -Number 6 -Total 6 -Label 'Creando symlinks de configuraciones...' -Script (Join-Path $scriptsDir 'symlink.ps1')

Write-Host ""
Write-Host "====================================="
if ($WhatIf) {
    Write-Host "  Modo WhatIf finalizado."
} else {
    Write-Host "  Instalación finalizada."
    Write-Host "  Reiniciá Warp/PowerShell para cargar los cambios."
}
Write-Host "====================================="
