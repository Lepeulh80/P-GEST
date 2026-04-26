import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../models/product.dart';
import '../models/contact.dart';
import '../models/invoice.dart';
import '../services/database_service.dart';

class POSProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();
  
  List<InvoiceItem> _cartItems = [];
  Contact? _selectedClient;
  double _globalDiscount = 0.0;
  double _shippingCost = 0.0;
  double _taxRate = 18.0;
  
  List<InvoiceItem> get cartItems => _cartItems;
  Contact? get selectedClient => _selectedClient;
  double get globalDiscount => _globalDiscount;
  double get shippingCost => _shippingCost;
  double get taxRate => _taxRate;
  
  double get subtotal => _cartItems.fold(0.0, (sum, item) => sum + item.subtotal);
  double get totalHT => subtotal * (1 - _globalDiscount / 100);
  double get totalTVA => totalHT * (_taxRate / 100);
  double get totalTTC => totalHT + totalTVA + _shippingCost;
  
  int get itemCount => _cartItems.fold(0, (sum, item) => sum + item.quantity.toInt());

  // Ajouter un produit au panier
  void addToCart(Product product, {double quantity = 1}) {
    final existingIndex = _cartItems.indexWhere((item) => item.productId == product.id);
    
    if (existingIndex >= 0) {
      // Mettre à jour la quantité
      final existingItem = _cartItems[existingIndex];
      final newQuantity = existingItem.quantity + quantity;
      
      if (newQuantity > product.stockQuantity) {
        throw Exception('Stock insuffisant pour ${product.name}');
      }
      
      _cartItems[existingIndex] = existingItem.copyWith(quantity: newQuantity);
    } else {
      // Nouveau produit
      if (quantity > product.stockQuantity) {
        throw Exception('Stock insuffisant pour ${product.name}');
      }
      
      _cartItems.add(InvoiceItem(
        id: const Uuid().v4(),
        productId: product.id,
        productName: product.name,
        quantity: quantity,
        unit: product.unit,
        unitPrice: product.price,
        discount: 0.0,
        taxRate: _taxRate,
      ));
    }
    
    notifyListeners();
  }

  // Retirer un produit du panier
  void removeFromCart(String productId) {
    _cartItems.removeWhere((item) => item.productId == productId);
    notifyListeners();
  }

  // Mettre à jour la quantité
  void updateQuantity(String productId, double quantity) {
    final index = _cartItems.indexWhere((item) => item.productId == productId);
    if (index >= 0) {
      if (quantity <= 0) {
        removeFromCart(productId);
        return;
      }
      
      final product = _db.getProduct(productId);
      if (product != null && quantity > product.stockQuantity) {
        throw Exception('Stock insuffisant');
      }
      
      _cartItems[index] = _cartItems[index].copyWith(quantity: quantity);
      notifyListeners();
    }
  }

  // Mettre à jour la remise d'un article
  void updateItemDiscount(String productId, double discount) {
    final index = _cartItems.indexWhere((item) => item.productId == productId);
    if (index >= 0) {
      _cartItems[index] = _cartItems[index].copyWith(discount: discount);
      notifyListeners();
    }
  }

  // Définir le client
  void setClient(Contact? client) {
    _selectedClient = client;
    notifyListeners();
  }

  // Définir la remise globale
  void setGlobalDiscount(double discount) {
    if (discount < 0 || discount > 100) {
      throw Exception('La remise doit être entre 0 et 100%');
    }
    _globalDiscount = discount;
    notifyListeners();
  }

  // Définir les frais de livraison
  void setShippingCost(double cost) {
    if (cost < 0) {
      throw Exception('Les frais de livraison ne peuvent pas être négatifs');
    }
    _shippingCost = cost;
    notifyListeners();
  }

  // Vider le panier
  void clearCart() {
    _cartItems = [];
    _selectedClient = null;
    _globalDiscount = 0.0;
    _shippingCost = 0.0;
    notifyListeners();
  }

  // Créer une facture depuis le panier
  Future<Invoice> createInvoice({
    required InvoiceType type,
    PaymentMethod paymentMethod = PaymentMethod.especes,
    DateTime? dueDate,
    String? notes,
    String? terms,
  }) async {
    if (_cartItems.isEmpty) {
      throw Exception('Le panier est vide');
    }
    
    if (_selectedClient == null && type == InvoiceType.facture) {
      throw Exception('Veuillez sélectionner un client');
    }

    // Générer le numéro de facture
    final now = DateTime.now();
    final invoiceCount = _db.getAllInvoices().length + 1;
    String number;
    
    switch (type) {
      case InvoiceType.facture:
        number = 'FAC-${now.year}-${invoiceCount.toString().padLeft(3, '0')}';
        break;
      case InvoiceType.proforma:
        number = 'PRO-${now.year}-${invoiceCount.toString().padLeft(3, '0')}';
        break;
      case InvoiceType.bonLivraison:
        number = 'BL-${now.year}-${invoiceCount.toString().padLeft(3, '0')}';
        break;
      case InvoiceType.avoir:
        number = 'AVR-${now.year}-${invoiceCount.toString().padLeft(3, '0')}';
        break;
    }

    // Créer la facture
    final invoice = Invoice(
      id: const Uuid().v4(),
      number: number,
      type: type,
      status: InvoiceStatus.validee,
      clientId: _selectedClient?.id ?? 'CLIENT_COMPTE',
      clientName: _selectedClient?.displayName ?? 'Client de passage',
      clientEmail: _selectedClient?.email,
      items: List.from(_cartItems),
      globalDiscount: _globalDiscount,
      taxRate: _taxRate,
      shippingCost: _shippingCost,
      payments: [],
      notes: notes,
      terms: terms,
      issueDate: now,
      dueDate: dueDate,
    );

    // Si paiement immédiat, ajouter le paiement
    if (paymentMethod != PaymentMethod.credit) {
      final payment = Payment(
        id: const Uuid().v4(),
        invoiceId: invoice.id,
        amount: invoice.totalTTC,
        method: paymentMethod,
        paymentDate: now,
      );
      
      // Mettre à jour la facture avec le paiement
      final paidInvoice = invoice.copyWith(
        payments: [payment],
        status: InvoiceStatus.payee,
      );
      
      // Mettre à jour les stocks
      await _updateStocks(paidInvoice);
      
      // Sauvegarder la facture
      await _db.addInvoice(paidInvoice);
      
      return paidInvoice;
    } else {
      // Paiement différé
      final unpaidInvoice = invoice.copyWith(
        status: InvoiceStatus.partiellementPayee,
        dueDate: dueDate ?? now.add(const Duration(days: 30)),
      );
      
      // Mettre à jour les stocks
      await _updateStocks(unpaidInvoice);
      
      // Sauvegarder la facture
      await _db.addInvoice(unpaidInvoice);
      
      return unpaidInvoice;
    }
  }

  // Mettre à jour les stocks après une vente
  Future<void> _updateStocks(Invoice invoice) async {
    for (final item in invoice.items) {
      final product = _db.getProduct(item.productId);
      if (product != null) {
        final newStock = product.stockQuantity - item.quantity.toInt();
        await _db.updateProduct(product.copyWith(
          stockQuantity: newStock,
        ));
      }
    }
  }

  // Rechercher un produit par code-barres
  Product? searchProductByBarcode(String barcode) {
    try {
      return _db.getProductByBarcode(barcode);
    } catch (e) {
      return null;
    }
  }

  // Obtenir tous les produits
  List<Product> getAllProducts() {
    return _db.getAllProducts();
  }

  // Obtenir les produits par catégorie
  List<Product> getProductsByCategory(String categoryId) {
    return _db.getProductsByCategory(categoryId);
  }

  // Obtenir tous les clients
  List<Contact> getClients() {
    return _db.getClients();
  }
}
