import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/design_system/design_system.dart';
import '../core/constants/app_constants.dart';
import '../providers/app_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const DashboardScreen(),
    const ProductsScreen(),
    const SalesScreen(),
    const InvoicesScreen(),
    const SettingsScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          selectedItemColor: FlagestColors.primary,
          unselectedItemColor: FlagestColors.textTertiary,
          selectedLabelStyle: FlagestTypography.labelMedium,
          unselectedLabelStyle: FlagestTypography.bodySmall,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.dashboard_outlined),
              activeIcon: Icon(Icons.dashboard),
              label: 'Tableau de bord',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.inventory_2_outlined),
              activeIcon: Icon(Icons.inventory_2),
              label: 'Stocks',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.point_of_sale_outlined),
              activeIcon: Icon(Icons.point_of_sale),
              label: 'Ventes',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.receipt_long_outlined),
              activeIcon: Icon(Icons.receipt_long),
              label: 'Factures',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.settings_outlined),
              activeIcon: Icon(Icons.settings),
              label: 'Paramètres',
            ),
          ],
        ),
      ),
    );
  }
}

// Écrans placeholders
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    
    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Tableau de bord',
              style: FlagestTypography.h4,
            ),
            if (appProvider.currentStore != null)
              Text(
                appProvider.currentStore!.name,
                style: FlagestTypography.bodySmall.copyWith(
                  color: FlagestColors.textSecondary,
                ),
              ),
          ],
        ),
        actions: [
          // Sélecteur de magasin
          if (appProvider.storeService.hasMultipleStores)
            PopupMenuButton<String>(
              onSelected: (storeId) => appProvider.changeStore(storeId),
              itemBuilder: (context) => appProvider.storeService.stores
                  .map((store) => PopupMenuItem(
                        value: store.id,
                        child: Row(
                          children: [
                            if (store.id == appProvider.currentStore?.id)
                              const Icon(
                                Icons.check_circle,
                                color: FlagestColors.success,
                                size: 18,
                              ),
                            const SizedBox(width: 8),
                            Text(store.name),
                          ],
                        ),
                      ))
                  .toList(),
            ),
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.analytics_outlined,
              size: 80,
              color: FlagestColors.primary.withOpacity(0.3),
            ),
            const SizedBox(height: 24),
            Text(
              'Tableau de bord',
              style: FlagestTypography.h3,
            ),
            const SizedBox(height: 8),
            Text(
              'Statistiques et rapports en temps réel',
              style: FlagestTypography.bodyMedium.copyWith(
                color: FlagestColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class ProductsScreen extends StatelessWidget {
  const ProductsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Produits & Stocks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {},
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inventory_2_outlined,
              size: 80,
              color: FlagestColors.secondary.withOpacity(0.3),
            ),
            const SizedBox(height: 24),
            Text(
              'Gestion des stocks',
              style: FlagestTypography.h3,
            ),
            const SizedBox(height: 8),
            Text(
              'Catalogue produits et suivi des stocks',
              style: FlagestTypography.bodyMedium.copyWith(
                color: FlagestColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SalesScreen extends StatelessWidget {
  const SalesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Point de Vente'),
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () {},
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.point_of_sale_outlined,
              size: 80,
              color: FlagestColors.success.withOpacity(0.3),
            ),
            const SizedBox(height: 24),
            Text(
              'Point de Vente',
              style: FlagestTypography.h3,
            ),
            const SizedBox(height: 8),
            Text(
              'Vente rapide et encaissement',
              style: FlagestTypography.bodyMedium.copyWith(
                color: FlagestColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {},
        icon: const Icon(Icons.add_shopping_cart),
        label: const Text('Nouvelle vente'),
      ),
    );
  }
}

class InvoicesScreen extends StatelessWidget {
  const InvoicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Factures'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {},
          ),
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () {},
          ),
        ],
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 80,
              color: FlagestColors.info.withOpacity(0.3),
            ),
            const SizedBox(height: 24),
            Text(
              'Factures & Documents',
              style: FlagestTypography.h3,
            ),
            const SizedBox(height: 8),
            Text(
              'Gestion des factures, proformas et bons',
              style: FlagestTypography.bodyMedium.copyWith(
                color: FlagestColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appProvider = context.watch<AppProvider>();
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Paramètres'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(FlagestSpacing.md),
        children: [
          // Profil utilisateur
          Card(
            child: Padding(
              padding: const EdgeInsets.all(FlagestSpacing.md),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: FlagestColors.primaryLight,
                    child: Icon(
                      Icons.person,
                      size: 30,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: FlagestSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appProvider.currentUser?.displayName ?? 'Utilisateur',
                          style: FlagestTypography.h4,
                        ),
                        Text(
                          appProvider.currentUser?.email ?? '',
                          style: FlagestTypography.bodySmall.copyWith(
                            color: FlagestColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          
          const SizedBox(height: FlagestSpacing.md),
          
          // Magasins
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.store_outlined),
                  title: const Text('Mes magasins'),
                  subtitle: Text('${appProvider.storeService.stores.length} magasin(s)'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    // Navigation vers gestion des magasins
                  },
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.dark_mode_outlined),
                  title: const Text('Mode sombre'),
                  value: appProvider.isDarkMode,
                  onChanged: (value) => appProvider.setDarkMode(value),
                ),
              ],
            ),
          ),
          
          const SizedBox(height: FlagestSpacing.md),
          
          // Application
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.language_outlined),
                  title: const Text('Langue'),
                  subtitle: const Text('Français'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: const Text('À propos'),
                  subtitle: Text('Version ${AppConstants.appVersion}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {},
                ),
              ],
            ),
          ),
          
          const SizedBox(height: FlagestSpacing.xl),
          
          // Déconnexion
          OutlinedButton.icon(
            onPressed: () => _showLogoutDialog(context),
            icon: const Icon(Icons.logout, color: FlagestColors.error),
            label: const Text(
              'Se déconnecter',
              style: TextStyle(color: FlagestColors.error),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: FlagestColors.error),
              padding: const EdgeInsets.all(FlagestSpacing.md),
            ),
          ),
        ],
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Déconnexion'),
        content: const Text('Voulez-vous vraiment vous déconnecter ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AppProvider>().signOut();
              Navigator.pop(context);
              Navigator.pushReplacementNamed(context, '/login');
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: FlagestColors.error,
            ),
            child: const Text('Se déconnecter'),
          ),
        ],
      ),
    );
  }
}
