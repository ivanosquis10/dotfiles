# Herramientas que probablemente podemos tener en cuenta para tener en nuestro dotfile

## Incluidas en la fase inicial

1. **Mise** -> https://mise.jdx.dev | Instalado via Scoop en `windows/dev-tools.ps1`. Gestiona Node, Python y pnpm como runtimes globales en `windows/mise.ps1`.
2. **gh** -> GitHub CLI | Instalado via Scoop en `windows/dev-tools.ps1`.
3. **zoxide** -> https://github.com/ajeetdsouza/zoxide | Instalado via Scoop en `windows/dev-tools.ps1`.
4. **fzf** -> Fuzzy finder | Instalado via Scoop en `windows/dev-tools.ps1`.
5. **ripgrep (`rg`)** -> Búsqueda rápida | Instalado via Scoop en `windows/dev-tools.ps1`.
6. **fd** -> Reemplazo de `find` | Instalado via Scoop en `windows/dev-tools.ps1`.
7. **go** -> Lenguaje Go | Instalado via Scoop en `windows/dev-tools.ps1`.
8. **pnpm** -> Package manager de Node | Gestionado via mise en `windows/mise.ps1`.
9. **node** -> Runtime de JavaScript | Gestionado via mise en `windows/mise.ps1`.
10. **python** -> Runtime de Python | Gestionado via mise en `windows/mise.ps1`.
11. **oh-my-posh** -> Prompt | Instalado via Scoop en `windows/dev-tools.ps1`.
12. **Claude Code** -> Agente de coding | Instalado en `windows/ai-tools.ps1`.
13. **OpenCode** -> Agente de coding | Instalado via `mise exec node -- npm install -g opencode` en `windows/ai-tools.ps1`.
14. **Antigravity CLI** -> CLI de Google | Instalado en `windows/ai-tools.ps1`.

## Descartadas para la fase inicial

- **Starship**: se mantiene Oh My Posh porque ya está configurado.
- **bat**: no crítico; PowerShell cubre lo básico. Se revisa después.
- **delta**: mejora diffs de Git, pero requiere ajustar `.gitconfig` y probar. Se aplaza.
- **gh-dash**: depende de autenticación de `gh`; no prioritario por ahora.

## Gestores de paquetes y runtimes

- **Scoop**: herramientas CLI de desarrollo (git, gh, go, oh-my-posh, fzf, fd, rg, zoxide, mise).
- **mise**: runtimes de Node, Python y pnpm.
- **winget**: aplicaciones con GUI (Warp Terminal).
- **npm**: OpenCode, ejecutado dentro del runtime de Node gestionado por mise.
