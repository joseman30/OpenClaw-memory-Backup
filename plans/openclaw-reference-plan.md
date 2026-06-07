# Plan: OpenClaw Reference

**Documento destino**: `knowledge/llm-tools/openclaw-reference.md`
**Formato del documento**: documento de referencia completo estilo manual técnico, con secciones jerárquicas, tablas resumen, enlaces a docs originales, y ejemplos de configuración/uso.
**Fuente**: `/usr/lib/node_modules/openclaw/docs/` (~400+ archivos .md, versión 2026.5.20)
**Estrategia**: leer primero los archivos índice de cada directorio, luego los archivos clave más densos, y finalmente los archivos de detalle. Cada bloque produce una sección en el documento final.

**Convenciones**:
- Cada bloque indica archivos a leer ordenados por prioridad (1° índices, 2° archivos densos, 3° archivos de detalle)
- `[x]` = completado, `[ ]` = pendiente
- La sección resultante debe ir a `knowledge/llm-tools/openclaw-reference.md`
- El documento final debe tener tabla de contenidos al inicio

---

## Bloque 1: Fundamentos Arquitectónicos y Conceptos Base

**Estado**: pendiente
**Depende de**: —
**Objetivo**: Establecer qué es OpenClaw, su arquitectura, el workspace del agente, y los conceptos fundacionales (agente, sesión, contexto).

**Archivos a leer**:
| Prioridad | Archivo | Propósito |
|-----------|---------|-----------|
| 1° | `concepts/architecture.md` | Arquitectura general del sistema |
| 1° | `concepts/agent.md` | Runtime del agente, ciclo de vida |
| 1° | `concepts/agent-workspace.md` | Estructura del workspace |
| 2° | `concepts/features.md` | Lista completa de capacidades |
| 2° | `concepts/soul.md` | Concepto de personalidad (SOUL.md) |
| 2° | `concepts/system-prompt.md` | System prompt injection |
| 2° | `concepts/context.md` | Sistema de contexto |
| 3° | `concepts/markdown-formatting.md` | Formateo de mensajes |
| 3° | `concepts/timezone.md` | Manejo de zonas horarias |
| 3° | `concepts/experimental-features.md` | Features experimentales |
| 3° | `concepts/presence.md` | Sistema de presencia |
| 3° | `concepts/usage-tracking.md` | Tracking de uso |
| 3° | `concepts/retry.md` | Políticas de reintento |
| 3° | `concepts/progress-drafts.md` | Drafts de progreso |

**Pasos**:
1. [ ] Leer `concepts/architecture.md` y extraer: componentes, flujo de datos, diagramas
2. [ ] Leer `concepts/agent.md` y `concepts/agent-workspace.md`: workspace layout, bootstrap files, built-in tools, skills
3. [ ] Leer `concepts/features.md` para lista de capacidades completa
4. [ ] Leer archivos de concepto secundarios y extraer definiciones clave
5. [ ] Escribir sección "Fundamentos" en `openclaw-reference.md` (~300-500 líneas)

---

## Bloque 2: Sesiones, Contexto, Streaming y Colas

**Estado**: pendiente
**Depende de**: Bloque 1 (usa conceptos de agente y sesión)
**Objetivo**: Documentar el ciclo de vida de sesiones, manejo de contexto, streaming, colas de mensajes y steering.

**Archivos a leer**:
| Prioridad | Archivo | Propósito |
|-----------|---------|-----------|
| 1° | `concepts/session.md` | Ciclo de vida de sesiones |
| 1° | `concepts/messages.md` | Estructura de mensajes |
| 1° | `concepts/streaming.md` | Streaming y chunking |
| 2° | `concepts/queue.md` | Sistema de colas |
| 2° | `concepts/queue-steering.md` | Steering de mensajes |
| 2° | `concepts/context-engine.md` | Motor de contexto |
| 2° | `concepts/session-pruning.md` | Poda de sesiones |
| 3° | `concepts/compaction.md` | Compacción de sesiones |
| 3° | `concepts/commitments.md` | Compromisos inferidos |
| 3° | `concepts/typing-indicators.md` | Indicadores de escritura |
| 3° | `concepts/active-memory.md` | Memoria activa |
| 3° | `concepts/agent-runtimes.md` | Runtimes de agente |

