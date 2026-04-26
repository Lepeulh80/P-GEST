import 'package:flutter/material.dart';
import '../models/store.dart';
import '../services/store_service.dart';

class StoreProvider with ChangeNotifier {
  List<Store> _stores = [];
  Store? _currentStore;
  bool _isLoading = false;
  String? _error;

  final StoreService _storeService = StoreService();

  // Getters
  List<Store> get stores => _stores;
  Store? get currentStore => _currentStore;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasStores => _stores.isNotEmpty;

  // Initialiser et charger les magasins
  Future<void> initialize(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _stores = await _storeService.getUserStores(userId);
      
      // Si aucun magasin, créer le premier par défaut
      if (_stores.isEmpty) {
        await createDefaultStore(userId);
      }

      // Définir le magasin actuel (premier de la liste ou celui sauvegardé)
      if (_stores.isNotEmpty) {
        _currentStore = _stores.first;
      }
      
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Créer un magasin par défaut
  Future<void> createDefaultStore(String userId) async {
    try {
      final store = await _storeService.createStore(
        name: 'Magasin Principal',
        code: 'MAIN',
        currency: 'USD',
        ownerId: userId,
      );
      _stores.add(store);
      _currentStore = store;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Charger tous les magasins
  Future<void> loadStores(String userId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _stores = await _storeService.getUserStores(userId);
      _error = null;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Changer de magasin actuel
  void setCurrentStore(Store store) {
    if (_currentStore?.id != store.id) {
      _currentStore = store;
      notifyListeners();
    }
  }

  // Créer un nouveau magasin
  Future<Store> createStore({
    required String name,
    required String code,
    String? address,
    String? phone,
    String? email,
    String? logoUrl,
    String currency = 'USD',
    String? managerId,
  }) async {
    _isLoading = true;
    notifyListeners();

    try {
      final store = await _storeService.createStore(
        name: name,
        code: code,
        address: address,
        phone: phone,
        email: email,
        logoUrl: logoUrl,
        currency: currency,
        ownerId: _currentStore?.ownerId ?? '',
        managerId: managerId,
      );
      
      _stores.add(store);
      _error = null;
      notifyListeners();
      return store;
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
    }
  }

  // Mettre à jour un magasin
  Future<void> updateStore(String storeId, Map<String, dynamic> updates) async {
    try {
      final updatedStore = await _storeService.updateStore(storeId, updates);
      
      final index = _stores.indexWhere((s) => s.id == storeId);
      if (index != -1) {
        _stores[index] = updatedStore;
        
        // Mettre à jour le magasin actuel si nécessaire
        if (_currentStore?.id == storeId) {
          _currentStore = updatedStore;
        }
      }
      
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Activer/Désactiver un magasin
  Future<void> toggleStoreStatus(String storeId, bool isActive) async {
    try {
      await _storeService.toggleStoreStatus(storeId, isActive);
      await loadStores(_currentStore?.ownerId ?? '');
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Assigner un utilisateur à un magasin
  Future<void> assignUserToStore(String storeId, String userId) async {
    try {
      await _storeService.assignUserToStore(storeId, userId);
      await loadStores(_currentStore?.ownerId ?? '');
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Retirer un utilisateur d'un magasin
  Future<void> removeUserFromStore(String storeId, String userId) async {
    try {
      await _storeService.removeUserFromStore(storeId, userId);
      await loadStores(_currentStore?.ownerId ?? '');
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Supprimer un magasin (soft delete)
  Future<void> deleteStore(String storeId) async {
    try {
      await _storeService.deleteStore(storeId);
      await loadStores(_currentStore?.ownerId ?? '');
      
      // Si le magasin actuel est supprimé, changer vers un autre
      if (_currentStore?.id == storeId && _stores.isNotEmpty) {
        _currentStore = _stores.first;
        notifyListeners();
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    }
  }

  // Vérifier si l'utilisateur a accès à un magasin
  Future<bool> hasUserAccess(String storeId, String userId) async {
    return await _storeService.hasUserAccess(storeId, userId);
  }

  // Obtenir les magasins actifs uniquement
  List<Store> get activeStores {
    return _stores.where((store) => store.isActive).toList();
  }

  // Obtenir le nombre de magasins
  int get storesCount => _stores.length;
  
  // Obtenir le nombre de magasins actifs
  int get activeStoresCount => activeStores.length;
}
