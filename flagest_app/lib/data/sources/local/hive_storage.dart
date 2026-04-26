import 'package:hive/hive.dart';

class HiveStorage {
  static late Box<dynamic> _userBox;
  static late Box<dynamic> _productsBox;
  static late Box<dynamic> _inventoryBox;
  static late Box<dynamic> _invoicesBox;
  static late Box<dynamic> _salesBox;
  static late Box<dynamic> _customersBox;
  static late Box<dynamic> _suppliersBox;
  static late Box<dynamic> _settingsBox;
  static late Box<dynamic> _cacheBox;

  static Future<void> initialize() async {
    _userBox = await Hive.openBox('user_box');
    _productsBox = await Hive.openBox('products_box');
    _inventoryBox = await Hive.openBox('inventory_box');
    _invoicesBox = await Hive.openBox('invoices_box');
    _salesBox = await Hive.openBox('sales_box');
    _customersBox = await Hive.openBox('customers_box');
    _suppliersBox = await Hive.openBox('suppliers_box');
    _settingsBox = await Hive.openBox('settings_box');
    _cacheBox = await Hive.openBox('cache_box');
  }

  static Future<void> registerAdapters() async {
    // Adapters will be registered after code generation
  }

  // User Box Operations
  static Box get userBox => _userBox;
  
  static Future<void> saveUser(String key, dynamic value) async {
    await _userBox.put(key, value);
  }

  static dynamic getUser(String key, {dynamic defaultValue}) {
    return _userBox.get(key, defaultValue: defaultValue);
  }

  static Future<void> removeUser(String key) async {
    await _userBox.delete(key);
  }

  static Future<void> clearUser() async {
    await _userBox.clear();
  }

  // Products Box Operations
  static Box get productsBox => _productsBox;

  static Future<void> saveProduct(String key, dynamic value) async {
    await _productsBox.put(key, value);
  }

  static dynamic getProduct(String key, {dynamic defaultValue}) {
    return _productsBox.get(key, defaultValue: defaultValue);
  }

  static Map<String, dynamic> getAllProducts() {
    return Map<String, dynamic>.from(_productsBox.toMap());
  }

  static Future<void> removeProduct(String key) async {
    await _productsBox.delete(key);
  }

  static Future<void> clearProducts() async {
    await _productsBox.clear();
  }

  // Invoices Box Operations
  static Box get invoicesBox => _invoicesBox;

  static Future<void> saveInvoice(String key, dynamic value) async {
    await _invoicesBox.put(key, value);
  }

  static dynamic getInvoice(String key, {dynamic defaultValue}) {
    return _invoicesBox.get(key, defaultValue: defaultValue);
  }

  static Map<String, dynamic> getAllInvoices() {
    return Map<String, dynamic>.from(_invoicesBox.toMap());
  }

  static Future<void> removeInvoice(String key) async {
    await _invoicesBox.delete(key);
  }

  static Future<void> clearInvoices() async {
    await _invoicesBox.clear();
  }

  // Customers Box Operations
  static Box get customersBox => _customersBox;

  static Future<void> saveCustomer(String key, dynamic value) async {
    await _customersBox.put(key, value);
  }

  static dynamic getCustomer(String key, {dynamic defaultValue}) {
    return _customersBox.get(key, defaultValue: defaultValue);
  }

  static Map<String, dynamic> getAllCustomers() {
    return Map<String, dynamic>.from(_customersBox.toMap());
  }

  static Future<void> removeCustomer(String key) async {
    await _customersBox.delete(key);
  }

  // Settings Box Operations
  static Box get settingsBox => _settingsBox;

  static Future<void> saveSetting(String key, dynamic value) async {
    await _settingsBox.put(key, value);
  }

  static dynamic getSetting(String key, {dynamic defaultValue}) {
    return _settingsBox.get(key, defaultValue: defaultValue);
  }

  static Future<void> removeSetting(String key) async {
    await _settingsBox.delete(key);
  }

  // Cache Box Operations
  static Box get cacheBox => _cacheBox;

  static Future<void> saveCache(String key, dynamic value) async {
    await _cacheBox.put(key, value);
  }

  static dynamic getCache(String key, {dynamic defaultValue}) {
    return _cacheBox.get(key, defaultValue: defaultValue);
  }

  static Future<void> removeCache(String key) async {
    await _cacheBox.delete(key);
  }

  static Future<void> clearCache() async {
    await _cacheBox.clear();
  }

  // Generic operations
  static Future<void> clearAll() async {
    await _userBox.clear();
    await _productsBox.clear();
    await _invoicesBox.clear();
    await _customersBox.clear();
    await _settingsBox.clear();
    await _cacheBox.clear();
  }

  static Future<void> closeAll() async {
    await _userBox.close();
    await _productsBox.close();
    await _invoicesBox.close();
    await _customersBox.close();
    await _settingsBox.close();
    await _cacheBox.close();
  }
}
