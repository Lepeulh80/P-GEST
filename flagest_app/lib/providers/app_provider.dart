import 'package:flutter/material.dart';
import '../core/design_system/design_system.dart';
import '../services/auth_service.dart';
import '../services/store_service.dart';

/// Provider global pour l'état de l'application
class AppProvider extends ChangeNotifier {
  final AuthService _authService;
  final StoreService _storeService;

  bool _isDarkMode = false;
  bool _isInitialized = false;
  String _languageCode = 'fr';

  AppProvider({
    required AuthService authService,
    required StoreService storeService,
  })  : _authService = authService,
        _storeService = storeService;

  // Getters
  AuthService get authService => _authService;
  StoreService get storeService => _storeService;
  bool get isDarkMode => _isDarkMode;
  bool get isInitialized => _isInitialized;
  String get languageCode => _languageCode;
  bool get isAuthenticated => _authService.isAuthenticated;
  User? get currentUser => _authService.currentUser;
  Store? get currentStore => _storeService.currentStore;
  
  ThemeData get currentTheme => _isDarkMode ? flagestDarkTheme() : flagestLightTheme();

  /// Initialiser l'application
  Future<void> init() async {
    try {
      // Initialiser les services
      await _authService.init();
      
      // Si authentifié, initialiser les magasins
      if (_authService.isAuthenticated) {
        final userId = _authService.currentUser!.id;
        await _storeService.init(userId);
        
        // Créer un magasin par défaut si aucun n'existe
        if (_storeService.stores.isEmpty) {
          await _storeService.createDefaultStore(userId);
        }
      }
      
      // Charger les préférences (thème, langue)
      await _loadPreferences();
      
      _isInitialized = true;
      notifyListeners();
    } catch (e) {
      debugPrint('Erreur d\'initialisation: $e');
      _isInitialized = true;
      notifyListeners();
      rethrow;
    }
  }

  /// Charger les préférences utilisateur
  Future<void> _loadPreferences() async {
    // TODO: Implémenter avec SharedPreferences
    // Pour l'instant, utiliser les valeurs par défaut
    _isDarkMode = false;
    _languageCode = 'fr';
    notifyListeners();
  }

  /// Basculer le mode sombre/clair
  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    // TODO: Sauvegarder dans SharedPreferences
    notifyListeners();
  }

  /// Définir le mode sombre
  Future<void> setDarkMode(bool value) async {
    _isDarkMode = value;
    // TODO: Sauvegarder dans SharedPreferences
    notifyListeners();
  }

  /// Changer la langue
  Future<void> setLanguage(String languageCode) async {
    _languageCode = languageCode;
    // TODO: Sauvegarder dans SharedPreferences et mettre à jour les locales
    notifyListeners();
  }

  /// Changer de magasin
  Future<void> changeStore(String storeId) async {
    await _storeService.setCurrentStore(storeId);
    notifyListeners();
  }

  /// Déconnexion
  Future<void> signOut() async {
    await _authService.signOut();
    _isInitialized = false;
    notifyListeners();
    
    // Réinitialiser après déconnexion
    await init();
  }

  /// Vérifier une permission
  bool hasPermission(String permission) {
    return _authService.hasPermission(permission);
  }

  /// Vérifier un rôle
  bool hasRole(String role) {
    return _authService.hasRole(role);
  }
}
