# Pre-requisitos del dotfile
# Verifica que el entorno de Windows esté listo para correr el resto de scripts.

param(
    [switch]$WhatIf
)

function Test-Command {
    param([string]$Name)
    return [bool](Get-Command $Name -ErrorAction SilentlyContinue)
}

function Test-DeveloperMode {
    try {
        $reg = Get-ItemProperty -Path 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\AppModelUnlock' -Name 'AllowDevelopmentWithoutDevLicense' -ErrorAction Stop
        return $reg.AllowDevelopmentWithoutDevLicense -eq 1
    } catch {
        return $false
    }
}

Write-Host "Verificando pre-requisitos..."

# 1. Política de ejecución de scripts
$execPolicy = Get-ExecutionPolicy -Scope CurrentUser
if ($execPolicy -eq 'Restricted') {
    if ($WhatIf) {
        Write-Host "[WhatIf] Se ejecutaría: Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser -Force"
    } else {
        Write-Warning "La política de ejecución está en Restricted."
        Write-Host "Ejecutá primero: Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser"
        exit 1
    }
}

# 2. Developer Mode (requerido para symlinks sin admin)
if (-not (Test-DeveloperMode)) {
    Write-Warning "Developer Mode no está activa. Los symlinks requerirán ejecutar como administrador."
    Write-Host "Activala en: Configuración > Para desarrolladores > Modo de desarrollador"
}

# 3. winget disponible
if (-not (Test-Command winget)) {
    Write-Warning "winget no está disponible. Algunas apps no se podrán instalar."
} else {
    Write-Host "  [ok] winget disponible."
}

# 4. git (mínimo para clonar/actualizar dotfiles)
if (-not (Test-Command git)) {
    Write-Warning "git no está disponible."
} else {
    Write-Host "  [ok] git disponible."
}

Write-Host "Pre-requisitos verificados."
