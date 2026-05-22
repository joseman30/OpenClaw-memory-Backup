#!/usr/bin/env bash
# ======================================================================
# restart-gateway.sh — Reinicio inteligente del gateway OpenClaw
# ======================================================================
# Reinicio controlado con backup, rollback, verificación y notificación.
#
# Uso:
#   ./scripts/restart-gateway.sh                          # reinicio normal
#   ./scripts/restart-gateway.sh --reason "cambio X"      # con motivo
#   ./scripts/restart-gateway.sh --dry-run                 # solo previsualizar
#   ./scripts/restart-gateway.sh --rollback <backup>       # restaurar backup
#   ./scripts/restart-gateway.sh --status                  # solo verificar estado
#   ./scripts/restart-gateway.sh --help                    # esta ayuda
# ======================================================================

set -euo pipefail

# ── Rutas ─────────────────────────────────────────────────────────────
OPENCLAW_BIN="openclaw"
CONFIG_DIR="${HOME}/.openclaw"
CONFIG_FILE="${CONFIG_DIR}/openclaw.json"
BACKUP_DIR="${CONFIG_DIR}/backups"
LOG_DIR="${CONFIG_DIR}/logs"
LOG_FILE="${LOG_DIR}/restart.log"
LOCK_FILE="/tmp/openclaw-restart.lock"
SESSION_STATE_FILE="${CONFIG_DIR}/session-state-pre-restore.json"
HEALTH_LOG="${LOG_DIR}/health.json"

SYSTEMD_SERVICE="openclaw-gateway"
OPENCLAW_CLI="/usr/bin/openclaw"

# ── Colores ───────────────────────────────────────────────────────────
if [[ -t 1 ]]; then
    RED='\033[0;31m'; GREEN='\033[0;32m'; YELLOW='\033[1;33m'
    CYAN='\033[0;36m'; BOLD='\033[1m'; NC='\033[0m'
else
    RED=''; GREEN=''; YELLOW=''; CYAN=''; BOLD=''; NC=''
fi

# ── Flags ─────────────────────────────────────────────────────────────
MODE="restart"
REASON="sin motivo especificado"
DRY_RUN=false
ROLLBACK_TARGET=""
VERIFY_ONLY=false

while [[ $# -gt 0 ]]; do
    case "$1" in
        --reason)    REASON="$2"; shift 2 ;;
        --dry-run)   DRY_RUN=true; shift ;;
        --rollback)  MODE="rollback"; ROLLBACK_TARGET="$2"; shift 2 ;;
        --status)    VERIFY_ONLY=true; shift ;;
        --help|-h)
            sed -n '3,12p' "$0" | sed 's/^#//; s/^ //'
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
title(){ echo -e "\n${BOLD}$*${NC}"; }

mkdir -p "${LOG_DIR}" "${BACKUP_DIR}"
echo "" >> "${LOG_FILE}"
echo "$(date -Iseconds) ===== INICIO (modo: ${MODE}, motivo: ${REASON}) =====" >> "${LOG_FILE}"

# ── Lock ──────────────────────────────────────────────────────────────
acquire_lock() {
    if [[ -f "${LOCK_FILE}" ]]; then
        LOCK_PID=$(cat "${LOCK_FILE}" 2>/dev/null || echo "unknown")
        if kill -0 "${LOCK_PID}" 2>/dev/null; then
            err "Ya hay un reinicio en curso (PID ${LOCK_PID}). Abortando."
            exit 1
        else
            warn "Lockfile huérfano (PID ${LOCK_PID}). Limpiando..."
            rm -f "${LOCK_FILE}"
        fi
    fi
    echo $$ > "${LOCK_FILE}"
    trap 'rm -f "${LOCK_FILE}"; echo "[$(date -Iseconds)] Limpieza completa." >> "${LOG_FILE}"' EXIT
}

