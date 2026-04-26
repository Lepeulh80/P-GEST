import 'package:hive/hive.dart';

part 'product_model.g.dart';

@HiveType(typeId: 0)
class ProductModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String description;

  @HiveField(3)
  String sku;

  @HiveField(4)
  String barcode;

  @HiveField(5)
  String categoryId;

  @HiveField(6)
  String categoryName;

  @HiveField(7)
  double purchasePrice;

  @HiveField(8)
  double sellingPrice;

  @HiveField(9)
  int quantity;

  @HiveField(10)
  int minStockLevel;

  @HiveField(11)
  int maxStockLevel;

  @HiveField(12)
  String unit;

  @HiveField(13)
  double taxRate;

  @HiveField(14)
  List<String> images;

  @HiveField(15)
  Map<String, dynamic> attributes;

  @HiveField(16)
  bool isActive;

  @HiveField(17)
  bool isFavorite;

  @HiveField(18)
  DateTime createdAt;

  @HiveField(19)
  DateTime updatedAt;

  @HiveField(20)
  String? supplierId;

  @HiveField(21)
  String? supplierName;

  @HiveField(22)
  String? location;

  @HiveField(23)
  double? weight;

  @HiveField(24)
  Map<String, dynamic>? dimensions;

  ProductModel({
    required this.id,
    required this.name,
    this.description = '',
    required this.sku,
    this.barcode = '',
    required this.categoryId,
    this.categoryName = '',
    required this.purchasePrice,
    required this.sellingPrice,
    required this.quantity,
    this.minStockLevel = 10,
    this.maxStockLevel = 1000,
    this.unit = 'unité',
    this.taxRate = 18.0,
    this.images = const [],
    this.attributes = const {},
    this.isActive = true,
    this.isFavorite = false,
    required this.createdAt,
    required this.updatedAt,
    this.supplierId,
    this.supplierName,
    this.location,
    this.weight,
    this.dimensions,
  });

  // Get total value
  double get totalValue => sellingPrice * quantity;

  // Get profit margin
  double get profitMargin => sellingPrice - purchasePrice;

  // Get profit margin percentage
  double get profitMarginPercentage =>
      ((sellingPrice - purchasePrice) / sellingPrice) * 100;

  // Check if stock is low
  bool get isLowStock => quantity <= minStockLevel;

  // Check if stock is critical
  bool get isCriticalStock => quantity <= (minStockLevel / 2);

  // Get stock status
  String get stockStatus {
    if (quantity == 0) return 'Épuisé';
    if (isCriticalStock) return 'Critique';
    if (isLowStock) return 'Faible';
    return 'En stock';
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'sku': sku,
      'barcode': barcode,
      'categoryId': categoryId,
      'categoryName': categoryName,
      'purchasePrice': purchasePrice,
      'sellingPrice': sellingPrice,
      'quantity': quantity,
      'minStockLevel': minStockLevel,
      'maxStockLevel': maxStockLevel,
      'unit': unit,
      'taxRate': taxRate,
      'images': images,
      'attributes': attributes,
      'isActive': isActive,
      'isFavorite': isFavorite,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'supplierId': supplierId,
      'supplierName': supplierName,
      'location': location,
      'weight': weight,
      'dimensions': dimensions,
    };
  }

  // Create from JSON
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      sku: json['sku'] ?? '',
      barcode: json['barcode'] ?? '',
      categoryId: json['categoryId'] ?? '',
      categoryName: json['categoryName'] ?? '',
      purchasePrice: (json['purchasePrice'] ?? 0).toDouble(),
      sellingPrice: (json['sellingPrice'] ?? 0).toDouble(),
      quantity: json['quantity'] ?? 0,
      minStockLevel: json['minStockLevel'] ?? 10,
      maxStockLevel: json['maxStockLevel'] ?? 1000,
      unit: json['unit'] ?? 'unité',
      taxRate: (json['taxRate'] ?? 18.0).toDouble(),
      images: List<String>.from(json['images'] ?? []),
      attributes: Map<String, dynamic>.from(json['attributes'] ?? {}),
      isActive: json['isActive'] ?? true,
      isFavorite: json['isFavorite'] ?? false,
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      supplierId: json['supplierId'],
      supplierName: json['supplierName'],
      location: json['location'],
      weight: json['weight']?.toDouble(),
      dimensions: json['dimensions'] != null
          ? Map<String, dynamic>.from(json['dimensions'])
          : null,
    );
  }

  // Copy with
  ProductModel copyWith({
    String? id,
    String? name,
    String? description,
    String? sku,
    String? barcode,
    String? categoryId,
    String? categoryName,
    double? purchasePrice,
    double? sellingPrice,
    int? quantity,
    int? minStockLevel,
    int? maxStockLevel,
    String? unit,
    double? taxRate,
    List<String>? images,
    Map<String, dynamic>? attributes,
    bool? isActive,
    bool? isFavorite,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? supplierId,
    String? supplierName,
    String? location,
    double? weight,
    Map<String, dynamic>? dimensions,
  }) {
    return ProductModel(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      sku: sku ?? this.sku,
      barcode: barcode ?? this.barcode,
      categoryId: categoryId ?? this.categoryId,
      categoryName: categoryName ?? this.categoryName,
      purchasePrice: purchasePrice ?? this.purchasePrice,
      sellingPrice: sellingPrice ?? this.sellingPrice,
      quantity: quantity ?? this.quantity,
      minStockLevel: minStockLevel ?? this.minStockLevel,
      maxStockLevel: maxStockLevel ?? this.maxStockLevel,
      unit: unit ?? this.unit,
      taxRate: taxRate ?? this.taxRate,
      images: images ?? this.images,
      attributes: attributes ?? this.attributes,
      isActive: isActive ?? this.isActive,
      isFavorite: isFavorite ?? this.isFavorite,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      supplierId: supplierId ?? this.supplierId,
      supplierName: supplierName ?? this.supplierName,
      location: location ?? this.location,
      weight: weight ?? this.weight,
      dimensions: dimensions ?? this.dimensions,
    );
  }

  @override
  String toString() {
    return 'ProductModel(id: $id, name: $name, sku: $sku, quantity: $quantity)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ProductModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}
