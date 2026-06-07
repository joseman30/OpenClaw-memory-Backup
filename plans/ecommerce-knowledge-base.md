# Plan: Base de Conocimiento de Herramientas Ecommerce

**Creado**: 2026-05-22
**Objetivo**: Construir una base de conocimiento documental de las 22 herramientas de ecommerce que Manuel usa, integrada con OpenClaw, accesible desde Telegram, y mantenible en el tiempo.

**Modelo para planificación**: deepseek/deepseek-v4-pro
**Modelo para ejecución**: deepseek/deepseek-v4-flash (1M contexto)

---

## ⚡ Decisión Arquitectónica Clave: RAG vs Context7 vs Archivos Markdown

### Análisis comparativo

| Enfoque | Pros | Contras | Veredicto |
|---------|------|---------|-----------|
| **RAG completo** (Chroma/Qdrant + embeddings) | Búsqueda semántica precisa; escala a miles de docs | Infra adicional (vector DB); mantenimiento embeddings; overkill para 22 herramientas | ❌ No recomendado |
| **Context7** (API externa) | Contexto vivo y actualizado automáticamente | Dependencia externa; no hay API key configurada; costo adicional; no cubre herramientas nicho (Kaching, ParcelWill) | ⏸️ Evaluar después |
| **Brave Search + web_fetch** (ya configurado) | Ya funciona; 0 infra; datos vivos directamente de la fuente | Resultados no estructurados; depende de calidad de búsqueda; no hay documentación offline | ✅ Complemento ideal |
| **Archivos Markdown estructurados** | Simple; versionable (git); legible por humanos/LLMs; carga directa a contexto 1M; 0 infra | Requiere mantenimiento manual; no escala a 1000+ documentos | ✅ **Elegido como base** |

### Recomendación final

**No construyas RAG.** No vale la pena por las siguientes razones concretas:

1. **DeepSeek V4 Flash tiene 1M de contexto.** 22 herramientas bien documentadas en markdown ocupan ~300-500KB (~100-150K tokens). Cabe todo holgadamente.
2. **Brave Search ya está configurado** en OpenClaw. Para docs que cambian (APIs, endpoints nuevos), una búsqueda + fetch es más precisa que un RAG con docs desactualizados.
3. **RAG añade complejidad operativa:** Vector DB corriendo, pipeline de embeddings, chunking, retrieval. Para un catálogo de 22 herramientas, el ROI es negativo.
4. **Context7 queda como opción futura** si la base crece a 50+ herramientas o si Manuel quiere integraciones en vivo desde Telegram. Por ahora no está configurado y Brave Search ya cumple.

## Restricciones del entorno

- **VM Proxmox con espacio limitado** → todo debe ser liviano, API-first, nada de software pesado local
- **Portable** → todo el conocimiento es Markdown + Git. Se mueve a otro servidor con solo clonar el repo
- **Obsidian como frontend** → Manuel abre `knowledge/` como vault de Obsidian, explora, linkea, hace graph view
- **OneDrive como backup** → el repo git se sincroniza vía remote que esté dentro de OneDrive, o mediante un cron que haga push a un bare repo en OneDrive
- **Sin RDBMS, sin vector DB, sin nada instalado** — solo archivos, git, APIs externas

### Arquitectura final

```
workspace/
├── knowledge/                    ← TAMBIÉN ES UN VAULT DE OBSIDIAN + REPO GIT
│   ├── .git/                     ← historial completo, portable
│   ├── .gitignore                ← ignora .obsidian/ (config local)
│   ├── .obsidian/                ← config local de Manuel (no en git)
│   ├── INDEX.md                  ← Índice maestro linkeable (Obsidian graph view)
│   ├── shopify/                  ← Carpeta por herramienta
│   │   ├── README.md             ← Visión general, casos de uso, autenticación
│   │   ├── rest-api.md           ← Endpoints REST clave
│   │   ├── graphql.md            ← Queries/mutations GraphQL clave
│   │   ├── webhooks.md           ← Eventos webhook relevantes
│   │   └── kaching.md            ← Kaching Subscriptions (shopify app)
│   ├── google-workspace/
│   │   ├── README.md
│   │   └── gmail-api.md
│   ├── chatwoot/
│   │   └── README.md
│   ├── automation/
│   │   ├── activepieces.md
│   │   ├── n8n.md
│   │   ├── baserow.md
│   │   └── docker-portainer.md
│   ├── analytics/
│   │   ├── looker-studio.md
│   │   ├── triple-whale.md
│   │   └── facebook-ads.md
│   ├── scraping/
│   │   ├── apify.md
│   │   └── tiktok.md
│   ├── ai-video/
│   │   ├── fal-ai.md
│   │   └── kie-ai.md
│   ├── infrastructure/
│   │   ├── proxmox.md
│   │   ├── cloudflare.md
│   │   └── gcp.md
│   └── llm-tools/
│       ├── context7.md
│       └── openrouter.md
├── MEMORY.md                     ← Referencia a la KB en memorias de largo plazo
└── AGENTS.md                     ← Skills de acceso a la KB
```

