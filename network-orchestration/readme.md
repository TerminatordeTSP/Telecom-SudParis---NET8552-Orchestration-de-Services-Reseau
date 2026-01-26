```markdown
# Orchestration de Services Réseau (xOpera / Docker)

Ce projet met en œuvre une chaîne de services réseau (SFC - Service Function Chaining) orchestrée par **xOpera** (basé sur le standard TOSCA) et **Ansible**.

Il déploie une infrastructure Docker composée de trois fonctions réseau virtualisées (VNF) :

1.  **Firewall** (Wallarm API Firewall)
2.  **Load Balancer** (HAProxy)
3.  **Web Server** (Nginx)

## 🏗 Architecture

Le trafic suit le chemin suivant :

```mermaid
graph LR
    User[Utilisateur] -- port 8080 --> FW[Firewall]
    FW -- port 80 --> LB[Load Balancer]
    LB -- port 80 --> Web[Web Server]

```

## 📋 Pré-requis Système

Le projet a été testé sur une machine **Ubuntu/Debian** vierge.
Avant de lancer les scripts, installez les outils de base :

```bash
sudo apt update
sudo apt install -y git python3-venv python3-pip docker.io docker-compose

```

> **Note :** Idéalement, ajoutez votre utilisateur au groupe docker : `sudo usermod -aG docker $USER` (nécessite une reconnexion).

---

## 🚀 Méthode 1 : Orchestration avec xOpera (Recommandé)

C'est la méthode principale du TP, utilisant TOSCA et Ansible.

### 1. Installation de l'environnement

Ce script configure l'environnement virtuel Python, patche les incompatibilités de versions et installe les collections Ansible.

```bash
chmod +x install.sh start.sh stop.sh
./install.sh

```

### 2. Démarrage

Ce script lance le déploiement TOSCA et gère automatiquement la stabilisation des services.

```bash
./start.sh

```

### 3. Arrêt

Pour nettoyer l'environnement orchestré :

```bash
./stop.sh

```

---

## 🐳 Méthode 2 : Déploiement Manuel (Docker Compose)

Si vous souhaitez tester l'infrastructure sans passer par l'orchestrateur xOpera, vous pouvez utiliser Docker Compose directement.

**Attention : Une étape manuelle est nécessaire.**

1. Lancer les conteneurs :
```bash
sudo docker-compose up -d

```


2. **⚠️ ÉTAPE CRITIQUE : Redémarrer le Load Balancer**
Au démarrage simultané, HAProxy démarre souvent avant que le serveur Web ne soit prêt et le marque comme "DOWN". Vous obtiendrez une erreur 503 si vous ne faites pas cette commande immédiatement après :
```bash
sudo docker restart vnf-lb

```


3. Pour arrêter cette méthode :
```bash
sudo docker-compose down

```



---

## ✅ Vérification et Test

Quelle que soit la méthode de déploiement choisie, testez l'accès au serveur web à travers la chaîne complète :

```bash
curl -v http://localhost:8080

```

Vous devriez recevoir une réponse **HTTP 200 OK** contenant le code HTML de Nginx.

## 📂 Structure du Projet

* `install.sh` : Initialisation de l'environnement (venv, dépendances).
* `start.sh` : Script de déploiement xOpera.
* `stop.sh` : Script de suppression xOpera.
* `service-chain.yaml` : Descripteur TOSCA de la topologie.
* `playbooks/` : Playbooks Ansible pour configurer les VNFs.
* `docker-compose.yml` : Définition alternative pour test rapide.
* `requirements.txt` : Liste des dépendances Python.

---

*Projet réalisé dans le cadre du cours Orchestration de Services Réseau - Télécom SudParis.*

```

```
