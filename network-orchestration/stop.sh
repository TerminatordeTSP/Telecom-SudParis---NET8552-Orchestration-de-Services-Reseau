#!/bin/bash
echo "🛑 Arrêt..."
# Commande exacte demandée page 5 [cite: 110, 219]
opera undeploy

#Suppression des conteneurs docker
docker rm -f vnf-firewall vnf-lb vnf-web 2>/dev/null