### Flujo de sincronización

```
OpenClaw VM (Proxmox)           Tu máquina local
┌───────────────────┐           ┌──────────────────┐
│  workspace/       │           │  OneDrive/       │
│  └── knowledge/   │  git push │  └── knowledge/  │
│      (repo git)   │ ────────→ │      (bare/clone)│
│                   │           │      ↑ abre como │
│  Cron o manual:   │           └──────│ Obsidian   │
│  git push origin  │                  └── .obsidian/
└───────────────────┘
```

**Setup de sincronización:**
1. En la VM: `knowledge/` es un repo git
2. En tu máquina: clonas el repo dentro de OneDrive → se sincroniza solo
3. Abres `OneDrive/knowledge/` como vault de Obsidian
4. Yo hago `git add + commit + push` cada vez que documento algo nuevo
5. Tú haces `git pull` (o automático) para tener lo último
6. Tú también puedes añadir notas desde Obsidian y hacer `git push` para que yo las vea

**Ventajas:**
- 0 infraestructura extra en la VM
- OneDrive no tiene que estar montado en la VM
- Todo el conocimiento vive en ambos lados
- Si migras a otro servidor: `git clone` y listo

---

## Bloques

### Bloque 1: Preparación de infraestructura y estructura
**Estado**: ✅ completado
**Depende de**: —
**Descripción**: Crear la estructura de directorios, inicializar el repo git, configurar plantilla y sincronización. Todo liviano, 0 servicios extra.

**Pasos**:
1. [ ] Crear `knowledge/` con todas las subcarpetas según la arquitectura
2. [ ] Inicializar `knowledge/` como repo git: `git init`, `.gitignore` con `.obsidian/`
3. [ ] Crear `knowledge/INDEX.md` — índice maestro linkeable desde Obsidian
4. [ ] Crear `knowledge/TEMPLATE.md` — plantilla estándar para cada herramienta
5. [ ] Agregar entrada en `MEMORY.md` que registre la existencia de la KB con ruta exacta
6. [ ] Configurar git remote para que Manuel pueda clonar y sync con OneDrive
7. [ ] Crear `scripts/sync-knowledge.sh` — script pull + push automático (opcional, para cron)

---

### Bloque 2: Herramientas críticas de ecommerce (Prioridad Alta)
**Estado**: ✅ completado
**Depende de**: Bloque 1
**Descripción**: Documentar las herramientas que Manuel usa directamente en su operación de ecommerce. Estas son las que más se beneficiarán de tener documentación offline estructurada.

**Pasos**:
1. [ ] **Shopify** — Documentar en `knowledge/shopify/README.md`:
     - Autenticación (API key / OAuth / token privado)
     - Endpoints REST esenciales: Productos, Órdenes, Clientes, Inventario, Colecciones
     - GraphQL: Storefront API vs Admin API, queries comunes
     - Webhooks: eventos clave (orders/create, products/update, etc.), formato payload
     - Límites de rate limiting y mejores prácticas
     - ShopifyQL para reportes
     - SDKs disponibles (REST, GraphQL)
2. [ ] **Shopify → Kaching Subscriptions** en `knowledge/shopify/kaching.md`:
     - Qué es Kaching y cómo se integra con Shopify
     - Si tiene API pública documentada (investigar)
     - Endpoints relevantes si existen
     - Webhooks de suscripciones
     - Nota: si no tiene API pública, documentar cómo se configura desde el panel de Shopify
