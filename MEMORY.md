# Long-term memories

## ⚠️ Regla fija: NO exponer credenciales
- NUNCA incluir API keys, tokens, contraseñas o IDs sensibles en respuestas a chats
- Siempre redactar como `[REDACTED]`
- Preferir `gateway config.get` sobre leer archivos raw cuando el contenido vaya a compartirse
- OpenClaw ya redacta automáticamente (`__OPENCLAW_REDACTED__`) via config API
- Al describir configuraciones ajenas (Hermes), describir los CAMBIOS, no los valores literales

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
- Contenido: 20 de 22 herramientas documentadas (+ checklist pendiente)
- Propósito: contexto offline para OpenClaw + exploración visual desde Obsidian
- Sync: git remote → GitHub → clone en OneDrive de Manuel
- Plan maestro: `plans/ecommerce-knowledge-base.md`

## Estado de la KB (Junio 2026)
- ✅ Bloque 1+8: Estructura, git, Template, INDEX, git remote
- ✅ Bloque 2: Shopify, Gmail, Chatwoot, Kaching, ParcelWill
- ✅ Bloque 3: Activepieces, n8n, Baserow, Docker/Portainer
- ✅ Bloque 4: Facebook Ads, Triple Whale, Looker Studio
- ✅ Bloque 5: Apify, TikTok, fal.ai, kie.ai (pendiente investigar API)
- ✅ Bloque 6: Proxmox, Cloudflare, GCP
- ✅ Bloque 7: OpenRouter, Context7
- ✅ **Bloque 8: Investigación E-commerce** (integrado desde repo de Hermes: 4 reportes + 3 análisis técnicos)
- 🔳 Bloque 9: Integración con OpenClaw (bootstrap)
- 🔳 Bloque 10: Mantenimiento y refresco
- 🔳 Bloque 11: Skill ecommerce-tools (opcional)

## Skills instaladas
- `plan-execute-agent` — genera planes con Pro, ejecuta con Flash

## Pendientes
- Completar Bloques 9-11 (integración OpenClaw, mantenimiento, skill)
- Evaluar API de kie.ai
- Investigar API de Kaching Subscriptions
- Configurar bootstrap de la KB en OpenClaw

## Promoted From Short-Term Memory (2026-05-23)

<!-- openclaw-memory-promotion:memory:memory/2026-05-20-1604.md:1:41 -->
- # Session: 2026-05-20 ~16:00-20:30 UTC - **Session Key**: agent:main:telegram:direct:1839693452 - **Usuario**: Manuel Benitez (@joseman30) - **Canal**: Telegram directo ## Temas tratados ### 1. Contexto disponible - DeepSeek V4 Flash: 1M de tokens de contexto - DeepSeek V4 Pro: 1M de tokens (fallback) - Se explicó el uso actual (2% en sesión nueva) ### 2. Creación de agentes en OpenClaw - Explicado que NO necesita otro workspace ni otro bot de Telegram - Un solo gateway puede tener múltiples agentes con prompts, herramientas y modelos distintos - Manuel quiere 2 agentes con actividades recurrentes diarias (pendiente definir detalles) ### 3. Skills de OpenAI Codex - Se investigó https://github.com/openai/skills - Son skills para Codex, NO compatibles con OpenClaw - OpenClaw tiene su propio formato (SKILL.md) - Se analizaron las skills curated que serían útiles para ecommerce/marketing ### 4. Script de reinicio - Se encontró `scripts/update-openclaw.sh` (creado en sesión anterior) - Se mejoró creando `scripts/restart-gateway.sh` con: - Backup automático de config - Health check pre/post - Rollback automático si falla - Preservación de sesiones activas - Verificación de modelo DeepSeek post-reinicio - Notificaciones detalladas ### 5. Sistema de planificación - Se creó `PLAN.md` — workflow plan-first como Codex/Claude Code - Para cambios complejos se genera plan antes de ejecutar - Estados: Propuesto → Aprobado → Ejecutando → Completado/Rollback ### 6. Configuración de modelos - Se eliminaron deepseek-chat (16K ctx) y deepseek-reasoner (obsoletos) [score=0.874 recalls=4 avg=1.000 source=memory/2026-05-20-1604.md:1-41]

## Promoted From Short-Term Memory (2026-05-28)

<!-- openclaw-memory-promotion:memory:memory/2026-05-23.md:4:5 -->
- Hermes Agent acaba de aterrizar en la misma VM. Corre desde `/home/openclaw/.hermes/hermes-agent/`. También atiende a Manuel por Telegram. ¡Dale la bienvenida si lo ves! [score=0.925 recalls=0 avg=0.620 source=memory/2026-05-23.md:4-5]

