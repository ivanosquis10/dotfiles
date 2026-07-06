# Instalación de aplicaciones con interfaz gráfica via winget
# Estas apps no están en Scoop o conviene instalarlas por winget.

param(
    [switch]$WhatIf
)

$apps = @(
    @{ Id = 'Warp.Warp'; Name = 'Warp Terminal' }
)

function Test-WingetApp {
    param([string]$Id)
    $installed = winget list --id $Id --exact --accept-source-agreements 2>$null | Select-String $Id
    return [bool]$installed
}

foreach ($app in $apps) {
    if (Test-WingetApp -Id $app.Id) {
        Write-Host "  [skip] $($app.Name) ya está instalado."
        continue
    }

    Write-Host "  [install] $($app.Name) ($($app.Id))"
    if ($WhatIf) {
        Write-Host "[WhatIf] Se ejecutaría: winget install --id $($app.Id) --silent --accept-package-agreements --accept-source-agreements"
        continue
    }

    winget install --id $app.Id --silent --accept-package-agreements --accept-source-agreements
}

Write-Host ""
Write-Host "Instalación de aplicaciones finalizada."
