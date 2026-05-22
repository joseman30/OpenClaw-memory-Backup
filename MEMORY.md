# Long-term memories

## About Manuel (May 2026)
- Nombre: Manuel Benitez (@joseman30)
- Telegram directo
- Zona horaria: Venezuela UTC-4 (VET)
- Especialista en ecommerce, marketing digital y automatización
- Prefiere controlar todo desde Telegram, no dashboards web
- Valora estabilidad y planes antes de ejecutar cambios grandes

## Stack técnico
- OpenClaw modo local (loopback, puerto 13989)
- DeepSeek V4 Flash como modelo principal (1M contexto)
- DeepSeek V4 Pro como fallback
- Deprecated models removed: deepseek-chat, deepseek-reasoner

## Workspace scripts
- `scripts/restart-gateway.sh` — reinicio inteligente con backup, rollback, health checks
- `scripts/update-openclaw.sh` — actualización de OpenClaw vía npm
- `PLAN.md` — workflow plan-first para cambios complejos

## Knowledge Base (Segundo Cerebro)
- Ubicación: `workspace/knowledge/`
- Formato: Markdown + git + Obsidian vault
- Contenido: documentación estructurada de las 22 herramientas de ecommerce de Manuel
- Propósito: contexto offline para OpenClaw + exploración visual desde Obsidian
- Sync: git remote hacia OneDrive de Manuel
- Plan maestro: `plans/ecommerce-knowledge-base.md`

## Skills instaladas
- `plan-execute-agent` — genera planes con Pro, ejecuta con Flash. Comandos: /plan, /run, /plans

## Pendientes
- Crear 2 agentes con tareas recurrentes diarias (faltan detalles: propósito, horarios, tareas)
- Ejecutar KB knowledge base: Bloque 1+8 hecho, falta documentar herramientas (Bloques 2-7)
- Configurar git remote + cron de sync cuando Manuel tenga repo
- Evaluar skill ecommerce-tools (opcional)
