import 'package:flutter/material.dart';

enum InvoiceType { facture, proforma, bonLivraison, avoir }

enum InvoiceStatus { brouillon, envoyee, validee, partiellementPayee, payee, annulee }

enum PaymentMethod { especes, mobileMoney, carte, virement, cheque, credit }

/// Extension pour convertir un devis en facture
extension InvoiceTypeExtension on InvoiceType {
  bool get isProforma => this == InvoiceType.proforma;
  bool get isFacture => this == InvoiceType.facture;
}

class InvoiceItem {
  final String id;
  final String productId;
  final String productName;
  final double quantity;
  final String unit;
  final double unitPrice;
  final double discount; // en pourcentage (0-100)
  final double taxRate; // TVA en pourcentage
  final double total;

  InvoiceItem({
    required this.id,
    required this.productId,
    required this.productName,
    required this.quantity,
    this.unit = 'pièce',
    required this.unitPrice,
    this.discount = 0.0,
    this.taxRate = 18.0, // TVA par défaut
    double? total,
  }) : total = total ?? _calculateTotal(quantity, unitPrice, discount, taxRate);

  static double _calculateTotal(double qty, double price, double discount, double tax) {
    double subtotal = qty * price;
    double afterDiscount = subtotal * (1 - discount / 100);
    return afterDiscount * (1 + tax / 100);
  }

  double get subtotal => quantity * unitPrice;
  double get discountAmount => subtotal * (discount / 100);
  double get priceAfterDiscount => subtotal - discountAmount;
  double get taxAmount => priceAfterDiscount * (taxRate / 100);

  InvoiceItem copyWith({
    String? id,
    String? productId,
    String? productName,
    double? quantity,
    String? unit,
    double? unitPrice,
    double? discount,
    double? taxRate,
  }) {
    return InvoiceItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      productName: productName ?? this.productName,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      unitPrice: unitPrice ?? this.unitPrice,
      discount: discount ?? this.discount,
      taxRate: taxRate ?? this.taxRate,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'productId': productId,
      'productName': productName,
      'quantity': quantity,
      'unit': unit,
      'unitPrice': unitPrice,
      'discount': discount,
      'taxRate': taxRate,
      'total': total,
    };
  }

  factory InvoiceItem.fromMap(Map<String, dynamic> map) {
    return InvoiceItem(
      id: map['id'],
      productId: map['productId'],
      productName: map['productName'],
      quantity: (map['quantity'] as num).toDouble(),
      unit: map['unit'] ?? 'pièce',
      unitPrice: (map['unitPrice'] as num).toDouble(),
      discount: (map['discount'] as num?)?.toDouble() ?? 0.0,
      taxRate: (map['taxRate'] as num?)?.toDouble() ?? 18.0,
      total: (map['total'] as num).toDouble(),
    );
  }
}

class Payment {
  final String id;
  final String invoiceId;
  final double amount;
  final PaymentMethod method;
  final DateTime paymentDate;
  final String? reference; // N° transaction
  final String? notes;

  Payment({
    required this.id,
    required this.invoiceId,
    required this.amount,
    required this.method,
    DateTime? paymentDate,
    this.reference,
    this.notes,
  }) : paymentDate = paymentDate ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoiceId': invoiceId,
      'amount': amount,
      'method': method.index,
      'paymentDate': paymentDate.toIso8601String(),
      'reference': reference,
      'notes': notes,
    };
  }

  factory Payment.fromMap(Map<String, dynamic> map) {
    return Payment(
      id: map['id'],
      invoiceId: map['invoiceId'],
      amount: (map['amount'] as num).toDouble(),
      method: PaymentMethod.values[map['method'] as int],
      paymentDate: DateTime.parse(map['paymentDate']),
      reference: map['reference'],
      notes: map['notes'],
    );
  }
}

