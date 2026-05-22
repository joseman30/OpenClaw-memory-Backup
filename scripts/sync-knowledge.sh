#!/usr/bin/env bash
# sync-knowledge.sh — Sincroniza el repo knowledge/ con git remote
# Uso: ./scripts/sync-knowledge.sh [commit-message]
set -euo pipefail

cd "$(dirname "$0")/../knowledge"

MSG="${1:-auto-sync $(date +%Y-%m-%d_%H:%M)}"

git add -A
if git diff --cached --quiet; then
    echo "📭 No hay cambios que sincronizar"
    exit 0
fi

git commit -m "${MSG}"
echo "📦 Commit: ${MSG}"

# Intentar push si hay remote configurado
if git remote -v | grep -q origin; then
    git push origin main 2>&1 && echo "✅ Push exitoso" || echo "⚠️  Push falló (puede que no haya remote configurado)"
else
    echo "ℹ️  No hay remote configurado. Para configurar:"
    echo "   git remote add origin <url>"
fi

echo "📊 Estado del repo:"
git log --oneline -3
