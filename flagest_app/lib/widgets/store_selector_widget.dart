import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/store_provider.dart';
import '../models/store.dart';
import '../core/design_system/design_system.dart';

class StoreSelectorWidget extends StatelessWidget {
  const StoreSelectorWidget({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<StoreProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading || provider.stores.isEmpty) {
          return const SizedBox.shrink();
        }

        // Afficher le sélecteur seulement s'il y a plus d'un magasin
        if (provider.stores.length <= 1) {
          return const SizedBox.shrink();
        }

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white.withOpacity(0.3)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<Store>(
              value: provider.currentStore,
              icon: const Icon(Icons.keyboard_arrow_down, color: Colors.white),
              dropdownColor: DesignSystem.darkColor,
              style: DesignSystem.bodySmall.copyWith(color: Colors.white),
              items: provider.activeStores.map((store) {
                return DropdownMenuItem<Store>(
                  value: store,
                  child: Row(
                    children: [
                      Icon(
                        Icons.store,
                        size: 16,
                        color: Colors.white.withOpacity(0.8),
                      ),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          store.name,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
              onChanged: (store) {
                if (store != null) {
                  provider.setCurrentStore(store);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Magasin: ${store.name}'),
                      backgroundColor: DesignSystem.primaryColor,
                      duration: const Duration(seconds: 1),
                    ),
                  );
                }
              },
            ),
          ),
        );
      },
    );
  }
}

// Widget pour afficher dans le drawer
class StoreInfoWidget extends StatelessWidget {
  final VoidCallback? onTap;
  
  const StoreInfoWidget({Key? key, this.onTap}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer<StoreProvider>(
      builder: (context, provider, child) {
        final store = provider.currentStore;
        
        if (store == null) {
          return const SizedBox.shrink();
        }

        return InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: DesignSystem.primaryGradient,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.store,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            store.name,
                            style: DesignSystem.h4.copyWith(
                              color: Colors.white,
                              fontSize: 16,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(
                                Icons.circle,
                                size: 8,
                                color: store.isActive 
                                    ? Colors.greenAccent 
                                    : Colors.orangeAccent,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                store.statusLabel,
                                style: TextStyle(
                                  color: Colors.white.withOpacity(0.8),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_down,
                      color: Colors.white.withOpacity(0.7),
                    ),
                  ],
                ),
                if (store.address != null || store.phone != null) ...[
                  const Divider(
                    height: 24,
                    color: Colors.white24,
                  ),
                  if (store.address != null)
                    _buildInfoRow(
                      icon: Icons.location_on_outlined,
                      text: store.address!,
                    ),
                  if (store.phone != null) ...[
                    const SizedBox(height: 4),
                    _buildInfoRow(
                      icon: Icons.phone_outlined,
                      text: store.phone!,
                    ),
                  ],
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildInfoRow({required IconData icon, required String text}) {
    return Row(
      children: [
        Icon(
          icon,
          size: 14,
          color: Colors.white.withOpacity(0.8),
        ),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 12,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}
