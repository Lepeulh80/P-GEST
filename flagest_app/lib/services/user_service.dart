import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/contact.dart';

/// Service de gestion des utilisateurs (équipe) avec Firestore
class UserService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String collectionName = 'users';

  // Rôles disponibles dans l'application
  static const List<String> availableRoles = [
    'ADMIN',
    'GERANT',
    'CAISSIER',
    'MAGASINIER',
    'COMPTABLE',
  ];

  /// Stream de tous les utilisateurs
  Stream<List<Contact>> getUsersStream() {
    return _firestore.collection(collectionName).snapshots().map(
      (snapshot) => snapshot.docs.map((doc) {
        // Adapter Contact pour les utilisateurs
        return Contact.fromFirestore(doc);
      }).toList(),
    );
  }

  /// Récupérer tous les utilisateurs
  Future<List<Map<String, dynamic>>> getAllUsers() async {
    final snapshot = await _firestore.collection(collectionName).get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return {
        'id': doc.id,
        ...data,
      };
    }).toList();
  }

  /// Récupérer un utilisateur par ID
  Future<Map<String, dynamic>?> getUserById(String id) async {
    try {
      final doc = await _firestore.collection(collectionName).doc(id).get();
      if (doc.exists) {
        return {'id': doc.id, ...doc.data()!};
      }
      return null;
    } catch (e) {
      print('Erreur lors de la récupération de l\'utilisateur: $e');
      return null;
    }
  }

  /// Créer un nouvel utilisateur
  Future<Map<String, dynamic>> createUser({
    required String email,
    required String password,
    String? displayName,
    String role = 'CAISSIER',
    String? storeId,
    String? phone,
    String? photoUrl,
    List<String> permissions = const [],
  }) async {
    try {
      // Note: La création réelle de l'authentification se fait via AuthService
      // Ici on crée juste le profil dans Firestore
      
      final userData = {
        'email': email,
        'displayName': displayName,
        'role': role,
        'storeId': storeId,
        'phone': phone,
        'photoUrl': photoUrl,
        'permissions': permissions.isNotEmpty 
            ? permissions 
            : _getDefaultPermissionsForRole(role),
        'isActive': true,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      };

      // Si vous utilisez Firebase Auth, décommentez ceci:
      // final credential = await FirebaseAuth.instance.createUserWithEmailAndPassword(
      //   email: email,
      //   password: password,
      // );
      // await _firestore.collection(collectionName).doc(credential.user!.uid).set(userData);
      // return {'id': credential.user!.uid, ...userData};
      
      // Pour l'instant, on retourne juste les données
      throw Exception('Utilisez AuthService.signUpWithEmailAndPassword pour créer un utilisateur complet');
    } catch (e) {
      throw Exception('Erreur lors de la création de l\'utilisateur: $e');
    }
  }

  /// Mettre à jour un utilisateur
  Future<void> updateUser(String id, Map<String, dynamic> updates) async {
    try {
      updates['updatedAt'] = FieldValue.serverTimestamp();
      await _firestore.collection(collectionName).doc(id).update(updates);
    } catch (e) {
      throw Exception('Erreur lors de la mise à jour de l\'utilisateur: $e');
    }
  }

  /// Changer le rôle d'un utilisateur
  Future<void> updateUserRole(String userId, String newRole) async {
    if (!availableRoles.contains(newRole)) {
      throw Exception('Rôle invalide. Rôles disponibles: ${availableRoles.join(", ")}');
    }
    
    await updateUser(userId, {
      'role': newRole,
      'permissions': _getDefaultPermissionsForRole(newRole),
    });
  }

  /// Activer/Désactiver un utilisateur
  Future<void> toggleUserStatus(String userId, bool isActive) async {
    await updateUser(userId, {'isActive': isActive});
  }

  /// Assigner un utilisateur à un magasin
  Future<void> assignUserToStore(String userId, String storeId) async {
    await updateUser(userId, {'storeId': storeId});
  }

  /// Retirer un utilisateur d'un magasin
  Future<void> removeUserFromStore(String userId) async {
    await updateUser(userId, {'storeId': null});
  }

  /// Supprimer un utilisateur (soft delete)
  Future<void> deleteUser(String userId) async {
    await toggleUserStatus(userId, false);
  }

  /// Récupérer les utilisateurs par rôle
  Future<List<Map<String, dynamic>>> getUsersByRole(String role) async {
    final snapshot = await _firestore
        .collection(collectionName)
        .where('role', isEqualTo: role)
        .get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return {'id': doc.id, ...data};
    }).toList();
  }

  /// Récupérer les utilisateurs d'un magasin
  Future<List<Map<String, dynamic>>> getUsersByStore(String storeId) async {
    final snapshot = await _firestore
        .collection(collectionName)
        .where('storeId', isEqualTo: storeId)
        .where('isActive', isEqualTo: true)
        .get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return {'id': doc.id, ...data};
    }).toList();
  }

  /// Obtenir les permissions par défaut pour un rôle
  List<String> _getDefaultPermissionsForRole(String role) {
    switch (role) {
      case 'ADMIN':
        return ['ALL'];
      case 'GERANT':
        return [
          'VIEW_DASHBOARD',
          'MANAGE_SALES',
          'MANAGE_INVOICES',
          'MANAGE_STOCK',
          'MANAGE_CUSTOMERS',
          'VIEW_REPORTS',
          'MANAGE_TEAM',
        ];
      case 'CAISSIER':
        return [
          'VIEW_DASHBOARD',
          'CREATE_SALE',
          'CREATE_INVOICE',
          'VIEW_CUSTOMERS',
        ];
      case 'MAGASINIER':
        return [
          'MANAGE_STOCK',
          'VIEW_PRODUCTS',
          'CREATE_PRODUCT',
          'UPDATE_PRODUCT',
        ];
      case 'COMPTABLE':
        return [
          'VIEW_DASHBOARD',
          'VIEW_REPORTS',
          'MANAGE_INVOICES',
          'VIEW_CUSTOMERS',
          'EXPORT_DATA',
        ];
      default:
        return [];
    }
  }

  /// Vérifier si un utilisateur a une permission
  Future<bool> hasPermission(String userId, String permission) async {
    final user = await getUserById(userId);
    if (user == null) return false;
    
    final permissions = List<String>.from(user['permissions'] ?? []);
    if (permissions.contains('ALL')) return true;
    return permissions.contains(permission);
  }

  /// Rechercher des utilisateurs
  Future<List<Map<String, dynamic>>> searchUsers(String query) async {
    if (query.isEmpty) {
      return getAllUsers();
    }
    
    final lowerQuery = query.toLowerCase();
    final allUsers = await getAllUsers();
    
    return allUsers.where((user) {
      final email = (user['email'] as String?).toLowerCase() ?? '';
      final name = (user['displayName'] as String?).toLowerCase() ?? '';
      return email.contains(lowerQuery) || name.contains(lowerQuery);
    }).toList();
  }
}
