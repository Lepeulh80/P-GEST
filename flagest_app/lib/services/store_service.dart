import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/store.dart';

class StoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collectionName = 'stores';

  // Stream de tous les magasins
  Stream<List<Store>> getStoresStream() {
    return _firestore.collection(collectionName).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) {
        return Store.fromFirestore(doc);
      }).toList(),
    );
  }

  // Récupérer tous les magasins
  Future<List<Store>> getAllStores() async {
    final snapshot = await _firestore.collection(collectionName).get();
    return snapshot.docs.map((doc) => Store.fromFirestore(doc)).toList();
  }

  // Récupérer un magasin par ID
  Future<Store?> getStoreById(String id) async {
    try {
      final doc = await _firestore.collection(collectionName).doc(id).get();
      if (doc.exists) {
        return Store.fromFirestore(doc);
      }
      return null;
    } catch (e) {
      print('Erreur lors de la récupération du magasin: $e');
      return null;
    }
  }

  // Créer un nouveau magasin avec logo
  Future<Store> createStore({
    required String name,
    required String code,
    String? address,
    String? phone,
    String? email,
    String? logoUrl,
    String currency = 'USD',
    String ownerId = '',
    String? managerId,
  }) async {
    try {
      final storeData = {
        'name': name,
        'code': code,
        'address': address,
        'phone': phone,
        'email': email,
        'logoUrl': logoUrl,
        'currency': currency,
        'status': 'active',
        'userIds': <String>[],
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'ownerId': ownerId,
        'managerId': managerId,
      };

      final docRef = await _firestore.collection(collectionName).add(storeData);
      final doc = await docRef.get();
      return Store.fromFirestore(doc);
    } catch (e) {
      throw Exception('Erreur lors de la création du magasin: $e');
    }
  }

  /// Mettre à jour le logo d'un magasin
  Future<Store> updateStoreLogo(String storeId, String logoUrl) async {
    return updateStore(storeId, {'logoUrl': logoUrl});
  }

  /// Filtrer les magasins par statut (ouvert/fermé)
  Future<List<Store>> getStoresByStatus(bool isOpen) async {
    final status = isOpen ? 'active' : 'inactive';
    final snapshot = await _firestore
        .collection(collectionName)
        .where('status', isEqualTo: status)
        .get();
    return snapshot.docs.map((doc) => Store.fromFirestore(doc)).toList();
  }

  // Mettre à jour un magasin
  Future<Store> updateStore(String id, Map<String, dynamic> updates) async {
    try {
      updates['updatedAt'] = FieldValue.serverTimestamp();
      await _firestore.collection(collectionName).doc(id).update(updates);
      final doc = await _firestore.collection(collectionName).doc(id).get();
      return Store.fromFirestore(doc);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour du magasin: $e');
    }
  }

  // Activer/Désactiver un magasin
  Future<Store> toggleStoreStatus(String id, bool isActive) async {
    return updateStore(id, {
      'status': isActive ? 'active' : 'inactive',
    });
  }

  // Mettre en maintenance un magasin
  Future<Store> setMaintenanceMode(String id, bool inMaintenance) async {
    return updateStore(id, {
      'status': inMaintenance ? 'maintenance' : 'active',
    });
  }

  // Assigner un utilisateur à un magasin
  Future<Store> assignUserToStore(String storeId, String userId) async {
    try {
      final storeDoc = _firestore.collection(collectionName).doc(storeId);
      
      return await _firestore.runTransaction((transaction) async {
        final storeSnapshot = await transaction.get(storeDoc);
        if (!storeSnapshot.exists) {
          throw Exception('Magasin non trouvé');
        }

        final currentUsers = List<String>.from(storeSnapshot.data()?['userIds'] ?? []);
        if (!currentUsers.contains(userId)) {
          currentUsers.add(userId);
          transaction.update(storeDoc, {'userIds': currentUsers});
        }

        final updatedDoc = await storeDoc.get();
        return Store.fromFirestore(updatedDoc);
      });
    } catch (e) {
      throw Exception('Erreur lors de l\'assignation de l\'utilisateur: $e');
    }
  }

  // Retirer un utilisateur d'un magasin
  Future<Store> removeUserFromStore(String storeId, String userId) async {
    try {
      final storeDoc = _firestore.collection(collectionName).doc(storeId);
      
      return await _firestore.runTransaction((transaction) async {
        final storeSnapshot = await transaction.get(storeDoc);
        if (!storeSnapshot.exists) {
          throw Exception('Magasin non trouvé');
        }

        final currentUsers = List<String>.from(storeSnapshot.data()?['userIds'] ?? []);
        currentUsers.remove(userId);
        transaction.update(storeDoc, {'userIds': currentUsers});

        final updatedDoc = await storeDoc.get();
        return Store.fromFirestore(updatedDoc);
      });
    } catch (e) {
      throw Exception('Erreur lors du retrait de l\'utilisateur: $e');
    }
  }

  // Supprimer un magasin (soft delete - changer le statut)
  Future<void> deleteStore(String id) async {
    try {
      // On ne supprime pas vraiment, on désactive
      await updateStore(id, {'status': 'inactive'});
    } catch (e) {
      throw Exception('Erreur lors de la suppression du magasin: $e');
    }
  }

  // Récupérer les magasins d'un utilisateur
  Future<List<Store>> getUserStores(String userId) async {
    final snapshot = await _firestore
        .collection(collectionName)
        .where('userIds', arrayContains: userId)
        .get();
    return snapshot.docs.map((doc) => Store.fromFirestore(doc)).toList();
  }

  // Vérifier si un utilisateur a accès à un magasin
  Future<bool> hasUserAccess(String storeId, String userId) async {
    final store = await getStoreById(storeId);
    if (store == null) return false;
    return store.userIds.contains(userId) || store.ownerId == userId;
  }
}
