# Plan dotfiles multiplataforma — Windows (fase inicial)

> **Estado:** implementado en archivos, pendiente de prueba en máquina aparte.  
> Objetivo: tener un dotfile funcional en Windows lo antes posible, sin abrumar. Se respeta el setup actual: Warp + Oh My Posh + PowerShell + Cursor.

---

## 1. Estado actual detectado

- **Terminal principal:** Warp (Windows), con configuración propia (`settings.toml`) y tema `Ayu Dark`.
- **Shell:** PowerShell 5.1 con perfil existente que carga **Oh My Posh** (tema spaceship).
- **Fuente:** FiraCode Nerd Font (ya configurada en Warp y Windows Terminal).
- **Git:** Instalado con `user.name`, `user.email` y `core.longpaths=true`.
- **GitHub CLI (`gh`):** Instalado.
- **IDE principal:** Cursor (VS Code queda fuera del dotfile por ahora).
- **WSL:** Ubuntu + docker-desktop disponibles, pero no son parte de esta fase inicial.
- **No instalados aún:** Scoop, fzf, fd, ripgrep, zoxide, mise, go, pnpm.

---

## 2. Decisiones de scope

### Herramientas que SÍ entran ahora

| Herramienta | Por qué |
|-------------|---------|
| **Scoop** | Package manager de Windows. Reemplazo de Homebrew en este entorno. |
| **fzf** | Fuzzy finder para historial y archivos. Impacto inmediato. |
| **zoxide** | `cd` inteligente. Aprende dónde navegás. |
| **ripgrep (`rg`)** | Búsqueda rápida de texto en proyectos. |
| **fd** | Reemplazo simple de `find`. |
| **mise** | Manejo de versiones de Node/Python/Java. |
| **go** | Lenguaje y toolchain de Go. |
| **pnpm** | Package manager de Node rápido y eficiente. |
| **GitHub CLI (`gh`)** | Interacción con GitHub desde la terminal. |
| **Claude Code** | Agente de coding de Anthropic. |
| **OpenCode** | Agente de coding (instalado por npm en Windows nativo). |
| **Antigravity CLI** | CLI de Antigravity (Google). |

### Herramientas que NO entran por ahora

| Herramienta | Motivo |
|-------------|--------|
| `bat` | No crítico; PowerShell ya tiene `Get-Content` decente. Se revisa después. |
| `delta` | Mejora Git, pero requiere ajustar `.gitconfig` y probar. Se aplaza. |
| `gh-dash` | Depende de tener autenticación de `gh` al día; no es prioritario. |

### IDEs

- **Cursor** es el IDE principal y único que se gestionará en esta fase.
- VS Code queda fuera del dotfile inicial.

---

## 3. Estructura del repo

```text
dotfiles/
├── PLAN.md                      # Este archivo
├── tools.md                     # Notas e investigación de herramientas
├── install.ps1                  # Entry point: orquesta todos los pasos
├── windows/
│   ├── prereq.ps1               # Verifica permisos, Developer Mode, winget
│   ├── apps.ps1                 # Aplicaciones con GUI via winget (Warp)
│   ├── dev-tools.ps1            # Scoop + herramientas CLI de desarrollo
│   ├── mise.ps1                 # Runtimes globales con mise
│   ├── ai-tools.ps1             # Claude Code, OpenCode, Antigravity CLI
│   ├── symlink.ps1              # Crea symlinks de las configs al home
│   └── powershell/
│       ├── profile.ps1          # Perfil de PowerShell (Oh My Posh + aliases)
│       └── spaceship.omp.json   # Tema del prompt
├── home/
│   ├── .gitconfig               # Config de Git
│   └── .cursor/
│       └── settings.json        # Settings de Cursor
└── warp/
    ├── settings.toml            # Config de Warp
    └── themes/
        ├── ayu_dark.yaml        # Tema por defecto
        ├── ayu_mirage.yaml
        ├── claudecode.yaml
        └── rose-pine-default.yaml
```

---

## 4. Fases de implementación

### Fase 1 — Respaldar configuraciones actuales

