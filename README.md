# dotfiles

Configuración personal de entorno de desarrollo en Windows: terminal, shell, editores, Git y toolchain de CLI.

El objetivo es clonar este repo en una máquina limpia, correr un solo script y tener el mismo setup que se usa día a día.

---

## Quick start

1. Clonar el repo en `~\dotfiles`:
   ```powershell
   git clone <url-del-repo> ~\dotfiles
   cd ~\dotfiles
   ```

2. (Opcional) Ver qué haría sin tocar nada:
   ```powershell
   .\install.ps1 -WhatIf
   ```

3. Ejecutar la instalación:
   ```powershell
   .\install.ps1
   ```

4. Cerrar y volver a abrir Warp / PowerShell para que los cambios de `PATH` y perfil apliquen.

---

## Qué instala

| Herramienta | Cómo se instala | Para qué sirve |
|---|---|---|
| Warp Terminal | `winget install --id Warp.Warp` | Terminal principal. |
| Scoop | script oficial `get.scoop.sh` | Package manager de Windows para CLI tools. |
| git | `scoop install git` | Control de versiones. |
| GitHub CLI (`gh`) | `scoop install gh` | Interactuar con GitHub desde terminal. |
| Go | `scoop install go` | Lenguaje y toolchain. |
| Oh My Posh | `scoop install oh-my-posh` | Prompt personalizado. |
| fzf | `scoop install fzf` | Fuzzy finder. |
| fd | `scoop install fd` | Reemplazo simple de `find`. |
| ripgrep (`rg`) | `scoop install ripgrep` | Búsqueda rápida de texto. |
| zoxide | `scoop install zoxide` | `cd` inteligente que aprende rutas. |
| mise | `scoop install mise` | Gestor de runtimes (Node, Python, pnpm). |
| Node.js LTS | `mise use --global node@lts` | Runtime de JavaScript. |
| Python (latest) | `mise use --global python@latest` | Runtime de Python. |
| pnpm (latest) | `mise use --global pnpm@latest` | Package manager de Node. |
| Claude Code | `irm https://claude.ai/install.ps1 \| iex` | Agente de coding de Anthropic. |
| OpenCode | `mise exec node -- npm install -g opencode` | Agente de coding local. |
| Antigravity CLI (`agy`) | `irm https://antigravity.google/cli/install.ps1 \| iex` | CLI de Antigravity (Google). |

> **Nota:** las herramientas de IA (`claude`, `opencode`, `agy`) requieren autenticación manual después de instalarlas.

---

## Estructura del repo

```text
dotfiles/
├── install.ps1                  # Entry point: ejecuta todo en orden
├── windows/
│   ├── prereq.ps1               # Requisitos: execution policy, Developer Mode, winget, git
│   ├── apps.ps1                 # Apps con GUI via winget (Warp)
│   ├── dev-tools.ps1            # Scoop + herramientas CLI
│   ├── mise.ps1                 # Runtimes globales (Node, Python, pnpm)
│   ├── ai-tools.ps1             # Claude Code, OpenCode, Antigravity
│   ├── symlink.ps1              # Enlaza configs del repo al home de Windows
│   └── powershell/
│       ├── profile.ps1          # Perfil de PowerShell (prompt, aliases, helpers)
│       └── spaceship.omp.json   # Tema de Oh My Posh
├── home/
│   ├── .gitconfig               # Config global de Git
│   ├── .cursor/settings.json    # Settings de Cursor
│   └── warp/
│       ├── settings.toml        # Settings de Warp
│       └── themes/              # Temas de Warp
└── README.md                    # Este archivo
```

---

## Alias y funciones de PowerShell

El perfil en `windows/powershell/profile.ps1` agrega:

### Git

| Alias | Comando |
|---|---|
| `g` | `git` |
| `gs` | `git status` |
| `ga` | `git add` |
| `gaa` | `git add .` |
| `gcm` | `git commit -m` |
| `gp` | `git push` |
| `gco` | `git checkout` |
| `gcb` | `git checkout -b` |
| `gbd` | `git branch -d` |
| `gl` | `git log --oneline --graph --decorate -20` |
| `gll` | `git log --oneline --graph --decorate --all` |
| `gcleanbranches` | borra ramas locales cuyo remoto ya no existe |

### Helpers de puertos

| Función | Uso |
|---|---|
| `port <puerto>` | muestra el proceso en ese puerto |
| `killport <puerto>` | mata el proceso en ese puerto |
| `devports` | lista procesos en puertos comunes de desarrollo |
| `killdev` | mata todos los procesos en puertos comunes de desarrollo |

### Navegación

- `z <carpeta>` → salta a directorios recientes con zoxide.
- `Ctrl + r` → historial con fzf.
- `Ctrl + t` → buscador de archivos con fzf.

---

## Requisitos

- Windows con PowerShell.
- **Developer Mode activa** o ejecutar `install.ps1` como administrador (sin esto no se pueden crear symlinks).
- Conexión a internet para descargar winget, Scoop, npm y los instaladores remotos.
- `winget` y `git` disponibles en `PATH`.

---

## Verificación post-instalación

En una **nueva** ventana de PowerShell o Warp:

```powershell
scoop --version
fzf --version
zoxide --version
rg --version
fd --version
mise --version
go version
pnpm --version
gh --version
claude --version
opencode --version
agy --version
```

Y probar los alias:

```powershell
gs        # git status
gl        # log gráfico
gco main  # checkout
gcb feat  # nueva rama
z ~\dotfiles
```

---

## Cómo se actualiza

1. Hacer cambios en los archivos del repo.
2. Si modificaste `home/` o `windows/powershell/`, volver a correr solo el paso de symlinks:
   ```powershell
   .\windows\symlink.ps1
   ```
3. Si agregaste una herramienta, agregala al script correspondiente (`dev-tools.ps1`, `mise.ps1`, etc.) para que la próxima instalación limpia la incluya.

---

## Troubleshooting

| Síntoma | Causa probable | Solución |
|---|---|---|
| `install.ps1` no corre | Execution policy restringida | Correr `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser` |
| `symlink.ps1` falla al crear enlaces | Falta Developer Mode | Activarla en *Settings > System > For developers > Developer Mode* o correr como admin |
| `z` no funciona | zoxide no está en `PATH` | Cerrar y reabrir la terminal; si persiste, verificar `scoop which zoxide` |
| `Set-PsFzfOption` da error | Falta el módulo `PSFzf` | Instalarlo con `Install-Module PSFzf -Scope CurrentUser` |
| `claude` / `opencode` / `agy` no responden | Requieren login | Correr el comando de cada uno y seguir el flujo de autenticación |

---

## Scope actual

Este dotfiles cubre Windows nativo. Por ahora **no** incluye:

- WSL / Ubuntu.
- macOS / Linux (`install.sh`).
- VS Code (se gestiona solo Cursor).
- `bat`, `delta`, `gh-dash` (se evalúan en una fase posterior).