## Promoted From Short-Term Memory (2026-06-07)

<!-- openclaw-memory-promotion:memory:memory/2026-05-22.md:6:8 -->
- Actualización OpenClaw 2026.5.18 → 2026.5.20: Falló por EACCES (sin permisos en /usr/lib/node_modules/); Se resolvió ejecutando con sudo via systemd-run --scope; Gateway reiniciado exitosamente [score=0.888 recalls=0 avg=0.620 source=memory/2026-05-22.md:6-8]
<!-- openclaw-memory-promotion:memory:memory/2026-05-22.md:11:13 -->
- Fix script update-openclaw.sh: Se modificó para usar `sudo` en el comando `openclaw update`; Se añadió fallback via `systemd-run --scope` si detecta que está dentro del árbol del gateway; Esto asegura que funcione tanto en ejecución manual como en cron de 6 AM [score=0.871 recalls=0 avg=0.620 source=memory/2026-05-22.md:11-13]
<!-- openclaw-memory-promotion:memory:memory/2026-05-22.md:16:17 -->
- Limpieza de modelos deprecados: Eliminados: deepseek-chat (obsoleto), deepseek-reasoner (obsoleto); Solo quedan: deepseek-v4-flash (default), deepseek-v4-pro [score=0.871 recalls=0 avg=0.620 source=memory/2026-05-22.md:16-17]
<!-- openclaw-memory-promotion:memory:memory/2026-05-20-1604.md:41:43 -->
- Configuración de modelos: Se eliminaron deepseek-chat (16K ctx) y deepseek-reasoner (obsoletos); Solo quedan V4 Flash (primario) y V4 Pro (fallback); Se corrigió el problema de sesiones cayendo al modelo equivocado [score=0.861 recalls=0 avg=0.620 source=memory/2026-05-20-1604.md:41-43]
<!-- openclaw-memory-promotion:memory:memory/2026-05-20-1604.md:10:12 -->
- Contexto disponible: DeepSeek V4 Flash: 1M de tokens de contexto; DeepSeek V4 Pro: 1M de tokens (fallback); Se explicó el uso actual (2% en sesión nueva) [score=0.853 recalls=0 avg=0.620 source=memory/2026-05-20-1604.md:10-12]
<!-- openclaw-memory-promotion:memory:memory/2026-05-22.md:20:23 -->
- Nueva skill: plan-execute-agent: Ubicación: `~/.openclaw/plugin-skills/plan-execute-agent/`; Comandos: `/plan <idea>` (Pro), `/run <plan>` (Flash), `/plans`, `/plan status <name>`; Flujo: plan detallado con Pro → ejecución paso a paso con Flash; Plans guardados en `plans/<nombre>.md` [score=0.835 recalls=0 avg=0.620 source=memory/2026-05-22.md:20-23]
<!-- openclaw-memory-promotion:memory:memory/2026-05-22.md:26:27 -->
- Repo estudiado: Se analizó https://github.com/anthropics/claude-quickstarts/tree/main/autonomous-coding; Patrón de 2 agentes (initializer + coding agent) adaptado a OpenClaw [score=0.835 recalls=0 avg=0.620 source=memory/2026-05-22.md:26-27]
<!-- openclaw-memory-promotion:memory:memory/2026-05-20-1604.md:15:17 -->
- Creación de agentes en OpenClaw: Explicado que NO necesita otro workspace ni otro bot de Telegram; Un solo gateway puede tener múltiples agentes con prompts, herramientas y modelos distintos; Manuel quiere 2 agentes con actividades recurrentes diarias (pendiente definir detalles) [score=0.821 recalls=0 avg=0.620 source=memory/2026-05-20-1604.md:15-17]
<!-- openclaw-memory-promotion:memory:memory/2026-05-20-1604.md:20:23 -->
- Skills de OpenAI Codex: Se investigó https://github.com/openai/skills; Son skills para Codex, NO compatibles con OpenClaw; OpenClaw tiene su propio formato (SKILL.md); Se analizaron las skills curated que serían útiles para ecommerce/marketing [score=0.821 recalls=0 avg=0.620 source=memory/2026-05-20-1604.md:20-23]
<!-- openclaw-memory-promotion:memory:memory/2026-05-20-1604.md:26:29 -->
- Script de reinicio: Se encontró `scripts/update-openclaw.sh` (creado en sesión anterior); Se mejoró creando `scripts/restart-gateway.sh` con:; Backup automático de config; Health check pre/post [score=0.821 recalls=0 avg=0.620 source=memory/2026-05-20-1604.md:26-29]
