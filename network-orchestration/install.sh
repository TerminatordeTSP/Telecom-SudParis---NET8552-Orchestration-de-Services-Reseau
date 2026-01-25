#!/bin/bash

# Nom de l'environnement virtuel
VENV_NAME="venv_opera"

echo "🚀 Démarrage de l'installation (Mode Hacker Python 3.12)..."

# 1. Vérification de Python
if ! command -v python3 &> /dev/null; then
    echo "❌ Python3 n'est pas installé."
    exit 1
fi

# 2. Création de l'environnement virtuel
if [ ! -d "$VENV_NAME" ]; then
    echo "📦 Création de l'environnement virtuel '$VENV_NAME'..."
    python3 -m venv $VENV_NAME
else
    echo "✅ L'environnement virtuel existe déjà."
fi

# 3. Activation
source $VENV_NAME/bin/activate
pip install --upgrade pip

# 4. Installation des dépendances
echo "⬇️  Installation des librairies saines..."

# A. Bases
pip install wheel setuptools

# B. Dépendances standards (Ansible, Docker, PyYAML récent)
pip install -r requirements.txt

# C. LE HACK : Installation forcée des composants Opera
# On ignore les dépendances pour contourner le conflit PyYAML
echo "⚠️  Installation forcée de Opera & Parser (Bypass versions)..."
pip install opera-tosca-parser --no-deps
pip install opera==0.7.0 --no-deps

# 5. LE PATCH DICTDEPTH
SITE_PACKAGES=$(python3 -c "import site; print(site.getsitepackages()[0])")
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

# 6. Installation de la collection Ansible Docker
echo "🐳 Installation de la collection Ansible Docker..."
TARGET_DIR="$HOME/.ansible/collections/ansible_collections/community"
mkdir -p "$TARGET_DIR"

if [ ! -d "$TARGET_DIR/docker" ]; then
    if command -v git &> /dev/null; then
        git clone https://github.com/ansible-collections/community.docker.git "$TARGET_DIR/docker"
        echo "✅ Collection installée via Git."
    else
        echo "⚠️  Git absent. Tentative via Galaxy..."
        ansible-galaxy collection install community.docker
    fi
else
    echo "✅ La collection Docker est déjà installée."
fi

echo " "
echo "🎉 Installation terminée !"
echo "👉 Pour lancer le projet : ./start.sh"
