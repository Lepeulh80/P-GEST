import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../data/database.dart';
import '../models/product.dart';
import '../models/category.dart';
import '../models/contact.dart';
import '../models/invoice.dart';
import '../models/store.dart';

class DatabaseService extends ChangeNotifier {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  Box<ProductBox>? _productsBox;
  Box<CategoryBox>? _categoriesBox;
  Box<ContactBox>? _contactsBox;
  Box<InvoiceBox>? _invoicesBox;
  Box<StoreBox>? _storesBox;

  String? _currentStoreId; // Magasin actuellement sélectionné

  bool _isInitialized = false;

  bool get isInitialized => _isInitialized;
  String? get currentStoreId => _currentStoreId;

  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      await Hive.initFlutter();

      // Register adapters
      Hive.registerAdapter(ProductBoxAdapter());
      Hive.registerAdapter(CategoryBoxAdapter());
      Hive.registerAdapter(ContactBoxAdapter());
      Hive.registerAdapter(InvoiceBoxAdapter());
      Hive.registerAdapter(StoreBoxAdapter());

      // Open boxes
      _productsBox = await Hive.openBox<ProductBox>('products');
      _categoriesBox = await Hive.openBox<CategoryBox>('categories');
      _contactsBox = await Hive.openBox<ContactBox>('contacts');
      _invoicesBox = await Hive.openBox<InvoiceBox>('invoices');
      _storesBox = await Hive.openBox<StoreBox>('stores');

      _isInitialized = true;
      notifyListeners();
      
