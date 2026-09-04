# PowerShell profile — dotfiles
# Este archivo es la fuente de verdad del perfil de PowerShell.
# Se enlaza simbólicamente a la ubicación indicada por $PROFILE.
#
# Requisitos: Oh My Posh, fzf, zoxide.

# ─── Oh My Posh ─────────────────────────────────────────────────────────────
# Usa el tema incluido en este mismo repositorio para que funcione en
# cualquier máquina, sin depender de rutas de usuario específicas.
$themePath = Join-Path $PSScriptRoot 'spaceship.omp.json'
oh-my-posh init pwsh --config $themePath | Invoke-Expression

# ─── zoxide (cd inteligente) ────────────────────────────────────────────────
Invoke-Expression (& { (zoxide init powershell | Out-String) })

# ─── fzf (fuzzy finder) ─────────────────────────────────────────────────────
# Integración básica con PSReadLine: Ctrl+t para buscar archivos,
# Ctrl+r para buscar en el historial.
if (Get-Command fzf -ErrorAction SilentlyContinue) {
    Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'
}

# ─── Alias de Git (basados en fmontes/dotfiles) ─────────────────────────────
Set-Alias g git

function gs { git status }
function ga { git add @args }
function gaa { git add . }
function gcm { git commit -m @args }
function gp { git push }
funcntion gpl { git pull }
function gco { git checkout @args }
function gcb { git checkout -b @args }
function gbd { git branch -d @args }
function gl { git log --oneline --graph --decorate -20 }
function gll { git log --oneline --graph --decorate --all }

function gcleanbranches {
    git fetch -p
    git branch -vv | Select-String ': gone]' | ForEach-Object {
        ($_ -split '\s+')[0]
    } | ForEach-Object {
        if ($_ -and ($_ -ne '*')) {
            git branch -d $_
        }
    }
}

# ─── Funciones útiles para desarrollo ───────────────────────────────────────
function port {
    param([int]$Port)
    Get-Process -Id (Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue).OwningProcess -ErrorAction SilentlyContinue |
        Select-Object Name, Id, @{Name='Port'; Expression={ $Port }}
}

function killport {
    param([int]$Port)
    $conn = Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue
    if (-not $conn) {
        Write-Host "Nothing listening on port $Port"
        return
    }
    $proc = Get-Process -Id $conn.OwningProcess -ErrorAction SilentlyContinue
    if ($proc) {
        Write-Host "Killing $($proc.Name) (PID $($proc.Id)) on port $Port"
        Stop-Process -Id $proc.Id -Force
    }
}

function devports {
    $commonPorts = 3000, 3001, 4200, 5173, 8080, 8090, 8443
    Get-NetTCPConnection -LocalPort $commonPorts -State Listen -ErrorAction SilentlyContinue |
        Select-Object LocalPort, @{Name='Process'; Expression={ (Get-Process -Id $_.OwningProcess -ErrorAction SilentlyContinue).Name }}, OwningProcess |
        Sort-Object LocalPort
}

function killdev {
    $commonPorts = 3000, 3001, 4200, 5173, 8080, 8090, 8443
    Get-NetTCPConnection -LocalPort $commonPorts -State Listen -ErrorAction SilentlyContinue |
        ForEach-Object { $_.OwningProcess } |
        Select-Object -Unique |
        ForEach-Object {
            $proc = Get-Process -Id $_ -ErrorAction SilentlyContinue
            if ($proc) {
                Stop-Process -Id $proc.Id -Force
            }
        }
    Write-Host "Killed common dev ports"
}