3. [ ] **Shopify → ParcelWill** en `knowledge/shopify/parcelwill.md`:
     - Integración con Shopify para tracking
     - APIs de tracking disponibles (ParcelWill API pública o solo app)
     - Webhooks de actualización de envíos
     - Endpoints para consultar tracking
4. [ ] **Gmail / Google Workspace** en `knowledge/google-workspace/gmail-api.md`:
     - Autenticación OAuth 2.0
     - Gmail API: leer correos, filtrar, enviar, gestionar labels
     - Webhooks push (pub/sub) para notificaciones de correo nuevo
     - Integración con OpenClaw para leer correos
     - Scopes necesarios
5. [ ] **Chatwoot** en `knowledge/chatwoot/README.md`:
     - API REST: conversaciones, mensajes, contactos, agentes
     - Webhooks entrantes y salientes
     - Inboxes: configuración de canales
     - Automatizaciones internas
     - Caso de uso: notificar a Manuel cuando un cliente escribe

---

### Bloque 3: Automatización e integraciones (Prioridad Alta)
**Estado**: ✅ completado
**Depende de**: Bloque 1
**Descripción**: Documentar las herramientas de automatización y workflow, ya que OpenClaw necesitará interactuar con ellas para orquestar procesos.

**Pasos**:
1. [ ] **Activepieces** en `knowledge/automation/activepieces.md`:
     - API REST: flujos, ejecuciones, triggers
     - Piezas disponibles para ecommerce (Shopify, Gmail, etc.)
     - Webhooks para triggers externos
     - Autenticación y API keys
2. [ ] **n8n** en `knowledge/automation/n8n.md`:
     - API REST: workflows, ejecuciones, credenciales
     - Nodos clave: HTTP Request, Webhook, Funciones Code
     - Autenticación (API key, OAuth)
     - Comparativa con Activepieces: cuándo usar cuál
3. [ ] **Docker + Portainer** en `knowledge/automation/docker-portainer.md`:
     - Comandos Docker esenciales para el stack (Activepieces, n8n, etc.)
     - Portainer API: stacks, contenedores, logs
     - Docker Compose del stack de herramientas
4. [ ] **Baserow** en `knowledge/automation/baserow.md`:
     - API REST: bases, tablas, filas, vistas
     - Webhooks por cambios en tablas
     - Autenticación y tokens
     - Esquemas de datos típicos para ecommerce
     - Integración con n8n/Activepieces para sincronización

---

### Bloque 4: Analítica y publicidad (Prioridad Media-Alta)
**Estado**: ✅ completado
**Depende de**: Bloque 1
**Descripción**: Documentar las herramientas de analytics y ads para reportes y dashboards.

**Pasos**:
1. [ ] **Looker Studio** en `knowledge/analytics/looker-studio.md`:
     - API (si existe pública)
     - Cómo conecta con fuentes de datos
     - Alternativa: generar reportes sin dashboard web
     - Posible reemplazo con scripts Python que generen reportes por Telegram
2. [ ] **Triple Whale** en `knowledge/analytics/triple-whale.md`:
     - API pública o privada (investigar)
     - Métricas clave: ROAS, CAC, LTV, atribución
     - Integración con Shopify y Facebook Ads
     - Webhooks o endpoints para extraer datos
3. [ ] **Facebook Ads** en `knowledge/analytics/facebook-ads.md`:
     - Graph API: campañas, adsets, anuncios, insights
     - Autenticación: long-lived tokens, Facebook Login
     - Endpoints clave para reportes de rendimiento
     - Webhooks de cambios de estado

---

### Bloque 5: Scraping, búsqueda y contenido (Prioridad Media)
**Estado**: ✅ completado
**Depende de**: Bloque 1
**Descripción**: Documentar herramientas de extracción de datos y contenido de redes.

**Pasos**:
1. [ ] **Apify** en `knowledge/scraping/apify.md`:
     - API REST: actores, ejecuciones, datasets, schedules
     - Actores relevantes para ecommerce: Shopify scraper, Google Shopping, TikTok, etc.
     - Webhooks de finalización de ejecuciones
     - Integración con n8n/Activepieces
2. [ ] **TikTok** en `knowledge/scraping/tiktok.md`:
     - TikTok API (Research API, Business API)
     - Búsqueda de videos, perfiles, hashtags
     - Limitaciones de la API
     - Alternativas: scraping via Apify
