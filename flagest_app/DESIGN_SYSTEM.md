# 🎨 Design System FlaGest - Documentation Complète

## 📋 Vue d'ensemble

Le Design System de **FlaGest** a été conçu pour offrir une expérience utilisateur moderne, professionnelle et cohérente, inspirée des meilleures applications de gestion commerciale (Payme, Square, Shopify) avec une identité visuelle unique.

---

## 🎨 Palette de Couleurs

### Couleurs Principales

| Nom | Code | Usage |
|-----|------|-------|
| **Primary** | `#0066FF` | Bleu électrique - Actions principales, boutons, liens |
| **Primary Light** | `#3385FF` | États hover, variantes claires |
| **Primary Dark** | `#004CCC` | États active, ombres |

### Couleurs Secondaires

| Nom | Code | Usage |
|-----|------|-------|
| **Secondary** | `#06B6D4` | Cyan - Éléments secondaires, dégradés |
| **Accent** | `#8B5CF6` | Violet - Points d'accentuation, créativité |

### Statuts & Badges

| Statut | Code | Usage |
|--------|------|-------|
| **Success** | `#10B981` | Validé, Payé, Complété, Stock OK |
| **Warning** | `#F59E0B` | En attente, Partiel, Attention |
| **Error** | `#EF4444` | Annulé, Erreur, Stock faible |
| **Info** | `#3B82F6` | Information, Neutre |

### Couleurs Neutres

| Nom | Code | Usage |
|-----|------|-------|
| **Background** | `#F8FAFC` | Fond d'écran principal |
| **Surface** | `#FFFFFF` | Cartes, surfaces élevées |
| **Text Primary** | `#1E293B` | Titres, texte important |
| **Text Secondary** | `#64748B` | Texte secondaire, descriptions |
| **Text Tertiary** | `#94A3B8` | Texte tertiaire, placeholders |
| **Border** | `#E2E8F0` | Bordures, séparateurs |

### Dégradés Signature

```dart
// Dégradé principal: Bleu → Cyan
LinearGradient primaryGradient = LinearGradient(
  colors: [Color(0xFF0066FF), Color(0xFF06B6D4)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);

// Dégradé carte: Indigo → Cyan
LinearGradient cardGradient = LinearGradient(
  colors: [Color(0xFF6366F1), Color(0xFF06B6D4)],
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
);
```

---

## 📝 Typographie

### Polices Utilisées

- **Titres**: Poppins (Bold, SemiBold)
- **Corps de texte**: Inter (similaire à Satoshi)
- **Chiffres**: Poppins (pour les statistiques)

### Hiérarchie Typographique

| Style | Taille | Poids | Usage |
|-------|--------|-------|-------|
| **H1** | 28px | Bold | Titres principaux |
| **H2** | 22px | SemiBold | Titres de section |
| **H3** | 18px | SemiBold | Sous-titres |
| **H4** | 16px | SemiBold | Titres de cartes |
| **Body Large** | 16px | Regular | Paragraphes importants |
| **Body** | 14px | Regular | Texte courant |
| **Caption** | 12px | Regular | Légendes, notes |
| **Label** | 12px | SemiBold | Labels, tags |
| **Statistic** | 32px | Bold | Chiffres clés |

---

## 📐 Espacements

```dart
class AppSpacing {
  static const double xs = 4.0;   // Micro espacement
  static const double sm = 8.0;   // Petit espacement
  static const double md = 16.0;  // Espacement standard
  static const double lg = 24.0;  // Grand espacement
  static const double xl = 32.0;  // Très grand
  static const double xxl = 48.0; // Maximum
}
```

---

## 🔘 Rayons (Border Radius)

```dart
class AppRadius {
  static const double sm = 8.0;    // Petits boutons, chips
  static const double md = 12.0;   // Inputs, cartes simples
  static const double lg = 16.0;   // Cartes principales
  static const double xl = 24.0;   // Conteneurs spéciaux
  static const double full = 9999.0; // Cercles, pills
}
```

---

## 🌑 Ombres

