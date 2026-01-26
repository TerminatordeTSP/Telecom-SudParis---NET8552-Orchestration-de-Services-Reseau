#!/bin/bash

# Arrêter le script dès qu'une erreur survient
set -e

VENV_NAME="venv_opera"

echo "🚀 Démarrage de l'installation..."

# 1. Vérification des pré-requis SYSTÈME
# On vérifie si python3-venv est installé (nécessaire pour créer l'env)
dpkg -s python3-venv &> /dev/null || {
    echo "❌ ERREUR : Le paquet système 'python3-venv' est manquant."
    echo "👉 Lancez : sudo apt install python3-venv"
    exit 1
}

# On vérifie si Docker est installé
if ! command -v docker &> /dev/null; then
    echo "❌ ERREUR : Docker n'est pas installé."
    echo "👉 Lancez : sudo apt install docker.io"
    exit 1
}

# 2. Création de l'environnement virtuel
# On force la recréation pour être sûr qu'il est propre
if [ -d "$VENV_NAME" ]; then
    echo "🧹 Nettoyage de l'ancien environnement..."
    rm -rf "$VENV_NAME"
fi

echo "📦 Création de l'environnement virtuel '$VENV_NAME'..."
python3 -m venv $VENV_NAME

# DÉFINITION DES CHEMINS DIRECTS (Plus fiable que 'source activate')
PIP="$PWD/$VENV_NAME/bin/pip"
PYTHON="$PWD/$VENV_NAME/bin/python3"

# 3. Installation des dépendances
echo "⬇️  Installation des librairies..."

# Mise à jour de pip interne
$PIP install --upgrade pip wheel setuptools

# Installation des dépendances saines
$PIP install -r requirements.txt

# HACK : Installation forcée de xOpera (Bypass conflits PyYAML)
echo "⚠️  Installation forcée de Opera & Parser..."
$PIP install opera-tosca-parser --no-deps
$PIP install opera==0.7.0 --no-deps

# 4. LE PATCH DICTDEPTH
# On utilise le python de l'env pour trouver le chemin
SITE_PACKAGES=$($PYTHON -c "import site; print(site.getsitepackages()[0])")
if [ ! -f "$SITE_PACKAGES/dictdepth.py" ]; then
    echo "🔧 Application du patch 'dictdepth'..."
    cat << 'EOF' > "$SITE_PACKAGES/dictdepth.py"
def depth(d):
    if not isinstance(d, dict) or not d:
        return 0
    return max(depth(v) for v in d.values()) + 1
EOF
    echo "✅ Patch appliqué."
fi

# 5. Collection Ansible Docker
echo "🐳 Installation de la collection Ansible Docker..."
TARGET_DIR="$HOME/.ansible/collections/ansible_collections/community"
mkdir -p "$TARGET_DIR"

if [ ! -d "$TARGET_DIR/docker" ]; then
    if command -v git &> /dev/null; then
        git clone https://github.com/ansible-collections/community.docker.git "$TARGET_DIR/docker"
        echo "✅ Collection installée via Git."
    else
        echo "⚠️  Git absent. Tentative via Galaxy..."
        # On utilise l'ansible-galaxy de l'environnement virtuel !
        $PWD/$VENV_NAME/bin/ansible-galaxy collection install community.docker
    fi
else
    echo "✅ La collection Docker est déjà installée."
fi

echo " "
echo "🎉 Installation terminée !"
echo "👉 Pour lancer : ./start.sh"