3. [ ] **fal.ai** en `knowledge/ai-video/fal-ai.md`:
     - API REST: generación de video, modelos disponibles
     - Casos de uso: crear videos de productos automáticamente
     - Autenticación y rate limits
4. [ ] **kie.ai** en `knowledge/ai-video/kie-ai.md`:
     - API disponible (investigar: puede tener API similar a fal.ai)
     - Capacidades de generación de video
     - Comparativa con fal.ai

---

### Bloque 6: Infraestructura y red (Prioridad Media)
**Estado**: ✅ completado
**Depende de**: Bloque 1
**Descripción**: Documentar la infraestructura que soporta todo el stack.

**Pasos**:
1. [ ] **Proxmox** en `knowledge/infrastructure/proxmox.md`:
     - API REST: VMs, contenedores, snapshots, backups
     - Automatización con scripts
     - Monitorización desde Telegram
     - Nota para Manuel: si no expone API, solo documentar comandos útiles
2. [ ] **Cloudflare** en `knowledge/infrastructure/cloudflare.md`:
     - API: DNS, Workers, Durable Objects, Tunnels
     - Cloudflare Workers: despliegue de funciones serverless
     - Tunnels: exponer servicios locales sin puertos abiertos
     - Zero Trust / Access para autenticación
3. [ ] **GCP** en `knowledge/infrastructure/gcp.md`:
     - Servicios relevantes: Cloud Run, Cloud Functions, Cloud Storage, Secret Manager
     - gcloud CLI esencial
     - Integración con Docker/Cloudflare Workers

---

### Bloque 7: Herramientas LLM y orquestación (Prioridad Media-Baja)
**Estado**: ✅ completado
**Depende de**: Bloque 1
**Descripción**: Documentar herramientas complementarias para el stack LLM de OpenClaw.

**Pasos**:
1. [ ] **OpenRouter** en `knowledge/llm-tools/openrouter.md`:
     - API: ruteo de modelos, costos, rate limits
     - Modelos disponibles recomendados para ecommerce
     - Comparativa de costos DeepSeek vs OpenRouter
2. [ ] **Context7** en `knowledge/llm-tools/context7.md`:
     - API: cómo obtener contexto vivo para LLMs
     - Cuándo usarlo: documentación de APIs en tiempo real
     - Comparativa: Brave Search (ya disponible) vs Context7 (suscripción externa)
     - **Decisión**: documentar opción pero recomendar no activar por ahora — Brave Search cubre el caso

---

### Bloque 8: Git, Obsidian y sincronización con OneDrive
**Estado**: ✅ completado
**Depende de**: Bloque 1
**Descripción**: Configurar el repo git y la sincronización para que Manuel pueda ver y editar la KB desde Obsidian en su máquina local, con OneDrive como backup.

**Pasos**:
1. [ ] Configurar .gitignore: ignorar `.obsidian/`, `node_modules/` si hay, archivos temporales
2. [ ] Hacer `git init` en `knowledge/`, primer commit con INDEX.md y TEMPLATE.md
3. [ ] Configurar git remote donde Manuel hará push (GitHub, GitLab, o bare repo local que apunte a OneDrive)
4. [ ] Crear `scripts/sync-knowledge.sh`: `git add -A && git commit -m "auto-sync $(date)" && git push origin main 2>&1 || echo "waiting for remote"`
5. [ ] (Opcional) Configurar cron para sync automático cada N horas
6. [ ] Documentar para Manuel: cómo clonar, abrir en Obsidian, hacer pull/push

### Bloque 9: Integración con OpenClaw
**Estado**: ✅ completado
**Depende de**: Bloques 2-7
**Descripción**: Hacer que OpenClaw pueda usar la base de conocimiento de forma efectiva.

**Pasos**:
1. [ ] Configurar `bootstrap-extra-files` en OpenClaw para que la KB se cargue automáticamente al inicio de cada sesión:
     - Editar `~/.openclaw/openclaw.json` → agregar `knowledge/INDEX.md` como bootstrap file
     - Esto asegura que el agente principal siempre tenga el índice de herramientas disponible
2. [ ] Crear skill personalizada `ecommerce-tools` (opcional):
     - Si se crea, estructura: `~/.openclaw/plugin-skills/ecommerce-tools/SKILL.md`
     - Que describa cómo leer archivos de la KB según consultas del usuario
     - Pero evaluar si es necesario (con 1M contexto, puede leer archivos directamente)
