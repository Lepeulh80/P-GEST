// Configuration Firebase pour FlaGest
// 
// INSTRUCTIONS:
// 1. Créez un projet sur https://console.firebase.google.com
// 2. Ajoutez une application Android avec le package: com.flagest.app
// 3. Ajoutez une application iOS avec le bundle ID: com.flagest.app
// 4. Téléchargez google-services.json (Android) et GoogleService-Info.plist (iOS)
// 5. Placez google-services.json dans android/app/
// 6. Placez GoogleService-Info.plist dans ios/Runner/
// 7. Activez Authentication (Email/Password, Google)
// 8. Activez Firestore Database
// 9. Activez Storage (pour les logos et images)
//
// Règles de sécurité Firestore à configurer:
//
// rules_version = '2';
// service cloud.firestore {
//   match /databases/{database}/documents {
//     
//     // Fonction helper pour vérifier l'authentification
//     function isAuthenticated() {
//       return request.auth != null;
//     }
//     
//     // Fonction pour vérifier si l'utilisateur est owner du document
//     function isOwner(userId) {
//       return isAuthenticated() && request.auth.uid == userId;
//     }
//     
//     // Fonction pour vérifier le rôle admin
//     function isAdmin() {
//       return isAuthenticated() && 
//              get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'ADMIN';
//     }
//     
//     // Users - Chaque utilisateur peut lire son profil, admins peuvent tout voir
//     match /users/{userId} {
//       allow read: if isAuthenticated() && (isOwner(userId) || isAdmin());
//       allow create: if isOwner(userId);
//       allow update: if isOwner(userId) || isAdmin();
//       allow delete: if isAdmin();
//     }
//     
//     // Stores - Utilisateurs authentifiés peuvent lire, admins peuvent écrire
//     match /stores/{storeId} {
//       allow read: if isAuthenticated();
//       allow create: if isAdmin();
//       allow update: if isAdmin();
//       allow delete: if isAdmin();
//     }
//     
//     // Products - Lecture pour tous authentifiés, écriture selon permissions
//     match /products/{productId} {
//       allow read: if isAuthenticated();
//       allow create: if isAuthenticated() && 
//                      (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER', 'MAGASINIER']);
//       allow update: if isAuthenticated() && 
//                      (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER', 'MAGASINIER']);
//       allow delete: if isAuthenticated() && 
//                      get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'ADMIN';
//     }
//     
//     // Categories
//     match /categories/{categoryId} {
//       allow read: if isAuthenticated();
//       allow write: if isAuthenticated() && 
//                     (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER']);
//     }
//     
//     // Contacts (Clients & Fournisseurs)
//     match /contacts/{contactId} {
//       allow read: if isAuthenticated();
//       allow create: if isAuthenticated() && 
//                      (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER', 'VENDEUR']);
//       allow update: if isAuthenticated() && 
//                      (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER', 'VENDEUR', 'COMPTABLE']);
//       allow delete: if isAuthenticated() && 
//                      get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'ADMIN';
//     }
//     
//     // Invoices - Factures
//     match /invoices/{invoiceId} {
//       allow read: if isAuthenticated();
//       allow create: if isAuthenticated() && 
//                      (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER', 'VENDEUR']);
//       allow update: if isAuthenticated() && 
//                      (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER', 'VENDEUR', 'COMPTABLE']);
//       allow delete: if isAuthenticated() && 
//                      get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role == 'ADMIN';
//     }
//     
//     // Payments - Paiements
//     match /payments/{paymentId} {
//       allow read: if isAuthenticated();
//       allow create: if isAuthenticated() && 
//                      (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER', 'VENDEUR', 'COMPTABLE']);
//       allow update: if isAuthenticated() && 
//                      (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER', 'COMPTABLE']);
//       allow delete: if isAdmin();
//     }
//     
//     // Stock Movements - Mouvements de stock
//     match /stock_movements/{movementId} {
//       allow read: if isAuthenticated();
//       allow create: if isAuthenticated() && 
//                      (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER', 'MAGASINIER']);
//       allow update: if isAuthenticated() && 
//                      (get(/databases/$(database)/documents/users/$(request.auth.uid)).data.role in ['ADMIN', 'MANAGER']);
//       allow delete: if isAdmin();
//     }
//     
//     // Settings - Paramètres globaux
//     match /settings/{settingId} {
//       allow read: if isAuthenticated();
//       allow write: if isAdmin();
//     }
//   }
// }

class FirebaseConfig {
  // À remplacer par vos vraies valeurs Firebase
  static const String apiKey = 'VOTRE_API_KEY_FIREBASE';
  static const String appId = 'VOTRE_APP_ID';
  static const String messagingSenderId = 'VOTRE_SENDER_ID';
  static const String projectId = 'flagest-app';
  static const String storageBucket = 'flagest-app.appspot.com';
  
  // Configuration Android
  static const String androidPackageName = 'com.flagest.app';
  static const String androidSha1Cert = 'VOTRE_SHA1_CERTIFICATE';
  
  // Configuration iOS
  static const String iosBundleId = 'com.flagest.app';
  static const String iosClientId = 'VOTRE_CLIENT_ID_IOS';
  
  // Regions Firebase
  static const String firestoreRegion = 'europe-west1';
  static const String storageRegion = 'europe-west1';
  static const String functionsRegion = 'europe-west1';
}
