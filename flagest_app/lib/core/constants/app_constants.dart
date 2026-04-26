/// Constantes globales de l'application FlaGest
class AppConstants {
  // Informations application
  static const String appName = 'FlaGest';
  static const String appVersion = '1.0.0';
  static const String appDescription = 'Application de gestion commerciale multi-magasins';
  
  // Configuration Firebase
  static const String firebaseProjectId = 'flagest-app';
  
  // API Configuration
  static const String baseUrl = 'https://api.flagest.com';
  static const int apiTimeout = 30000; // ms
  
  // Database
  static const String dbName = 'flagest_db';
  static const int dbVersion = 1;
  
  // Devise par défaut
  static const String defaultCurrency = 'USD';
  static const String currencySymbol = '\$';
  static const String secondaryCurrency = 'CDF';
  
  // Pagination
  static const int defaultPageSize = 20;
  static const int largePageSize = 50;
  static const int maxPageSize = 100;
  
  // Délais (jours)
  static const int defaultCreditDays = 30;
  static const int maxCreditDays = 90;
  static const int invoiceValidityDays = 30;
  
  // Seuils d'alerte stock
  static const int defaultStockAlertThreshold = 5;
  static const int lowStockThreshold = 10;
  static const int criticalStockThreshold = 5;
  
  // Formats de date
  static const String dateFormat = 'dd/MM/yyyy';
  static const String dateTimeFormat = 'dd/MM/yyyy HH:mm';
  static const String timeFormat = 'HH:mm';
  
  // Préfixes de documents
  static const String invoicePrefix = 'FAC';
  static const String proformaPrefix = 'PRO';
  static const String receiptPrefix = 'REC';
  static const String deliveryNotePrefix = 'BL';
  static const String creditNotePrefix = 'AVOIR';
  
  // Types de documents
  static const List<String> documentTypes = [
    'FACTURE',
    'PROFORMA',
    'BON_LIVRAISON',
    'AVOIR',
    'COMMANDE',
  ];
  
  // Statuts de paiement
  static const List<String> paymentStatuses = [
    'PAYE',
    'PARTIEL',
    'EN_ATTENTE',
    'ECHEANCE_DEPASSEE',
  ];
  
  // Méthodes de paiement
  static const List<String> paymentMethods = [
    'ESPECES',
    'MOBILE_MONEY',
    'CARTE_BANCAIRE',
    'VIREMENT',
    'CHEQUE',
    'CREDIT',
  ];
  
  // Types de contacts
  static const List<String> contactTypes = [
    'CLIENT',
    'FOURNISSEUR',
    'LES_DEUX',
  ];
  
  // Unités de mesure
  static const List<String> units = [
    'PIECE',
    'KG',
    'LITRE',
    'METRE',
    'BOITE',
    'PACK',
    'LOT',
  ];
  
  // Rôles utilisateurs
  static const List<String> userRoles = [
    'ADMIN',
    'MANAGER',
    'VENDEUR',
    'MAGASINIER',
    'COMPTABLE',
  ];
  
  // Permissions
  static const Map<String, List<String>> rolePermissions = {
    'ADMIN': ['ALL'],
    'MANAGER': ['VIEW_ALL', 'EDIT_ALL', 'DELETE_OWN', 'REPORTS'],
    'VENDEUR': ['VIEW_PRODUCTS', 'CREATE_SALE', 'VIEW_OWN_SALES'],
    'MAGASINIER': ['VIEW_STOCK', 'EDIT_STOCK', 'VIEW_PRODUCTS'],
    'COMPTABLE': ['VIEW_ALL', 'EXPORT_REPORTS', 'MANAGE_INVOICES'],
  };
  
