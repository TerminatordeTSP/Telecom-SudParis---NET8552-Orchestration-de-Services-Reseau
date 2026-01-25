#!/bin/bash

# Nom de l'environnement virtuel défini dans install.sh
VENV_NAME="venv_opera"

# Vérifier si l'installation a été faite
if [ ! -d "$VENV_NAME" ]; then
    echo "⚠️  L'environnement n'est pas installé."
    echo "👉 Veuillez lancer ./install.sh d'abord."
    exit 1
fi

# Activer l'environnement
source $VENV_NAME/bin/activate

echo "🚀 Lancement de l'orchestration..."
sudo chmod 666 /var/run/docker.sock 2>/dev/null

# Lancement avec nettoyage (-c) et chemin courant (PWD) pour la portabilité
opera deploy --clean-state service-chain.yaml -vvv

echo "⏳ Attente de la stabilisation des services (10s)..."
sleep 10

echo "🔄 Redémarrage de sécurité du Load Balancer..."
docker restart vnf-lb

echo "✅ Déploiement terminé ! Testez avec : curl -v http://localhost:8080"
