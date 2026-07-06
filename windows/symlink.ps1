# Symlink de configuraciones al home del usuario
# Este script enlaza simbólicamente las configs del repo a sus rutas destino.
# Requiere Developer Mode activa o ejecutar como administrador.

param(
    [switch]$WhatIf
)

$dotfilesDir = Split-Path -Parent $PSScriptRoot
$homeDir = $env:USERPROFILE

# PowerShell profile path is dynamic: it depends on the current user's
# documents folder and PowerShell version. $PROFILE gives us the right
# location on any machine.
$powerShellProfileTarget = $PROFILE

$links = @(
    # PowerShell profile
    @{
        Source = Join-Path $dotfilesDir 'windows\powershell\profile.ps1'
        Target = $powerShellProfileTarget
    }

    # Git
    @{
        Source = Join-Path $dotfilesDir 'home\.gitconfig'
        Target = Join-Path $homeDir '.gitconfig'
    }

    # Cursor
    @{
        Source = Join-Path $dotfilesDir 'home\.cursor\settings.json'
        Target = Join-Path $env:APPDATA 'Cursor\User\settings.json'
    }

    # Warp settings
    @{
        Source = Join-Path $dotfilesDir 'home\warp\settings.toml'
        Target = Join-Path $env:LOCALAPPDATA 'warp\Warp\config\settings.toml'
    }

    # Warp themes
    @{
        Source = Join-Path $dotfilesDir 'home\warp\themes'
        Target = Join-Path $env:APPDATA 'warp\Warp\data\themes'
    }
)

function New-SafeSymlink {
    param(
        [string]$Source,
        [string]$Target,
        [switch]$WhatIf
    )

    if (-not (Test-Path $Source)) {
        Write-Warning "Origen no encontrado: $Source"
        return
    }

    $targetDir = Split-Path -Parent $Target
    if (-not (Test-Path $targetDir)) {
        if ($WhatIf) {
            Write-Host "[WhatIf] Se crearía directorio: $targetDir"
        } else {
            New-Item -ItemType Directory -Path $targetDir -Force | Out-Null
        }
    }

    if (Test-Path $Target) {
        $item = Get-Item $Target -Force
        if ($item.Attributes -band [System.IO.FileAttributes]::ReparsePoint) {
            Write-Host "  [skip] $Target ya es un symlink."
            return
        }

        $backup = "$Target.bak.$(Get-Date -Format 'yyyyMMddHHmmss')"
        if ($WhatIf) {
            Write-Host "[WhatIf] Se haría backup de $Target a $backup"
        } else {
            Rename-Item -Path $Target -NewName $backup -Force
            Write-Host "  [backup] $Target -> $backup"
        }
    }

    if ($WhatIf) {
        Write-Host "[WhatIf] Se crearía symlink: $Target -> $Source"
    } else {
        $itemType = if (Test-Path $Source -PathType Container) { 'SymbolicLink' } else { 'SymbolicLink' }
        New-Item -ItemType $itemType -Path $Target -Target $Source -Force | Out-Null
        Write-Host "  [linked] $Target -> $Source"
    }
}

Write-Host "Creando symlinks de configuración..."
foreach ($link in $links) {
    New-SafeSymlink -Source $link.Source -Target $link.Target -WhatIf:$WhatIf
}
Write-Host "Symlinks finalizados."