class Invoice {
  final String id;
  final String number; // N° de facture (ex: FAC-2024-001)
  final InvoiceType type;
  final InvoiceStatus status;
  final String clientId;
  final String clientName;
  final String? clientEmail;
  final List<InvoiceItem> items;
  final double subtotal; // Total HT avant remise globale
  final double globalDiscount; // Remise globale en pourcentage
  final double taxRate; // TVA par défaut
  final double shippingCost; // Frais de livraison
  final double totalHT; // Total HT après remise globale
  final double totalTVA; // Montant TVA
  final double totalTTC; // Total TTC
  final List<Payment> payments;
  final double remainingBalance; // Reste à payer
  final DateTime issueDate;
  final DateTime? dueDate; // Date d'échéance
  final String? notes;
  final String? terms; // Conditions de paiement
  final String? pdfPath;
  final bool isSent;
  final DateTime createdAt;
  final DateTime updatedAt;

  Invoice({
    required this.id,
    required this.number,
    required this.type,
    this.status = InvoiceStatus.brouillon,
    required this.clientId,
    required this.clientName,
    this.clientEmail,
    required this.items,
    this.globalDiscount = 0.0,
    this.taxRate = 18.0,
    this.shippingCost = 0.0,
    this.payments = const [],
    this.notes,
    this.terms,
    this.pdfPath,
    this.isSent = false,
    DateTime? issueDate,
    this.dueDate,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : issueDate = issueDate ?? DateTime.now(),
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now(),
        subtotal = _calculateSubtotal(items),
        totalHT = _calculateTotalHT(items, globalDiscount),
        totalTVA = _calculateTotalTVA(items, globalDiscount, taxRate),
        totalTTC = _calculateTotalTTC(items, globalDiscount, taxRate, shippingCost),
        remainingBalance = _calculateRemainingBalance(_calculateTotalTTC(items, globalDiscount, taxRate, shippingCost), payments);

  static double _calculateSubtotal(List<InvoiceItem> items) {
    return items.fold(0.0, (sum, item) => sum + item.subtotal);
  }

  static double _calculateTotalHT(List<InvoiceItem> items, double globalDiscount) {
    double subtotal = _calculateSubtotal(items);
    return subtotal * (1 - globalDiscount / 100);
  }

  static double _calculateTotalTVA(List<InvoiceItem> items, double globalDiscount, double taxRate) {
    double totalHT = _calculateTotalHT(items, globalDiscount);
    // Calcul simplifié - dans un cas réel, il faudrait calculer par taux de TVA
    return totalHT * (taxRate / 100);
  }

  static double _calculateTotalTTC(List<InvoiceItem> items, double globalDiscount, double taxRate, double shippingCost) {
    double totalHT = _calculateTotalHT(items, globalDiscount);
    double totalTVA = _calculateTotalTVA(items, globalDiscount, taxRate);
    return totalHT + totalTVA + shippingCost;
  }

  static double _calculateRemainingBalance(double totalTTC, List<Payment> payments) {
    double paid = payments.fold(0.0, (sum, payment) => sum + payment.amount);
    return totalTTC - paid;
  }

  bool get isFullyPaid => remainingBalance <= 0.01;
  bool get hasPartialPayment => payments.isNotEmpty && !isFullyPaid;
  bool get isOverdue => dueDate != null && DateTime.now().isAfter(dueDate!) && !isFullyPaid;

  double get totalPaid => payments.fold(0.0, (sum, payment) => sum + payment.amount);

  /// Vérifier si c'est un devis (proforma)
  bool get isProforma => type == InvoiceType.proforma;
  
  /// Vérifier si c'est une facture
  bool get isFacture => type == InvoiceType.facture;

  /// Convertir ce devis en facture
  /// Retourne une nouvelle Invoice de type facture avec les mêmes données
  Invoice convertToFacture({String? newNumber}) {
    if (!isProforma) {
      throw Exception('Seuls les devis (proformas) peuvent être convertis en facture');
    }

    return copyWith(
      type: InvoiceType.facture,
      number: newNumber ?? number.replaceAll('DEVIS', 'FAC'),
      status: InvoiceStatus.brouillon,
      updatedAt: DateTime.now(),
    );
  }

  /// Obtenir le label du statut pour l'affichage
  String get statusLabel {
    switch (status) {
      case InvoiceStatus.brouillon:
        return 'Brouillon';
      case InvoiceStatus.envoyee:
        return 'Envoyée';
      case InvoiceStatus.validee:
        return 'Validée';
      case InvoiceStatus.partiellementPayee:
        return 'Partiellement payée';
      case InvoiceStatus.payee:
        return 'Payée';
      case InvoiceStatus.annulee:
        return 'Annulée';
    }
  }

  /// Obtenir la couleur du statut pour l'affichage
  Color getStatusColor() {
    switch (status) {
      case InvoiceStatus.brouillon:
        return Colors.grey;
      case InvoiceStatus.envoyee:
        return Colors.blue;
      case InvoiceStatus.validee:
        return Colors.orange;
      case InvoiceStatus.partiellementPayee:
        return Colors.amber;
      case InvoiceStatus.payee:
        return Colors.green;
      case InvoiceStatus.annulee:
        return Colors.red;
    }
  }

  Invoice copyWith({
    String? id,
    String? number,
    InvoiceType? type,
    InvoiceStatus? status,
    String? clientId,
    String? clientName,
    String? clientEmail,
    List<InvoiceItem>? items,
    double? globalDiscount,
    double? taxRate,
    double? shippingCost,
    List<Payment>? payments,
    String? notes,
    String? terms,
    String? pdfPath,
    bool? isSent,
    DateTime? issueDate,
    DateTime? dueDate,
    DateTime? updatedAt,
  }) {
    return Invoice(
      id: id ?? this.id,
      number: number ?? this.number,
      type: type ?? this.type,
      status: status ?? this.status,
      clientId: clientId ?? this.clientId,
      clientName: clientName ?? this.clientName,
      clientEmail: clientEmail ?? this.clientEmail,
      items: items ?? this.items,
      globalDiscount: globalDiscount ?? this.globalDiscount,
      taxRate: taxRate ?? this.taxRate,
      shippingCost: shippingCost ?? this.shippingCost,
      payments: payments ?? this.payments,
      notes: notes ?? this.notes,
      terms: terms ?? this.terms,
      pdfPath: pdfPath ?? this.pdfPath,
      isSent: isSent ?? this.isSent,
      issueDate: issueDate ?? this.issueDate,
      dueDate: dueDate ?? this.dueDate,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'number': number,
      'type': type.index,
      'status': status.index,
      'clientId': clientId,
      'clientName': clientName,
      'clientEmail': clientEmail,
      'items': items.map((item) => item.toMap()).toList(),
      'globalDiscount': globalDiscount,
      'taxRate': taxRate,
      'shippingCost': shippingCost,
      'subtotal': subtotal,
      'totalHT': totalHT,
      'totalTVA': totalTVA,
      'totalTTC': totalTTC,
      'payments': payments.map((payment) => payment.toMap()).toList(),
      'remainingBalance': remainingBalance,
      'issueDate': issueDate.toIso8601String(),
      'dueDate': dueDate?.toIso8601String(),
      'notes': notes,
      'terms': terms,
      'pdfPath': pdfPath,
      'isSent': isSent ? 1 : 0,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  factory Invoice.fromMap(Map<String, dynamic> map) {
    List<InvoiceItem> items = (map['items'] as List)
        .map((item) => InvoiceItem.fromMap(item as Map<String, dynamic>))
        .toList();
    
    List<Payment> payments = (map['payments'] as List?)
            ?.map((payment) => Payment.fromMap(payment as Map<String, dynamic>))
            .toList() ??
        [];

    return Invoice(
      id: map['id'],
      number: map['number'],
      type: InvoiceType.values[map['type'] as int],
      status: InvoiceStatus.values[map['status'] as int],
      clientId: map['clientId'],
      clientName: map['clientName'],
      clientEmail: map['clientEmail'],
      items: items,
      globalDiscount: (map['globalDiscount'] as num?)?.toDouble() ?? 0.0,
      taxRate: (map['taxRate'] as num?)?.toDouble() ?? 18.0,
      shippingCost: (map['shippingCost'] as num?)?.toDouble() ?? 0.0,
      payments: payments,
      notes: map['notes'],
      terms: map['terms'],
      pdfPath: map['pdfPath'],
      isSent: map['isSent'] == 1 || map['isSent'] == true,
      issueDate: DateTime.parse(map['issueDate']),
      dueDate: map['dueDate'] != null ? DateTime.parse(map['dueDate']) : null,
      createdAt: DateTime.parse(map['createdAt']),
      updatedAt: DateTime.parse(map['updatedAt']),
    );
  }

  @override
  String toString() => '$type $number - $clientName';
}