```dart
class AppShadows {
  // Ombre légère pour cartes standards
  static List<BoxShadow> get card => [
    BoxShadow(
      color: Colors.black.withOpacity(0.05),
      blurRadius: 10,
      offset: const Offset(0, 4),
    ),
  ];
  
  // Ombre élevée pour éléments flottants
  static List<BoxShadow> get elevated => [
    BoxShadow(
      color: Colors.black.withOpacity(0.1),
      blurRadius: 20,
      offset: const Offset(0, 8),
    ),
  ];
  
  // Ombre colorée pour FAB et actions
  static List<BoxShadow> get floating => [
    BoxShadow(
      color: AppColors.primary.withOpacity(0.3),
      blurRadius: 16,
      offset: const Offset(0, 8),
    ),
  ];
}
```

---

## 🧩 Composants Réutilisables Créés

### 1. StatCardWidget
**Usage**: Afficher des statistiques dans le Dashboard

```dart
StatCardWidget(
  title: 'Ventes du jour',
  value: '1,234 \$',
  icon: Icons.shopping_cart,
  color: AppColors.primary,
  trend: '+12%',
  trendUp: true,
)
```

### 2. QuickActionWidget
**Usage**: Boutons d'actions rapides

```dart
QuickActionWidget(
  title: 'Nouvelle Vente',
  icon: Icons.point_of_sale,
  color: AppColors.primary,
  onTap: () { /* action */ },
)
```

### 3. RecentActivityWidget
**Usage**: Items dans la timeline d'activité

```dart
RecentActivityWidget(
  activity: ActivityModel(
    type: 'sale',
    title: 'Nouvelle vente',
    subtitle: 'Client: Jean Dupont',
    amount: 150.00,
    status: 'completed',
    timestamp: DateTime.now(),
  ),
)
```

---

## 📱 Dashboard Principal

### Structure

```
┌─────────────────────────────────────┐
│  Header avec dégradé                │
│  - Salutation                       │
│  - Notifications                    │
├─────────────────────────────────────┤
│  Cartes Statistiques (2x2 grid)     │
│  - Ventes du jour                   │
│  - Valeur Stock                     │
│  - En attente                       │
│  - Clients actifs                   │
├─────────────────────────────────────┤
│  Actions Rapides (2x2 grid)         │
│  - Nouvelle Vente                   │
│  - Ajouter Stock                    │
│  - Factures                         │
│  - Rapports                         │
├─────────────────────────────────────┤
│  Activité Récente (liste)           │
│  - Timeline des transactions        │
└─────────────────────────────────────┘
```

### Fonctionnalités

✅ **Header personnalisé** avec dégradé signature  
✅ **4 cartes statistiques** avec tendances  
✅ **4 actions rapides** avec icônes en dégradé  
✅ **Timeline d'activité** avec statuts colorés  
✅ **Animations fluides** au chargement  
✅ **Responsive design** adaptatif  

---

## 🎯 Bonnes Pratiques d'Utilisation

### 1. Cohérence des Couleurs
- Utiliser `AppColors.primary` pour toutes les actions principales
- Réserver `AppColors.success` uniquement pour les états positifs
- Ne pas mélanger les couleurs de statut

### 2. Hiérarchie Visuelle
- H1 pour les titres de page uniquement
- H2 pour les sections principales
- H3/H4 pour les sous-sections et cartes

### 3. Espacements
- Toujours utiliser les constantes `AppSpacing`
- Garder un multiple de 8px (4, 8, 16, 24, 32...)
- Éviter les valeurs arbitraires

### 4. Accessibilité
- Contraste minimum 4.5:1 pour le texte
- Touch targets minimum 44x44px
- Labels ARIA sur les éléments interactifs

---

## 🚀 Intégration dans les Nouveaux Écrans

### Template de Base

```dart
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class MonEcran extends StatelessWidget {
  const MonEcran({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Titre'),
        backgroundColor: AppColors.surface,
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          children: [
            // Votre contenu ici
          ],
        ),
      ),
    );
  }
}
```

---

## 📊 Métriques de Performance

- **Temps de chargement**: < 2s
- **Score Lighthouse**: > 90
- **Taille APK**: Optimisée avec tree-shaking
- **Animations**: 60 FPS garantis

---

## 🔮 Évolutions Futures

- [ ] Mode sombre complet
- [ ] Support tablette optimisé
- [ ] Animations Lottie personnalisées
- [ ] Thèmes personnalisables par magasin
- [ ] Accessibilité WCAG AAA

---

**FlaGest Design System v1.0**  
*Créé avec ❤️ pour une gestion commerciale moderne*
