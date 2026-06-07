#!/usr/bin/env bash
# ======================================================================
# update-openclaw.sh — Actualización automática de OpenClaw
# ======================================================================
# Este script actualiza OpenClaw vía npm, maneja el reinicio del gateway
# y verifica que Telegram reconecte correctamente.
#
# Uso:
#   ./scripts/update-openclaw.sh                   # update normal (stable)
#   ./scripts/update-openclaw.sh --channel beta    # cambiar a beta
#   ./scripts/update-openclaw.sh --channel dev     # cambiar a dev
#   ./scripts/update-openclaw.sh --dry-run         # solo previsualizar
#   ./scripts/update-openclaw.sh --force           # forzar aunque no haya cambios
# ======================================================================

set -euo pipefail

# ── Config ────────────────────────────────────────────────────────────
OPENCLAW_BIN="openclaw"
OPENCLAW_CLI="/usr/bin/openclaw"
SYSTEMD_SERVICE="openclaw-gateway"
LOG_FILE="${HOME}/.openclaw/logs/update.log"
LOCK_FILE="/tmp/openclaw-update.lock"
LONG_TASK_FLAG="/tmp/openclaw-long-task-active"
TELEGRAM_CHAT="telegram:1839693452"   # Manuel — se usa para notificar

# Colores (si el terminal los soporta)
if [[ -t 1 ]]; then
    RED='\033[0;31m'
    GREEN='\033[0;32m'
    YELLOW='\033[1;33m'
    CYAN='\033[0;36m'
    NC='\033[0m' # No Color
else
    RED='' GREEN='' YELLOW='' CYAN='' NC=''
fi

# ── Flags ─────────────────────────────────────────────────────────────
CHANNEL="stable"
DRY_RUN=false
FORCE=false
RESTART=true
DEFER_IF_BUSY=true   # Si hay trabajo largo activo, no reinicia

while [[ $# -gt 0 ]]; do
    case "$1" in
        --channel) CHANNEL="$2"; shift 2 ;;
        --dry-run) DRY_RUN=true; shift ;;
        --force)   FORCE=true; shift ;;
        --no-restart) RESTART=false; shift ;;
        --no-defer) DEFER_IF_BUSY=false; shift ;;
        --help|-h)
            sed -n '3,/^$/p' "$0" | sed 's/^#//; s/^ //'
            exit 0
            ;;
        *) echo "❌ Flag desconocido: $1"; exit 1 ;;
    esac
done

# ── Logger ────────────────────────────────────────────────────────────
log()  { echo -e "${GREEN}[✓]${NC} $*"; echo "$(date -Iseconds) [INFO] $*" >> "${LOG_FILE}"; }
warn() { echo -e "${YELLOW}[!]${NC} $*"; echo "$(date -Iseconds) [WARN] $*" >> "${LOG_FILE}"; }
err()  { echo -e "${RED}[✗]${NC} $*"; echo "$(date -Iseconds) [ERROR] $*" >> "${LOG_FILE}"; }
step() { echo -e "${CYAN}──${NC} $*"; }

# ── Lock ──────────────────────────────────────────────────────────────
if [[ -f "${LOCK_FILE}" ]]; then
    LOCK_PID=$(cat "${LOCK_FILE}" 2>/dev/null || echo "unknown")
    if kill -0 "${LOCK_PID}" 2>/dev/null; then
        err "Ya hay una actualización en curso (PID ${LOCK_PID}). Abortando."
        exit 1
    else
        warn "Lockfile huérfano (PID ${LOCK_PID} no existe). Limpiando..."
        rm -f "${LOCK_FILE}"
    fi
fi
echo $$ > "${LOCK_FILE}"
trap 'rm -f "${LOCK_FILE}"; echo "[$(date -Iseconds)] Limpieza completa." >> "${LOG_FILE}"' EXIT

mkdir -p "$(dirname "${LOG_FILE}")"
echo "" >> "${LOG_FILE}"
echo "$(date -Iseconds) ===== INICIO DE ACTUALIZACIÓN (canal: ${CHANNEL}) =====" >> "${LOG_FILE}"

# ── Paso 1: Verificar prerequisitos ───────────────────────────────────
step "1/6 Verificando prerequisitos..."

if ! command -v "${OPENCLAW_CLI}" &>/dev/null; then
    err "No se encuentra openclaw en ${OPENCLAW_CLI}"
    exit 1
fi

OLD_VERSION=$("${OPENCLAW_CLI}" --version 2>/dev/null | head -1 || echo "desconocida")
log "Versión actual: ${OLD_VERSION}"

