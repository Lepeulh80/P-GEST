import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../presentation/screens/auth/login_screen.dart';
import '../../presentation/screens/auth/splash_screen.dart';
import '../../presentation/screens/home/home_screen.dart';
import '../../presentation/screens/dashboard/dashboard_screen.dart';
import '../../presentation/screens/inventory/inventory_screen.dart';
import '../../presentation/screens/inventory/product_detail_screen.dart';
import '../../presentation/screens/inventory/add_product_screen.dart';
import '../../presentation/screens/inventory/category_screen.dart';
import '../../presentation/screens/sales/pos_screen.dart';
import '../../presentation/screens/sales/sales_history_screen.dart';
import '../../presentation/screens/sales/sale_detail_screen.dart';
import '../../presentation/screens/invoices/invoice_list_screen.dart';
import '../../presentation/screens/invoices/invoice_detail_screen.dart';
import '../../presentation/screens/invoices/create_invoice_screen.dart';
import '../../presentation/screens/customers/customer_list_screen.dart';
import '../../presentation/screens/customers/customer_detail_screen.dart';
import '../../presentation/screens/customers/add_customer_screen.dart';
import '../../presentation/screens/suppliers/supplier_list_screen.dart';
import '../../presentation/screens/suppliers/supplier_detail_screen.dart';
import '../../presentation/screens/reports/reports_screen.dart';
import '../../presentation/screens/settings/settings_screen.dart';
import '../../presentation/screens/settings/profile_screen.dart';
import '../../presentation/screens/settings/shop_settings_screen.dart';

class AppRouter {
  static const String splash = '/';
  static const String login = '/login';
  static const String home = '/home';
  static const String dashboard = '/dashboard';
  static const String inventory = '/inventory';
  static const String productDetail = '/product-detail';
  static const String addProduct = '/add-product';
  static const String categories = '/categories';
  static const String pos = '/pos';
  static const String salesHistory = '/sales-history';
  static const String saleDetail = '/sale-detail';
  static const String invoices = '/invoices';
  static const String invoiceDetail = '/invoice-detail';
  static const String createInvoice = '/create-invoice';
  static const String customers = '/customers';
  static const String customerDetail = '/customer-detail';
  static const String addCustomer = '/add-customer';
  static const String suppliers = '/suppliers';
  static const String supplierDetail = '/supplier-detail';
  static const String reports = '/reports';
  static const String settings = '/settings';
  static const String profile = '/profile';
  static const String shopSettings = '/shop-settings';

  static final GoRouter router = GoRouter(
    initialLocation: splash,
    debugLogDiagnostics: true,
    routes: [
      // Auth Routes
      GoRoute(
        path: splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: login,
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      
      // Main App Routes
      GoRoute(
        path: home,
        name: 'home',
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'dashboard',
            name: 'dashboard',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: 'inventory',
            name: 'inventory',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const InventoryScreen(),
            routes: [
              GoRoute(
                path: 'detail/:id',
                name: 'productDetail',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => ProductDetailScreen(
                  productId: state.pathParameters['id']!,
                ),
              ),
              GoRoute(
                path: 'add',
                name: 'addProduct',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => const AddProductScreen(),
              ),
              GoRoute(
                path: 'categories',
                name: 'categories',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => const CategoryScreen(),
              ),
            ],
          ),
          GoRoute(
            path: 'pos',
            name: 'pos',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const POSScreen(),
          ),
          GoRoute(
            path: 'sales',
            name: 'salesHistory',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const SalesHistoryScreen(),
            routes: [
              GoRoute(
                path: 'detail/:id',
                name: 'saleDetail',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => SaleDetailScreen(
                  saleId: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'invoices',
            name: 'invoices',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const InvoiceListScreen(),
            routes: [
              GoRoute(
                path: 'detail/:id',
                name: 'invoiceDetail',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => InvoiceDetailScreen(
                  invoiceId: state.pathParameters['id']!,
                ),
              ),
              GoRoute(
                path: 'create',
                name: 'createInvoice',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => const CreateInvoiceScreen(),
              ),
            ],
          ),
          GoRoute(
            path: 'customers',
            name: 'customers',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const CustomerListScreen(),
            routes: [
              GoRoute(
                path: 'detail/:id',
                name: 'customerDetail',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => CustomerDetailScreen(
                  customerId: state.pathParameters['id']!,
                ),
              ),
              GoRoute(
                path: 'add',
                name: 'addCustomer',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => const AddCustomerScreen(),
              ),
            ],
          ),
          GoRoute(
            path: 'suppliers',
            name: 'suppliers',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const SupplierListScreen(),
            routes: [
              GoRoute(
                path: 'detail/:id',
                name: 'supplierDetail',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => SupplierDetailScreen(
                  supplierId: state.pathParameters['id']!,
                ),
              ),
            ],
          ),
          GoRoute(
            path: 'reports',
            name: 'reports',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const ReportsScreen(),
          ),
          GoRoute(
            path: 'settings',
            name: 'settings',
            parentNavigatorKey: rootNavigatorKey,
            builder: (context, state) => const SettingsScreen(),
            routes: [
              GoRoute(
                path: 'profile',
                name: 'profile',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => const ProfileScreen(),
              ),
              GoRoute(
                path: 'shop',
                name: 'shopSettings',
                parentNavigatorKey: rootNavigatorKey,
                builder: (context, state) => const ShopSettingsScreen(),
              ),
            ],
          ),
        ],
      ),
    ],
  );

  static final GlobalKey<NavigatorState> rootNavigatorKey =
      GlobalKey<NavigatorState>(debugLabel: 'root');
}
