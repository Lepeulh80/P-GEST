import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter/foundation.dart';
import '../core/constants/app_constants.dart';

/// Modèle d'utilisateur pour FlaGest
class User {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String role;
  final List<String> permissions;
  final String? storeId;
  final bool isActive;
  final DateTime createdAt;
  final DateTime? lastLoginAt;
  final Map<String, dynamic>? metadata;

  User({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.role = 'VENDEUR',
    this.permissions = const [],
    this.storeId,
    this.isActive = true,
    required this.createdAt,
    this.lastLoginAt,
    this.metadata,
  });

  factory User.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return User(
      id: doc.id,
      email: data['email'] ?? '',
      displayName: data['displayName'],
      photoUrl: data['photoUrl'],
      role: data['role'] ?? 'VENDEUR',
      permissions: List<String>.from(data['permissions'] ?? []),
      storeId: data['storeId'],
      isActive: data['isActive'] ?? true,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      lastLoginAt: data['lastLoginAt'] != null 
          ? (data['lastLoginAt'] as Timestamp).toDate() 
          : null,
      metadata: data['metadata'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'email': email,
      'displayName': displayName,
      'photoUrl': photoUrl,
      'role': role,
      'permissions': permissions,
      'storeId': storeId,
      'isActive': isActive,
      'createdAt': Timestamp.fromDate(createdAt),
      'lastLoginAt': lastLoginAt != null ? Timestamp.fromDate(lastLoginAt!) : null,
      'metadata': metadata,
    };
  }

  User copyWith({
    String? id,
    String? email,
    String? displayName,
    String? photoUrl,
    String? role,
    List<String>? permissions,
    String? storeId,
    bool? isActive,
    DateTime? createdAt,
    DateTime? lastLoginAt,
    Map<String, dynamic>? metadata,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      photoUrl: photoUrl ?? this.photoUrl,
      role: role ?? this.role,
      permissions: permissions ?? this.permissions,
      storeId: storeId ?? this.storeId,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
      lastLoginAt: lastLoginAt ?? this.lastLoginAt,
      metadata: metadata ?? this.metadata,
    );
  }

  bool hasPermission(String permission) {
    if (permissions.contains('ALL')) return true;
    return permissions.contains(permission);
  }
}

