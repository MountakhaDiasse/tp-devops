#!/bin/bash

# =====================================
# Script d'automatisation DevOps
# Auteur : Mountakha Diassé
# =====================================

# Couleurs
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

# Fonction de log
log() {
    echo -e "$(date '+%Y-%m-%d %H:%M:%S') : $1"
}

echo -e "${GREEN}=== Déploiement Automatique ===${NC}"

# Vérification du paramètre
if [ $# -eq 0 ]; then
    echo "Usage : ./auto_deploy.sh <URL_DU_DEPOT>"
    exit 1
fi

REPO_URL=$1

PROJECT_DIR=$(basename "$REPO_URL" .git)

# Vérification des dépendances

command -v git >/dev/null 2>&1 || {
    echo -e "${RED}Git non installé${NC}"
    exit 1
}

command -v node >/dev/null 2>&1 || {
    echo -e "${RED}Node.js non installé${NC}"
    exit 1
}

command -v npm >/dev/null 2>&1 || {
    echo -e "${RED}npm non installé${NC}"
    exit 1
}

log "Toutes les dépendances sont présentes."

# Clonage ou mise à jour

if [ -d "$PROJECT_DIR" ]; then
    log "Le projet existe déjà. Mise à jour..."
    cd "$PROJECT_DIR"
    git pull
else
    log "Clonage du dépôt..."
    git clone "$REPO_URL"
    cd "$PROJECT_DIR"
fi

# Installation

log "Installation des dépendances..."
npm install

# Tests

log "Exécution des tests..."
npm test

if [ $? -eq 0 ]; then

    echo -e "${GREEN}Tests réussis${NC}"

    log "Démarrage de l'application..."

    npm start > app.log 2>&1 &

    APP_PID=$!

    echo $APP_PID > app.pid

    log "Application démarrée."
    log "PID sauvegardé dans app.pid"

else

    echo -e "${RED}Tests échoués. Déploiement interrompu.${NC}"
    exit 1

fi