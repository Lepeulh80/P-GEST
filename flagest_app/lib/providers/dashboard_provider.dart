import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../models/invoice.dart';
import '../models/product.dart';
import '../services/database_service.dart';

class DashboardProvider extends ChangeNotifier {
  final DatabaseService _db = DatabaseService();

  DateTime _selectedStartDate = DateTime.now().subtract(const Duration(days: 30));
  DateTime _selectedEndDate = DateTime.now();

  DateTime get selectedStartDate => _selectedStartDate;
  DateTime get selectedEndDate => _selectedEndDate;

  void setDateRange(DateTime start, DateTime end) {
    _selectedStartDate = start;
    _selectedEndDate = end;
    notifyListeners();
  }

  // Statistiques générales
  Map<String, dynamic> getDashboardStats() {
    final allInvoices = _db.getAllInvoices();
    final allProducts = _db.getAllProducts();
    final allClients = _db.getClients();

    // Filtrer par période
    final filteredInvoices = allInvoices.where((invoice) {
      return invoice.issueDate.isAfter(_selectedStartDate.subtract(const Duration(days: 1))) &&
          invoice.issueDate.isBefore(_selectedEndDate.add(const Duration(days: 1)));
    }).toList();

    final totalRevenue = filteredInvoices
        .where((i) => i.type == InvoiceType.facture)
        .fold(0.0, (sum, invoice) => sum + invoice.totalTTC);

    final totalPaid = filteredInvoices
        .where((i) => i.type == InvoiceType.facture)
        .fold(0.0, (sum, invoice) => sum + invoice.totalPaid);

    final totalReceivable = totalRevenue - totalPaid;

    final totalProducts = allProducts.length;
    final lowStockProducts = allProducts.where((p) => p.isLowStock).length;
    final outOfStockProducts = allProducts.where((p) => p.isOutOfStock).length;

    final totalClients = allClients.length;
    final clientsWithDebt = allClients.where((c) => c.hasDebt).length;

    final totalInvoices = filteredInvoices.length;
    final unpaidInvoices = filteredInvoices.where((i) => !i.isFullyPaid && i.type == InvoiceType.facture).length;

    return {
      'totalRevenue': totalRevenue,
      'totalPaid': totalPaid,
      'totalReceivable': totalReceivable,
      'totalProducts': totalProducts,
      'lowStockProducts': lowStockProducts,
      'outOfStockProducts': outOfStockProducts,
      'totalClients': totalClients,
      'clientsWithDebt': clientsWithDebt,
      'totalInvoices': totalInvoices,
      'unpaidInvoices': unpaidInvoices,
    };
  }

  // Ventes par jour (pour le graphique)
  List<FlSpot> getSalesByDay() {
    final allInvoices = _db.getAllInvoices();
    
    final filteredInvoices = allInvoices.where((invoice) {
      return invoice.issueDate.isAfter(_selectedStartDate.subtract(const Duration(days: 1))) &&
          invoice.issueDate.isBefore(_selectedEndDate.add(const Duration(days: 1)));
    }).toList();

    // Grouper par jour
    Map<String, double> salesByDay = {};
    
    for (var invoice in filteredInvoices) {
      if (invoice.type == InvoiceType.facture) {
        final dateKey = DateFormat('yyyy-MM-dd').format(invoice.issueDate);
        salesByDay[dateKey] = (salesByDay[dateKey] ?? 0) + invoice.totalTTC;
      }
    }

    // Convertir en FlSpot
    List<FlSpot> spots = [];
    int index = 0;
    
    var sortedDates = salesByDay.keys.toList()..sort();
    
    for (var date in sortedDates) {
      spots.add(FlSpot(index.toDouble(), salesByDay[date] ?? 0));
      index++;
    }

    return spots;
  }

  // Top produits vendus
  List<Map<String, dynamic>> getTopProducts({int limit = 5}) {
    final allInvoices = _db.getAllInvoices();
    
    final filteredInvoices = allInvoices.where((invoice) {
      return invoice.issueDate.isAfter(_selectedStartDate.subtract(const Duration(days: 1))) &&
          invoice.issueDate.isBefore(_selectedEndDate.add(const Duration(days: 1)));
    }).toList();

    Map<String, Map<String, dynamic>> productStats = {};

    for (var invoice in filteredInvoices) {
      for (var item in invoice.items) {
        if (!productStats.containsKey(item.productId)) {
          productStats[item.productId] = {
            'productId': item.productId,
            'productName': item.productName,
            'quantitySold': 0.0,
            'revenue': 0.0,
          };
        }
        
        productStats[item.productId]!['quantitySold'] += item.quantity;
        productStats[item.productId]!['revenue'] += item.total;
      }
    }

    var topProducts = productStats.values.toList()
      ..sort((a, b) => (b['revenue'] as double).compareTo(a['revenue'] as double));

    return topProducts.take(limit).toList();
  }