- [x] Copiar `settings.toml` de Warp al repo (`warp/settings.toml`).
- [x] Copiar los temas seleccionados al repo (`warp/themes/`): `ayu_dark.yaml`, `ayu_mirage.yaml`, `claudecode.yaml`, `rose-pine-default.yaml`.
- [x] Copiar el perfil actual de PowerShell al repo (`windows/powershell/profile.ps1`).
- [x] Copiar el tema spaceship de Oh My Posh al repo (`windows/powershell/spaceship.omp.json`).
- [x] Copiar `.gitconfig` actual al repo (`home/.gitconfig`).
- [x] Extraer settings de Cursor al repo (`home/.cursor/settings.json`).

> Todo esto se hizo una sola vez. Ahora el repo es la fuente de verdad.

### Fase 2 — Instalar aplicaciones con GUI

Archivo listo: [`windows/apps.ps1`](windows/apps.ps1). Instala via winget:
- **Warp Terminal** (`Warp.Warp`)

### Fase 3 — Instalar herramientas de desarrollo

Archivo listo: [`windows/dev-tools.ps1`](windows/dev-tools.ps1). Instala Scoop y paquetes:
```powershell
scoop install git gh go oh-my-posh fzf fd ripgrep zoxide mise
```

> Nota: `node`, `python` y `pnpm` **no** se instalan por Scoop. Se gestionan como runtimes globales via `mise` en [`windows/mise.ps1`](windows/mise.ps1).

Verificar que cada herramienta esté disponible en `PATH`.

### Fase 4 — Configurar runtimes con mise

Archivo listo: [`windows/mise.ps1`](windows/mise.ps1). Configura runtimes globales:
```powershell
mise use --global node@lts
mise use --global python@latest
mise use --global pnpm@latest
mise install
```

> Esto hace que mise sea el dueño de Node, Python y pnpm. [`windows/ai-tools.ps1`](windows/ai-tools.ps1) depende de este paso para instalar OpenCode con `mise exec node -- npm install -g opencode`.

### Fase 5 — Instalar herramientas de IA

Archivo listo: [`windows/ai-tools.ps1`](windows/ai-tools.ps1). Instala:
- **Claude Code** (`irm https://claude.ai/install.ps1 | iex`)
- **OpenCode** (`mise exec node -- npm install -g opencode`)
- **Antigravity CLI** (`irm https://antigravity.google/cli/install.ps1 | iex`)

### Fase 6 — Armar el perfil de PowerShell

Archivo listo: [`windows/powershell/profile.ps1`](windows/powershell/profile.ps1). Incluye:

1. **Oh My Posh** con tema desde el repo:
   ```powershell
   $themePath = Join-Path $PSScriptRoot 'spaceship.omp.json'
   oh-my-posh init pwsh --config $themePath | Invoke-Expression
   ```

2. **zoxide**:
   ```powershell
   Invoke-Expression (& { (zoxide init powershell | Out-String) })
   ```

3. **fzf**:
   ```powershell
   Set-PsFzfOption -PSReadlineChordProvider 'Ctrl+t' -PSReadlineChordReverseHistory 'Ctrl+r'
   ```

4. **Alias de Git** (basados en fmontes):
   | Alias | Comando |
   |-------|---------|
   | `g`   | `git` |
   | `gs`  | `git status` |
   | `ga`  | `git add` |
   | `gaa` | `git add .` |
   | `gcm` | `git commit -m` |
   | `gp`  | `git push` |
   | `gco` | `git checkout` |
   | `gcb` | `git checkout -b` |
   | `gbd` | `git branch -d` |
   | `gl`  | `git log --oneline --graph --decorate -20` |
   | `gll` | `git log --oneline --graph --decorate --all` |
   | `gcleanbranches` | borra ramas locales cuyo remoto ya no existe |

5. **Alias port / procesos** (adaptados a PowerShell):
   - `port 3000` → muestra el proceso en el puerto.
   - `killport 3000` → mata el proceso en el puerto.
   - `devports` → procesos en puertos comunes de desarrollo.
   - `killdev` → mata todos los procesos en puertos comunes de desarrollo.

### Fase 7 — Script de instalación (`install.ps1`)

