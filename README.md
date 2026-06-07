# OpenClaw Memory Backup

Backup de memoria, configuración y conocimientos del agente OpenClaw.

## Contenido

| Ruta | Descripción |
|---|---|
| `MEMORY.md` | Memoria a largo plazo del agente |
| `SOUL.md` | Personalidad e identidad del agente |
| `USER.md` | Información del humano (Manuel) |
| `AGENTS.md` | Reglas del workspace |
| `TOOLS.md` | Notas locales del agente |
| `HEARTBEAT.md` | Configuración de heartbeats |
| `IDENTITY.md` | Autoidentidad del agente |
| `memory/` | Notas diarias y recuerdos |
| `knowledge/` | Base de conocimiento (segundo cerebro) |
| `plans/` | Planes de proyecto |
| `scripts/` | Scripts de automatización |
| `GITHUB-WORKFLOW.md` | Flujo de trabajo con GitHub |

## Mantenimiento

Este repo se actualiza automáticamente. Para hacer un push manual:

```bash
cd ~/.openclaw/workspace
git add -A
git commit -m "backup: <descripción>"
git push
```

## Propósito

Tener la memoria y configuraciones del agente versionadas y accesibles desde cualquier lugar, permitiendo:
- Restauración ante desastres
- Sincronización entre dispositivos
- Historial de cambios en la memoria del agente
