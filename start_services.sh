#!/bin/bash

echo "🚀 Lancement des services Bc1Hunter avec Screen"
echo "=============================================="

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

# Vérifier si screen est installé
if ! command -v screen &> /dev/null; then
    print_error "Screen n'est pas installé. Installation en cours..."
    sudo apt update
    sudo apt install screen -y
fi

# Aller dans le dossier du projet
cd /home/ludovic/Bureau/bc1hunter-bot

# Vérifier si le bot est compilé
if [ ! -f "bc1hunter" ]; then
    print_error "Le bot n'est pas compilé. Compilation en cours..."
    go build -o bc1hunter main.go
    chmod +x bc1hunter
fi

# Vérifier la configuration
if [ ! -f "bot.conf" ]; then
    print_error "bot.conf non trouvé! Veuillez configurer le bot d'abord."
    exit 1
fi

# Tuer les sessions existantes si elles existent
print_status "Nettoyage des sessions existantes..."
screen -S bc1hunter-auto -X quit 2>/dev/null || true
screen -S bc1hunter-server -X quit 2>/dev/null || true

# Lancer le mode auto
print_status "Lancement du mode automatique..."
screen -dmS bc1hunter-auto bash -c "cd /home/ludovic/Bureau/bc1hunter-bot && ./bc1hunter --auto; exec bash"

# Attendre un peu
sleep 2

# Lancer le serveur
print_status "Lancement du serveur web..."
screen -dmS bc1hunter-server bash -c "cd /home/ludovic/Bureau/bc1hunter-bot && ./bc1hunter --server; exec bash"

# Attendre un peu
sleep 2

# Vérifier que les sessions sont actives
print_status "Vérification des sessions..."
screen -ls

print_success "Services lancés avec succès!"
echo ""
echo "📋 Commandes utiles:"
echo "  screen -ls                    # Lister les sessions"
echo "  screen -r bc1hunter-auto      # Reconnecter au mode auto"
echo "  screen -r bc1hunter-server    # Reconnecter au serveur"
echo "  screen -S bc1hunter-auto -X quit    # Arrêter le mode auto"
echo "  screen -S bc1hunter-server -X quit  # Arrêter le serveur"
echo ""
echo "💡 Pour détacher une session: Ctrl+A puis D"
echo "💡 Pour quitter une session: Ctrl+A puis K" 