Archivo listo: [`install.ps1`](install.ps1). El script ejecuta en orden:

1. [`windows/prereq.ps1`](windows/prereq.ps1)
2. [`windows/apps.ps1`](windows/apps.ps1)
3. [`windows/dev-tools.ps1`](windows/dev-tools.ps1)
4. [`windows/mise.ps1`](windows/mise.ps1)
5. [`windows/ai-tools.ps1`](windows/ai-tools.ps1)
6. [`windows/symlink.ps1`](windows/symlink.ps1)

> Nota: la activación de **Developer Mode** para symlinks sin admin quedó documentada en [`windows/symlink.ps1`](windows/symlink.ps1). Si no está activa, el script fallará al crear symlinks; se puede ejecutar como administrador como alternativa.

---

## 4. Archivos creados

```text
dotfiles/
├── install.ps1                  # Entry point
├── windows/
│   ├── prereq.ps1               # Pre-requisitos
│   ├── apps.ps1                 # GUI apps via winget
│   ├── dev-tools.ps1            # Scoop + dev CLI
│   ├── mise.ps1                 # Runtimes globales con mise
│   ├── ai-tools.ps1             # AI CLIs
│   ├── symlink.ps1              # Symlinks de configs
│   └── powershell/
│       ├── profile.ps1          # Oh My Posh + zoxide + fzf + aliases
│       └── spaceship.omp.json   # Tema del prompt
├── home/
│   ├── .gitconfig               # Config de Git
│   └── .cursor/
│       └── settings.json        # Settings de Cursor
└── warp/
    ├── settings.toml            # Config de Warp
    └── themes/
        ├── ayu_dark.yaml        # Tema por defecto
        ├── ayu_mirage.yaml
        ├── claudecode.yaml
        └── rose-pine-default.yaml
```

## 5. No se toca por ahora

- **zsh / Oh My Zsh**: no aplica a Windows nativo.
- **Homebrew**: se reemplaza por Scoop.
- **Starship**: ya tenés Oh My Posh; no se cambia el prompt.
- **Ghostty / WezTerm / Alacritty**: Warp es la terminal principal.
- **AI agent sync (chai)**: se puede agregar después, no es prioritario.
- **WSL configs**: fase futura.

---

## 6. Cómo probar en la máquina aparte

1. Clonar el repo en `~\dotfiles`.
2. Abrir una terminal de PowerShell en esa carpeta.
3. (Opcional) Ver en modo simulacro:
   ```powershell
   .\install.ps1 -WhatIf
   ```
4. Ejecutar la instalación real:
   ```powershell
   .\install.ps1
   ```
5. Cerrar y volver a abrir Warp/PowerShell.
6. Probar:
   - `scoop --version`
   - `fzf --version`
   - `zoxide --version`
   - `rg --version`
   - `fd --version`
   - `mise --version`
   - `go version`
   - `pnpm --version`
   - `gh --version`
   - Alias: `gs`, `gl`, `gco`, `gcb`
   - `z` (zoxide) después de navegar a un par de carpetas.
   - `claude --version`
   - `opencode --version`
   - `agy --version`

## 7. Criterio de éxito de la fase inicial

- [ ] `install.ps1` corre sin errores en una máquina limpia.
- [ ] `scoop`, `fzf`, `fd`, `rg`, `zoxide` y `mise` responden en una nueva terminal.
- [ ] `go`, `pnpm`, `gh` responden en una nueva terminal.
- [ ] `claude`, `opencode`, `agy` (Antigravity) están disponibles (requieren autenticación manual).
- [ ] Los alias `g`, `gs`, `ga`, `gcm`, `gl`, etc. funcionan en PowerShell.
- [ ] `zoxide` recuerda directorios recientes.
- [ ] Warp sigue abriendo con la misma apariencia actual.
- [ ] Cursor mantiene sus settings esenciales.

---

## 8. Próximos pasos después de esta fase

1. Decidir si se agregan `bat`, `delta` y `gh-dash`.
2. Limpiar y versionar settings de Cursor en el dotfile.
3. Agregar config para WSL/Ubuntu (zsh opcional).
4. Preparar un `install.sh` equivalente para macOS/Linux.
