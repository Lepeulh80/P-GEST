import 'package:hive/hive.dart';

part 'invoice_model.g.dart';

enum InvoiceType {
  @HiveField(0)
  invoice,
  @HiveField(1)
  proforma,
  @HiveField(2)
  receipt,
}

enum InvoiceStatus {
  @HiveField(0)
  draft,
  @HiveField(1)
  sent,
  @HiveField(2)
  paid,
  @HiveField(3)
  partial,
  @HiveField(4)
  cancelled,
  @HiveField(5)
  overdue,
}

@HiveType(typeId: 1)
class InvoiceModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String invoiceNumber;

  @HiveField(2)
  InvoiceType type;

  @HiveField(3)
  InvoiceStatus status;

  @HiveField(4)
  String customerId;

  @HiveField(5)
  String customerName;

  @HiveField(6)
  String? customerEmail;

  @HiveField(7)
  String? customerPhone;

  @HiveField(8)
  String? customerAddress;

  @HiveField(9)
  List<InvoiceItemModel> items;

  @HiveField(10)
  double subtotal;

  @HiveField(11)
  double discount;

  @HiveField(12)
  double discountType; // 0 = percentage, 1 = fixed

  @HiveField(13)
  double taxRate;

  @HiveField(14)
  double taxAmount;

  @HiveField(15)
  double total;

  @HiveField(16)
  double amountPaid;

  @HiveField(17)
  double balance;

  @HiveField(18)
  String paymentMethod;

  @HiveField(19)
  DateTime issueDate;

  @HiveField(20)
  DateTime dueDate;

  @HiveField(21)
  DateTime? paidDate;

  @HiveField(22)
  String? notes;

  @HiveField(23)
  String? terms;

  @HiveField(24)
  String? footer;

  @HiveField(25)
  String shopName;

  @HiveField(26)
  String? shopAddress;

  @HiveField(27)
  String? shopPhone;

  @HiveField(28)
  String? shopEmail;

  @HiveField(29)
  String? shopLogo;

  @HiveField(30)
  String? shopNif;

  @HiveField(31)
  String currency;

  @HiveField(32)
  DateTime createdAt;

  @HiveField(33)
  DateTime updatedAt;

  @HiveField(34)
  String? createdBy;

  @HiveField(35)
  bool isSent;

  @HiveField(36)
  DateTime? sentDate;

  @HiveField(37)
  bool isViewed;

  @HiveField(38)
  DateTime? viewedDate;

  @HiveField(39)
  Map<String, dynamic>? metadata;

  InvoiceModel({
    required this.id,
    required this.invoiceNumber,
    required this.type,
    this.status = InvoiceStatus.draft,
    required this.customerId,
    required this.customerName,
    this.customerEmail,
    this.customerPhone,
    this.customerAddress,
    required this.items,
    this.subtotal = 0,
    this.discount = 0,
    this.discountType = 0,
    this.taxRate = 18.0,
    this.taxAmount = 0,
    this.total = 0,
    this.amountPaid = 0,
    this.balance = 0,
    this.paymentMethod = 'Espèces',
    required this.issueDate,
    required this.dueDate,
    this.paidDate,
    this.notes,
    this.terms,
    this.footer,
    required this.shopName,
    this.shopAddress,
    this.shopPhone,
    this.shopEmail,
    this.shopLogo,
    this.shopNif,
    this.currency = 'XOF',
    required this.createdAt,
    required this.updatedAt,
    this.createdBy,
    this.isSent = false,
    this.sentDate,
    this.isViewed = false,
    this.viewedDate,
    this.metadata,
  });

  // Calculate totals
  void calculateTotals() {
    subtotal = items.fold(
      0,
      (sum, item) => sum + (item.price * item.quantity),
    );

    double discountAmount = discountType == 0
        ? (subtotal * discount) / 100
        : discount;

    double afterDiscount = subtotal - discountAmount;
    taxAmount = (afterDiscount * taxRate) / 100;
    total = afterDiscount + taxAmount;
    balance = total - amountPaid;

    // Update status based on payment
    if (balance <= 0 && amountPaid > 0) {
      status = InvoiceStatus.paid;
      paidDate ??= DateTime.now();
    } else if (amountPaid > 0 && balance > 0) {
      status = InvoiceStatus.partial;
    } else if (status != InvoiceStatus.cancelled &&
        DateTime.now().isAfter(dueDate)) {
      status = InvoiceStatus.overdue;
    }
  }

  // Get prefix based on type
  String get prefix {
    switch (type) {
      case InvoiceType.invoice:
        return 'FAC';
      case InvoiceType.proforma:
        return 'PRO';
      case InvoiceType.receipt:
        return 'REC';
    }
  }

  // Get status color
  String get statusColor {
    switch (status) {
      case InvoiceStatus.paid:
        return '0xFF00C853';
      case InvoiceStatus.partial:
      case InvoiceStatus.sent:
        return '0xFFFFAB00';
      case InvoiceStatus.draft:
        return '0xFF9E9E9E';
      case InvoiceStatus.cancelled:
        return '0xFFD50000';
      case InvoiceStatus.overdue:
        return '0xFFFF6B6B';
    }
  }

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'invoiceNumber': invoiceNumber,
      'type': type.index,
      'status': status.index,
      'customerId': customerId,
      'customerName': customerName,
      'customerEmail': customerEmail,
      'customerPhone': customerPhone,
      'customerAddress': customerAddress,
      'items': items.map((item) => item.toJson()).toList(),
      'subtotal': subtotal,
      'discount': discount,
      'discountType': discountType,
      'taxRate': taxRate,
      'taxAmount': taxAmount,
      'total': total,
      'amountPaid': amountPaid,
      'balance': balance,
      'paymentMethod': paymentMethod,
      'issueDate': issueDate.toIso8601String(),
      'dueDate': dueDate.toIso8601String(),
      'paidDate': paidDate?.toIso8601String(),
      'notes': notes,
      'terms': terms,
      'footer': footer,
      'shopName': shopName,
      'shopAddress': shopAddress,
      'shopPhone': shopPhone,
      'shopEmail': shopEmail,
      'shopLogo': shopLogo,
      'shopNif': shopNif,
      'currency': currency,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'createdBy': createdBy,
      'isSent': isSent,
      'sentDate': sentDate?.toIso8601String(),
      'isViewed': isViewed,
      'viewedDate': viewedDate?.toIso8601String(),
      'metadata': metadata,
    };
  }

  // Create from JSON
  factory InvoiceModel.fromJson(Map<String, dynamic> json) {
    return InvoiceModel(
      id: json['id'] ?? '',
      invoiceNumber: json['invoiceNumber'] ?? '',
      type: InvoiceType.values[json['type'] ?? 0],
      status: InvoiceStatus.values[json['status'] ?? 0],
      customerId: json['customerId'] ?? '',
      customerName: json['customerName'] ?? '',
      customerEmail: json['customerEmail'],
      customerPhone: json['customerPhone'],
      customerAddress: json['customerAddress'],
      items: (json['items'] as List?)
              ?.map((item) => InvoiceItemModel.fromJson(item))
              .toList() ??
          [],
      subtotal: (json['subtotal'] ?? 0).toDouble(),
      discount: (json['discount'] ?? 0).toDouble(),
      discountType: (json['discountType'] ?? 0).toDouble(),
      taxRate: (json['taxRate'] ?? 18.0).toDouble(),
      taxAmount: (json['taxAmount'] ?? 0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
      amountPaid: (json['amountPaid'] ?? 0).toDouble(),
      balance: (json['balance'] ?? 0).toDouble(),
      paymentMethod: json['paymentMethod'] ?? 'Espèces',
      issueDate: DateTime.parse(json['issueDate']),
      dueDate: DateTime.parse(json['dueDate']),
      paidDate: json['paidDate'] != null ? DateTime.parse(json['paidDate']) : null,
      notes: json['notes'],
      terms: json['terms'],
      footer: json['footer'],
      shopName: json['shopName'] ?? '',
      shopAddress: json['shopAddress'],
      shopPhone: json['shopPhone'],
      shopEmail: json['shopEmail'],
      shopLogo: json['shopLogo'],
      shopNif: json['shopNif'],
      currency: json['currency'] ?? 'XOF',
      createdAt: DateTime.parse(json['createdAt']),
      updatedAt: DateTime.parse(json['updatedAt']),
      createdBy: json['createdBy'],
      isSent: json['isSent'] ?? false,
      sentDate: json['sentDate'] != null ? DateTime.parse(json['sentDate']) : null,
      isViewed: json['isViewed'] ?? false,
      viewedDate: json['viewedDate'] != null ? DateTime.parse(json['viewedDate']) : null,
      metadata: json['metadata'] != null ? Map<String, dynamic>.from(json['metadata']) : null,
    );
  }

  // Copy with
  InvoiceModel copyWith({
    String? id,
    String? invoiceNumber,
    InvoiceType? type,
    InvoiceStatus? status,
    String? customerId,
    String? customerName,
    String? customerEmail,
    String? customerPhone,
    String? customerAddress,
    List<InvoiceItemModel>? items,
    double? subtotal,
    double? discount,
    double? discountType,
    double? taxRate,
    double? taxAmount,
    double? total,
    double? amountPaid,
    double? balance,
    String? paymentMethod,
    DateTime? issueDate,
    DateTime? dueDate,
    DateTime? paidDate,
    String? notes,
    String? terms,
    String? footer,
    String? shopName,
    String? shopAddress,
    String? shopPhone,
    String? shopEmail,
    String? shopLogo,
    String? shopNif,
    String? currency,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? createdBy,
    bool? isSent,
    DateTime? sentDate,
    bool? isViewed,
    DateTime? viewedDate,
    Map<String, dynamic>? metadata,
  }) {
    return InvoiceModel(
      id: id ?? this.id,
      invoiceNumber: invoiceNumber ?? this.invoiceNumber,
      type: type ?? this.type,
      status: status ?? this.status,
      customerId: customerId ?? this.customerId,
      customerName: customerName ?? this.customerName,
      customerEmail: customerEmail ?? this.customerEmail,
      customerPhone: customerPhone ?? this.customerPhone,
      customerAddress: customerAddress ?? this.customerAddress,
      items: items ?? this.items,
      subtotal: subtotal ?? this.subtotal,
      discount: discount ?? this.discount,
      discountType: discountType ?? this.discountType,
      taxRate: taxRate ?? this.taxRate,
      taxAmount: taxAmount ?? this.taxAmount,
      total: total ?? this.total,
      amountPaid: amountPaid ?? this.amountPaid,
      balance: balance ?? this.balance,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      issueDate: issueDate ?? this.issueDate,
      dueDate: dueDate ?? this.dueDate,
      paidDate: paidDate ?? this.paidDate,
      notes: notes ?? this.notes,
      terms: terms ?? this.terms,
      footer: footer ?? this.footer,
      shopName: shopName ?? this.shopName,
      shopAddress: shopAddress ?? this.shopAddress,
      shopPhone: shopPhone ?? this.shopPhone,
      shopEmail: shopEmail ?? this.shopEmail,
      shopLogo: shopLogo ?? this.shopLogo,
      shopNif: shopNif ?? this.shopNif,
      currency: currency ?? this.currency,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      createdBy: createdBy ?? this.createdBy,
      isSent: isSent ?? this.isSent,
      sentDate: sentDate ?? this.sentDate,
      isViewed: isViewed ?? this.isViewed,
      viewedDate: viewedDate ?? this.viewedDate,
      metadata: metadata ?? this.metadata,
    );
  }
}