**Pasos**:
1. [ ] Leer `session.md`, `messages.md`, `streaming.md`
2. [ ] Leer `queue.md`, `queue-steering.md`
3. [ ] Leer archivos de sesión/contexto secundarios
4. [ ] Escribir sección "Sesiones y Mensajes" (~200-300 líneas)

---

## Bloque 3: Gateway — Configuración y Operación Base

**Estado**: pendiente
**Depende de**: Bloque 1 (conceptos base)
**Objetivo**: Documentar el Gateway: instalación, configuración, runbook, autenticación, ciclo de vida del servicio.

**Archivos a leer**:
| Prioridad | Archivo | Propósito |
|-----------|---------|-----------|
| 1° | `gateway/index.md` | Runbook del Gateway |
| 1° | `gateway/configuration.md` | Guía de configuración |
| 1° | `gateway/configuration-reference.md` | Referencia completa de config (~1393 líneas) |
| 2° | `gateway/authentication.md` | Autenticación y tokens |
| 2° | `gateway/trusted-proxy-auth.md` | Proxy confiable |
| 2° | `gateway/background-process.md` | Proceso en background |
| 2° | `gateway/gateway-lock.md` | Gateway lock (single instance) |
| 2° | `gateway/health.md` | Health checks |
| 2° | `gateway/diagnostics.md` | Diagnóstico |
| 2° | `gateway/doctor.md` | Doctor command |
| 3° | `gateway/configuration-examples.md` | Ejemplos de configuración |
| 3° | `gateway/cli-backends.md` | CLI backends |
| 3° | `gateway/operator-scopes.md` | Ámbitos de operador |
| 3° | `gateway/bridge-protocol.md` | Bridge protocol |

**Pasos**:
1. [ ] Leer `gateway/index.md` (runbook completo)
2. [ ] Leer `gateway/configuration.md` y `configuration-reference.md` (el archivo más grande)
3. [ ] Leer `authentication.md`, `health.md`, `diagnostics.md`, `doctor.md`
4. [ ] Leer archivos secundarios de configuración
5. [ ] Escribir sección "Gateway: Configuración y Operación" (~400-600 líneas)

---

## Bloque 4: Gateway — Protocolos, APIs HTTP, Logging, Secretos y Seguridad

