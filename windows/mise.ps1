# Setup de runtimes globales con mise
# Instala versiones globales de Node, Python y pnpm.

param(
    [switch]$WhatIf
)

if (-not (Get-Command mise -ErrorAction SilentlyContinue)) {
    Write-Warning "mise no está instalado. Saltando setup de runtimes."
    exit 0
}

Write-Host "Configurando runtimes globales con mise..."

$runtimes = @(
    'node@lts'
    'python@latest'
    'pnpm@latest'
)

foreach ($runtime in $runtimes) {
    Write-Host "  [setup] $runtime"
    if ($WhatIf) {
        Write-Host "[WhatIf] Se ejecutaría: mise use --global $runtime"
    } else {
        mise use --global $runtime
    }
}

if (-not $WhatIf) {
    Write-Host ""
    Write-Host "Instalando runtimes si es necesario..."
    mise install

    Write-Host ""
    Write-Host "Runtimes listos:"
    mise exec node -- node --version
    mise exec python -- python --version
    mise exec pnpm -- pnpm --version
}
