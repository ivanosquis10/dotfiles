# Herramientas de IA CLI
# Instala agentes de coding que se usan desde la terminal.

param(
    [switch]$WhatIf
)

function Test-Command {
    param([string]$Name)
    return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

function Install-ClaudeCode {
    if (Test-Command claude) {
        Write-Host "  [skip] Claude Code ya está instalado."
        return
    }

    Write-Host "  [install] Claude Code"
    if ($WhatIf) {
        Write-Host "[WhatIf] Se ejecutaría: irm https://claude.ai/install.ps1 | iex"
        return
    }

    irm https://claude.ai/install.ps1 | iex
}

function Install-OpenCode {
    if (Test-Command opencode) {
        Write-Host "  [skip] OpenCode ya está instalado."
        return
    }

    if (-not (Test-Command mise)) {
        Write-Warning "mise no está disponible. Saltando OpenCode."
        return
    }

    Write-Host "  [install] OpenCode via npm (gestionado por mise)"
    if ($WhatIf) {
        Write-Host "[WhatIf] Se ejecutaría: mise exec node -- npm install -g opencode"
        return
    }

    mise exec node -- npm install -g opencode
}

function Install-Antigravity {
    if (Test-Command agy) {
        Write-Host "  [skip] Antigravity CLI ya está instalado."
        return
    }

    Write-Host "  [install] Antigravity CLI"
    if ($WhatIf) {
        Write-Host "[WhatIf] Se ejecutaría: irm https://antigravity.google/cli/install.ps1 | iex"
        return
    }

    irm https://antigravity.google/cli/install.ps1 | iex
}

Write-Host "Instalando herramientas de IA..."

Install-ClaudeCode
Install-OpenCode
Install-Antigravity

Write-Host ""
Write-Host "Herramientas de IA instaladas."