**Estado**: pendiente
**Depende de**: Bloque 3 (Gateway config)
**Objetivo**: Documentar protocolo WebSocket, APIs HTTP (/v1/*, /tools/invoke), OpenAI-compatible endpoints, logging, secrets management, y seguridad del gateway.

**Archivos a leer**:
| Prioridad | Archivo | Propósito |
|-----------|---------|-----------|
| 1° | `gateway/protocol.md` | Protocolo WebSocket (~803 líneas) |
| 1° | `gateway/openai-http-api.md` | API HTTP compatible OpenAI |
| 1° | `gateway/openresponses-http-api.md` | API Responses |
| 1° | `gateway/tools-invoke-http-api.md` | HTTP Tools Invoke |
| 2° | `gateway/secrets.md` | Secrets management |
| 2° | `gateway/secrets-plan-contract.md` | Contrato de secrets |
| 2° | `gateway/logging.md` | Sistema de logging |
| 2° | `gateway/sandboxing.md` | Sandboxing |
| 2° | `gateway/sandbox-vs-tool-policy-vs-elevated.md` | Comparativa de seguridad |
| 3° | `gateway/security/index.md` | Seguridad del gateway |
| 3° | `gateway/security/audit-checks.md` | Auditorías de seguridad |
| 3° | `gateway/security/secure-file-operations.md` | Operaciones seguras de archivos |
| 3° | `gateway/opentelemetry.md` | OpenTelemetry |
| 3° | `gateway/prometheus.md` | Métricas Prometheus |
| 3° | `gateway/discovery.md` | Service discovery |

**Pasos**:
1. [ ] Leer `gateway/protocol.md` (full protocol spec)
2. [ ] Leer las 3 APIs HTTP (`openai-http-api`, `openresponses-http-api`, `tools-invoke-http-api`)
3. [ ] Leer `secrets.md`, `secrets-plan-contract.md`, `logging.md`
4. [ ] Leer archivos de seguridad y sandboxing
5. [ ] Escribir sección "Gateway: Protocolos, APIs y Seguridad" (~300-500 líneas)

---

## Bloque 5: Gateway — Remote Access, Múltiples Gateways, Heartbeat y Red

**Estado**: pendiente
**Depende de**: Bloque 3 (Gateway base)
**Objetivo**: Documentar acceso remoto, Tailscale, SSH, múltiples gateways, heartbeat, network model, local models.

**Archivos a leer**:
| Prioridad | Archivo | Propósito |
|-----------|---------|-----------|
| 1° | `gateway/remote.md` | Acceso remoto SSH |
| 1° | `gateway/tailscale.md` | Tailscale |
| 1° | `gateway/heartbeat.md` | Heartbeat system |
| 2° | `gateway/multiple-gateways.md` | Múltiples gateways |
| 2° | `gateway/network-model.md` | Modelo de red |
| 2° | `gateway/local-models.md` | Modelos locales |
| 2° | `gateway/local-model-services.md` | Servicios de modelos locales |
| 3° | `gateway/remote-gateway-readme.md` | Remote gateway README |
| 3° | `gateway/bonjour.md` | Bonjour/mDNS |
| 3° | `gateway/config-agents.md` | Configuración de agentes |
| 3° | `gateway/config-channels.md` | Configuración de canales |
| 3° | `gateway/config-tools.md` | Configuración de herramientas |

**Pasos**:
1. [ ] Leer `remote.md`, `tailscale.md`, `heartbeat.md`
2. [ ] Leer `multiple-gateways.md`, `network-model.md`, `local-models.md`
3. [ ] Leer `config-agents.md`, `config-channels.md`, `config-tools.md`
4. [ ] Escribir sección "Gateway: Red, Remoto y Heartbeat" (~200-300 líneas)

---

## Bloque 6: Canales de Mensajería

**Estado**: pendiente
**Depende de**: Bloque 1, 3 (conceptos y gateway)
**Objetivo**: Documentar todos los canales: configuración, autenticación, features por canal, enrutamiento, grupos, seguridad.

**Archivos a leer**:
| Prioridad | Archivo | Propósito |
|-----------|---------|-----------|
| 1° | `channels/index.md` | Visión general de canales |
| 1° | `channels/channel-routing.md` | Enrutamiento de canales |
| 1° | `channels/groups.md` | Grupos |
| 1° | `channels/group-messages.md` | Mensajes en grupos |
| 1° | `channels/telegram.md` | Canal Telegram (~1107 líneas) |
| 1° | `channels/whatsapp.md` | Canal WhatsApp (~739 líneas) |
| 2° | `channels/discord.md` | Canal Discord |
| 2° | `channels/signal.md` | Canal Signal |
| 2° | `channels/slack.md` | Canal Slack |
| 2° | `channels/matrix.md` | Canal Matrix |
| 2° | `channels/msteams.md` | Microsoft Teams |
| 2° | `channels/imessage.md` | iMessage |
| 2° | `channels/access-groups.md` | Grupos de acceso |
| 2° | `channels/broadcast-groups.md` | Grupos de broadcast |
| 2° | `channels/pairing.md` | Pairing de canales |
| 3° | `channels/bot-loop-protection.md` | Protección loops de bots |
| 3° | `channels/ambient-room-events.md` | Eventos ambientales |
| 3° | `channels/clickclack.md` | ClickClack |
| 3° | `channels/location.md` | Ubicación |
| 3° | `channels/line.md`, `irc.md`, `feishu.md`, `googlechat.md`, `mattermost.md`, `nostr.md`, `wechat.md`, `zalo.md`, `twitch.md`, `tlon.md`, `qqbot.md`, `synology-chat.md`, `nextcloud-talk.md`, `yuanbao.md`, `zalouser.md` | Canales adicionales |
| 3° | `channels/matrix-migration.md`, `matrix-presentation.md`, `matrix-push-rules.md` | Matrix detalle |
| 3° | `channels/imessage-from-bluebubbles.md` | iMessage via BlueBubbles |
| 3° | `channels/troubleshooting.md` | Resolución de problemas |

**Pasos**:
1. [ ] Leer `index.md`, `channel-routing.md`, `groups.md`, `group-messages.md`
2. [ ] Leer `telegram.md`, `whatsapp.md` (canales principales)
3. [ ] Leer `discord.md`, `signal.md`, `slack.md`, `matrix.md`, `msteams.md`, `imessage.md`
4. [ ] Leer `access-groups.md`, `broadcast-groups.md`, `pairing.md`
5. [ ] Leer canales secundarios (resumen rápido)
6. [ ] Escribir sección "Canales de Mensajería" (~400-600 líneas con tabla comparativa)

---

## Bloque 7: Automatización (Cron, Heartbeat, Hooks, Tasks, TaskFlow, Standing Orders)

**Estado**: pendiente
**Depende de**: Bloque 1, 3 (conceptos, gateway)
**Objetivo**: Documentar todos los mecanismos de automatización con tabla comparativa y ejemplos prácticos.

**Archivos a leer**:
| Prioridad | Archivo | Propósito |
|-----------|---------|-----------|
| 1° | `automation/index.md` | Guía de decisión de automatización |
| 1° | `automation/cron-jobs.md` | Scheduled tasks (cron) |
| 1° | `automation/tasks.md` | Background tasks ledger |
| 1° | `automation/hooks.md` | Event hooks |
| 2° | `automation/taskflow.md` | Task Flow orquestación |
| 2° | `automation/standing-orders.md` | Standing orders |
| 2° | `automation/webhook.md` | Webhooks inbound |
| 2° | `automation/cron-vs-heartbeat.md` | Comparativa cron vs heartbeat |
| 2° | `automation/poll.md` | Polling |
| 3° | `automation/auth-monitoring.md` | Monitorización de auth |
| 3° | `automation/gmail-pubsub.md` | Gmail Pub/Sub |
| 3° | `automation/clawflow.md` | ClawFlow |
| 3° | `automation/troubleshooting.md` | Troubleshooting |

**Pasos**:
1. [ ] Leer `automation/index.md` (tabla decisión completa)
2. [ ] Leer `cron-jobs.md`, `tasks.md`, `hooks.md`
3. [ ] Leer `taskflow.md`, `standing-orders.md`, `webhook.md`, `poll.md`
4. [ ] Leer archivos secundarios
5. [ ] Escribir sección "Automatización" (~300-450 líneas)

---

## Bloque 8: CLI Reference Completa

**Estado**: pendiente
**Depende de**: Bloque 3 (gateway)
**Objetivo**: Documentar todos los comandos CLI de `openclaw` ~58 command files.

**Archivos a leer**:
| Prioridad | Archivo | Propósito |
|-----------|---------|-----------|
| 1° | `cli/index.md` | Índice de todos los comandos (~396 líneas) |
| 1° | `cli/gateway.md` | Gestión del gateway |
| 1° | `cli/configure.md` | Comando configure |
| 1° | `cli/setup.md` | Comando setup |
| 1° | `cli/onboard.md` | Onboarding wizard |
| 2° | `cli/status.md` | Estado del sistema |
| 2° | `cli/logs.md` | Logs |
| 2° | `cli/config.md` | Config management |
| 2° | `cli/doctor.md` | Diagnóstico |
| 2° | `cli/agents.md` | Gestión de agentes |
| 2° | `cli/channels.md` | Gestión de canales |
| 2° | `cli/nodes.md` | Gestión de nodos |
| 2° | `cli/tasks.md` | Gestión de tareas |
| 2° | `cli/cron.md` | Gestión de cron |
| 2° | `cli/hooks.md` | Gestión de hooks |
| 2° | `cli/secrets.md` | Gestión de secrets |
| 2° | `cli/message.md` | Envío de mensajes |
| 2° | `cli/sessions.md` | Gestión de sesiones |
| 2° | `cli/security.md` | Seguridad CLI |
| 2° | `cli/models.md` | Modelos disponibles |
| 3° | `cli/acp.md`, `cli/agent.md`, `cli/approvals.md`, `cli/backup.md`, `cli/browser.md`, `cli/clawbot.md`, `cli/commitments.md`, `cli/completion.md`, `cli/crestodian.md`, `cli/daemon.md`, `cli/dashboard.md`, `cli/devices.md`, `cli/directory.md`, `cli/dns.md`, `cli/docs.md`, `cli/flows.md`, `cli/health.md`, `cli/infer.md`, `cli/mcp.md`, `cli/memory.md`, `cli/migrate.md`, `cli/node.md`, `cli/pairing.md`, `cli/path.md`, `cli/plugins.md`, `cli/policy.md`, `cli/proxy.md`, `cli/qr.md`, `cli/reset.md`, `cli/sandbox.md`, `cli/skills.md`, `cli/system.md`, `cli/tui.md`, `cli/uninstall.md`, `cli/update.md`, `cli/voicecall.md`, `cli/webhooks.md`, `cli/wiki.md` | Comandos restantes |

**Pasos**:
1. [ ] Leer `cli/index.md` (índice + overview)
2. [ ] Leer comandos core: `gateway`, `configure`, `setup`, `onboard`
3. [ ] Leer comandos de operación: `status`, `logs`, `config`, `doctor`, `agents`, `channels`, `nodes`, `tasks`, `cron`, `hooks`, `secrets`
4. [ ] Escanear comandos restantes (resumen breve de cada uno)
5. [ ] Escribir sección "CLI Reference" (~300-500 líneas con tabla de todos los comandos)

---

## Bloque 9: Sistema de Herramientas (Tools)

**Estado**: pendiente
**Depende de**: Bloque 1 (conceptos)
**Objetivo**: Documentar todas las herramientas disponibles: exec, browser, search, skills, subagentes, media, aprobaciones, etc.

**Archivos a leer**:
| Prioridad | Archivo | Propósito |
|-----------|---------|-----------|
| 1° | `tools/index.md` | Visión general de tools |
| 1° | `tools/exec.md` | Ejecución de comandos |
| 1° | `tools/browser.md` | Navegador web |
| 1° | `tools/exec-approvals.md` | Aprobaciones de exec |
| 1° | `tools/skills.md` | Sistema de skills (~535 líneas) |
| 1° | `tools/creating-skills.md` | Creación de skills |
| 2° | `tools/subagents.md` | Subagentes |
| 2° | `tools/thinking.md` | Thinking/reasoning |
| 2° | `tools/web.md` | Web search/fetch |
| 2° | `tools/web-fetch.md` | Web fetch tool |
| 2° | `tools/code-execution.md` | Ejecución de código |
| 2° | `tools/media-overview.md` | Overview de media tools |
| 2° | `tools/image-generation.md` | Generación de imágenes |
| 2° | `tools/plugin.md` | Plugins |
| 2° | `tools/slash-commands.md` | Slash commands |
| 2° | `tools/steer.md` | Steering |
| 2° | `tools/reactions.md` | Reacciones |
| 2° | `tools/tts.md` | Text-to-speech |
| 2° | `tools/llm-task.md` | LLM task tool |
| 3° | `tools/agent-send.md`, `tools/apply-patch.md`, `tools/brave-search.md`, `tools/browser-control.md`, `tools/btw.md`, `tools/capability-cookbook.md`, `tools/clawhub.md`, `tools/diffs.md`, `tools/duckduckgo-search.md`, `tools/elevated.md`, `tools/exa-search.md`, `tools/exec-approvals-advanced.md`, `tools/firecrawl.md`, `tools/gemini-search.md`, `tools/grok-search.md`, `tools/kimi-search.md`, `tools/lobster.md`, `tools/loop-detection.md`, `tools/minimax-search.md`, `tools/multi-agent-sandbox-tools.md`, `tools/music-generation.md`, `tools/ollama-search.md`, `tools/pdf.md`, `tools/perplexity-search.md`, `tools/searxng-search.md`, `tools/skills-config.md`, `tools/tavily.md`, `tools/tokenjuice.md`, `tools/tool-search.md`, `tools/trajectory.md`, `tools/video-generation.md` | Herramientas detalladas |
| 3° | `tools/acp-agents.md`, `tools/acp-agents-setup.md` | ACP agents |
| 3° | `tools/browser-login.md`, `tools/browser-control.md`, `tools/browser-linux-troubleshooting.md`, `tools/browser-wsl2-windows-remote-cdp-troubleshooting.md` | Browser detalles |

**Pasos**:
1. [ ] Leer `tools/index.md` para overview
2. [ ] Leer `exec.md`, `browser.md`, `skills.md`, `creating-skills.md`
3. [ ] Leer `subagents.md`, `thinking.md`, `web.md`, `web-fetch.md`, `code-execution.md`
4. [ ] Leer archivos de herramientas restantes (resumen)
5. [ ] Escribir sección "Sistema de Herramientas" (~400-600 líneas con tabla de todas las tools)

---

## Bloque 10: Nodos Móviles, Web UI e Instalación

**Estado**: pendiente
**Depende de**: Bloque 3 (gateway)
**Objetivo**: Documentar nodos iOS/Android (cámara, audio, talk, media), Web UI (dashboard, control-ui, webchat, TUI) y opciones de instalación/despliegue.

**Archivos a leer**:
| Prioridad | Archivo | Propósito |
|-----------|---------|-----------|
| 1° | `nodes/index.md` | Overview de nodos |
| 1° | `nodes/talk.md` | Talk/audio en nodos |
| 1° | `nodes/media-understanding.md` | Comprensión de medios |
| 1° | `nodes/images.md` | Imágenes |
| 1° | `web/index.md` | Web surfaces overview |
| 1° | `web/control-ui.md` | Control UI dashboard |
| 1° | `web/webchat.md` | WebChat |
| 1° | `install/index.md` | Guía de instalación |
| 1° | `install/docker.md` | Instalación Docker |
| 1° | `install/node.md` | Instalación Node |
| 2° | `nodes/camera.md` | Cámara en nodos |
| 2° | `nodes/audio.md` | Audio en nodos |
| 2° | `nodes/voicewake.md` | Voice wake |
| 2° | `nodes/location-command.md` | Ubicación |
| 2° | `web/dashboard.md` | Dashboard web |
| 2° | `web/tui.md` | Terminal UI |
| 2° | `install/installer.md` | Instalador |
| 2° | `install/updating.md` | Actualización |
| 2° | `install/uninstall.md` | Desinstalación |
| 2° | `install/raspberry-pi.md` | Raspberry Pi |
| 2° | `install/ansible.md` | Ansible deploy |
| 2° | `install/kubernetes.md` | K8s deploy |
| 2° | `install/clawdock.md` | Clawdock |
| 3° | `nodes/troubleshooting.md` | Troubleshooting nodos |
| 3° | `install/azure.md`, `digitalocean.md`, `fly.md`, `gcp.md`, `hetzner.md`, `hostinger.md`, `oracle.md`, `docker-vm-runtime.md`, `bun.md`, `nix.md`, `podman.md`, `macos-vm.md`, `exe-dev.md`, `development-channels.md`, `migrating.md`, `migrating-claude.md`, `migrating-hermes.md` | Opciones de despliegue |
| 3° | `start/getting-started.md`, `start/quickstart.md`, `start/setup.md`, `start/onboarding.md`, `start/bootstrapping.md`, `start/wizard.md`, `start/lore.md`, `start/showcase.md` | Guías de inicio |

**Pasos**:
1. [ ] Leer `nodes/index.md`, `talk.md`, `media-understanding.md`, `images.md`
2. [ ] Leer `web/index.md`, `control-ui.md`, `webchat.md`
3. [ ] Leer `install/index.md`, `docker.md`, `node.md`, `installer.md`, `updating.md`
4. [ ] Leer archivos restantes de nodos, web e instalación
5. [ ] Escribir sección "Nodos, Web UI e Instalación" (~300-500 líneas)

---

## Bloque 11 (Bonus): Topics Avanzados — Plugins, Providers, Seguridad, Referencia

**Estado**: pendiente
**Depende de**: Bloques anteriores
**Objetivo**: Documentar plugins (~165 archivos), providers (~58), seguridad (~5), y docs de referencia (~32). Incluir guías de seguridad (threat model, incident response), plugin SDK, y providers de modelos.

**Archivos a leer** (selectivo — los archivos más importantes):
| Prioridad | Archivo | Propósito |
|-----------|---------|-----------|
| 1° | `plugins/index.md` | Visión general de plugins |
| 1° | `plugins/manifest.md` | Plugin manifest |
| 1° | `plugins/building-plugins.md` | Creación de plugins |
| 1° | `plugins/manage-plugins.md` | Gestión de plugins |
| 1° | `plugins/sdk-overview.md` | SDK overview |
| 1° | `plugins/hooks.md` | Plugin hooks |
| 1° | `providers/index.md` | Visión general providers |
| 1° | `providers/models.md` | Modelos disponibles |
| 2° | `plugins/sdk-channel-plugins.md` | SDK canales |
| 2° | `plugins/sdk-provider-plugins.md` | SDK providers |
| 2° | `plugins/plugin-inventory.md` | Inventario de plugins |
| 2° | `security/THREAT-MODEL-ATLAS.md` | Threat model |
| 2° | `security/incident-response.md` | Respuesta a incidentes |
| 2° | `security/formal-verification.md` | Verificación formal |
| 2° | `security/network-proxy.md` | Proxy de red |
| 2° | `security/CONTRIBUTING-THREAT-MODEL.md` | Contribuir al threat model |
| 2° | `reference/prompt-caching.md` | Prompt caching |
| 2° | `reference/rpc.md` | RPC reference |
| 2° | `reference/session-management-compaction.md` | Compacción de sesiones |
| 2° | `reference/token-use.md` | Uso de tokens |
| 2° | `reference/transcript-hygiene.md` | Higiene de transcripciones |
| 2° | `reference/code-mode.md` | Code mode |
| 2° | `reference/rich-output-protocol.md` | Rich output protocol |
| 2° | `reference/device-models.md` | Device models |
| 3° | `plugins/*` restantes (skimming) | Archivos restantes de plugins |
| 3° | `reference/templates/*.md` | Templates (AGENTS, SOUL, USER, etc.) |
| 3° | `start/hubs.md`, `openclaw.md`, `bootstrapping.md`, `docs-directory.md`, `wizard-cli-automation.md`, `wizard-cli-reference.md` | Guías de inicio adicionales |

**Pasos**:
1. [ ] Leer overview de plugins, SDK overview, hooks
2. [ ] Leer overview de providers y modelos
3. [ ] Leer threat model y seguridad
4. [ ] Leer docs de referencia clave (prompt-caching, rpc, tokens, code-mode)
5. [ ] Escribir sección "Plugins, Providers, Seguridad y Referencia" (~300-500 líneas)

---

## Resumen de Bloques

| Bloque | Título | Archivos a leer | Prioridad | Dependencias |
|--------|--------|-----------------|-----------|--------------|
| 1 | Fundamentos Arquitectónicos | ~14 (concepts/) | 🔴 Alta | — |
| 2 | Sesiones, Streaming y Colas | ~12 (concepts/) | 🔴 Alta | Bloque 1 |
| 3 | Gateway: Config y Operación | ~14 (gateway/) | 🔴 Alta | Bloque 1 |
| 4 | Gateway: Protocolos, APIs y Seguridad | ~18 (gateway/) | 🔴 Alta | Bloque 3 |
| 5 | Gateway: Red, Remoto y Heartbeat | ~12 (gateway/) | 🟡 Media | Bloque 3 |
| 6 | Canales de Mensajería | ~39 (channels/) | 🟡 Media | Bloques 1, 3 |
| 7 | Automatización | ~13 (automation/) | 🟡 Media | Bloques 1, 3 |
| 8 | CLI Reference | ~58 (cli/) | 🔴 Alta | Bloque 3 |
| 9 | Sistema de Herramientas | ~55 (tools/) | 🟡 Media | Bloque 1 |
| 10 | Nodos, Web UI e Instalación | ~45 (nodes/, web/, install/, start/) | 🟡 Media | Bloque 3 |
| 11 | Plugins, Providers, Seguridad y Referencia | ~270 (selectivo ~30) | 🟢 Baja | Todos anteriores |

**Nota**: Los bloques se pueden ejecutar en paralelo siempre que se respeten las dependencias. Bloques sin dependencias entre sí (ej: 8 y 9, 6 y 7) pueden ejecutarse concurrentemente.

## Estructura del Documento Final

```
# OpenClaw Reference

## Tabla de Contenidos

## 1. Fundamentos
   1.1 ¿Qué es OpenClaw?
   1.2 Arquitectura
   1.3 Workspace del Agente
   1.4 Archivos Bootstrap (AGENTS.md, SOUL.md, etc.)
   1.5 Capacidades Principales

## 2. Sesiones y Mensajes
   2.1 Ciclo de Vida de Sesiones
   2.2 Estructura de Mensajes
   2.3 Streaming y Chunking
   2.4 Colas y Steering
   2.5 Compromisos (Commitments)

## 3. Gateway: Configuración y Operación
   3.1 Runbook del Gateway
   3.2 Configuración (Referencia Completa)
   3.3 Autenticación
   3.4 Supervisión (systemd, launchd, Windows)
   3.5 Health Checks y Diagnóstico

## 4. Gateway: Protocolos, APIs y Seguridad
   4.1 Protocolo WebSocket
   4.2 APIs HTTP Compatibles con OpenAI
   4.3 Tools Invoke HTTP API
   4.4 Secrets Management
   4.5 Logging
   4.6 Sandboxing y Tool Policy
   4.7 Seguridad del Gateway

## 5. Gateway: Red, Remoto y Heartbeat
   5.1 Acceso Remoto (SSH, Tailscale)
   5.2 Múltiples Gateways
   5.3 Heartbeat System
   5.4 Modelos Locales
   5.5 Network Model

## 6. Canales de Mensajería
   6.1 Visión General (tabla comparativa)
   6.2 Enrutamiento y Grupos
   6.3 Telegram
   6.4 WhatsApp
   6.5 Discord
   6.6 Signal / Slack / Matrix / Teams / iMessage
   6.7 Canales Adicionales
   6.8 Seguridad de Canales

## 7. Automatización
   7.1 Guía de Decisión (tabla)
   7.2 Scheduled Tasks (Cron)
   7.3 Heartbeat vs Cron
   7.4 Background Tasks
   7.5 Task Flow
   7.6 Hooks
   7.7 Standing Orders
   7.8 Webhooks

## 8. CLI Reference
   8.1 Comandos Core (setup, configure, onboard, gateway)
   8.2 Comandos de Operación (status, logs, config, doctor)
   8.3 Gestión (agents, channels, nodes, sessions, tasks)
   8.4 Utilidades (message, memory, secrets, backup)
   8.5 Tabla Completa de Comandos

## 9. Sistema de Herramientas
   9.1 Visión General
   9.2 Exec / Browser / Web Search
   9.3 Skills y Creación de Skills
   9.4 Subagentes
   9.5 Media Tools (imagen, audio, video)
   9.6 Thinking y Steering
   9.7 Aprobaciones y Seguridad
   9.8 Tabla de Todas las Tools

## 10. Nodos, Web UI e Instalación
    10.1 Nodos Móviles (iOS/Android)
    10.2 Talk, Cámara, Audio, Voice Wake
    10.3 Control UI Dashboard
    10.4 WebChat y TUI
    10.5 Instalación (npm, docker, platform-specific)
    10.6 Actualización y Desinstalación

## 11. Plugins, Providers y Seguridad
    11.1 Sistema de Plugins
    11.2 Plugin SDK
    11.3 Providers de Modelos (tabla)
    11.4 Threat Model y Seguridad
    11.5 Referencias Adicionales
```
