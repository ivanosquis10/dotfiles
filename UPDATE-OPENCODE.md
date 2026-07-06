# Actualización de OpenCode en Windows (con Volta)

Cuando actualices `opencode` (cuyo paquete en npm es `opencode-ai`), es posible que encuentres errores de **Acceso denegado (os error 5)**. Esto ocurre porque el ejecutable de `opencode` se queda corriendo en segundo plano y bloquea los archivos en el directorio de Volta, impidiendo que este los elimine para instalar la nueva versión.

Sigue estos pasos para realizar una actualización limpia:

## Paso 1: Cerrar procesos activos de OpenCode
Antes de ejecutar la actualización, debes asegurarte de que no haya ninguna instancia de `opencode` ejecutándose. 

Abre PowerShell y ejecuta:
```powershell
Stop-Process -Name opencode -Force -ErrorAction SilentlyContinue
```

## Paso 2: Ejecutar la actualización con Volta
Una vez cerrado el proceso, ejecuta el comando de instalación de Volta para descargar y configurar la última versión:
```powershell
volta install opencode-ai
```

> **Nota:** El paquete global se llama `opencode-ai`, pero registra el comando ejecutable como `opencode`.

## Paso 3: Verificar la instalación
Comprueba que la nueva versión esté instalada y sea reconocida por el sistema:
```powershell
opencode --version
```

---

## Automatización (Script rápido)
Si prefieres automatizar esto, puedes ejecutar el script de PowerShell `update-opencode.ps1` que se encuentra en este mismo directorio.
