# PLAN.md — Sistema de Planificación Previa a la Implementación

Así como Claude Code y Codex generan un plan antes de ejecutar, acá documentamos el workflow para que **cada cambio** pase por: **Propuesta → Aprobación → Ejecución**.

---

## 🔷 Cuándo se usa

Siempre que pidas algo que implique:

- Cambios de configuración del gateway
- Creación o modificación de agentes
- Scripts o automatizaciones nuevas
- Integración con APIs externas
- Skills personalizados
- Cualquier cambio que pueda afectar la estabilidad del sistema

Para cosas simples (consultas, búsquedas, respuestas rápidas) **no es necesario**, se responde directo.

---

## 🔷 Formato del Plan

Cuando te pida un plan o cuando la tarea sea compleja, voy a responder con una estructura como esta:

```
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━
📋 PLAN: [Nombre de la tarea]
━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━

🎯 Objetivo:
  [Qué queremos lograr, en una frase]

📦 Archivos afectados:
  • [ruta/archivo] — [qué cambio]
  • [ruta/archivo] — [qué cambio]

👣 Pasos:
  1️⃣ [Paso 1 — descripción clara]
  2️⃣ [Paso 2 — descripción clara]
  3️⃣ [Paso 3 — descripción clara]

⚠️ Riesgos:
  • [riesgo potencial y mitigación]

🛡️ Rollback:
  • [cómo revertir si algo sale mal]

💰 Costo estimado:
  • [tokens, APIs calls, etc. si aplica]

🤔 Duda / Decisión pendiente:
  • [lo que necesito que decidas antes de arrancar]
```

Puedes **aprobar, modificar o rechazar** el plan. Solo después de tu aprobación empiezo a ejecutar.

---

## 🔷 Estados de un plan

| Estado | Significado |
|---|---|
| 📋 Propuesto | Plan enviado, esperando aprobación |
| ✅ Aprobado | Aprobaste, empiezo a ejecutar |
| 🔄 En ejecución | Estoy trabajando en los pasos |
| ❌ Rechazado | No te gustó, lo descartamos o ajustamos |
| ✅ Completado | Todo ejecutado correctamente |
| ⚠️ Rollback | Hubo error y se restauró el estado anterior |

---

## 🔷 Cómo solicitarlo

Cualquiera de estas frases activa el modo plan:

- "Haz un plan para..."
- "Propón cómo hacer..."
- "Antes de ejecutar, haz un plan"
- "Quiero implementar [X], haz el plan primero"
- "PLAN: [lo que sea]"

O simplemente si la tarea se ve compleja, lo voy a proponer automáticamente antes de tocar archivos.

---

## 🔷 Después del plan

Una vez apruebes:

1. **Backup automático** de la configuración actual (vía `restart-gateway.sh`)
2. **Ejecución paso a paso** con confirmación en cada etapa si es riesgoso
3. **Verificación** post-cambio (health check)
4. **Resumen** de lo que cambió y cómo revertir si es necesario

---

_Este documento puede evolucionar. Si se actualiza, te aviso._
