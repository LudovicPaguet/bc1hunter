#!/bin/bash

echo "🚀 Installation et lancement de Bc1Hunter Trading Bot"
echo "=================================================="

# Couleurs pour les messages
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Fonction pour afficher les messages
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

# 1. Vérifier si Go est installé
print_status "Vérification de Go..."
if ! command -v go &> /dev/null; then
    print_error "Go n'est pas installé. Installation en cours..."
    
    # Télécharger Go
    print_status "Téléchargement de Go 1.23.4..."
    wget https://go.dev/dl/go1.23.4.linux-amd64.tar.gz
    
    # Extraire Go
    print_status "Extraction de Go..."
    sudo tar -C /usr/local -xzf go1.23.4.linux-amd64.tar.gz
    
    # Ajouter au PATH
    echo 'export PATH=$PATH:/usr/local/go/bin' >> ~/.bashrc
    export PATH=$PATH:/usr/local/go/bin
    
    # Nettoyer
    rm go1.23.4.linux-amd64.tar.gz
    
    print_success "Go installé avec succès!"
else
    print_success "Go est déjà installé: $(go version)"
fi

# 2. Cloner le repository
print_status "Clonage du repository..."
if [ ! -d "bc1hunter" ]; then
    git clone https://github.com/LudovicPaguet/bc1hunter.git
    cd bc1hunter
else
    print_warning "Le dossier bc1hunter existe déjà. Mise à jour..."
    cd bc1hunter
    git pull origin master
fi

# 3. Installer les dépendances
print_status "Installation des dépendances..."
go mod tidy

# 4. Configuration
print_status "Configuration..."
if [ ! -f "bot.conf" ]; then
    if [ -f "bot.conf.example" ]; then
        cp bot.conf.example bot.conf
        print_warning "Fichier bot.conf créé à partir de bot.conf.example"
        print_warning "⚠️  IMPORTANT: Éditez bot.conf avec vos clés API avant de continuer!"
        echo ""
        echo "Configuration requise dans bot.conf:"
        echo "- EMAIL: votre email"
        echo "- MEXC_API_KEY: votre clé API MEXC"
        echo "- MEXC_SECRET_KEY: votre clé secrète MEXC"
        echo "- GUMROAD_API_TOKEN: votre token Gumroad"
        echo "- GUMROAD_PRODUCT_ID: votre product ID Gumroad"
        echo ""
        read -p "Appuyez sur Entrée après avoir configuré bot.conf..."
    else
        print_error "bot.conf.example non trouvé!"
        exit 1
    fi
else
    print_success "bot.conf existe déjà"
fi

# 5. Compilation
print_status "Compilation de l'application..."
go build -o bc1hunter main.go
chmod +x bc1hunter

if [ -f "bc1hunter" ]; then
    print_success "Compilation réussie!"
else
    print_error "Erreur lors de la compilation!"
    exit 1
fi

# 6. Menu de lancement
echo ""
echo "🎯 Bc1Hunter est prêt! Choisissez une option:"
echo "1) Lancer le mode automatique"
echo "2) Lancer le serveur web"
echo "3) Lancer les deux (mode auto + serveur)"
echo "4) Quitter"
echo ""

read -p "Votre choix (1-4): " choice

case $choice in
    1)
        print_status "Lancement du mode automatique..."
        ./bc1hunter --auto
        ;;
    2)
        print_status "Lancement du serveur web..."
        ./bc1hunter --server
        ;;
    3)
        print_status "Lancement du mode automatique en arrière-plan..."
        ./bc1hunter --auto &
        AUTO_PID=$!
        print_success "Mode auto lancé avec PID: $AUTO_PID"
        
        print_status "Lancement du serveur web..."
        ./bc1hunter --server
        ;;
    4)
        print_status "Au revoir!"
        exit 0
        ;;
    *)
        print_error "Choix invalide!"
        exit 1
        ;;
esac 