  // Évolution mensuelle
  List<FlSpot> getMonthlyEvolution({int months = 6}) {
    final allInvoices = _db.getAllInvoices();
    
    Map<String, double> salesByMonth = {};
    
    for (var invoice in allInvoices) {
      if (invoice.type == InvoiceType.facture) {
        final monthKey = DateFormat('yyyy-MM').format(invoice.issueDate);
        salesByMonth[monthKey] = (salesByMonth[monthKey] ?? 0) + invoice.totalTTC;
      }
    }

    List<FlSpot> spots = [];
    int index = 0;
    
    var sortedMonths = salesByMonth.keys.toList()..sort();
    // Prendre les derniers mois
    if (sortedMonths.length > months) {
      sortedMonths = sortedMonths.sublist(sortedMonths.length - months);
    }
    
    for (var month in sortedMonths) {
      spots.add(FlSpot(index.toDouble(), salesByMonth[month] ?? 0));
      index++;
    }

    return spots;
  }

  // Répartition des paiements par méthode
  Map<String, double> getPaymentMethodDistribution() {
    final allInvoices = _db.getAllInvoices();
    
    final filteredInvoices = allInvoices.where((invoice) {
      return invoice.issueDate.isAfter(_selectedStartDate.subtract(const Duration(days: 1))) &&
          invoice.issueDate.isBefore(_selectedEndDate.add(const Duration(days: 1)));
    }).toList();

    Map<String, double> distribution = {};

    for (var invoice in filteredInvoices) {
      for (var payment in invoice.payments) {
        final methodName = _getPaymentMethodName(payment.method);
        distribution[methodName] = (distribution[methodName] ?? 0) + payment.amount;
      }
    }

    return distribution;
  }

  String _getPaymentMethodName(PaymentMethod method) {
    switch (method) {
      case PaymentMethod.especes:
        return 'Espèces';
      case PaymentMethod.mobileMoney:
        return 'Mobile Money';
      case PaymentMethod.carte:
        return 'Carte';
      case PaymentMethod.virement:
        return 'Virement';
      case PaymentMethod.cheque:
        return 'Chèque';
      case PaymentMethod.credit:
        return 'Crédit';
    }
  }

  // Dernières factures
  List<Invoice> getRecentInvoices({int limit = 10}) {
    final allInvoices = _db.getAllInvoices();
    allInvoices.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return allInvoices.take(limit).toList();
  }

  // Alertes stock
  List<Product> getLowStockAlerts() {
    return _db.getLowStockProducts();
  }

  // Clients avec dettes
  List<Map<String, dynamic>> getTopDebtors({int limit = 5}) {
    final clients = _db.getClients();
    final debtors = clients.where((c) => c.hasDebt).toList();
    
    debtors.sort((a, b) => b.currentBalance.compareTo(a.currentBalance));
    
    return debtors.take(limit).map((client) {
      return {
        'client': client,
        'amount': client.currentBalance,
      };
    }).toList();
  }

  // Marge bénéficiaire
  double getProfitMargin() {
    final allInvoices = _db.getAllInvoices();
    
    final filteredInvoices = allInvoices.where((invoice) {
      return invoice.issueDate.isAfter(_selectedStartDate.subtract(const Duration(days: 1))) &&
          invoice.issueDate.isBefore(_selectedEndDate.add(const Duration(days: 1)));
    }).toList();

    double totalRevenue = 0;
    double totalCost = 0;

    for (var invoice in filteredInvoices) {
      if (invoice.type == InvoiceType.facture) {
        totalRevenue += invoice.totalTTC;
        
        for (var item in invoice.items) {
          final product = _db.getProduct(item.productId);
          if (product != null) {
            totalCost += product.costPrice * item.quantity;
          }
        }
      }
    }

    if (totalRevenue == 0) return 0;
    return ((totalRevenue - totalCost) / totalRevenue) * 100;
  }
}