if ! systemctl --user --quiet is-active "${SYSTEMD_SERVICE}" 2>/dev/null; then
    # Intentar iniciarlo
    warn "Gateway no está activo. Intentando iniciar..."
    if ! ${DRY_RUN}; then
        systemctl --user start "${SYSTEMD_SERVICE}" 2>/dev/null || true
        sleep 2
    fi
fi

# ── Paso 2: Verificar estado de Telegram ──────────────────────────────
step "2/6 Verificando estado de Telegram..."

TELEGRAM_OK=false
if ${DRY_RUN}; then
    TELEGRAM_OK=true
    log "[DRY-RUN] Saltando verificación de Telegram"
else
    # Intentar detectar si Telegram está conectado via logs de systemd
    if journalctl --user -u "${SYSTEMD_SERVICE}" --since "30 seconds ago" -n 20 2>/dev/null | grep -qi "telegram.*connected\|telegram.*ready\|telegram.*polling\|telegram.*running"; then
        TELEGRAM_OK=true
        log "Telegram parece estar conectado"
    else
        warn "No se pudo confirmar estado de Telegram. Se verificará post-update."
        TELEGRAM_OK=true  # Seguimos igual
    fi
fi

# ── Paso 3: Ejecutar la actualización ─────────────────────────────────
step "3/6 Ejecutando actualización (${CHANNEL})..."

UPDATE_ARGS=( "--channel" "${CHANNEL}" "--yes" "--json" )
if ${DRY_RUN}; then
    UPDATE_ARGS+=( "--dry-run" )
fi
if ! ${RESTART}; then
    UPDATE_ARGS+=( "--no-restart" )
fi

# Intentar con sudo primero (necesario para escribir en /usr/lib/node_modules)
UPDATE_OUTPUT=$(sudo "${OPENCLAW_CLI}" update "${UPDATE_ARGS[@]}" 2>&1) || {
    UPDATE_EXIT=$?
    echo "${UPDATE_OUTPUT}" >> "${LOG_FILE}"

    # Si falló por estar dentro del árbol del gateway, intentar via systemd-run
    if echo "${UPDATE_OUTPUT}" | grep -qi "inside the gateway process tree"; then
        warn "Detectado: ejecutando dentro del gateway. Reintentando via systemd-run --scope..."
        UPDATE_OUTPUT=$(systemd-run --user --scope --unit=openclaw-update-cron sudo "${OPENCLAW_CLI}" update "${UPDATE_ARGS[@]}" 2>&1) || {
            UPDATE_EXIT2=$?
            echo "${UPDATE_OUTPUT}" >> "${LOG_FILE}"
            err "La actualización falló incluso via systemd-run (código ${UPDATE_EXIT2}). Output:"
            echo "${UPDATE_OUTPUT}"
            exit ${UPDATE_EXIT2}
        }
    else
        err "La actualización falló (código ${UPDATE_EXIT}). Output:"
        echo "${UPDATE_OUTPUT}"
        exit ${UPDATE_EXIT}
    fi
}
echo "${UPDATE_OUTPUT}" >> "${LOG_FILE}"
log "Comando update ejecutado exitosamente"

# Extraer versión nueva si está disponible en JSON output
NEW_VERSION=$(echo "${UPDATE_OUTPUT}" | python3 -c "import sys,json; d=json.load(sys.stdin); print(d.get('version',''))" 2>/dev/null || echo "")

# ── Paso 4: Determinar si hubo cambios reales ─────────────────────────
step "4/6 Evaluando resultado..."

if ${DRY_RUN}; then
    log "[DRY-RUN] No se realizaron cambios (modo preview)"
    echo ""
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    echo "  RESUMEN DRY-RUN"
    echo "  Versión actual: ${OLD_VERSION}"
    echo "  Canal destino:  ${CHANNEL}"
    echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
    exit 0
fi

# Si no hay nueva versión o es igual, ver si hubo cambios
if [[ -z "${NEW_VERSION}" ]] || [[ "${NEW_VERSION}" == "${OLD_VERSION}"* ]]; then
    if ${FORCE}; then
        warn "Misma versión (${OLD_VERSION}) pero --force activo. Se reiniciará igual."
    else
        log "Ya estás en la última versión (${OLD_VERSION}). No hay nada que actualizar."
        exit 0
    fi
fi

# ── Paso 5: Verificar si hay trabajo largo activo ─────────────────────
if ${DEFER_IF_BUSY} && [[ -f "${LONG_TASK_FLAG}" ]]; then
    warn "Trabajo largo detectado (${LONG_TASK_FLAG}). Aplazando reinicio."
    warn "El update se ejecutará en el próximo ciclo del cron."
    log "⏸️  Update diferido — trabajo activo detectado."
    exit 0
fi