# ── Backup ────────────────────────────────────────────────────────────
create_backup() {
    local TIMESTAMP
    TIMESTAMP=$(date +%Y%m%d-%H%M%S)
    local BACKUP_PATH="${BACKUP_DIR}/config-${TIMESTAMP}.json"

    step "Creando backup de configuración..."

    if [[ ! -f "${CONFIG_FILE}" ]]; then
        warn "Archivo de config no encontrado en ${CONFIG_FILE}. Se omitirá backup."
        return 1
    fi

    cp "${CONFIG_FILE}" "${BACKUP_PATH}"
    
    # También guardar el hash para verificar integridad después
    sha256sum "${BACKUP_PATH}" > "${BACKUP_PATH}.sha256"

    log "Backup creado: ${BACKUP_PATH}"

    # Limpiar backups viejos (conservar últimos 10)
    local OLD_BACKUPS
    OLD_BACKUPS=$(ls -1t "${BACKUP_DIR}"/config-*.json 2>/dev/null | tail -n +11)
    if [[ -n "${OLD_BACKUPS}" ]]; then
        echo "${OLD_BACKUPS}" | while read -r OLD; do
            rm -f "${OLD}" "${OLD}.sha256" 2>/dev/null || true
            warn "Backup antiguo eliminado: ${OLD}"
        done
    fi

    echo "${BACKUP_PATH}"
    return 0
}

# ── Verificación de integridad ────────────────────────────────────────
verify_backup() {
    local BACKUP_PATH="$1"
    if [[ ! -f "${BACKUP_PATH}" ]]; then
        err "Backup no encontrado: ${BACKUP_PATH}"
        return 1
    fi
    if [[ -f "${BACKUP_PATH}.sha256" ]]; then
        if cd "${BACKUP_DIR}" && sha256sum -c "${BACKUP_PATH}.sha256" &>/dev/null; then
            log "Integridad del backup verificada ✅"
            return 0
        else
            err "⚠️  El backup está corrupto (hash no coincide)"
            return 1
        fi
    fi
    warn "Sin hash para verificar. Asumiendo válido."
    return 0
}

# ── Preservar estado de sesiones ──────────────────────────────────────
save_session_state() {
    step "Preservando estado de sesiones activas..."

    # Obtener sesiones activas vía openclaw CLI si está disponible
    local SESSIONS_JSON
    if command -v "${OPENCLAW_CLI}" &>/dev/null; then
        SESSIONS_JSON=$("${OPENCLAW_CLI}" session list --json 2>/dev/null || echo "[]")
        echo "${SESSIONS_JSON}" > "${SESSION_STATE_FILE}"
        local COUNT
        COUNT=$(echo "${SESSIONS_JSON}" | python3 -c "import sys,json; d=json.load(sys.stdin); print(len(d) if isinstance(d,list) else 0)" 2>/dev/null || echo "0")
        log "Estado de ${COUNT} sesiones preservado"
    else
        warn "openclaw CLI no disponible. Saltando preservación de sesiones."
        echo "{}" > "${SESSION_STATE_FILE}"
    fi
}