3. [ ] Agregar referencias en `AGENTS.md`:
     - Nota sobre la base de conocimiento y cómo acceder a ella
     - Comando sugerido: `lee de knowledge/<tool>/README.md` para consultar una herramienta
4. [ ] Configurar `TOOLS.md` con las herramientas que tienen APIs activas y credenciales:
     - API keys de Shopify, Gmail, Chatwoot, etc.
     - URLs de instancias locales (n8n, Activepieces, Baserow)
     - Servir como "cheat sheet" de conexiones activas

---

### Bloque 10: Mantenimiento y refresco
**Estado**: ✅ completado
**Depende de**: Bloques 2-9
**Descripción**: Estrategia para mantener la KB actualizada sin que se vuelva obsoleta.

**Pasos**:
1. [ ] Definir calendario de revisión:
     - **Críticas** (Shopify, Gmail, Chatwoot): revisar cada 3 meses o cuando cambien APIs
     - **Media** (Activepieces, n8n, Facebook Ads): revisar cada 6 meses
     - **Baja** (Infra, video AI): revisar 1 vez al año
     - 🚨 **Evento disparador**: si Brave Search encuentra documentación nueva, actualizar automáticamente
2. [ ] Estrategia de actualización:
     - Script `scripts/refresh-knowledge.sh` que:
       1. Busca cambios recientes en documentación pública de cada herramienta
       2. Compara con la KB actual
       3. Reporta diferencias encontradas
     - Ejecución manual o mediante heartbeat
3. [ ] Versionamiento con git:
     - Los cambios en la KB se commitan y pushean al workspace
     - Historial de cambios accesible para saber qué se actualizó y cuándo
4. [ ] Estrategia de expansión:
     - Si la KB supera los 500K tokens comprimidos (actualmente improbable), evaluar:
       a) Compresión de archivos menos usados
       b) Context7 como complemento para datos en vivo
       c) RAG solo si llega a 50+ herramientas y 2M+ tokens

---

### Bloque 11: (Opcional) Skill ecommerce-tools para OpenClaw
**Estado**: 🔳 Pendiente (evaluar si es necesaria)
**Descripción**: Crear una skill de OpenClaw que encapsule el acceso a la KB y permita consultas rápidas sin cargar todo en contexto.

**Pasos**:
1. [ ] Evaluar si la skill es necesaria vs cargar INDEX.md en bootstrap
2. [ ] Si se crea, diseñar comandos:
     - `ecommerce:list` — lista todas las herramientas disponibles
     - `ecommerce:info <tool>` — resumen de una herramienta
     - `ecommerce:api <tool> <endpoint>` — detalle de un endpoint específico
     - `ecommerce:search <query>` — buscar en toda la KB
3. [ ] Implementar SKILL.md con acceso a archivos locales
4. [ ] Probar que funciona desde Telegram

---

## Notas

### Decisiones técnicas importantes

- **Formato de almacenamiento**: Markdown puro + enlaces relativos [[wiki-style]] para Obsidian. Markdown es legible por humanos, versionable con git, carga limpia al contexto del LLM, y Obsidian lo renderiza nativamente.
- **Cada archivo debe ser autocontenido**: Un README.md de una herramienta debe poder entenderse sin leer otros archivos. Las referencias cruzadas son enlaces relativos.
- **Obsidian-friendly**: usar `[[enlaces]]` entre herramientas donde tenga sentido, para que el graph view de Obsidian muestre las conexiones entre APIs, webhooks, y herramientas.
- **Git como columna vertebral**: cada cambio queda en historial. Si algo se rompe, `git revert`. Si migras de servidor, `git clone`.
- **OneDrive es el canal de distribución**: no montamos OneDrive en la VM. Usamos git remote. Tú clonas el repo dentro de tu OneDrive local.
- **Nada de software pesado en la VM**: no Chroma, no Qdrant, no PostgreSQL, no Elasticsearch. Solo Node.js (OpenClaw), git, y archivos.
- **API-first**: si una herramienta no tiene API (Kaching, ParcelWill), se documenta lo que se puede hacer desde el panel y se marca como "sin API pública". No se instalan scrapers locales.
- **Portabilidad total**: todo el conocimiento viaja como archivos markdown. Si mañana te mudas a un servidor con más recursos, `git clone` + apuntar OpenClaw al nuevo workspace y listo.