      debugPrint('✅ Database initialized successfully');
    } catch (e) {
      debugPrint('❌ Database initialization error: $e');
      rethrow;
    }
  }

  // ==================== PRODUCTS ====================
  
  Future<void> addProduct(Product product) async {
    await _checkInitialization();
    final productBox = ProductBox(
      id: product.id,
      name: product.name,
      description: product.description,
      price: product.price,
      costPrice: product.costPrice,
      stockQuantity: product.stockQuantity,
      minStockAlert: product.minStockAlert,
      categoryId: product.categoryId,
      categoryName: product.categoryName,
      barcode: product.barcode,
      qrCode: product.qrCode,
      imageUrl: product.imageUrl,
      unit: product.unit,
      isActive: product.isActive,
      createdAt: product.createdAt,
      updatedAt: product.updatedAt,
    );
    await _productsBox!.put(product.id, productBox);
    notifyListeners();
  }

  Future<void> updateProduct(Product product) async {
    await _checkInitialization();
    await addProduct(product.copyWith(updatedAt: DateTime.now()));
  }

  Future<void> deleteProduct(String productId) async {
    await _checkInitialization();
    await _productsBox!.delete(productId);
    notifyListeners();
  }

  Product? getProduct(String productId) {
    final boxProduct = _productsBox?.get(productId);
    if (boxProduct == null) return null;
    
    return Product(
      id: boxProduct.id,
      name: boxProduct.name,
      description: boxProduct.description,
      price: boxProduct.price,
      costPrice: boxProduct.costPrice,
      stockQuantity: boxProduct.stockQuantity,
      minStockAlert: boxProduct.minStockAlert,
      categoryId: boxProduct.categoryId,
      categoryName: boxProduct.categoryName,
      barcode: boxProduct.barcode,
      qrCode: boxProduct.qrCode,
      imageUrl: boxProduct.imageUrl,
      unit: boxProduct.unit,
      isActive: boxProduct.isActive,
      createdAt: boxProduct.createdAt,
      updatedAt: boxProduct.updatedAt,
    );
  }

  List<Product> getAllProducts() {
    if (_productsBox == null) return [];
    
    return _productsBox!.values.map((boxProduct) {
      return Product(
        id: boxProduct.id,
        name: boxProduct.name,
        description: boxProduct.description,
        price: boxProduct.price,
        costPrice: boxProduct.costPrice,
        stockQuantity: boxProduct.stockQuantity,
        minStockAlert: boxProduct.minStockAlert,
        categoryId: boxProduct.categoryId,
        categoryName: boxProduct.categoryName,
        barcode: boxProduct.barcode,
        qrCode: boxProduct.qrCode,
        imageUrl: boxProduct.imageUrl,
        unit: boxProduct.unit,
        isActive: boxProduct.isActive,
        createdAt: boxProduct.createdAt,
        updatedAt: boxProduct.updatedAt,
      );
    }).toList();
  }

  List<Product> getLowStockProducts() {
    return getAllProducts().where((p) => p.isLowStock).toList();
  }

  List<Product> getProductsByCategory(String categoryId) {
    return getAllProducts().where((p) => p.categoryId == categoryId).toList();
  }

  Product? getProductByBarcode(String barcode) {
    return getAllProducts().firstWhere(
      (p) => p.barcode == barcode,
      orElse: () => throw Exception('Product not found'),
    );
  }

  // ==================== CATEGORIES ====================
  
  Future<void> addCategory(Category category) async {
    await _checkInitialization();
    final categoryBox = CategoryBox(
      id: category.id,
      name: category.name,
      description: category.description,
      parentCategoryId: category.parentCategoryId,
      colorValue: category.color?.value,
      iconPath: category.iconPath,
      isActive: category.isActive,
      productCount: category.productCount,
      createdAt: category.createdAt,
    );
    await _categoriesBox!.put(category.id, categoryBox);
    notifyListeners();
  }

  Future<void> updateCategory(Category category) async {
    await _checkInitialization();
    await addCategory(category);
  }

  Future<void> deleteCategory(String categoryId) async {
    await _checkInitialization();
    await _categoriesBox!.delete(categoryId);
    notifyListeners();
  }

  List<Category> getAllCategories() {
    if (_categoriesBox == null) return [];
    
    return _categoriesBox!.values.map((boxCategory) {
      return Category(
        id: boxCategory.id,
        name: boxCategory.name,
        description: boxCategory.description,
        parentCategoryId: boxCategory.parentCategoryId,
        color: boxCategory.colorValue != null ? Color(boxCategory.colorValue!) : null,
        iconPath: boxCategory.iconPath,
        isActive: boxCategory.isActive,
        productCount: boxCategory.productCount,
        createdAt: boxCategory.createdAt,
      );
    }).toList();
  }

  // ==================== CONTACTS ====================
  
  Future<void> addContact(Contact contact) async {
    await _checkInitialization();
    final contactBox = ContactBox(
      id: contact.id,
      type: contact.type.index,
      name: contact.name,
      companyName: contact.companyName,
      email: contact.email,
      phone: contact.phone,
      mobile: contact.mobile,
      address: contact.address,
      city: contact.city,
      country: contact.country,
      taxId: contact.taxId,
      registrationNumber: contact.registrationNumber,
      defaultPaymentTerm: contact.defaultPaymentTerm.index,
      creditLimit: contact.creditLimit,
      currentBalance: contact.currentBalance,
      notes: contact.notes,
      logoPath: contact.logoPath,
      isActive: contact.isActive,
      createdAt: contact.createdAt,
      updatedAt: contact.updatedAt,
    );
    await _contactsBox!.put(contact.id, contactBox);
    notifyListeners();
  }

  Future<void> updateContact(Contact contact) async {
    await _checkInitialization();
    await addContact(contact.copyWith(updatedAt: DateTime.now()));
  }

  Future<void> deleteContact(String contactId) async {
    await _checkInitialization();
    await _contactsBox!.delete(contactId);
    notifyListeners();
  }

  Contact? getContact(String contactId) {
    final boxContact = _contactsBox?.get(contactId);
    if (boxContact == null) return null;
    
    return Contact(
      id: boxContact.id,
      type: ContactType.values[boxContact.type],
      name: boxContact.name,
      companyName: boxContact.companyName,
      email: boxContact.email,
      phone: boxContact.phone,
      mobile: boxContact.mobile,
      address: boxContact.address,
      city: boxContact.city,
      country: boxContact.country,
      taxId: boxContact.taxId,
      registrationNumber: boxContact.registrationNumber,
      defaultPaymentTerm: PaymentTerm.values[boxContact.defaultPaymentTerm],
      creditLimit: boxContact.creditLimit,
      currentBalance: boxContact.currentBalance,
      notes: boxContact.notes,
      logoPath: boxContact.logoPath,
      isActive: boxContact.isActive,
      createdAt: boxContact.createdAt,
      updatedAt: boxContact.updatedAt,
    );
  }

  List<Contact> getAllContacts() {
    if (_contactsBox == null) return [];
    
    return _contactsBox!.values.map((boxContact) {
      return Contact(
        id: boxContact.id,
        type: ContactType.values[boxContact.type],
        name: boxContact.name,
        companyName: boxContact.companyName,
        email: boxContact.email,
        phone: boxContact.phone,
        mobile: boxContact.mobile,
        address: boxContact.address,
        city: boxContact.city,
        country: boxContact.country,
        taxId: boxContact.taxId,
        registrationNumber: boxContact.registrationNumber,
        defaultPaymentTerm: PaymentTerm.values[boxContact.defaultPaymentTerm],
        creditLimit: boxContact.creditLimit,
        currentBalance: boxContact.currentBalance,
        notes: boxContact.notes,
        logoPath: boxContact.logoPath,
        isActive: boxContact.isActive,
        createdAt: boxContact.createdAt,
        updatedAt: boxContact.updatedAt,
      );
    }).toList();
  }

  List<Contact> getClients() {
    return getAllContacts().where((c) => c.isClient).toList();
  }

  List<Contact> getFournisseurs() {
    return getAllContacts().where((c) => c.isFournisseur).toList();
  }

  List<Contact> getClientesWithDebt() {
    return getClients().where((c) => c.hasDebt).toList();
  }

  // ==================== INVOICES ====================
  
  Future<void> addInvoice(Invoice invoice) async {
    await _checkInitialization();
    final invoiceBox = InvoiceBox(
      id: invoice.id,
      number: invoice.number,
      type: invoice.type.index,
      status: invoice.status.index,
      clientId: invoice.clientId,
      clientName: invoice.clientName,
      clientEmail: invoice.clientEmail,
      items: invoice.items.map((item) => item.toMap()).toList(),
      globalDiscount: invoice.globalDiscount,
      taxRate: invoice.taxRate,
      shippingCost: invoice.shippingCost,
      subtotal: invoice.subtotal,
      totalHT: invoice.totalHT,
      totalTVA: invoice.totalTVA,
      totalTTC: invoice.totalTTC,
      payments: invoice.payments.map((payment) => payment.toMap()).toList(),
      remainingBalance: invoice.remainingBalance,
      issueDate: invoice.issueDate,
      dueDate: invoice.dueDate,
      notes: invoice.notes,
      terms: invoice.terms,
      pdfPath: invoice.pdfPath,
      isSent: invoice.isSent,
      createdAt: invoice.createdAt,
      updatedAt: invoice.updatedAt,
    );
    await _invoicesBox!.put(invoice.id, invoiceBox);
    
    // Update client balance if it's a facture
    if (invoice.type == InvoiceType.facture) {
      await _updateClientBalance(invoice.clientId, invoice.remainingBalance);
    }
    
    notifyListeners();
  }

  Future<void> _updateClientBalance(String clientId, double remainingBalance) async {
    final contact = getContact(clientId);
    if (contact != null) {
      await updateContact(
        contact.copyWith(
          currentBalance: contact.currentBalance + remainingBalance,
          updatedAt: DateTime.now(),
        ),
      );
    }
  }

  Future<void> updateInvoice(Invoice invoice) async {
    await _checkInitialization();
    await addInvoice(invoice.copyWith(updatedAt: DateTime.now()));
  }

  Future<void> deleteInvoice(String invoiceId) async {
    await _checkInitialization();
    await _invoicesBox!.delete(invoiceId);
    notifyListeners();
  }

  Invoice? getInvoice(String invoiceId) {
    final boxInvoice = _invoicesBox?.get(invoiceId);
    if (boxInvoice == null) return null;
    
    List<InvoiceItem> items = (boxInvoice.items as List)
        .map((item) => InvoiceItem.fromMap(item as Map<String, dynamic>))
        .toList();
    
    List<Payment> payments = (boxInvoice.payments as List)
        .map((payment) => Payment.fromMap(payment as Map<String, dynamic>))
        .toList();
    
    return Invoice(
      id: boxInvoice.id,
      number: boxInvoice.number,
      type: InvoiceType.values[boxInvoice.type],
      status: InvoiceStatus.values[boxInvoice.status],
      clientId: boxInvoice.clientId,
      clientName: boxInvoice.clientName,
      clientEmail: boxInvoice.clientEmail,
      items: items,
      globalDiscount: boxInvoice.globalDiscount,
      taxRate: boxInvoice.taxRate,
      shippingCost: boxInvoice.shippingCost,
      payments: payments,
      notes: boxInvoice.notes,
      terms: boxInvoice.terms,
      pdfPath: boxInvoice.pdfPath,
      isSent: boxInvoice.isSent,
      issueDate: boxInvoice.issueDate,
      dueDate: boxInvoice.dueDate,
      createdAt: boxInvoice.createdAt,
      updatedAt: boxInvoice.updatedAt,
    );
  }

  List<Invoice> getAllInvoices() {
    if (_invoicesBox == null) return [];
    
    return _invoicesBox!.values.map((boxInvoice) {
      List<InvoiceItem> items = (boxInvoice.items as List)
          .map((item) => InvoiceItem.fromMap(item as Map<String, dynamic>))
          .toList();
      
      List<Payment> payments = (boxInvoice.payments as List)
          .map((payment) => Payment.fromMap(payment as Map<String, dynamic>))
          .toList();
      
      return Invoice(
        id: boxInvoice.id,
        number: boxInvoice.number,
        type: InvoiceType.values[boxInvoice.type],
        status: InvoiceStatus.values[boxInvoice.status],
        clientId: boxInvoice.clientId,
        clientName: boxInvoice.clientName,
        clientEmail: boxInvoice.clientEmail,
        items: items,
        globalDiscount: boxInvoice.globalDiscount,
        taxRate: boxInvoice.taxRate,
        shippingCost: boxInvoice.shippingCost,
        payments: payments,
        notes: boxInvoice.notes,
        terms: boxInvoice.terms,
        pdfPath: boxInvoice.pdfPath,
        isSent: boxInvoice.isSent,
        issueDate: boxInvoice.issueDate,
        dueDate: boxInvoice.dueDate,
        createdAt: boxInvoice.createdAt,
        updatedAt: boxInvoice.updatedAt,
      );
    }).toList();
  }

  List<Invoice> getInvoicesByClient(String clientId) {
    return getAllInvoices().where((i) => i.clientId == clientId).toList();
  }

  List<Invoice> getOverdueInvoices() {
    return getAllInvoices().where((i) => i.isOverdue).toList();
  }

  // ==================== UTILS ====================
  
  Future<void> _checkInitialization() async {
    if (!_isInitialized) {
      await initialize();
    }
  }

  Future<void> clearAllData() async {
    await _checkInitialization();
    await _productsBox!.clear();
    await _categoriesBox!.clear();
    await _contactsBox!.clear();
    await _invoicesBox!.clear();
    notifyListeners();
  }

  Future<void> close() async {
    await _productsBox?.close();
    await _categoriesBox?.close();
    await _contactsBox?.close();
    await _invoicesBox?.close();
    await _storesBox?.close();
    _isInitialized = false;
  }

  // ==================== STORES (Multi-magasins) ====================
  
  Future<void> addStore(Store store) async {
    await _checkInitialization();
    final storeBox = StoreBox(
      id: store.id,
      name: store.name,
      address: store.address,
      phone: store.phone,
      email: store.email,
      logoPath: store.logoPath,
      currency: store.currency,
      isActive: store.isActive,
      createdAt: store.createdAt,
      managerId: store.managerId,
    );
    await _storesBox!.put(store.id, storeBox);
    notifyListeners();
  }

  Future<void> updateStore(Store store) async {
    await _checkInitialization();
    await addStore(store);
  }

  Future<void> deleteStore(String storeId) async {
    await _checkInitialization();
    if (_currentStoreId == storeId) {
      _currentStoreId = null;
    }
    await _storesBox!.delete(storeId);
    notifyListeners();
  }

  Store? getStore(String storeId) {
    final boxStore = _storesBox?.get(storeId);
    if (boxStore == null) return null;
    
    return Store(
      id: boxStore.id,
      name: boxStore.name,
      address: boxStore.address,
      phone: boxStore.phone,
      email: boxStore.email,
      logoPath: boxStore.logoPath,
      currency: boxStore.currency,
      isActive: boxStore.isActive,
      createdAt: boxStore.createdAt,
      managerId: boxStore.managerId,
    );
  }

  List<Store> getAllStores() {
    if (_storesBox == null) return [];
    
    return _storesBox!.values.map((boxStore) {
      return Store(
        id: boxStore.id,
        name: boxStore.name,
        address: boxStore.address,
        phone: boxStore.phone,
        email: boxStore.email,
        logoPath: boxStore.logoPath,
        currency: boxStore.currency,
        isActive: boxStore.isActive,
        createdAt: boxStore.createdAt,
        managerId: boxStore.managerId,
      );
    }).toList();
  }

  List<Store> getActiveStores() {
    return getAllStores().where((s) => s.isActive).toList();
  }

  Future<void> setCurrentStore(String? storeId) async {
    _currentStoreId = storeId;
    notifyListeners();
    debugPrint('🏪 Current store set to: ${storeId ?? "Aucun"}');
  }

  Store? getCurrentStore() {
    if (_currentStoreId == null) return null;
    return getStore(_currentStoreId!);
  }

  // Filtrer les données par magasin (à intégrer dans les autres méthodes)
  List<Product> getProductsByStore(String storeId) {
    // Pour l'instant, on retourne tous les produits
    // Dans une version avancée, chaque produit aurait un storeId
    return getAllProducts();
  }

  List<Invoice> getInvoicesByStore(String storeId) {
    // Pour l'instant, on retourne toutes les factures
    // Dans une version avancée, chaque facture aurait un storeId
    return getAllInvoices();
  }
}
