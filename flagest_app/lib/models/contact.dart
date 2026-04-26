import 'package:flutter/material.dart';

enum ContactType { client, fournisseur, both }

enum PaymentTerm { comptant, credit_30j, credit_60j, credit_90j, personnalise }

class Contact {
  final String id;
  final ContactType type;
  final String name;
  final String? companyName;
  final String? email;
  final String? phone;
  final String? mobile;
  final String? address;
  final String? city;
  final String? country;
  final String? postalCode;
  final String? taxId;
  final String? rccm;
  final String? logoUrl;
  final PaymentTerm defaultPaymentTerm;
  final double creditLimit;
  final int creditDays;
  final double currentBalance;
  final double totalPurchases;
  final double totalSales;
  final int transactionsCount;
  final String? notes;
  final bool isActive;
  final bool isVip;
  final String? storeId;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? lastTransactionDate;
  final Map<String, dynamic>? metadata;

  Contact({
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
    this.postalCode,
    this.taxId,
    this.rccm,
    this.logoUrl,
    this.defaultPaymentTerm = PaymentTerm.comptant,
    this.creditLimit = 0.0,
    this.creditDays = 0,
    this.currentBalance = 0.0,
    this.totalPurchases = 0.0,
    this.totalSales = 0.0,
    this.transactionsCount = 0,
    this.notes,
    this.isActive = true,
    this.isVip = false,
    this.storeId,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.lastTransactionDate,
    this.metadata,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  String get displayName => companyName ?? name;
  bool get isClient => type == ContactType.client || type == ContactType.both;
  bool get isFournisseur => type == ContactType.fournisseur || type == ContactType.both;
  bool get isBoth => type == ContactType.both;
  bool get hasDebt => currentBalance > 0;
  bool get hasCredit => currentBalance < 0;
  bool get isOverCreditLimit => currentBalance > creditLimit && creditLimit > 0;
  bool get canGrantCredit => !isOverCreditLimit && creditLimit > 0;
  
  int get score {
    if (transactionsCount == 0) return 50;
    int score = 50;
    if (type == ContactType.client || type == ContactType.both) {
      if (totalPurchases > 10000) score += 20;
      else if (totalPurchases > 5000) score += 15;
      else if (totalPurchases > 1000) score += 10;
    }
    if (type == ContactType.fournisseur || type == ContactType.both) {
      if (totalSales > 10000) score += 20;
      else if (totalSales > 5000) score += 15;
      else if (totalSales > 1000) score += 10;
    }
    if (transactionsCount > 50) score += 15;
    else if (transactionsCount > 20) score += 10;
    else if (transactionsCount > 5) score += 5;
    if (hasDebt) score -= 20;
    if (isOverCreditLimit) score -= 30;
    if (isVip) score += 10;
    return score.clamp(0, 100);
  }
  
  String get scoreLabel {
    final s = score;
    if (s >= 80) return 'Excellent';
    if (s >= 60) return 'Bon';
    if (s >= 40) return 'Moyen';
    return 'À surveiller';
  }
  
  Color get scoreColor {
    final s = score;
    if (s >= 80) return Colors.green;
    if (s >= 60) return Colors.orange;
    return Colors.red;
  }

  Contact copyWith({
    String? id, ContactType? type, String? name, String? companyName,
    String? email, String? phone, String? mobile, String? address,
    String? city, String? country, String? postalCode, String? taxId,
    String? rccm, String? logoUrl, PaymentTerm? defaultPaymentTerm,
    double? creditLimit, int? creditDays, double? currentBalance,
    double? totalPurchases, double? totalSales, int? transactionsCount,
    String? notes, bool? isActive, bool? isVip, String? storeId,
    DateTime? updatedAt, DateTime? lastTransactionDate,
    Map<String, dynamic>? metadata,
  }) {
    return Contact(
      id: id ?? this.id, type: type ?? this.type, name: name ?? this.name,
      companyName: companyName ?? this.companyName, email: email ?? this.email,
      phone: phone ?? this.phone, mobile: mobile ?? this.mobile,
      address: address ?? this.address, city: city ?? this.city,
      country: country ?? this.country, postalCode: postalCode ?? this.postalCode,
      taxId: taxId ?? this.taxId, rccm: rccm ?? this.rccm,
      logoUrl: logoUrl ?? this.logoUrl,
      defaultPaymentTerm: defaultPaymentTerm ?? this.defaultPaymentTerm,
      creditLimit: creditLimit ?? this.creditLimit,
      creditDays: creditDays ?? this.creditDays,
      currentBalance: currentBalance ?? this.currentBalance,
      totalPurchases: totalPurchases ?? this.totalPurchases,
      totalSales: totalSales ?? this.totalSales,
      transactionsCount: transactionsCount ?? this.transactionsCount,
      notes: notes ?? this.notes, isActive: isActive ?? this.isActive,
      isVip: isVip ?? this.isVip, storeId: storeId ?? this.storeId,
      createdAt: createdAt, updatedAt: updatedAt ?? DateTime.now(),
      lastTransactionDate: lastTransactionDate ?? this.lastTransactionDate,
      metadata: metadata ?? this.metadata,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id, 'type': type.index, 'name': name, 'companyName': companyName,
      'email': email, 'phone': phone, 'mobile': mobile, 'address': address,
      'city': city, 'country': country, 'postalCode': postalCode,
      'taxId': taxId, 'rccm': rccm, 'logoUrl': logoUrl,
      'defaultPaymentTerm': defaultPaymentTerm.index,
      'creditLimit': creditLimit, 'creditDays': creditDays,
      'currentBalance': currentBalance, 'totalPurchases': totalPurchases,
      'totalSales': totalSales, 'transactionsCount': transactionsCount,
      'notes': notes, 'isActive': isActive ? 1 : 0, 'isVip': isVip ? 1 : 0,
      'storeId': storeId, 'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'lastTransactionDate': lastTransactionDate?.toIso8601String(),
      'metadata': metadata,
    };
  }

  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      id: map['id'], type: ContactType.values[map['type'] as int],
      name: map['name'], companyName: map['companyName'],
      email: map['email'], phone: map['phone'], mobile: map['mobile'],
      address: map['address'], city: map['city'], country: map['country'],
      postalCode: map['postalCode'], taxId: map['taxId'], rccm: map['rccm'],
      logoUrl: map['logoUrl'],
      defaultPaymentTerm: PaymentTerm.values[map['defaultPaymentTerm'] as int],
      creditLimit: (map['creditLimit'] as num?)?.toDouble() ?? 0.0,
      creditDays: map['creditDays'] ?? 0,
      currentBalance: (map['currentBalance'] as num?)?.toDouble() ?? 0.0,
      totalPurchases: (map['totalPurchases'] as num?)?.toDouble() ?? 0.0,
      totalSales: (map['totalSales'] as num?)?.toDouble() ?? 0.0,
      transactionsCount: map['transactionsCount'] ?? 0,
      notes: map['notes'],
      isActive: map['isActive'] == 1 || map['isActive'] == true,
      isVip: map['isVip'] == 1 || map['isVip'] == true,
      storeId: map['storeId'],
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
      lastTransactionDate: map['lastTransactionDate'] != null 
          ? DateTime.parse(map['lastTransactionDate']) : null,
      metadata: map['metadata'] as Map<String, dynamic>?,
    );
  }

  @override
  String toString() => displayName;
}
