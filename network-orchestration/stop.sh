#!/bin/bash

VENV_NAME="venv_opera"

# Même fix : on met le venv dans le PATH
export PATH="$PWD/$VENV_NAME/bin:$PATH"

if ! command -v opera &> /dev/null; then
    echo "❌ Environnement non trouvé."
    exit 1
fi

echo "🛑 Arrêt et nettoyage de l'orchestration..."
opera undeploy

echo "🧹 Nettoyage des conteneurs orphelins (sécurité)..."
docker rm -f vnf-firewall vnf-lb vnf-web 2>/dev/null || true

echo "✅ Tout est éteint."
