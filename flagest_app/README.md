# 📱 FlaGest - Application de Gestion Commerciale Multi-Magasins

**Version:** 1.0.0  
**Plateformes:** Android, iOS, Web  
**Framework:** Flutter 3.x  

---

## 🎯 Présentation

**FlaGest** est une application de gestion commerciale complète et moderne conçue pour les magasins de matériel électronique et de quincaillerie. Elle offre une solution tout-en-un pour gérer vos ventes, stocks, factures, clients et fournisseurs avec une interface unique et attractive inspirée des meilleures applications du marché (Payme, Square, Shopify).

### ✨ Fonctionnalités Principales

#### 🏪 Module Multi-Magasins
- Gestion illimitée de points de vente
- Sélection rapide de magasin actif
- Devise spécifique par magasin
- Logo personnalisé par magasin
- Paramètres indépendants par magasin

#### 💰 Ventes & Facturation
- Point de vente (POS) rapide et intuitif
- Génération de factures PDF professionnelles
- Envoi de factures par email
- Impression et partage
- Types de documents: Facture, Proforma, Bon de Livraison, Avoir
- Paiements multiples (Espèces, Mobile Money, Carte, etc.)
- Calcul automatique TVA, remises, totaux

#### 📦 Gestion des Stocks
- Catalogue produits multi-catégories
- Codes-barres & QR Codes
- Seuils d'alerte de stock faible
- Prix achat/vente avec marges
- Unités multiples (pièce, kg, litre...)
- Mouvements de stock tracés

#### 👥 CRM Léger
- Gestion clients et fournisseurs
- Informations complètes (N° fiscal, RCCM, contacts)
- Conditions de paiement (comptant, crédit 30/60/90j)
- Limites de crédit et suivi des soldes
- Historique des transactions

#### 📊 Tableau de Bord & Rapports
- Statistiques en temps réel (CA, encaissé, à recouvrer)
- Graphiques d'évolution des ventes
- Top produits vendus
- Alertes stock faible
- Clients avec dettes
- Marge bénéficiaire
- Filtres par période personnalisable

#### 💳 Gestion des Dettes
- Suivi des créances clients
- Échéances de paiement
- Alertes factures échues
- Paiements partiels
- Historique complet

---

## 🚀 Installation et Configuration

### Prérequis

- **Flutter SDK:** >= 3.0.0 < 4.0.0
- **Dart SDK:** >= 3.0.0
- **Android Studio** ou **VS Code**
- **Xcode** (pour iOS sur macOS)
- **Compte Firebase**

### 1. Cloner le Projet

```bash
cd /workspace/flagest_app
```

### 2. Installer les Dépendances

```bash
flutter pub get
```

### 3. Configurer Firebase

#### Étape 3.1: Créer un Projet Firebase