@HiveType(typeId: 2)
class InvoiceItemModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String productId;

  @HiveField(2)
  String name;

  @HiveField(3)
  String description;

  @HiveField(4)
  int quantity;

  @HiveField(5)
  double price;

  @HiveField(6)
  double discount;

  @HiveField(7)
  double discountType; // 0 = percentage, 1 = fixed

  @HiveField(8)
  double taxRate;

  @HiveField(9)
  double total;

  @HiveField(10)
  String unit;

  InvoiceItemModel({
    required this.id,
    required this.productId,
    required this.name,
    this.description = '',
    required this.quantity,
    required this.price,
    this.discount = 0,
    this.discountType = 0,
    this.taxRate = 18.0,
    required this.total,
    this.unit = 'unité',
  });

  void calculateTotal() {
    double itemTotal = price * quantity;
    double discountAmount = discountType == 0
        ? (itemTotal * discount) / 100
        : discount;
    double afterDiscount = itemTotal - discountAmount;
    double tax = (afterDiscount * taxRate) / 100;
    total = afterDiscount + tax;
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'name': name,
      'description': description,
      'quantity': quantity,
      'price': price,
      'discount': discount,
      'discountType': discountType,
      'taxRate': taxRate,
      'total': total,
      'unit': unit,
    };
  }

  factory InvoiceItemModel.fromJson(Map<String, dynamic> json) {
    return InvoiceItemModel(
      id: json['id'] ?? '',
      productId: json['productId'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      quantity: json['quantity'] ?? 0,
      price: (json['price'] ?? 0).toDouble(),
      discount: (json['discount'] ?? 0).toDouble(),
      discountType: (json['discountType'] ?? 0).toDouble(),
      taxRate: (json['taxRate'] ?? 18.0).toDouble(),
      total: (json['total'] ?? 0).toDouble(),
      unit: json['unit'] ?? 'unité',
    );
  }

  InvoiceItemModel copyWith({
    String? id,
    String? productId,
    String? name,
    String? description,
    int? quantity,
    double? price,
    double? discount,
    double? discountType,
    double? taxRate,
    double? total,
    String? unit,
  }) {
    return InvoiceItemModel(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      description: description ?? this.description,
      quantity: quantity ?? this.quantity,
      price: price ?? this.price,
      discount: discount ?? this.discount,
      discountType: discountType ?? this.discountType,
      taxRate: taxRate ?? this.taxRate,
      total: total ?? this.total,
      unit: unit ?? this.unit,
    );
  }
}
