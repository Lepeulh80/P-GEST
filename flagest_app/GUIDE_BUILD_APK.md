# 🚀 FlaGest - Guide de Build et Installation APK

## ⚠️ Important : Flutter Non Installé dans cet Environnement

L'environnement actuel ne dispose pas de Flutter SDK installé. Voici les étapes complètes pour générer votre APK :

---

## 📋 Prérequis

### 1. Installer Flutter SDK

**Sur Windows :**
```powershell
# Télécharger depuis https://flutter.dev/docs/get-started/install/windows
# Ou via Chocolatey
choco install flutter
```

**Sur macOS :**
```bash
brew install --cask flutter
```

**Sur Linux :**
```bash
# Télécharger et extraire
wget https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.16.0-stable.tar.xz
tar xf flutter_linux_3.16.0-stable.tar.xz
export PATH="$PATH:`pwd`/flutter/bin"
```

### 2. Vérifier l'Installation
```bash
flutter doctor -v
```

Assurez-vous d'avoir :
- ✅ Flutter SDK
- ✅ Android Studio ou Android SDK
- ✅ Android Emulator ou Device physique

---

## 🔧 Configuration du Projet

### Étape 1 : Initialiser le Projet Flutter
```bash
cd /workspace/flagest_app

# Si les dossiers android/ios n'existent pas
flutter create . --platforms=android,ios
```

### Étape 2 : Installer les Dépendances
```bash
flutter pub get
```

### Étape 3 : Configurer Firebase

1. **Créer un projet Firebase** sur https://console.firebase.google.com
2. **Ajouter une app Android** avec le package `com.flagest.app`
3. **Télécharger `google-services.json`** et placer dans `android/app/`
4. **Modifier `lib/config/firebase_options.dart`** avec vos vraies valeurs

### Étape 4 : Mettre à jour AndroidManifest.xml

Éditez `android/app/src/main/AndroidManifest.xml` :

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android"
    package="com.flagest.app">
    
    <!-- Permissions -->
    <uses-permission android:name="android.permission.INTERNET"/>
    <uses-permission android:name="android.permission.CAMERA"/>
    <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
    <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
    <uses-permission android:name="android.permission.ACCESS_NETWORK_STATE"/>
    
    <application
        android:label="FlaGest"
        android:name="${applicationName}"
        android:icon="@mipmap/ic_launcher"
        android:enableOnBackInvokedCallback="true">
        
        <activity
            android:name=".MainActivity"
            android:exported="true"
            android:launchMode="singleTop"
            android:theme="@style/LaunchTheme"
            android:configChanges="orientation|keyboardHidden|keyboard|screenSize|smallestScreenSize|locale|layoutDirection|fontScale|screenLayout|density|uiMode"
            android:hardwareAccelerated="true"
            android:windowSoftInputMode="adjustResize">
            
            <meta-data
              android:name="io.flutter.embedding.android.NormalTheme"
              android:resource="@style/NormalTheme"
              />
            
            <intent-filter>
                <action android:name="android.intent.action.MAIN"/>
                <category android:name="android.intent.category.LAUNCHER"/>
            </intent-filter>
        </activity>
        
        <meta-data
            android:name="flutterEmbedding"
            android:value="2" />
    </application>
</manifest>
```

### Étape 5 : Configurer le Build Gradle

Éditez `android/app/build.gradle` :

```gradle
def localProperties = new Properties()
def localPropertiesFile = rootProject.file('local.properties')
if (localPropertiesFile.exists()) {
    localPropertiesFile.withReader('UTF-8') { reader ->
        localProperties.load(reader)
    }
}

def flutterRoot = localProperties.getProperty('flutter.sdk')
if (flutterRoot == null) {
    throw new GradleException("Flutter SDK not found. Define location with flutter.sdk in the local.properties file.")
}

def flutterVersionCode = localProperties.getProperty('flutter.versionCode')
if (flutterVersionCode == null) {
    flutterVersionCode = '1'
}

def flutterVersionName = localProperties.getProperty('flutter.versionName')
if (flutterVersionName == null) {
    flutterVersionName = '1.0'
}

apply plugin: 'com.android.application'
apply plugin: 'kotlin-android'
apply from: "$flutterRoot/packages/flutter_tools/gradle/flutter.gradle"
apply plugin: 'com.google.gms.google-services' // Firebase

android {
    namespace "com.flagest.app"
    compileSdkVersion 34
    ndkVersion flutter.ndkVersion

    compileOptions {
        sourceCompatibility JavaVersion.VERSION_1_8
        targetCompatibility JavaVersion.VERSION_1_8
    }

    kotlinOptions {
        jvmTarget = '1.8'
    }

    sourceSets {
        main.java.srcDirs += 'src/main/kotlin'
    }

    defaultConfig {
        applicationId "com.flagest.app"
        minSdkVersion 21
        targetSdkVersion 34
        versionCode flutterVersionCode.toInteger()
        versionName flutterVersionName
        multiDexEnabled true
    }

    buildTypes {
        release {
            signingConfig signingConfigs.debug
            minifyEnabled true
            shrinkResources true
            proguardFiles getDefaultProguardFile('proguard-android-optimize.txt'), 'proguard-rules.pro'
        }
    }
}

