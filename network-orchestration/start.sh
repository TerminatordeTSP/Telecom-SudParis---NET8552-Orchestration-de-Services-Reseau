#!/bin/bash

# Arrêter le script immédiatement en cas d'erreur
set -e

VENV_NAME="venv_opera"

# --- FIX CRITIQUE ---
# On ajoute le dossier bin de l'environnement virtuel au PATH du système.
# Cela permet à Opera de trouver "ansible-playbook" sans qu'on ait besoin d'activer l'env.
export PATH="$PWD/$VENV_NAME/bin:$PATH"

# Vérification basique
if ! command -v opera &> /dev/null; then
    echo "❌ Erreur : L'environnement virtuel n'est pas chargé correctement."
    echo "👉 Avez-vous lancé ./install.sh ?"
    exit 1
fi

echo "🚀 Lancement de l'orchestration..."

# Permission socket Docker (au cas où)
sudo chmod 666 /var/run/docker.sock 2>/dev/null

# Lancement (plus besoin de chemin compliqué, car opera est dans le PATH maintenant)
opera deploy --clean-state service-chain.yaml -vvv

echo "⏳ Attente de la stabilisation des services (10s)..."
sleep 10

echo "🔄 Redémarrage de sécurité du Load Balancer..."
docker restart vnf-lb

echo "✅ Déploiement terminé ! Testez avec : curl -v http://localhost:8080"
