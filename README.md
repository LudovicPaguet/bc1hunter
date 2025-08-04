# Bc1Hunter - Trading Bot

Bc1Hunter est un bot de trading automatisé développé en Go pour les cryptomonnaies. Il supporte actuellement l'exchange MEXC et utilise l'API Gumroad pour la gestion des abonnements.

## 🚀 Fonctionnalités

- **Trading automatisé** sur MEXC
- **Gestion des abonnements** via Gumroad
- **Interface CLI** pour la gestion des cycles de trading
- **Export des données** en CSV et JSON
- **Notifications Telegram** (optionnel)
- **Base de données locale** avec Clover DB

## 📋 Prérequis

- Go 1.23 ou supérieur
- Compte MEXC avec API Key et Secret Key
- Abonnement Gumroad (pour l'authentification)

## 🛠️ Installation

1. **Cloner le repository**
   ```bash
   git clone https://github.com/LudovicPaguet/bc1hunter.git
   cd bc1hunter
   ```

2. **Installer les dépendances**
   ```bash
   go mod tidy
   ```

3. **Configurer l'application**
   ```bash
   cp bot.conf.example bot.conf
   # Éditer bot.conf avec vos clés API
   ```

## ⚙️ Configuration

Créez un fichier `bot.conf` avec la configuration suivante :

```env
EMAIL=votre_email@gmail.com
# GUMROAD
GUMROAD_API_TOKEN=votre_token_gumroad
GUMROAD_PRODUCT_ID=votre_product_id
# MEXC
EXCHANGE=MEXC
BUY_OFFSET=-1000
SELL_OFFSET=1000
PERCENT=7
MEXC_API_KEY=votre_api_key_mexc
MEXC_SECRET_KEY=votre_secret_key_mexc
AUTO_INTERVAL_NEW=480
AUTO_INTERVAL_UPDATE=59
TELEGRAM=1
TELEGRAM_BOT_TOKEN=votre_bot_token
TELEGRAM_CHAT_ID=votre_chat_id
```

## 🎯 Utilisation

### Compilation
```bash
go build -o bc1hunter main.go
```

### Commandes disponibles

```bash
# Nouveau cycle de trading
./bc1hunter --new

# Lister tous les cycles
./bc1hunter --list

# Lister les cycles par page
./bc1hunter --list-per-page

# Exporter les données
./bc1hunter --export

# Mode automatique
./bc1hunter --auto

# Afficher l'aide
./bc1hunter --help
```

## 📊 Structure du projet

```
bc1hunter/
├── commands/          # Logique des commandes CLI
├── database/          # Gestion de la base de données
├── exchanges/         # Intégrations des exchanges
├── tools/            # Utilitaires (Gumroad, etc.)
├── exports/          # Fichiers d'export (générés)
├── main.go           # Point d'entrée principal
├── go.mod            # Dépendances Go
├── go.sum            # Checksums des dépendances
├── bot.conf          # Configuration (à créer)
└── README.md         # Documentation
```

## 🔧 Développement

### Architecture

- **commands/**: Contient la logique métier des commandes CLI
- **database/**: Gestion de la base de données Clover DB
- **exchanges/**: Intégrations avec les exchanges (MEXC, etc.)
- **tools/**: Utilitaires comme l'intégration Gumroad

### Ajouter un nouvel exchange

1. Créer un nouveau fichier dans `exchanges/`
2. Implémenter l'interface `Exchange`
3. Ajouter la logique dans `commands/commands.go`

## 📈 Fonctionnalités avancées

### Mode automatique
Le bot peut fonctionner en mode automatique avec des intervalles configurables :
- `AUTO_INTERVAL_NEW`: Intervalle pour créer de nouveaux cycles
- `AUTO_INTERVAL_UPDATE`: Intervalle pour mettre à jour les cycles existants

### Notifications Telegram
Configurez votre bot Telegram pour recevoir des notifications en temps réel sur l'état de vos trades.

### Export des données
Le bot peut exporter vos données de trading en CSV et JSON pour analyse externe.

## 🔒 Sécurité

- **Ne partagez jamais** vos clés API
- **Utilisez des permissions limitées** pour vos clés API
- **Gardez votre `bot.conf`** en local et ne le committez pas

## 📝 Licence

Ce projet est privé et propriétaire. Tous droits réservés.

## 🤝 Support

Pour toute question ou problème, veuillez ouvrir une issue sur GitHub.

## 📄 Changelog

### v1.0.0-beta
- Version initiale du bot de trading
- Support MEXC
- Intégration Gumroad
- Interface CLI complète
- Mode automatique
- Export des données 