### Plantilla estándar (`knowledge/TEMPLATE.md`):
  ```markdown
  # <Herramienta>

  **Categoría**: <ecommerce|automation|analytics|scraping|infra|llm>
  **API Pública**: Sí/No/Parcial
  **Autenticación**: <API Key|OAuth|Token>
  **Prioridad**: <Alta|Media|Baja>

  ## Descripción
  <2-3 párrafos>

  ## Casos de uso para Manuel
  - <caso concreto>

  ## Autenticación
  <cómo obtener y usar credenciales>

  ## Endpoints / API clave
  | Recurso | Método | Endpoint | Propósito |
  |---------|--------|----------|-----------|
  | ... | ... | ... | ... |

  ## Webhooks (si aplica)
  - <evento>: <payload>

  ## Integraciones con otras herramientas
  - <herramienta>: <cómo se conecta>

  ## Limitaciones / Rate limits
  - <límites conocidos>

  ## Referencias
  - <enlaces a documentación oficial>
  ```

### Sobre Context7

Context7 (https://context7.com) está diseñada para dar contexto en vivo a LLMs sobre herramientas/APIs. Podría ser útil para consultas sobre APIs que cambian frecuentemente. Sin embargo:

1. **No está configurado en OpenClaw** — habría que agregarlo como provider de search/fetch
2. **Brave Search ya está configurado** y cumple el mismo propósito con 0 costo adicional
3. **DeepSeek 1M contexto** ya puede cargar toda la documentación offline
4. **Decisión**: No implementar Context7 ahora. Documentarlo en la KB para referencia futura. Si Manuel empieza a necesitar información muy fresca de APIs que no está en Brave Search, reevaluar.

### Sobre RAG

**NO implementar RAG.** Razones:
- Overkill para 22 herramientas
- 1M contexto de DeepSeek ya cubre toda la KB
- Brave Search cubre datos vivos
- RAG añade: vector DB, pipeline embeddings, chunking, retrieval, mantenimiento
- Si en futuro la KB crece a 50+ herramientas y 1M+ tokens, reevaluar

### Dependencias entre bloques

- Bloque 1 (fundación) + Bloque 8 (git/Obsidian/OneDrive) se hacen primero
- Bloques 2-7 son independientes entre sí → pueden ejecutarse en paralelo
- Bloque 9 (integración OpenClaw) depende de 2-7 → no empezar hasta tener contenido
- Bloque 10 (mantenimiento) depende de 1-9 → cierre
- Bloque 11 es opcional → evaluar después

### Esfuerzo estimado

| Bloque | Archivos | Esfuerzo |
|--------|----------|----------|
| 1 (estructura) | ~5 archivos | 30 min |
| 2 (ecommerce crítico) | ~6 archivos | 3-4 horas |
| 3 (automatización) | ~4 archivos | 2 horas |
| 4 (analítica) | ~3 archivos | 2 horas |
| 5 (scraping) | ~4 archivos | 1.5 horas |
| 6 (infra) | ~3 archivos | 1.5 horas |
| 7 (LLM) | ~2 archivos | 30 min |
| 8 (git + Obsidian + OneDrive) | ~3 archivos | 30 min |
| 9 (integración OpenClaw) | ~2 archivos | 1 hora |
| 10 (mantenimiento) | 1 script | 30 min |
| 11 (skill opcional) | ~1 archivo | 30 min |
| **Total** | **~34 archivos** | **~13-15 horas** |

### Recomendación de orden de ejecución

1. **Bloque 1 + 8** (fundación + git/Obsidian/OneDrive) — se hace primero para que Manuel pueda ver el progreso desde el día 1
2. **Bloques 2 + 3** (máximo valor para el negocio: ecommerce + automatización)
3. **Bloque 4** (analítica — segundo tier)
4. **Bloques 5 + 6 + 7** (tercer tier, pueden ir en paralelo)
5. **Bloque 9** (integración OpenClaw) — una vez que haya contenido sólido
6. **Bloque 10** (mantenimiento) — después de tener la KB operativa
7. **Bloque 11** (skill opcional) — evaluar si hace falta
