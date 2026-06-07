# GitHub Workflow & Security — Prácticas para proyectos OpenClaw

> Versión: 1.0 — 2026-05-23
> Propósito: Definir cómo OpenClaw y Manuel colaboran en proyectos vía GitHub
> Aplica a: knowledge base, scripts, configs, y cualquier proyecto futuro

---

## 📋 Tabla de Contenidos

1. [Roles y contributors](#1-roles-y-contributors)
2. [Seguridad](#2-seguridad)
3. [Flujo de trabajo](#3-flujo-de-trabajo)
4. [Convenciones de commits](#4-convenciones-de-commits)
5. [Manejo de conflictos](#5-manejo-de-conflictos)
6. [Sync automático](#6-sync-automático)
7. [Checklist por proyecto](#7-checklist-por-proyecto)

---

## 1. Roles y contributors

| Rol | Quién | Push directo | Rama principal |
|---|---|---|---|
| **Propietario** | Manuel | ✅ Sí | `main` |
| **Agente** | OpenClaw | ✅ Sí (solo `main`) | `main` |
| **Humano** | Manuel (local) | ✅ Sí (desde OneDrive) | `main` |

**Regla fundamental:** Ambos hacemos push/pull directo a `main`. No hay ramas de feature porque somos un equipo de 2 en modo síncrono/asíncrono mixto. Cada push debe ser **atómico** (un cambio completo, no "work in progress").

---

## 2. Seguridad

### 2.1 Token de acceso

| Aspecto | Práctica |
|---|---|
| **Tipo** | Fine-grained PAT (más seguro que classic) |
| **Scope** | Solo `repo` (lectura/escritura en repos específicos) |
| **Repos** | Solo los que necesite (ej: `openclaw-dell-kb`) |
| **Expiración** | Configurar fecha de expiración |
| **Almacenaje** | Solo en `~/.openclaw/workspace/.git-credentials` (protegido) |
| **NUNCA** | En commits, scripts con push público, mensajes de chat |

**Rotación:** Cada 90 días renovar el PAT.

### 2.2 .gitignore obligatorio

Archivos que NUNCA deben estar en el repo:

```gitignore
# Configuración local del IDE
.obsidian/
.obsidian.vimrc

# Sistema
.DS_Store
Thumbs.db
*.swp
*.swo

# Credenciales
.git-credentials
.env
*.token
credentials.json

# Scripts temporales
tmp/
temp/
*.tmp

# Logs
*.log
```

### 2.3 Secretos y datos sensibles

- ❌ **No** incluir API keys, tokens, passwords en ningún archivo del repo
- ✅ Usar variables de entorno o `~/.config/<tool>/credentials.json` (fuera del repo)
- ✅ Documentar qué secrets necesita cada proyecto en `README.md` o `SETUP.md`
- ❌ **No** pegar tokens en chat de Telegram (Manuel: si necesitas darme uno, bórralo después)

### 2.4 Commit signing

Opcional para ahora. Si algún día se requiere verificación de firma, se configura GPG. Por ahora el PAT autentica al pusher.

---

## 3. Flujo de trabajo

### 3.1 Ciclo diario (Knowledge Base y proyectos activos)

```mermaid
flowchart LR
    A[Manuel edita en<br/>OneDrive/Obsidian] -->|git push| B[GitHub]
    C[OpenClaw] -->|git pull| B
    C -->|trabaja| D[nuevos archivos]
    D -->|git push| B
    B -->|git pull| A
```

### 3.2 Proyectos nuevos

1. **Plan primero** — Generar plan con `plan-execute-agent` (Pro → plan, Flash → ejecución)
2. **Crear repo** — Manuel crea el repo en GitHub (privado)
3. **Configurar remote** — OpenClaw configura git remote con PAT
4. **Definir .gitignore** — Antes del primer commit
5. **Hacer seed commit** — Estructura inicial
6. **Manuel clona en OneDrive** — Abre con Obsidian si es KB

### 3.3 Pull antes de push

Siempre: **pull → trabajar → add → commit → push**

```bash
# OpenClaw (automático)
cd /ruta/del/proyecto
git pull origin main    # traer cambios de Manuel primero
# ... trabajar ...
git add -A
git commit -m "tipo(scope): descripción"
git push origin main
```

---

## 4. Convenciones de commits

### 4.1 Formato: Conventional Commits

```
<tipo>(<scope>): <descripción>

[body opcional]
```

**Tipos:**

| Tipo | Cuándo | Ejemplo |
|---|---|---|
| `feat` | Nueva funcionalidad/doc | `feat(kaching): api key validation docs` |
| `fix` | Corrección | `fix(shopify): endpoint url typo` |
| `docs` | Solo documentación | `docs: add webhook troubleshooting` |
| `refactor` | Reorganización sin cambio funcional | `refactor(kb): merge gmail files` |
| `chore` | Mantenimiento (gitignore, config) | `chore: update gitignore for obsidian` |
| `sync` | Sincronización automática | `sync: auto-sync 2026-05-23` |

**Scopes comunes:** `shopify`, `kb`, `scripts`, `config`, `github-workflow`

### 4.2 Reglas de commits

- **Mensaje en español o inglés** (consistente dentro del proyecto)
- **Descripción en imperativo**: "add validation" no "added validation"
- **Un cambio por commit**: no mezclar "fix typo + add feature + refactor"
- **Commits automáticos de sync** usan tipo `sync` con fecha

---

## 5. Manejo de conflictos

### 5.1 Escenario típico

Manuel edita `shopify/README.md` desde OneDrive y push. OpenClaw también modificó el mismo archivo. El pull de OpenClaw detecta conflicto.

### 5.2 Resolución

**OpenClaw resuelve automáticamente:**

1. Detecta conflicto en `git pull`
2. Hace `git stash` de los cambios locales
3. Hace `git pull --rebase` para traer los cambios de Manuel limpios
4. Aplica los cambios locales encima (`git stash pop`)
5. Si hay conflicto real (misma línea editada):
   - Prioriza el cambio de Manuel (es el humano)
   - Log: "Conflicto en archivo X, priorizado cambio de Manuel"
   - Rehace el cambio local si es necesario

### 5.3 Si algo se rompe

```bash
# Último recurso: reset al estado de GitHub
git reset --hard origin/main
git clean -fd
```

(Siempre hay respaldo local de los últimos 30 días en el historial de sesiones)

---

## 6. Sync automático

### 6.1 Cron de sync (knowledge base)

```yaml
Cada 1 hora:
  - cd /ruta/knowledge
  - git pull origin main
  - Si hay cambios locales:
    - git add -A
    - git commit -m "sync: auto-sync YYYY-MM-DD HH:mm"
    - git push origin main
```

Esto asegura que los cambios de Manuel desde OneDrive lleguen al servidor en ≤1 hora.

### 6.2 Reglas del sync automático

- ❌ **No notificar** a Manuel por cada sync (es ruido)
- ✅ **Loggear** en `logs/sync-knowledge.log`
- ✅ **Ignorar** si el repo está en medio de un rebase/merge
- ✅ **Max 1 intento** por ciclo — si falla, espera al próximo

---

## 7. Checklist por proyecto

### 🆕 Proyecto nuevo

- [ ] ¿Repo creado en GitHub? (privado)
- [ ] ¿.gitignore configurado?
- [ ] ¿README.md con propósito, secrets necesarios, setup?
- [ ] ¿Token de OpenClaw configurado como remote?
- [ ] ¿Manuel tiene el repo clonado en OneDrive?
- [ ] ¿Plan generado con `plan-execute-agent`?
- [ ] ¿Sync automático configurado si aplica?

### 📝 Commit

- [ ] ¿Pull hecho primero?
- [ ] ¿Sin archivos de config local/credenciales?
- [ ] ¿Mensaje sigue Conventional Commits?
- [ ] ¿Un solo cambio por commit?
- [ ] ¿Push exitoso?

### 🔄 Sync automático

- [ ] ¿Cron activo en OpenClaw?
- [ ] ¿Delivery mode = none (silencioso)?
- [ ] ¿Logs revisados periódicamente?
- [ ] ¿Token sigue vigente? (chequear expiración 90 días)

---

## Apéndice: Comandos rápidos para Manuel (Windows/OneDrive)

```powershell
# Subir cambios desde OneDrive
cd X:\OneDrive\OBSIDIAN\knowledge
git add -A
git commit -m "feat(kb): descripción del cambio"
git push

# Traer cambios de OpenClaw
git pull

# Ver qué cambió
git log --oneline -5
git status
```