# ── Paso 6: Reinicio inteligente del gateway ──────────────────────────
step "6/6 Reiniciando gateway..."

if ! ${RESTART}; then
    log "Reinicio omitido por flag --no-restart"
    exit 0
fi

# Estrategia de reinicio controlado para evitar pérdida de conexión
log "Deteniendo gateway gracefulmente..."

# 1. Parada graceful
systemctl --user stop "${SYSTEMD_SERVICE}" 2>/dev/null || true
sleep 3

# 2. Verificar que realmente se detuvo
if systemctl --user --quiet is-active "${SYSTEMD_SERVICE}" 2>/dev/null; then
    warn "Gateway no se detuvo. Forzando..."
    systemctl --user kill -s SIGKILL "${SYSTEMD_SERVICE}" 2>/dev/null || true
    sleep 2
fi

log "Gateway detenido. Iniciando de nuevo..."

# 3. Inicio limpio
systemctl --user start "${SYSTEMD_SERVICE}" 2>/dev/null || {
    err "Falló al iniciar el gateway. Intentando de nuevo..."
    sleep 3
    systemctl --user start "${SYSTEMD_SERVICE}" 2>/dev/null || {
        err "Error crítico: no se pudo reiniciar el gateway."
        err "Ejecuta manualmente: systemctl --user start ${SYSTEMD_SERVICE}"
        exit 1
    }
}

# 4. Esperar a que el gateway esté listo
MAX_WAIT=30
WAIT=0
GATEWAY_READY=false
while [[ ${WAIT} -lt ${MAX_WAIT} ]]; do
    if systemctl --user --quiet is-active "${SYSTEMD_SERVICE}" 2>/dev/null; then
        GATEWAY_READY=true
        break
    fi
    sleep 1
    WAIT=$((WAIT + 1))
done

if ${GATEWAY_READY}; then
    log "Gateway activo después de ${WAIT}s"
else
    err "Gateway no respondió después de ${MAX_WAIT}s. Revisa: systemctl --user status ${SYSTEMD_SERVICE}"
    exit 1
fi

# Dar tiempo extra para que carguen los canales
sleep 5

# ── Paso 7: Verificar conectividad post-reinicio ──────────────────────
step "7/6 Verificando conectividad..."

# Esperar a que Telegram aparezca en los logs
MAX_LOG_WAIT=20
LOG_WAIT=0
TELEGRAM_CONNECTED=false

while [[ ${LOG_WAIT} -lt ${MAX_LOG_WAIT} ]]; do
    JOURNAL_LINES=$(journalctl --user -u "${SYSTEMD_SERVICE}" --since "30 seconds ago" -n 100 2>/dev/null || true)
    if echo "${JOURNAL_LINES}" | grep -qi "telegram.*ready\|telegram.*polling\|telegram.*started\|telegram.*connected"; then
        TELEGRAM_CONNECTED=true
        break
    fi
    sleep 1
    LOG_WAIT=$((LOG_WAIT + 1))
done

if ${TELEGRAM_CONNECTED}; then
    log "✅ Telegram reconectado correctamente después de ${LOG_WAIT}s"
else
    warn "⚠️  No se detectó conexión de Telegram en los logs."
    warn "   Esto puede ser normal si el canal tarda en inicializar."
    warn "   Verifica manualmente más tarde con: journalctl --user -u ${SYSTEMD_SERVICE} -n 50"
fi

# ── Resumen Final ─────────────────────────────────────────────────────
FINAL_VERSION=$("${OPENCLAW_CLI}" --version 2>/dev/null | head -1 || echo "desconocida")
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo "  ✅ ACTUALIZACIÓN COMPLETADA"
echo "  Versión anterior: ${OLD_VERSION}"
echo "  Versión nueva:    ${FINAL_VERSION}"
echo "  Canal:            ${CHANNEL}"
echo "  Estado gateway:   $(systemctl --user is-active ${SYSTEMD_SERVICE} 2>/dev/null || echo 'desconocido')"
echo "  Telegram:         $(${TELEGRAM_CONNECTED} && echo 'conectado ✅' || echo 'no verificado ⚠️')"
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
log "Actualización completada exitosamente."

# ── Consejos post-actualización ─────────────────────────────────────
if [[ -n "${NEW_VERSION}" ]] && [[ "${NEW_VERSION}" != "${OLD_VERSION}"* ]]; then
    echo ""
    echo "💡 Tips post-actualización:"
    echo "  • openclaw doctor       — diagnóstico completo"
    echo "  • openclaw config schema— revisar nuevas opciones de configuración"
    echo "  • journalctl --user -u ${SYSTEMD_SERVICE} -n 50 — ver logs recientes"
fi