  // Routes
  static const String routeSplash = '/';
  static const String routeLogin = '/login';
  static const String routeHome = '/home';
  static const String routeDashboard = '/dashboard';
  static const String routePOS = '/pos';
  static const String routeProducts = '/products';
  static const String routeStock = '/stock';
  static const String routeInvoices = '/invoices';
  static const String routeCRM = '/crm';
  static const String routeReports = '/reports';
  static const String routeSettings = '/settings';
  static const String routeStores = '/stores';
  
  // Collections Firestore
  static const String collectionUsers = 'users';
  static const String collectionStores = 'stores';
  static const String collectionProducts = 'products';
  static const String collectionCategories = 'categories';
  static const String collectionContacts = 'contacts';
  static const String collectionInvoices = 'invoices';
  static const String collectionPayments = 'payments';
  static const String collectionStockMovements = 'stock_movements';
  static const String collectionSettings = 'settings';
  
  // Hive boxes
  static const String boxProducts = 'products';
  static const String boxCategories = 'categories';
  static const String boxContacts = 'contacts';
  static const String boxInvoices = 'invoices';
  static const String boxStores = 'stores';
  static const String boxSettings = 'settings';
  static const String boxCache = 'cache';
  static const String boxUser = 'user';
  static const String boxInventory = 'inventory';
  static const String boxSales = 'sales';
  static const String boxCustomers = 'customers';
  static const String boxSuppliers = 'suppliers';
  
  // Clés de préférences
  static const String keyCurrentStoreId = 'current_store_id';
  static const String keyUserId = 'user_id';
  static const String keyUserEmail = 'user_email';
  static const String keyUserName = 'user_name';
  static const String keyThemeMode = 'theme_mode';
  static const String keyLanguage = 'language';
  static const String keyFirstLaunch = 'first_launch';
  static const String keyIsLoggedIn = 'is_logged_in';
  static const String keyShopName = 'shop_name';
  static const String keyShopAddress = 'shop_address';
  static const String keyShopPhone = 'shop_phone';
  static const String keyCurrencyCode = 'currency_code';
  static const String keyLanguageCode = 'language_code';
  
  // Messages d'erreur
  static const String errorGeneric = 'Une erreur est survenue. Veuillez réessayer.';
  static const String errorNetwork = 'Problème de connexion. Vérifiez votre réseau.';
  static const String errorUnauthorized = 'Non autorisé. Veuillez vous reconnecter.';
  static const String errorNotFound = 'Élément non trouvé.';
  static const String errorDatabase = 'Erreur de base de données.';
  
  // Messages de succès
  static const String successSave = 'Enregistré avec succès';
  static const String successDelete = 'Supprimé avec succès';
  static const String successUpdate = 'Mis à jour avec succès';
  static const String successSync = 'Synchronisation réussie';
  
  // Image
  static const int maxImageSize = 5 * 1024 * 1024; // 5MB
  static const List<String> allowedImageTypes = ['jpg', 'jpeg', 'png'];
  
  // Notifications
  static const String notificationChannelId = 'flagest_notifications';
  static const String notificationChannelName = 'FlaGest Notifications';
  
  // Features
  static const bool enableMultiShop = true;
  static const bool enableOfflineMode = true;
  static const bool enableBarcodeScanner = true;
  static const bool enableQRCode = true;
  static const bool enableEmailInvoices = true;
  static const bool enableSMSNotifications = false;
  static const bool enableCloudSync = true;
  
  // Business Types
  static const List<String> businessTypes = [
    'Électronique',
    'Quincaillerie',
    'Mixte',
    'Autre'
  ];
  
  // Tax Rates
  static const double defaultTaxRate = 18.0;
  static const double reducedTaxRate = 10.0;
  static const double zeroTaxRate = 0.0;
}

/// Extensions utilitaires
extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }
  
  String toTitleCase() {
    return split(' ').map((word) => word.capitalize()).join(' ');
  }
}

extension DoubleExtension on double {
  String formatCurrency({String symbol = '\$', int decimalDigits = 2}) {
    return '$symbol${toStringAsFixed(decimalDigits)}';
  }
}
