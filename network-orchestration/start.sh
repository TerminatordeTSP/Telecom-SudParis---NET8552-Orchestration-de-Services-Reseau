#!/bin/bash

VENV_NAME="venv_opera"
OPERA_CMD="./$VENV_NAME/bin/opera"

# Vérifier si l'environnement existe
if [ ! -f "$OPERA_CMD" ]; then
    echo "❌ Environnement virtuel non trouvé."
    echo "👉 Veuillez lancer ./install.sh d'abord."
    exit 1
fi

echo "🚀 Lancement de l'orchestration..."

# Permission socket Docker (au cas où)
sudo chmod 666 /var/run/docker.sock 2>/dev/null

# Lancement via le chemin direct de l'executable
$OPERA_CMD deploy --clean-state service-chain.yaml -vvv

echo "⏳ Attente de la stabilisation des services (10s)..."
sleep 10

echo "🔄 Redémarrage de sécurité du Load Balancer..."
docker restart vnf-lb

echo "✅ Déploiement terminé ! Testez avec : curl -v http://localhost:8080"