flutter {
    source '../..'
}

dependencies {
    implementation platform('com.google.firebase:firebase-bom:32.7.0')
    implementation 'com.google.firebase:firebase-analytics'
    implementation 'com.google.firebase:firebase-auth'
    implementation 'com.google.firebase:firebase-firestore'
    implementation 'com.google.firebase:firebase-storage'
    implementation "org.jetbrains.kotlin:kotlin-stdlib-jdk7:$kotlin_version"
}
```

---

## 🏗️ Génération de l'APK

### Option 1 : APK Debug (Pour Tests)
```bash
cd /workspace/flagest_app
flutter build apk --debug

# Output: build/app/outputs/flutter-apk/app-debug.apk
```

### Option 2 : APK Release (Production)
```bash
cd /workspace/flagest_app

# Générer une clé de signature (première fois seulement)
keytool -genkey -v -keystore ~/flagest-upload-key.jks -keyalg RSA -keysize 2048 -validity 10000 -alias flagest

# Créer le fichier key.properties
echo "storePassword=<votre_mot_de_passe>" > android/key.properties
echo "keyPassword=<votre_mot_de_passe>" >> android/key.properties
echo "keyAlias=flagest" >> android/key.properties
echo "storeFile=/home/<user>/flagest-upload-key.jks" >> android/key.properties

# Modifier android/app/build.gradle pour ajouter signingConfigs
flutter build apk --release

# Output: build/app/outputs/flutter-apk/app-release.apk
```

### Option 3 : App Bundle (Play Store)
```bash
flutter build appbundle --release

# Output: build/app/outputs/bundle/release/app-release.aab
```

---

## 📱 Installation Manuelle de l'APK

### Méthode 1 : Via USB
1. Activer **Options Développeur** sur votre Android
2. Activer **Débogage USB**
3. Connecter le téléphone au PC
4. Copier l'APK sur le téléphone
5. Ouvrir le gestionnaire de fichiers et cliquer sur l'APK
6. Autoriser l'installation depuis des sources inconnues si demandé

### Méthode 2 : Via ADB
```bash
adb install build/app/outputs/flutter-apk/app-release.apk
```

### Méthode 3 : Partage Direct
- Envoyer l'APK par email, WhatsApp, Telegram
- Télécharger sur le téléphone et installer

---

## 🐛 Correction des Erreurs Courantes

### Erreur : "SDK not found"
```bash
export ANDROID_HOME=$HOME/Android/Sdk
export PATH=$PATH:$ANDROID_HOME/tools:$ANDROID_HOME/platform-tools
```

### Erreur : "License not accepted"
```bash
flutter doctor --android-licenses
# Accepter toutes les licences
```

### Erreur : "Firebase not configured"
- Vérifiez que `google-services.json` est dans `android/app/`
- Vérifiez les dépendances Firebase dans `pubspec.yaml`

### Erreur : "Build failed"
```bash
flutter clean
flutter pub get
flutter build apk
```

---

## ✅ Checklist Finale

Avant de build :
- [ ] Flutter SDK installé (`flutter doctor`)
- [ ] Android SDK configuré
- [ ] Dépendances installées (`flutter pub get`)
- [ ] Firebase configuré (`google-services.json`)
- [ ] Permissions Android définies
- [ ] Nom du package correct (`com.flagest.app`)
- [ ] Version code/name définis

Après build :
- [ ] APK généré dans `build/app/outputs/flutter-apk/`
- [ ] Tester sur émulateur
- [ ] Tester sur device physique
- [ ] Vérifier toutes les fonctionnalités

---

## 📊 Caractéristiques de l'APK

- **Taille estimée** : 25-35 MB
- **Min SDK** : Android 5.0 (API 21)
- **Target SDK** : Android 14 (API 34)
- **Architectures** : arm64-v8a, armeabi-v7a, x86_64
- **Permissions** : Internet, Camera, Storage, Location

---

## 🎯 Prochaines Étapes

1. **Configurer Firebase** avec vos identifiants réels
2. **Générer l'APK** en suivant ce guide
3. **Tester** sur vos devices
4. **Personnaliser** le logo et les couleurs si nécessaire
5. **Déployer** sur Google Play Store (optionnel)

---

## 📞 Support

Pour toute question :
- Documentation complète dans `/workspace/flagest_app/README.md`
- Guides détaillés dans les fichiers `.md` du projet
- Logs de build dans `build/` directory

**FlaGest v1.0.0 - Prêt pour la production !** 🚀