# ── Health check ──────────────────────────────────────────────────────
health_check() {
    local LABEL="$1"  # "pre" o "post"
    local RESULTS="{}"

    step "Health check (${LABEL})..."

    # 1. ¿El binario existe?
    local BIN_OK=false
    if command -v "${OPENCLAW_CLI}" &>/dev/null; then
        BIN_OK=true
    fi

    # 2. ¿El servicio systemd está activo?
    local SERVICE_OK=false
    if systemctl --user --quiet is-active "${SYSTEMD_SERVICE}" 2>/dev/null; then
        SERVICE_OK=true
    fi

    # 3. ¿El puerto del gateway responde?
    local PORT_OK=false
    local GATEWAY_PORT
    GATEWAY_PORT=$(python3 -c "import json; c=json.load(open('${CONFIG_FILE}')); print(c.get('gateway',{}).get('port',13989))" 2>/dev/null || echo "13989")
    if curl -sf "http://127.0.0.1:${GATEWAY_PORT}/health" &>/dev/null; then
        PORT_OK=true
    fi

    # 4. ¿Telegram está conectado? (solo post-reinicio)
    local TELEGRAM_OK=false
    if [[ "${LABEL}" == "post" ]]; then
        local JOURNAL_LINES
        JOURNAL_LINES=$(journalctl --user -u "${SYSTEMD_SERVICE}" --since "30 seconds ago" -n 150 2>/dev/null || true)
        if echo "${JOURNAL_LINES}" | grep -qiE "telegram.*(ready|polling|started|connected|running|online)"; then
            TELEGRAM_OK=true
        fi
    else
        TELEGRAM_OK=true  # pre-reinicio no relevante
    fi

    # Resultado
    RESULTS=$(python3 -c "
import json
r = {
    'timestamp': '$(date -Iseconds)',
    'label': '${LABEL}',
    'binary': ${BIN_OK},
    'service': ${SERVICE_OK},
    'port': ${PORT_OK},
    'telegram': ${TELEGRAM_OK},
    'healthy': ${BIN_OK} and ${SERVICE_OK} and ${PORT_OK} and ${TELEGRAM_OK}
}
print(json.dumps(r))
" 2>/dev/null || echo "{}")

    echo "${RESULTS}" >> "${HEALTH_LOG}"

    local HEALTHY
    HEALTHY=$(echo "${RESULTS}" | python3 -c "import sys,json; r=json.load(sys.stdin); print('yes' if r.get('healthy') else 'no')" 2>/dev/null || echo "unknown")

    if [[ "${HEALTHY}" == "yes" ]]; then
        log "Health check ${LABEL}: ✅ TODO OK (bin=${BIN_OK}, svc=${SERVICE_OK}, port=${PORT_OK}, tg=${TELEGRAM_OK})"
        return 0
    else
        warn "Health check ${LABEL}: ⚠️  Parcial (bin=${BIN_OK}, svc=${SERVICE_OK}, port=${PORT_OK}, tg=${TELEGRAM_OK})"
        return 1
    fi
}

# ── Rollback ──────────────────────────────────────────────────────────
do_rollback() {
    local BACKUP_PATH="${ROLLBACK_TARGET}"

    title "🔄 MODO ROLLBACK"

    if [[ -z "${BACKUP_PATH}" ]]; then
        # Buscar el backup más reciente
        BACKUP_PATH=$(ls -1t "${BACKUP_DIR}"/config-*.json 2>/dev/null | head -1)
        if [[ -z "${BACKUP_PATH}" ]]; then
            err "No hay backups disponibles para restaurar."
            exit 1
        fi
        log "Usando backup más reciente: ${BACKUP_PATH}"
    fi

    if ! verify_backup "${BACKUP_PATH}"; then
        err "No se puede continuar con el rollback. Backup inválido."
        exit 1
    fi

    step "Restaurando configuración desde: ${BACKUP_PATH}"
    cp "${BACKUP_PATH}" "${CONFIG_FILE}"
    log "Configuración restaurada ✅"

    step "Reiniciando gateway con la configuración restaurada..."
    systemctl --user restart "${SYSTEMD_SERVICE}" 2>/dev/null || {
        systemctl --user start "${SYSTEMD_SERVICE}" 2>/dev/null || {
            err "Error crítico: no se pudo reiniciar el gateway tras rollback."
            exit 1
        }
    }

    wait_for_gateway
    wait_for_telegram

    title "✅ ROLLBACK COMPLETADO"
    echo "  Backup restaurado: ${BACKUP_PATH}"
    echo "  Gateway:           $(systemctl --user is-active ${SYSTEMD_SERVICE} 2>/dev/null || echo 'desconocido')"
    echo ""
    echo "💡 Revisa: openclaw doctor para diagnóstico completo"
    exit 0
}

# ── Esperar a que el gateway esté listo ──────────────────────────────
wait_for_gateway() {
    local MAX_WAIT=45
    local WAIT=0
    local SLEEP=2

    step "Esperando que el gateway esté listo (máx ${MAX_WAIT}s)..."

    while [[ ${WAIT} -lt ${MAX_WAIT} ]]; do
        if systemctl --user --quiet is-active "${SYSTEMD_SERVICE}" 2>/dev/null; then
            log "Gateway activo después de ${WAIT}s"
            # Dar tiempo extra para carga interna
            sleep 3
            return 0
        fi
        sleep ${SLEEP}
        WAIT=$((WAIT + SLEEP))
    done

    err "Gateway no respondió después de ${MAX_WAIT}s"
    return 1
}

# ── Esperar a que Telegram reconecte ──────────────────────────────────
wait_for_telegram() {
    local MAX_WAIT=30
    local WAIT=0

    step "Esperando reconexión de Telegram (máx ${MAX_WAIT}s)..."

    while [[ ${WAIT} -lt ${MAX_WAIT} ]]; do
        local LINES
        LINES=$(journalctl --user -u "${SYSTEMD_SERVICE}" --since "30 seconds ago" -n 100 2>/dev/null || true)
        if echo "${LINES}" | grep -qiE "telegram.*(ready|polling|started|connected|running|online)"; then
            log "Telegram reconectado después de ${WAIT}s ✅"
            return 0
        fi
        sleep 1
        WAIT=$((WAIT + 1))
    done

    warn "Telegram no confirmó reconexión en ${MAX_WAIT}s"
    warn "Esto puede ser normal si el canal tarda en inicializar."
    warn "Verifica: journalctl --user -u ${SYSTEMD_SERVICE} -n 50"
    return 1
}

# ── Verificar que deepseek responda ──────────────────────────────────
check_model_api() {
    step "Verificando conectividad con DeepSeek API..."
    # Usar openclaw para probar el modelo
    if command -v "${OPENCLAW_CLI}" &>/dev/null; then
        # Intentar un ping simple al modelo
        local MODEL_CHECK
        MODEL_CHECK=$("${OPENCLAW_CLI}" model test "deepseek/deepseek-v4-flash" 2>&1 | head -5 || echo "falló")
        if echo "${MODEL_CHECK}" | grep -qi "ok\|success\|ready\|connected"; then
            log "Modelo DeepSeek V4 Flash responde correctamente ✅"
            return 0
        else
            warn "Modelo DeepSeek: respuesta no concluyente: ${MODEL_CHECK}"
            return 1
        fi
    else
        warn "CLI no disponible, saltando verificación de modelo"
        return 1
    fi
}

# ── Reinicio principal ────────────────────────────────────────────────
do_restart() {
    local BACKUP_PATH=""

    title "🔄 REINICIO DEL GATEWAY"
    echo "  Motivo: ${REASON}"
    echo "  Fecha:  $(date -Iseconds)"
    echo ""

    # ── Paso 1: Backup ────────────────────────────────────────────────
    step "1/8 Creando backup de configuración..."
    if ${DRY_RUN}; then
        log "[DRY-RUN] Se crearía backup en ${BACKUP_DIR}/config-<timestamp>.json"
    else
        BACKUP_PATH=$(create_backup)
        if [[ -z "${BACKUP_PATH}" ]]; then
            warn "No se pudo crear backup, pero se continuará igual."
        fi
    fi

    # ── Paso 2: Health check pre-reinicio ─────────────────────────────
    step "2/8 Health check pre-reinicio..."
    if ${DRY_RUN}; then
        log "[DRY-RUN] Se ejecutaría health check"
    else
        health_check "pre" || true
    fi

    # ── Paso 3: Preservar sesiones activas ────────────────────────────
    step "3/8 Preservando estado de sesiones..."
    if ${DRY_RUN}; then
        log "[DRY-RUN] Se preservarían las sesiones activas"
    else
        save_session_state
    fi

    # ── Paso 4: Parada graceful ───────────────────────────────────────
    step "4/8 Deteniendo gateway gracefulmente..."
    if ${DRY_RUN}; then
        log "[DRY-RUN] systemctl --user stop ${SYSTEMD_SERVICE}"
    else
        if systemctl --user --quiet is-active "${SYSTEMD_SERVICE}" 2>/dev/null; then
            systemctl --user stop "${SYSTEMD_SERVICE}" 2>/dev/null || true
            sleep 3

            # Verificar si se detuvo
            if systemctl --user --quiet is-active "${SYSTEMD_SERVICE}" 2>/dev/null; then
                warn "Gateway no se detuvo con stop. Forzando parada..."
                systemctl --user kill -s SIGTERM "${SYSTEMD_SERVICE}" 2>/dev/null || true
                sleep 2
                if systemctl --user --quiet is-active "${SYSTEMD_SERVICE}" 2>/dev/null; then
                    systemctl --user kill -s SIGKILL "${SYSTEMD_SERVICE}" 2>/dev/null || true
                    sleep 2
                fi
            fi
            log "Gateway detenido"
        else
            log "Gateway ya estaba detenido"
        fi
    fi

    # ── Paso 5: Backup post-config por si hubo cambios recientes ──────
    step "5/8 Verificando cambios pendientes en configuración..."
    if ${DRY_RUN}; then
        log "[DRY-RUN] Se verificaría la configuración"
    else
        # Backupear de nuevo en caso de que hubiera cambios entre el paso 1 y ahora
        create_backup > /dev/null || true
    fi

    # ── Paso 6: Inicio limpio ─────────────────────────────────────────
    step "6/8 Iniciando gateway..."
    if ${DRY_RUN}; then
        log "[DRY-RUN] systemctl --user start ${SYSTEMD_SERVICE}"
    else
        systemctl --user start "${SYSTEMD_SERVICE}" 2>/dev/null || {
            err "Falló el inicio. Intentando de nuevo en 3s..."
            sleep 3
            systemctl --user start "${SYSTEMD_SERVICE}" 2>/dev/null || {
                err "Error crítico: no se pudo iniciar el gateway."
                err "Intentando rollback automático..."
                # Buscar el backup más reciente
                local LATEST_BACKUP
                LATEST_BACKUP=$(ls -1t "${BACKUP_DIR}"/config-*.json 2>/dev/null | head -1)
                if [[ -n "${LATEST_BACKUP}" ]]; then
                    err "Restaurando backup: ${LATEST_BACKUP}"
                    cp "${LATEST_BACKUP}" "${CONFIG_FILE}"
                    systemctl --user start "${SYSTEMD_SERVICE}" 2>/dev/null || {
                        err "ROLLBACK FALLÓ. Intervención manual requerida."
                        err "  Config backup en: ${LATEST_BACKUP}"
                        err "  systemctl --user start ${SYSTEMD_SERVICE}"
                        exit 1
                    }
                    warn "Rollback automático completado. Gateway iniciado con config anterior."
                else
                    err "No hay backups para rollback automático."
                    err "  systemctl --user start ${SYSTEMD_SERVICE}"
                    exit 1
                fi
            }
        }
        log "Gateway iniciado"
    fi

    # ── Paso 7: Esperar disponibilidad ────────────────────────────────
    step "7/8 Esperando disponibilidad de servicios..."
    if ${DRY_RUN}; then
        log "[DRY-RUN] Se esperaría hasta 45s por el gateway + 30s por Telegram"
    else
        wait_for_gateway || {
            do_rollback "${BACKUP_PATH}"
            exit 0
        }
        wait_for_telegram || true
    fi

    # ── Paso 8: Health check post-reinicio ────────────────────────────
    step "8/8 Health check post-reinicio..."
    if ${DRY_RUN}; then
        log "[DRY-RUN] Se ejecutaría health check final"
    else
        health_check "post" || {
            warn "El health check post-reinicio reportó problemas."
            warn "Puedes verificar con: openclaw doctor"
        }
        check_model_api || true
    fi

    # ── Resumen ───────────────────────────────────────────────────────
    local FINAL_VERSION
    FINAL_VERSION=$("${OPENCLAW_CLI}" --version 2>/dev/null | head -1 || echo "desconocida")

    title "✅ REINICIO COMPLETADO"
    echo "  Motivo:           ${REASON}"
    echo "  Versión:          ${FINAL_VERSION}"
    echo "  Gateway:          $(systemctl --user is-active ${SYSTEMD_SERVICE} 2>/dev/null || echo 'desconocido')"
    echo "  Backup creado:    ${BACKUP_PATH:-ninguno}"

    # Verificar que la configuración actual sea válida
    if [[ -f "${CONFIG_FILE}" ]]; then
        if python3 -c "import json; json.load(open('${CONFIG_FILE}'))" 2>/dev/null; then
            log "Configuración JSON válida ✅"
        else
            err "Configuración JSON inválida ❌ — ejecuta rollback urgente"
        fi
    fi

    echo ""
    echo "💡 Comandos útiles post-reinicio:"
    echo "  openclaw doctor          — diagnóstico completo"
    echo "  openclaw status          — estado general"
    echo "  ./scripts/restart-gateway.sh --status  — health check rápido"
}

# ── Modo status ───────────────────────────────────────────────────────
do_status() {
    title "📊 ESTADO DEL GATEWAY"

    echo -n "  Servicio systemd:  "
    if systemctl --user --quiet is-active "${SYSTEMD_SERVICE}" 2>/dev/null; then
        echo -e "${GREEN}activo${NC}"
    else
        echo -e "${RED}inactivo${NC}"
    fi

    local PORT
    PORT=$(python3 -c "import json; c=json.load(open('${CONFIG_FILE}')); print(c.get('gateway',{}).get('port',13989))" 2>/dev/null || echo "13989")
    echo -n "  Puerto ${PORT}:     "
    if curl -sf "http://127.0.0.1:${PORT}/health" &>/dev/null; then
        echo -e "${GREEN}respondiendo${NC}"
    else
        echo -e "${RED}sin respuesta${NC}"
    fi

    echo -n "  Config JSON:      "
    if python3 -c "import json; json.load(open('${CONFIG_FILE}'))" 2>/dev/null; then
        echo -e "${GREEN}válida${NC}"
    else
        echo -e "${ROJO}inválida${NC}"
    fi

    local MODEL
    MODEL=$(python3 -c "
import json
c=json.load(open('${CONFIG_FILE}'))
a=c.get('agents',{}).get('defaults',{}).get('model',{})
if isinstance(a, dict):
    print(a.get('primary','no configurado'))
elif isinstance(a, str):
    print(a)
else:
    print('no configurado')
" 2>/dev/null || echo "error al leer")
    echo "  Modelo primario:   ${MODEL}"

    local BACKUP_COUNT
    BACKUP_COUNT=$(ls -1 "${BACKUP_DIR}"/config-*.json 2>/dev/null | wc -l)
    echo "  Backups disponibles: ${BACKUP_COUNT}"

    echo ""
    echo "💡 Para reiniciar: ./scripts/restart-gateway.sh --reason \"motivo\""
    echo "   Para restaurar: ./scripts/restart-gateway.sh --rollback <backup>"
}

# ── Main ──────────────────────────────────────────────────────────────
case "${MODE}" in
    restart)
        acquire_lock
        do_restart
        ;;
    rollback)
        acquire_lock
        do_rollback
        ;;
esac

if ${VERIFY_ONLY}; then
    do_status
fi

exit 0
