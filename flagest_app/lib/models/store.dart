import 'package:cloud_firestore/cloud_firestore.dart';

enum StoreStatus { active, inactive, maintenance }

class Store {
  final String id;
  final String name;
  final String code; // Code unique pour identification rapide
  final String? address;
  final String? phone;
  final String? email;
  final String? logoUrl;
  final String currency; // Devise spécifique au magasin (FC, USD, EUR...)
  final StoreStatus status;
  final List<String> userIds; // IDs des utilisateurs assignés à ce magasin
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? ownerId; // Propriétaire principal
  final String? managerId; // ID du responsable du magasin

  Store({
    required this.id,
    required this.name,
    required this.code,
    this.address,
    this.phone,
    this.email,
    this.logoUrl,
    this.currency = 'USD',
    this.status = StoreStatus.active,
    this.userIds = const [],
    required this.createdAt,
    this.updatedAt,
    this.ownerId,
    this.managerId,
  });

  factory Store.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Store(
      id: doc.id,
      name: data['name'] ?? '',
      code: data['code'] ?? '',
      address: data['address'],
      phone: data['phone'],
      email: data['email'],
      logoUrl: data['logoUrl'],
      currency: data['currency'] ?? 'USD',
      status: StoreStatus.values.firstWhere(
        (e) => e.toString() == 'StoreStatus.${data['status']}',
        orElse: () => StoreStatus.active,
      ),
      userIds: List<String>.from(data['userIds'] ?? []),
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      updatedAt: data['updatedAt'] != null 
          ? (data['updatedAt'] as Timestamp).toDate() 
          : null,
      ownerId: data['ownerId'],
      managerId: data['managerId'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'name': name,
      'code': code,
      'address': address,
      'phone': phone,
      'email': email,
      'logoUrl': logoUrl,
      'currency': currency,
      'status': status.toString().split('.').last,
      'userIds': userIds,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': updatedAt != null 
          ? Timestamp.fromDate(updatedAt!) 
          : FieldValue.serverTimestamp(),
      'ownerId': ownerId,
      'managerId': managerId,
    };
  }

  Store copyWith({
    String? name,
    String? code,
    String? address,
    String? phone,
    String? email,
    String? logoUrl,
    String? currency,
    StoreStatus? status,
    List<String>? userIds,
    DateTime? updatedAt,
    String? ownerId,
    String? managerId,
  }) {
    return Store(
      id: id,
      name: name ?? this.name,
      code: code ?? this.code,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      logoUrl: logoUrl ?? this.logoUrl,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      userIds: userIds ?? this.userIds,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      ownerId: ownerId ?? this.ownerId,
      managerId: managerId ?? this.managerId,
    );
  }

  bool get isActive => status == StoreStatus.active;
  
  String get statusLabel {
    switch (status) {
      case StoreStatus.active: return 'Actif';
      case StoreStatus.inactive: return 'Désactivé';
      case StoreStatus.maintenance: return 'Maintenance';
    }
  }
}