1. Rendez-vous sur [Firebase Console](https://console.firebase.google.com)
2. Créez un nouveau projet nommé `flagest-app`
3. Activez les services suivants:
   - **Authentication** (Email/Password, Google Sign-In)
   - **Firestore Database**
   - **Cloud Storage** (pour les logos et images)

#### Étape 3.2: Ajouter les Applications

**Pour Android:**
1. Dans Firebase Console → Project Settings → Add App → Android
2. Package name: `com.flagest.app`
3. Téléchargez `google-services.json`
4. Placez-le dans `android/app/google-services.json`

**Pour iOS:**
1. Dans Firebase Console → Project Settings → Add App → iOS
2. Bundle ID: `com.flagest.app`
3. Téléchargez `GoogleService-Info.plist`
4. Placez-le dans `ios/Runner/GoogleService-Info.plist`

#### Étape 3.3: Mettre à Jour la Configuration

Modifiez le fichier `lib/config/firebase_options.dart` avec vos vraies valeurs Firebase:

```dart
class FirebaseConfig {
  static const String apiKey = 'VOTRE_API_KEY';
  static const String appId = 'VOTRE_APP_ID';
  static const String messagingSenderId = 'VOTRE_SENDER_ID';
  static const String projectId = 'VOTRE_PROJECT_ID';
  static const String storageBucket = 'VOTRE_BUCKET';
}
```

#### Étape 3.4: Configurer les Règles de Sécurité Firestore

Dans Firebase Console → Firestore Database → Rules, copiez les règles fournies dans `lib/config/firebase_options.dart`.

#### Étape 3.5: Activer les Méthodes d'Authentification

Dans Firebase Console → Authentication → Sign-in method:
- Activez **Email/Password**
- Activez **Google** (nécessite un SHA-1 certificate pour Android)

### 4. Exécuter l'Application

```bash
# Pour Android
flutter run

# Pour iOS (macOS uniquement)
flutter run -d ios

# Pour Web
flutter run -d chrome

# Mode release
flutter build apk --release
flutter build ios --release
```

---

## 🏗️ Architecture du Projet

```
lib/
├── config/                    # Configuration Firebase et environnement
│   └── firebase_options.dart
├── core/                      # Couche de base
│   ├── constants/             # Constantes globales
│   ├── design_system/         # Design system (couleurs, thèmes, typo)
│   ├── routes/                # Navigation et routing
│   └── theme/                 # Thèmes clair/sombre
├── data/                      # Couche données
│   ├── database.dart          # Configuration Hive & SQLite
│   └── models/                # Modèles de données
├── domain/                    # Règles métier
│   └── entities/              # Entités métier
├── presentation/              # Interface utilisateur
│   ├── screens/               # Écrans de l'application
│   └── widgets/               # Widgets réutilisables
├── providers/                 # State Management (Provider)
├── services/                  # Services métier
│   ├── auth_service.dart      # Authentification Firebase
│   ├── store_service.dart     # Gestion multi-magasins
│   ├── database_service.dart  # CRUD local et cloud
│   └── invoice_service.dart   # Génération PDF et email
├── utils/                     # Utilitaires
└── widgets/                   # Widgets partagés
```

---

## 🎨 Design System

### Couleurs Signature

- **Primaire:** Indigo (#6366F1) → Cyan (#06B6D4)
- **Secondaire:** Violet (#8B5CF6)
- **Succès:** Vert Émeraude (#10B981)
- **Avertissement:** Orange (#F59E0B)
- **Erreur:** Rouge (#EF4444)

### Typographie

- **Police:** Poppins (Google Fonts)
- **Hiérarchie:** H1, H2, H3, H4, Body, Caption, Button

### Thèmes

- **Mode Clair:** Fond blanc, texte sombre, accents colorés
- **Mode Sombre:** Fond sombre, texte clair, accents néon

---

## 🔐 Système d'Authentification et Rôles

### Rôles Utilisateurs

| Rôle | Permissions |
|------|-------------|
| **ADMIN** | Accès complet à toutes les fonctionnalités |
| **MANAGER** | Vue et édition globale, suppression limitée |
| **VENDEUR** | Création de ventes, vue produits et clients |
| **MAGASINIER** | Gestion des stocks, vue produits |
| **COMPTABLE** | Gestion factures, rapports, exports |

### Permissions

Chaque rôle dispose de permissions spécifiques configurées dans Firestore. Le système vérifie les permissions avant chaque action critique.

---

## 📂 Collections Firestore

### Structure de la Base de Données

```
flagest-app/
├── users/                    # Profils utilisateurs
│   └── {userId}/
│       ├── email
│       ├── displayName
│       ├── role
│       ├── permissions[]
│       ├── storeId
│       └── ...
├── stores/                   # Magasins
│   └── {storeId}/
│       ├── name
│       ├── code
│       ├── address
│       ├── currency
│       ├── logoUrl
│       └── settings{}
├── products/                 # Produits
│   └── {productId}/
│       ├── name
│       ├── categoryId
│       ├── price
│       ├── stock
│       ├── barcode
│       └── storeId
├── categories/               # Catégories
├── contacts/                 # Clients & Fournisseurs
├── invoices/                 # Factures et documents
├── payments/                 # Paiements
├── stock_movements/          # Mouvements de stock
└── settings/                 # Paramètres globaux
```

---

## 🛠️ Technologies Utilisées

### State Management
- **Provider** - Gestion d'état principale
- **ChangeNotifier** - Réactivité

### Base de Données
- **Firebase Firestore** - Cloud database temps réel
- **Hive** - Base locale rapide (mode offline)
- **SQLite** - Stockage structuré local

### UI & Design
- **Google Fonts** - Police Poppins
- **Flutter SVG** - Icons vectoriels
- **Lottie** - Animations
- **Shimmer** - Effets de chargement

### Navigation
- **GoRouter** - Routing déclaratif

### Facturation
- **PDF** - Génération de documents
- **Printing** - Impression native
- **Mailer** - Envoi d'emails

### Authentification
- **Firebase Auth** - Email/Password, Google Sign-In
- **Google Sign-In** - Connexion sociale

### Utilitaires
- **UUID** - Génération d'IDs uniques
- **Decimal** - Calculs précis
- **Money2** - Gestion monétaire
- **Connectivity Plus** - Détection réseau
- **Share Plus** - Partage de documents

---

## 📱 Captures d'Écran (À Venir)

- Splash Screen animée
- Login avec Google Sign-In
- Dashboard avec graphiques
- Point de vente (POS)
- Gestion des stocks
- Liste des factures
- CRM Clients/Fournisseurs
- Sélecteur de magasin

---

## 🔧 Personnalisation

### Changer les Couleurs

Modifiez `lib/core/design_system/design_system.dart`:

```dart
static const Color primary = Color(0xFF6366F1); // Votre couleur
static const Color secondary = Color(0xFF06B6D4); // Votre couleur
```

### Ajouter des Devises

Dans `lib/core/constants/app_constants.dart`:

```dart
static const List<String> supportedCurrencies = ['USD', 'CDF', 'EUR', 'XAF'];
```

### Modifier les Rôles

Dans `AppConstants.rolePermissions`:

```dart
static const Map<String, List<String>> rolePermissions = {
  'ADMIN': ['ALL'],
  'NOUVEAU_ROLE': ['PERMISSION_1', 'PERMISSION_2'],
};
```

---

## 🐛 Dépannage

### Erreur Firebase Initialization

```
FirebaseException: No Firebase App '[DEFAULT]' has been created
```

**Solution:** Vérifiez que `google-services.json` est bien placé dans `android/app/` et que `Firebase.initializeApp()` est appelé dans `main.dart`.

### Erreur de Build Android

```
Could not resolve com.google.gms:google-services
```

**Solution:** 
1. Vérifiez votre connexion internet
2. Exécutez `flutter clean`
3. Exécutez `flutter pub get`
4. Rebuild: `flutter build apk`

### Problème de Permissions Android

Ajoutez dans `android/app/src/main/AndroidManifest.xml`:

```xml
<uses-permission android:name="android.permission.INTERNET"/>
<uses-permission android:name="android.permission.CAMERA"/>
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
```

---

## 📝 Licence

Ce projet est propriétaire et confidentiel. Tous droits réservés © 2024 FlaGest.

---

## 👨‍💻 Support

Pour toute question ou assistance:
- 📧 Email: support@flagest.com
- 📱 Téléphone: +243 XX XXX XXXX
- 🌐 Site web: www.flagest.com

---

**Développé avec ❤️ en Flutter pour Android & iOS**
