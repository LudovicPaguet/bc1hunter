#!/bin/bash

echo "🛑 Arrêt des services Bc1Hunter"
echo "=============================="

# Couleurs
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

print_status() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Arrêter le mode auto
print_status "Arrêt du mode automatique..."
if screen -list | grep -q "bc1hunter-auto"; then
    screen -S bc1hunter-auto -X quit
    print_success "Mode automatique arrêté"
else
    print_warning "Session mode automatique non trouvée"
fi

# Arrêter le serveur
print_status "Arrêt du serveur web..."
if screen -list | grep -q "bc1hunter-server"; then
    screen -S bc1hunter-server -X quit
    print_success "Serveur web arrêté"
else
    print_warning "Session serveur web non trouvée"
fi

# Vérifier qu'il ne reste plus de sessions
print_status "Vérification des sessions restantes..."
screen -ls

print_success "Tous les services ont été arrêtés!" 