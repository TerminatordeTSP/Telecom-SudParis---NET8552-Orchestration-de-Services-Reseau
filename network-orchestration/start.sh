#!/bin/bash
echo "🚀 Lancement de l'orchestration conforme au PDF..."
sudo chmod 666 /var/run/docker.sock 2>/dev/null

# On ajoute --clean-state (-c) pour forcer le redéploiement même après une erreur
opera deploy --clean-state service-chain.yaml