/// Service d'authentification avec Firebase Auth et Google Sign-In
class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? _currentUser;
  bool _isLoading = false;
  String? _error;

  // Getters
  User? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _currentUser != null;

  Stream<User?> get authStateChanges => 
      _auth.authStateChanges().asyncMap((firebaseUser) async {
    if (firebaseUser == null) {
      _currentUser = null;
      notifyListeners();
      return null;
    }
    
    await loadUserProfile(firebaseUser.uid);
    return _currentUser;
  });

  /// Initialiser le service
  Future<void> init() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      final firebaseUser = _auth.currentUser;
      if (firebaseUser != null) {
        await loadUserProfile(firebaseUser.uid);
      }
    } catch (e) {
      _error = 'Erreur d\'initialisation: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Charger le profil utilisateur depuis Firestore
  Future<void> loadUserProfile(String uid) async {
    try {
      final doc = await _firestore
          .collection(AppConstants.collectionUsers)
          .doc(uid)
          .get();
      
      if (doc.exists) {
        _currentUser = User.fromFirestore(doc);
      } else {
        // Créer un profil par défaut si inexistant
        await createDefaultUserProfile(uid);
      }
      notifyListeners();
    } catch (e) {
      _error = 'Erreur de chargement du profil: ${e.toString()}';
      rethrow;
    }
  }

  /// Créer un profil utilisateur par défaut
  Future<void> createDefaultUserProfile(String uid) async {
    final firebaseUser = _auth.currentUser;
    if (firebaseUser == null) return;

    final newUser = User(
      id: uid,
      email: firebaseUser.email ?? '',
      displayName: firebaseUser.displayName,
      photoUrl: firebaseUser.photoURL,
      role: 'ADMIN',
      permissions: AppConstants.rolePermissions['ADMIN'] ?? [],
      createdAt: DateTime.now(),
      isActive: true,
    );

    await _firestore
        .collection(AppConstants.collectionUsers)
        .doc(uid)
        .set(newUser.toFirestore());
    
    _currentUser = newUser;
    notifyListeners();
  }

  /// Connexion avec email et mot de passe
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      await loadUserProfile(credential.user!.uid);
      
      // Mettre à jour la dernière connexion
      await _updateLastLogin(credential.user!.uid);
      
      return credential;
    } on FirebaseAuthException catch (e) {
      _error = _getAuthErrorMessage(e.code);
      rethrow;
    } catch (e) {
      _error = 'Erreur de connexion: ${e.toString()}';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Inscription avec email et mot de passe
  Future<UserCredential> signUpWithEmailAndPassword({
    required String email,
    required String password,
    String? displayName,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      // Mettre à jour le profil
      if (displayName != null) {
        await credential.user!.updateDisplayName(displayName);
      }

      // Créer le profil dans Firestore
      await createDefaultUserProfile(credential.user!.uid);
      
      return credential;
    } on FirebaseAuthException catch (e) {
      _error = _getAuthErrorMessage(e.code);
      rethrow;
    } catch (e) {
      _error = 'Erreur d\'inscription: ${e.toString()}';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Connexion avec Google
  Future<UserCredential?> signInWithGoogle() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        _isLoading = false;
        notifyListeners();
        return null; // Annulé par l'utilisateur
      }

      final googleAuth = await googleUser.authentication;
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(credential);
      
      // Créer ou mettre à jour le profil
      await loadUserProfile(userCredential.user!.uid);
      await _updateLastLogin(userCredential.user!.uid);
      
      return userCredential;
    } catch (e) {
      _error = 'Erreur de connexion Google: ${e.toString()}';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Déconnexion
  Future<void> signOut() async {
    try {
      await Future.wait([
        _auth.signOut(),
        _googleSignIn.signOut(),
      ]);
      _currentUser = null;
      _error = null;
      notifyListeners();
    } catch (e) {
      _error = 'Erreur de déconnexion: ${e.toString()}';
      rethrow;
    }
  }

  /// Réinitialiser le mot de passe
  Future<void> resetPassword(String email) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      await _auth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      _error = _getAuthErrorMessage(e.code);
      rethrow;
    } catch (e) {
      _error = 'Erreur de réinitialisation: ${e.toString()}';
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Mettre à jour la dernière connexion
  Future<void> _updateLastLogin(String uid) async {
    try {
      await _firestore
          .collection(AppConstants.collectionUsers)
          .doc(uid)
          .update({
        'lastLoginAt': Timestamp.fromDate(DateTime.now()),
      });
      
      if (_currentUser != null) {
        _currentUser = _currentUser!.copyWith(lastLoginAt: DateTime.now());
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Erreur mise à jour lastLogin: $e');
    }
  }

  /// Messages d'erreur personnalisés
  String _getAuthErrorMessage(String code) {
    switch (code) {
      case 'invalid-email':
        return 'Adresse email invalide';
      case 'user-disabled':
        return 'Ce compte a été désactivé';
      case 'user-not-found':
        return 'Aucun utilisateur trouvé avec cet email';
      case 'wrong-password':
        return 'Mot de passe incorrect';
      case 'email-already-in-use':
        return 'Cette adresse email est déjà utilisée';
      case 'operation-not-allowed':
        return 'Cette opération n\'est pas autorisée';
      case 'weak-password':
        return 'Le mot de passe est trop faible';
      case 'network-request-failed':
        return AppConstants.errorNetwork;
      default:
        return AppConstants.errorGeneric;
    }
  }

  /// Vérifier si l'utilisateur a une permission
  bool hasPermission(String permission) {
    return _currentUser?.hasPermission(permission) ?? false;
  }

  /// Vérifier le rôle de l'utilisateur
  bool hasRole(String role) {
    return _currentUser?.role == role;
  }
}
