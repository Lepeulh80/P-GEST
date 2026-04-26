import 'dart:io';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as path;

/// Service de gestion des fichiers (logos, images) avec Firebase Storage
class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _imagePicker = ImagePicker();

  /// Upload d'un logo de magasin
  /// Retourne l'URL de téléchargement du fichier uploadé
  Future<String?> uploadStoreLogo({
    required String storeId,
    File? file,
    XFile? xFile,
  }) async {
    try {
      File? imageFile;
      
      if (file != null) {
        imageFile = file;
      } else if (xFile != null) {
        imageFile = File(xFile.path);
      } else {
        throw Exception('Aucune image fournie');
      }

      // Nommer le fichier avec l'ID du magasin
      final extension = path.extension(imageFile.path);
      final fileName = 'store_${storeId}_logo$extension';
      
      // Référence au bucket Firebase Storage
      final ref = _storage.ref().child('store_logos').child(fileName);
      
      // Upload du fichier
      final uploadTask = ref.putFile(imageFile);
      
      // Attendre la fin de l'upload
      final snapshot = await uploadTask;
      
      // Récupérer l'URL de téléchargement
      final downloadUrl = await snapshot.ref.getDownloadURL();
      
      return downloadUrl;
    } catch (e) {
      print('Erreur lors de l\'upload du logo: $e');
      rethrow;
    }
  }

  /// Sélectionner une image depuis la galerie
  Future<XFile?> pickImageFromGallery() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      return pickedFile;
    } catch (e) {
      print('Erreur lors de la sélection de l\'image: $e');
      return null;
    }
  }

  /// Prendre une photo avec la caméra
  Future<XFile?> takePhotoWithCamera() async {
    try {
      final XFile? pickedFile = await _imagePicker.pickImage(
        source: ImageSource.camera,
        maxWidth: 800,
        maxHeight: 800,
        imageQuality: 85,
      );
      return pickedFile;
    } catch (e) {
      print('Erreur lors de la prise de photo: $e');
      return null;
    }
  }

  /// Supprimer un logo de magasin
  Future<void> deleteStoreLogo(String storeId) async {
    try {
      // Tenter de supprimer les fichiers avec différentes extensions
      final extensions = ['.jpg', '.jpeg', '.png', '.webp'];
      
      for (final ext in extensions) {
        try {
          final fileName = 'store_${storeId}_logo$ext';
          final ref = _storage.ref().child('store_logos').child(fileName);
          await ref.delete();
        } catch (e) {
          // Ignorer si le fichier n'existe pas
        }
      }
    } catch (e) {
      print('Erreur lors de la suppression du logo: $e');
      rethrow;
    }
  }

  /// Upload générique de fichier
  Future<String?> uploadFile({
    required String filePath,
    required File file,
  }) async {
    try {
      final ref = _storage.ref().child(filePath);
      final uploadTask = ref.putFile(file);
      final snapshot = await uploadTask;
      return await snapshot.ref.getDownloadURL();
    } catch (e) {
      print('Erreur lors de l\'upload du fichier: $e');
      rethrow;
    }
  }

  /// Télécharger un fichier
  Future<File?> downloadFile({
    required String remotePath,
    required String localPath,
  }) async {
    try {
      final ref = _storage.ref().child(remotePath);
      await ref.writeToFile(File(localPath));
      return File(localPath);
    } catch (e) {
      print('Erreur lors du téléchargement du fichier: $e');
      return null;
    }
  }
}
