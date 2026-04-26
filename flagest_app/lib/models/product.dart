import 'package:flutter/material.dart';

class Product {
  final String id;
  final String name;
  final String description;
  final double price;
  final double costPrice;
  final int stockQuantity;
  final int minStockAlert;
  final String categoryId;
  final String categoryName;
  final String? barcode;
  final String? qrCode;
  final String? imageUrl;
  final String unit; // pièce, kg, litre, etc.
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
  final Map<String, dynamic>? metadata; // Pour attributs personnalisés
  
  // NOUVEAU: Spécifique Électronique & Quincaillerie
  final bool hasSerialNumber; // Pour IMEI/SN (électronique)
  final List<String>? serialNumbers; // Liste des numéros de série en stock
  final bool hasWarranty;
  final int warrantyMonths;
  final String? supplierId;
  final String? storeId; // Multi-magasin
  final double marginPercent; // Marge calculée
  final String? location; // Emplacement dans le magasin (Rayon A, Étagère 3)
  final List<String>? images; // Multiple images du produit

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.costPrice,
    required this.stockQuantity,
    this.minStockAlert = 5,
    required this.categoryId,
    required this.categoryName,
    this.barcode,
    this.qrCode,
    this.imageUrl,
    this.unit = 'pièce',
    this.isActive = true,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.metadata,
    this.hasSerialNumber = false,
    this.serialNumbers,
    this.hasWarranty = false,
    this.warrantyMonths = 12,
    this.supplierId,
    this.storeId,
    this.marginPercent = 0.0,
    this.location,
    this.images,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now(),
        marginPercent = ((price - costPrice) / price * 100);

  double get margin => price - costPrice;
  bool get isLowStock => stockQuantity <= minStockAlert;
  bool get isOutOfStock => stockQuantity == 0;
  
  // Valeur totale du stock
  double get totalStockValue => costPrice * stockQuantity;
  
  // Valeur de vente totale potentielle
  double get potentialRevenue => price * stockQuantity;

  Product copyWith({
    String? id,
    String? name,
    String? description,
    double? price,
    double? costPrice,
    int? stockQuantity,
    int? minStockAlert,
    String? categoryId,
    String? categoryName,
    String? barcode,
    String? qrCode,
    String? imageUrl,
    String? unit,
    bool? isActive,
    DateTime? updatedAt,
    Map<String, dynamic>? metadata,
    bool? hasSerialNumber,
    List<String>? serialNumbers,
    bool? hasWarranty,
    int? warrantyMonths,
    String? supplierId,
    String? storeId,
    String? location,
    List<String>? images,
  }) {
    return Product(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      price: price ?? this.price,
      costPrice: costPrice ?? this.costPrice,
      stockQuantity: stockQuantity ?? this.stockQuantity,
      minStockAlert: minStockAlert ?? this.minStockAlert,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      barcode: barcode ?? this.barcode,
      qrCode: qrCode ?? this.qrCode,
      imageUrl: imageUrl ?? this.imageUrl,
      unit: unit ?? this.unit,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
      metadata: metadata ?? this.metadata,
      hasSerialNumber: hasSerialNumber ?? this.hasSerialNumber,
      serialNumbers: serialNumbers ?? this.serialNumbers,
      hasWarranty: hasWarranty ?? this.hasWarranty,
      warrantyMonths: warrantyMonths ?? this.warrantyMonths,
      supplierId: supplierId ?? this.supplierId,
      storeId: storeId ?? this.storeId,
      location: location ?? this.location,
      images: images ?? this.images,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'price': price,
      'costPrice': costPrice,
      'stockQuantity': stockQuantity,
      'minStockAlert': minStockAlert,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'barcode': barcode,
      'qrCode': qrCode,
      'imageUrl': imageUrl,
      'unit': unit,
      'isActive': isActive ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'metadata': metadata,
      'hasSerialNumber': hasSerialNumber,
      'serialNumbers': serialNumbers,
      'hasWarranty': hasWarranty,
      'warrantyMonths': warrantyMonths,
      'supplierId': supplierId,
      'storeId': storeId,
      'marginPercent': marginPercent,
      'location': location,
      'images': images,
    };
  }

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      name: map['name'],
      description: map['description'] ?? '',
      price: (map['price'] as num).toDouble(),
      costPrice: (map['costPrice'] as num).toDouble(),
      stockQuantity: map['stockQuantity'] as int,
      minStockAlert: map['minStockAlert'] as int? ?? 5,
      categoryId: map['categoryId'],
      categoryName: map['categoryName'],
      barcode: map['barcode'],
      qrCode: map['qrCode'],
      imageUrl: map['imageUrl'],
      unit: map['unit'] ?? 'pièce',
      isActive: map['isActive'] == 1 || map['isActive'] == true,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
      metadata: map['metadata'] as Map<String, dynamic>?,
      hasSerialNumber: map['hasSerialNumber'] ?? false,
      serialNumbers: map['serialNumbers'] != null 
          ? List<String>.from(map['serialNumbers']) 
          : null,
      hasWarranty: map['hasWarranty'] ?? false,
      warrantyMonths: map['warrantyMonths'] ?? 12,
      supplierId: map['supplierId'],
      storeId: map['storeId'],
      location: map['location'],
      images: map['images'] != null ? List<String>.from(map['images']) : null,
    );
  }

  @override
  String toString() => name;
}
