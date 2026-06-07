# Plan: Correcciones de seguridad OpenClaw

> Basado en `openclaw security audit --deep`
> Prioridad: ninguna urgente (0 críticas, 5 warn, 1 info)

---

## Resumen

```
Critical: 0
Warn:     5
Info:     1
```

Nada crítico. Todas las advertencias son de hardening opcional. No hay brechas activas.

---

## Warnings y soluciones

### 1. ⚠️ gateway.trusted_proxies_missing

**Problema:** `gateway.bind` está en loopback y `gateway.trustedProxies` está vacío. Si el Control UI se expone por reverse proxy, las verificaciones de cliente local pueden ser falseables.

**Contexto:** Tenemos Caddy como reverse proxy (HTTPS → loopback). Como proxy confiamos en Caddy.

**Solución:** Agregar la IP de Caddy como proxy confiable:

```json
"trustedProxies": ["127.0.0.1", "::1"]
```

**Riesgo:** Mínimo. Solo confía en conexiones desde localhost.

**Comando:**
```bash
openclaw config patch gateway.trustedProxies '["127.0.0.1", "::1"]'
```

---

### 2. ⚠️ gateway.control_ui.insecure_auth (duplicado en #3)

**Problema:** `gateway.controlUi.allowInsecureAuth=true` está activo.

**Contexto:** Se necesitaba porque accedíamos por HTTP. Ahora que Caddy provee HTTPS en puerto 443, el navegador sí ve un contexto seguro. Ya no es necesario.

**Solución:** Deshabilitarlo:

```json
"allowInsecureAuth": false
```

**Riesgo:** Bajo. HTTPS vía Caddy es contexto seguro para el navegador. Pero si se accede directamente por HTTP a 13989 desde la red local, fallaría (no debería pasar porque Twingate va por 443).

**¿Deshabilitar ahora o esperar?** → Recomiendo esperar a confirmar que HTTPS funciona estable desde Twingate antes de apagarlo.

---

### 3. ⚠️ config.insecure_or_dangerous_flags

**Problema:** Misma flag del punto 2. Se resuelve junto.

---

### 4. ⚠️ security.trust_model.multi_user_heuristic

**Problema:** Heurística detectó posible multi-usuario porque:
- Telegram groups configurados con allowlist
- Tools como `exec`/`process` expuestas sin sandboxing

**Contexto:** Es un **falso positivo**. OpenClaw está configurado como personal assistant (un solo operador: Manuel). La detección es por el `allowlist` en grupos de Telegram, que es normal para el uso de Manuel.

**Soluciones posibles:**

| Opción | Cambio | Impacto |
|---|---|---|
| A - Ignorar (recomendado) | Nada | Sin cambios. El audit sabe que es personal assistant y lo dice explícitamente. |
| B - Sandbox parcial | `sandbox.mode=all` + `workspaceOnly=true` | Restringe lo que puedo hacer, sin afectar acceso de Manuel |
| C - Sandbox completo | Separar gateways | Sobredimensionado para 1 usuario |

**Recomendación:** Opción A. El audit dice _"OpenClaw's default security model is personal-assistant (one trusted operator boundary)"_.

---

### 5. ⚠️ plugins.installs_unpinned_npm_specs

**Problema:** Plugin Brave instalado sin versión exacta (`@openclaw/brave-plugin` sin `@1.x.x`).

**Solución:** Pinear la versión (requiere investigar la versión actual):

```bash
openclaw plugin install @openclaw/brave-plugin@<version-exacta>
```

**Riesgo:** Mínimo. El plugin funciona hoy. Si se pinea, no recibirá actualizaciones automáticas.

---

## Orden de implementación sugerido

1. ✅ **#5** (pinear Brave) — indoloro, bajo riesgo
2. ⏳ **#1** (trustedProxies) — una línea, bajo riesgo
3. ⏸️ **#2/#3** (deshabilitar allowInsecureAuth) — esperar a confirmar HTTPS estable
4. ⏸️ **#4** (multi_user) — no tocar, falso positivo

---

## Riesgos de cada cambio

| Cambio | Riesgo | Rollback |
|---|---|---|
| trustedProxies | Mínimo | `openclaw config patch gateway.trustedProxies '[]'` |
| allowInsecureAuth=false | Medio si alguien accede por HTTP directo | Volver a `true` |
| Pinear Brave | Mínimo | Reinstalar sin versión |
| Sandbox | Alto (limita herramientas) | Revertir config |

---

## Conclusión

**No hay nada crítico.** Las 5 warnings son hardening opcional. Recomendación:

1. **Ahora:** Arreglar `trustedProxies` y pinear Brave (bajo riesgo)
2. **En unos días:** Deshabilitar `allowInsecureAuth` cuando confirmes que HTTPS funciona bien
3. **Ignorar:** Lo del multi-user (es personal assistant, no multi-tenant)

¿Aprobado?
