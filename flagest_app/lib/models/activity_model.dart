import 'package:cloud_firestore/cloud_firestore.dart';

/// 📊 Modèle d'Activité - Pour la timeline du Dashboard
/// Représente une transaction ou événement dans l'historique
class ActivityModel {
  final String id;
  final String type; // sale, payment, stock, invoice, customer
  final String title;
  final String subtitle;
  final double? amount;
  final bool isPositive;
  final String status; // completed, pending, cancelled
  final DateTime timestamp;
  final String? userId;
  final String? storeId;
  final Map<String, dynamic>? metadata;

  ActivityModel({
    required this.id,
    required this.type,
    required this.title,
    required this.subtitle,
    this.amount,
    this.isPositive = true,
    this.status = 'pending',
    required this.timestamp,
    this.userId,
    this.storeId,
    this.metadata,
  });

  factory ActivityModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ActivityModel(
      id: doc.id,
      type: data['type'] ?? '',
      title: data['title'] ?? '',
      subtitle: data['subtitle'] ?? '',
      amount: data['amount']?.toDouble(),
      isPositive: data['isPositive'] ?? true,
      status: data['status'] ?? 'pending',
      timestamp: (data['timestamp'] as Timestamp).toDate(),
      userId: data['userId'],
      storeId: data['storeId'],
      metadata: data['metadata'] != null 
          ? Map<String, dynamic>.from(data['metadata']) 
          : null,
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'type': type,
      'title': title,
      'subtitle': subtitle,
      'amount': amount,
      'isPositive': isPositive,
      'status': status,
      'timestamp': Timestamp.fromDate(timestamp),
      'userId': userId,
      'storeId': storeId,
      'metadata': metadata,
    };
  }

  /// Crée une activité de vente
  static ActivityModel createSale({
    required String id,
    required String clientName,
    required double amount,
    required DateTime timestamp,
    String? storeId,
  }) {
    return ActivityModel(
      id: id,
      type: 'sale',
      title: 'Nouvelle vente',
      subtitle: 'Client: $clientName',
      amount: amount,
      isPositive: true,
      status: 'completed',
      timestamp: timestamp,
      storeId: storeId,
      metadata: {'clientName': clientName},
    );
  }

  /// Crée une activité de paiement
  static ActivityModel createPayment({
    required String id,
    required String invoiceRef,
    required double amount,
    required DateTime timestamp,
    String? storeId,
  }) {
    return ActivityModel(
      id: id,
      type: 'payment',
      title: 'Paiement reçu',
      subtitle: 'Facture: $invoiceRef',
      amount: amount,
      isPositive: true,
      status: 'completed',
      timestamp: timestamp,
      storeId: storeId,
      metadata: {'invoiceRef': invoiceRef},
    );
  }

  /// Crée une activité de stock
  static ActivityModel createStock({
    required String id,
    required String productName,
    required int quantity,
    required DateTime timestamp,
    String? storeId,
  }) {
    return ActivityModel(
      id: id,
      type: 'stock',
      title: quantity > 0 ? 'Réapprovisionnement' : 'Sortie de stock',
      subtitle: 'Produit: $productName (${quantity > 0 ? '+' : ''}$quantity)',
      amount: null,
      isPositive: quantity > 0,
      status: 'completed',
      timestamp: timestamp,
      storeId: storeId,
      metadata: {'productName': productName, 'quantity': quantity},
    );
  }

  /// Crée une activité de facture
  static ActivityModel createInvoice({
    required String id,
    required String clientName,
    required double amount,
    required String status,
    required DateTime timestamp,
    String? storeId,
  }) {
    return ActivityModel(
      id: id,
      type: 'invoice',
      title: 'Facture ${status == 'paid' ? 'payée' : 'créée'}',
      subtitle: 'Client: $clientName',
      amount: amount,
      isPositive: status == 'paid',
      status: status,
      timestamp: timestamp,
      storeId: storeId,
      metadata: {'clientName': clientName, 'status': status},
    );
  }

  /// Crée une activité de nouveau client
  static ActivityModel createCustomer({
    required String id,
    required String customerName,
    required DateTime timestamp,
    String? storeId,
  }) {
    return ActivityModel(
      id: id,
      type: 'customer',
      title: 'Nouveau client',
      subtitle: customerName,
      amount: null,
      isPositive: true,
      status: 'completed',
      timestamp: timestamp,
      storeId: storeId,
      metadata: {'customerName': customerName},
    );
  }
}
