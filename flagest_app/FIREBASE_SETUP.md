# Guide de Configuration Firebase pour FlaGest

Ce guide vous accompagne pas à pas dans la configuration de Firebase pour votre application FlaGest.

## 📋 Prérequis

- Un compte Google
- Flutter SDK installé
- Accès terminal/command line

---

## Étape 1: Créer un Projet Firebase

### 1.1 Accéder à la Console Firebase

Rendez-vous sur [https://console.firebase.google.com](https://console.firebase.google.com) et connectez-vous avec votre compte Google.

### 1.2 Créer un Nouveau Projet

1. Cliquez sur **"Ajouter un projet"** (ou "+ Add project")
2. Nom du projet: `flagest-app` (ou votre choix)
3. Cliquez sur **Continuer**
4. (Optionnel) Activer Google Analytics
5. Cliquez sur **Créer un projet**
6. Attendez la création (environ 30 secondes)
7. Cliquez sur **Continuer**

---

## Étape 2: Ajouter l'Application Android

### 2.1 Enregistrer l'App Android

1. Dans la console Firebase, cliquez sur l'icône **Android** (🤖)
2. Package name: `com.flagest.app`
3. Surnom de l'app: `FlaGest Android` (optionnel)
4. Cliquez sur **Enregistrer l'application**

### 2.2 Télécharger google-services.json

1. Après l'enregistrement, cliquez sur **Télécharger google-services.json**
2. Placez ce fichier dans: `flagest_app/android/app/google-services.json`

### 2.3 Obtenir le SHA-1 (Pour Google Sign-In)

**Sur Windows:**
```bash
cd android
gradlew signingReport
```

**Sur macOS/Linux:**
```bash
cd android
./gradlew signingReport
```

Copiez le SHA-1 affiché et ajoutez-le dans Firebase:
1. Dans Firebase Console → Project Settings → Your apps
2. Cliquez sur **Add fingerprint**
3. Collez le SHA-1 et sauvegardez

---

## Étape 3: Ajouter l'Application iOS (Optionnel)

### 3.1 Enregistrer l'App iOS

1. Cliquez sur l'icône **iOS** (🍎)
2. Bundle ID: `com.flagest.app`
3. Surnom: `FlaGest iOS` (optionnel)
4. Cliquez sur **Enregistrer l'application**

### 3.2 Télécharger GoogleService-Info.plist

1. Téléchargez **GoogleService-Info.plist**
2. Ouvrez Xcode → ios/Runner.xcworkspace
3. Faites glisser le fichier dans le projet Runner (dans Xcode)
4. Cochez "Copy items if needed"

---

## Étape 4: Configurer Firestore Database

### 4.1 Activer Firestore

1. Dans le menu gauche, cliquez sur **Build** → **Firestore Database**
2. Cliquez sur **Créer une base de données**
3. Choisissez le mode: **Mode production** (recommandé) ou **Mode test**
4. Sélectionnez l'emplacement: `europe-west1` (Belgique) ou plus proche
5. Cliquez sur **Activer**

### 4.2 Configurer les Règles de Sécurité

1. Allez dans l'onglet **Rules**
2. Remplacez le contenu par défaut par les règles suivantes:

```javascript
rules_version = '2';
service cloud.firestore {
  match /databases/{database}/documents {
    
    // Fonctions helper
    function isAuthenticated() {
      return request.auth != null;
    }
    
    function isOwner(userId) {
      return isAuthenticated() && request.auth.uid == userId;
    }
    
    function isAdmin() {
      return isAuthenticated() && 
             get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'ADMIN';
    }
    
    // Users
    match /users/{userId} {
      allow read: if isAuthenticated() && (isOwner(userId) || isAdmin());
      allow create: if isOwner(userId);
      allow update: if isOwner(userId) || isAdmin();
      allow delete: if isAdmin();
    }
    
    // Stores
    match /stores/{storeId} {
      allow read: if isAuthenticated();
      allow create: if isAdmin();
      allow update: if isAdmin();
      allow delete: if isAdmin();
    }
    
    // Products
    match /products/{productId} {
      allow read: if isAuthenticated();
      allow create: if isAuthenticated() && 
                     (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER', 'MAGASINIER']);
      allow update: if isAuthenticated() && 
                     (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER', 'MAGASINIER']);
      allow delete: if isAdmin();
    }
    
    // Categories
    match /categories/{categoryId} {
      allow read: if isAuthenticated();
      allow write: if isAuthenticated() && 
                    (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER']);
    }
    
    // Contacts
    match /contacts/{contactId} {
      allow read: if isAuthenticated();
      allow create: if isAuthenticated() && 
                     (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER', 'VENDEUR']);
      allow update: if isAuthenticated() && 
                     (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER', 'VENDEUR', 'COMPTABLE']);
      allow delete: if isAdmin();
    }
    
    // Invoices
    match /invoices/{invoiceId} {
      allow read: if isAuthenticated();
      allow create: if isAuthenticated() && 
                     (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER', 'VENDEUR']);
      allow update: if isAuthenticated() && 
                     (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER', 'VENDEUR', 'COMPTABLE']);
      allow delete: if isAdmin();
    }
    
    // Payments
    match /payments/{paymentId} {
      allow read: if isAuthenticated();
      allow create: if isAuthenticated() && 
                     (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER', 'VENDEUR', 'COMPTABLE']);
      allow update: if isAuthenticated() && 
                     (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER', 'COMPTABLE']);
      allow delete: if isAdmin();
    }
    
    // Stock Movements
    match /stock_movements/{movementId} {
      allow read: if isAuthenticated();
      allow create: if isAuthenticated() && 
                     (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER', 'MAGASINIER']);
      allow update: if isAuthenticated() && 
                     (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER']);
      allow delete: if isAdmin();
    }
    
    // Settings
    match /settings/{settingId} {
      allow read: if isAuthenticated();
      allow write: if isAdmin();
    }
  }
}
```

3. Cliquez sur **Publier**

---

## Étape 5: Configurer l'Authentification

### 5.1 Activer Email/Mot de Passe

1. Allez dans **Build** → **Authentication**
2. Cliquez sur **Commencer** (Get Started)
3. Onglet **Sign-in method**
4. Cliquez sur **Email/Password**
5. Activez **Email/Password**
6. (Optionnel) Activez **Email link**
7. Cliquez sur **Enregistrer**

### 5.2 Activer Google Sign-In

1. Toujours dans **Sign-in method**
2. Cliquez sur **Google**
3. Activez **Google**
4. Entrez votre email de support
5. Cliquez sur **Enregistrer**

---

## Étape 6: Configurer Cloud Storage (Optionnel)

Pour stocker les logos de magasins et images produits:

### 6.1 Activer Storage

1. Allez dans **Build** → **Storage**
2. Cliquez sur **Commencer**
3. Choisissez **Mode production**
4. Sélectionnez l'emplacement (même que Firestore)
5. Cliquez sur **Terminer**

### 6.2 Configurer les Règles Storage

Dans l'onglet **Rules**:

```javascript
rules_version = '2';
service firebase.storage {
  match /b/{bucket}/o {
    match /stores/{storeId}/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null &&
                     request.auth.uid in get(/databases/$(database)/documents/stores/$(storeId)).data.adminIds;
    }
    match /products/{productId}/{allPaths=**} {
      allow read: if true;
      allow write: if request.auth != null;
    }
  }
}
```

---

## Étape 7: Mettre à Jour le Code Flutter

### 7.1 Modifier firebase_options.dart

Ouvrez `lib/config/firebase_options.dart` et remplacez les valeurs:

```dart
class FirebaseConfig {
  static const String apiKey = 'AIzaSy...'; // Depuis Firebase Console
  static const String appId = '1:123456789:android:abc123';
  static const String messagingSenderId = '123456789';
  static const String projectId = 'flagest-app';
  static const String storageBucket = 'flagest-app.appspot.com';
}
```

**Où trouver ces valeurs:**
- Firebase Console → Project Settings → General
- Section "Your apps" → SDK setup and configuration

### 7.2 Installer les Dépendances

```bash
cd flagest_app
flutter pub get
```

### 7.3 Initialiser Firebase dans main.dart

Le fichier `lib/main.dart` contient déjà:

```dart
await Firebase.initializeApp();
```

---

## Étape 8: Tester la Configuration

### 8.1 Lancer l'Application

```bash
flutter run
```

### 8.2 Vérifications

- ✅ L'application se lance sans erreur Firebase
- ✅ L'écran de login s'affiche
- ✅ La connexion email/mot de passe fonctionne
- ✅ Le bouton Google Sign-In apparaît

---

## Étape 9: Créer le Premier Utilisateur Admin

### Option 1: Via l'Application

1. Lancez l'application
2. Inscrivez-vous avec email/mot de passe
3. Le premier utilisateur est automatiquement ADMIN

### Option 2: Manuellement dans Firestore

1. Firebase Console → Firestore Database
2. Collection: `users`
3. Ajoutez un document avec l'UID de l'utilisateur
4. Champs:
   - `email`: votre@email.com
   - `displayName`: Votre Nom
   - `role`: ADMIN
   - `permissions`: ['ALL']
   - `isActive`: true
   - `createdAt`: (timestamp)

---

## 🔧 Dépannage

### Erreur: "No Firebase App '[DEFAULT]' has been created"

**Solution:**
- Vérifiez que `google-services.json` est dans `android/app/`
- Vérifiez que `Firebase.initializeApp()` est appelé avant `runApp()`

### Erreur: "SHA-1 certificate not found"

**Solution:**
```bash
cd android
./gradlew signingReport
# Copiez le SHA-1 et ajoutez-le dans Firebase Console
```

### Erreur: "Permission denied" sur Firestore

**Solution:**
- Vérifiez les règles de sécurité Firestore
- Assurez-vous que l'utilisateur est authentifié
- Vérifiez le rôle de l'utilisateur dans Firestore

---

## 📞 Support

Besoin d'aide supplémentaire?
- Documentation Firebase: https://firebase.google.com/docs
- FlutterFire: https://firebase.flutter.dev/

---

**Configuration terminée! 🎉**

Votre application FlaGest est maintenant connectée à Firebase et prête à être utilisée.
