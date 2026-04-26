import 'package:hive/hive.dart';

part 'database.g.dart';

@HiveType(typeId: 0)
class ProductBox extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String description;

  @HiveField(3)
  double price;

  @HiveField(4)
  double costPrice;

  @HiveField(5)
  int stockQuantity;

  @HiveField(6)
  int minStockAlert;

  @HiveField(7)
  String categoryId;

  @HiveField(8)
  String categoryName;

  @HiveField(9)
  String? barcode;

  @HiveField(10)
  String? qrCode;

  @HiveField(11)
  String? imageUrl;

  @HiveField(12)
  String unit;

  @HiveField(13)
  bool isActive;

  @HiveField(14)
  DateTime createdAt;

  @HiveField(15)
  DateTime updatedAt;

  ProductBox({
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
    required this.createdAt,
    required this.updatedAt,
  });
}

@HiveType(typeId: 1)
class CategoryBox extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? description;

  @HiveField(3)
  String? parentCategoryId;

  @HiveField(4)
  int? colorValue;

  @HiveField(5)
  String? iconPath;

  @HiveField(6)
  bool isActive;

  @HiveField(7)
  int productCount;

  @HiveField(8)
  DateTime createdAt;

  CategoryBox({
    required this.id,
    required this.name,
    this.description,
    this.parentCategoryId,
    this.colorValue,
    this.iconPath,
    this.isActive = true,
    this.productCount = 0,
    required this.createdAt,
  });
}

@HiveType(typeId: 2)
class ContactBox extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  int type; // 0 = client, 1 = fournisseur

  @HiveField(2)
  String name;

  @HiveField(3)
  String? companyName;

  @HiveField(4)
  String? email;

  @HiveField(5)
  String? phone;

  @HiveField(6)
  String? mobile;

  @HiveField(7)
  String? address;

  @HiveField(8)
  String? city;

  @HiveField(9)
  String? country;

  @HiveField(10)
  String? taxId;

  @HiveField(11)
  String? registrationNumber;

  @HiveField(12)
  int defaultPaymentTerm;

  @HiveField(13)
  double creditLimit;

  @HiveField(14)
  double currentBalance;

  @HiveField(15)
  String? notes;

  @HiveField(16)
  String? logoPath;

  @HiveField(17)
  bool isActive;

  @HiveField(18)
  DateTime createdAt;

  @HiveField(19)
  DateTime updatedAt;

  ContactBox({
    required this.id,
    required this.type,
    required this.name,
    this.companyName,
    this.email,
    this.phone,
    this.mobile,
    this.address,
    this.city,
    this.country,
    this.taxId,
    this.registrationNumber,
    this.defaultPaymentTerm = 0,
    this.creditLimit = 0.0,
    this.currentBalance = 0.0,
    this.notes,
    this.logoPath,
    this.isActive = true,
    required this.createdAt,
    required this.updatedAt,
  });
}

@HiveType(typeId: 3)
class InvoiceBox extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String number;

  @HiveField(2)
  int type; // 0=facture, 1=proforma, 2=bonLivraison, 3=avoir

  @HiveField(3)
  int status; // 0=brouillon, 1=envoyee, 2=validee, 3=partiellementPayee, 4=payee, 5=annulee

  @HiveField(4)
  String clientId;

  @HiveField(5)
  String clientName;

  @HiveField(6)
  String? clientEmail;

  @HiveField(7)
  List items; // List<Map<String, dynamic>>

  @HiveField(8)
  double globalDiscount;

  @HiveField(9)
  double taxRate;

  @HiveField(10)
  double shippingCost;

  @HiveField(11)
  double subtotal;

  @HiveField(12)
  double totalHT;

  @HiveField(13)
  double totalTVA;

  @HiveField(14)
  double totalTTC;

  @HiveField(15)
  List payments; // List<Map<String, dynamic>>

  @HiveField(16)
  double remainingBalance;

  @HiveField(17)
  DateTime issueDate;

  @HiveField(18)
  DateTime? dueDate;

  @HiveField(19)
  String? notes;

  @HiveField(20)
  String? terms;

  @HiveField(21)
  String? pdfPath;

  @HiveField(22)
  bool isSent;

  @HiveField(23)
  DateTime createdAt;

  @HiveField(24)
  DateTime updatedAt;

  @HiveField(25)
  String? storeId; // ID du magasin pour le multi-stores

  InvoiceBox({
    required this.id,
    required this.number,
    required this.type,
    this.status = 0,
    required this.clientId,
    required this.clientName,
    this.clientEmail,
    required this.items,
    this.globalDiscount = 0.0,
    this.taxRate = 18.0,
    this.shippingCost = 0.0,
    required this.subtotal,
    required this.totalHT,
    required this.totalTVA,
    required this.totalTTC,
    this.payments = const [],
    required this.remainingBalance,
    required this.issueDate,
    this.dueDate,
    this.notes,
    this.terms,
    this.pdfPath,
    this.isSent = false,
    required this.createdAt,
    required this.updatedAt,
    this.storeId,
  });
}

@HiveType(typeId: 8)
class StoreBox extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String? address;

  @HiveField(3)
  String? phone;

  @HiveField(4)
  String? email;

  @HiveField(5)
  String? logoPath;

  @HiveField(6)
  String currency;

  @HiveField(7)
  bool isActive;

  @HiveField(8)
  DateTime createdAt;

  @HiveField(9)
  String? managerId;

  StoreBox({
    required this.id,
    required this.name,
    this.address,
    this.phone,
    this.email,
    this.logoPath,
    this.currency = 'USD',
    this.isActive = true,
    required this.createdAt,
    this.managerId,
  });
}
