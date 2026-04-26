import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../../providers/store_provider.dart';
import '../../services/database_service.dart';
import '../../models/store.dart';

class StoreManagementScreen extends StatefulWidget {
  const StoreManagementScreen({super.key});

  @override
  State<StoreManagementScreen> createState() => _StoreManagementScreenState();
}

class _StoreManagementScreenState extends State<StoreManagementScreen> {
  final _formKey = GlobalKey<FormState>();
  final _db = DatabaseService();
  
  String? _editingStoreId;
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  String _currency = 'USD';

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _resetForm() {
    _editingStoreId = null;
    _nameController.clear();
    _addressController.clear();
    _phoneController.clear();
    _emailController.clear();
    _currency = 'USD';
  }

  Future<void> _saveStore() async {
    if (!_formKey.currentState!.validate()) return;

    final store = Store(
      id: _editingStoreId ?? const Uuid().v4(),
      name: _nameController.text.trim(),
      address: _addressController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      currency: _currency,
    );

    try {
      if (_editingStoreId == null) {
        await _db.addStore(store);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Magasin ajouté avec succès')),
        );
      } else {
        await _db.updateStore(store);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Magasin mis à jour avec succès')),
        );
      }
      
      _resetForm();
      setState(() {});
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Erreur: $e')),
      );
    }
  }

  void _editStore(Store store) {
    setState(() {
      _editingStoreId = store.id;
      _nameController.text = store.name;
      _addressController.text = store.address ?? '';
      _phoneController.text = store.phone ?? '';
      _emailController.text = store.email ?? '';
      _currency = store.currency;
    });
  }

  Future<void> _deleteStore(Store store) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmer la suppression'),
        content: Text('Voulez-vous vraiment supprimer le magasin "${store.name}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Annuler'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _db.deleteStore(store.id);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Magasin supprimé avec succès')),
        );
        if (_editingStoreId == store.id) {
          _resetForm();
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('❌ Erreur: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestion des Magasins'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_business),
            onPressed: () {
              _resetForm();
              setState(() {});
            },
            tooltip: 'Ajouter un magasin',
          ),
        ],
      ),
      body: Consumer<StoreProvider>(
        builder: (context, storeProvider, child) {
          if (storeProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final stores = storeProvider.stores;

          return Column(
            children: [
              // Formulaire d'ajout/modification
              if (_editingStoreId != null || stores.isEmpty)
                Card(
                  margin: const EdgeInsets.all(16),
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                _editingStoreId == null 
                                  ? 'Nouveau Magasin' 
                                  : 'Modifier le Magasin',
                                style: Theme.of(context).textTheme.titleLarge,
                              ),
                              IconButton(
                                icon: const Icon(Icons.close),
                                onPressed: () {
                                  _resetForm();
                                  setState(() {});
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _nameController,
                            decoration: const InputDecoration(
                              labelText: 'Nom du magasin *',
                              prefixIcon: Icon(Icons.storefront),
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Le nom est obligatoire';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _addressController,
                            decoration: const InputDecoration(
                              labelText: 'Adresse',
                              prefixIcon: Icon(Icons.location_on),
                            ),
                            maxLines: 2,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _phoneController,
                            decoration: const InputDecoration(
                              labelText: 'Téléphone',
                              prefixIcon: Icon(Icons.phone),
                            ),
                            keyboardType: TextInputType.phone,
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _emailController,
                            decoration: const InputDecoration(
                              labelText: 'Email',
                              prefixIcon: Icon(Icons.email),
                            ),
                            keyboardType: TextInputType.emailAddress,
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            value: _currency,
                            decoration: const InputDecoration(
                              labelText: 'Devise',
                              prefixIcon: Icon(Icons.attach_money),
                            ),
                            items: ['USD', 'CDF', 'EUR'].map((currency) {
                              return DropdownMenuItem(
                                value: currency,
                                child: Text(currency),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _currency = value!;
                              });
                            },
                          ),
                          const SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              TextButton(
                                onPressed: () {
                                  _resetForm();
                                  setState(() {});
                                },
                                child: const Text('Annuler'),
                              ),
                              const SizedBox(width: 8),
                              ElevatedButton.icon(
                                onPressed: _saveStore,
                                icon: const Icon(Icons.save),
                                label: Text(_editingStoreId == null ? 'Ajouter' : 'Mettre à jour'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

              // Liste des magasins
              Expanded(
                child: stores.isEmpty
                    ? const Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.storefront_outlined, size: 64, color: Colors.grey),
                            SizedBox(height: 16),
                            Text(
                              'Aucun magasin enregistré',
                              style: TextStyle(fontSize: 16, color: Colors.grey),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: stores.length,
                        itemBuilder: (context, index) {
                          final store = stores[index];
                          final isCurrentStore = store.id == storeProvider.currentStore?.id;

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: isCurrentStore
                                    ? Theme.of(context).colorScheme.primary
                                    : Colors.grey[300],
                                child: Icon(
                                  Icons.storefront,
                                  color: isCurrentStore ? Colors.white : Colors.grey[700],
                                ),
                              ),
                              title: Text(
                                store.name,
                                style: TextStyle(
                                  fontWeight: isCurrentStore ? FontWeight.bold : FontWeight.normal,
                                ),
                              ),
                              subtitle: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (store.address != null && store.address!.isNotEmpty)
                                    Text(store.address!),
                                  if (store.phone != null && store.phone!.isNotEmpty)
                                    Text('📞 ${store.phone}'),
                                  Text('💰 Devise: ${store.currency}'),
                                ],
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  if (isCurrentStore)
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: const Text(
                                        'Actif',
                                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  IconButton(
                                    icon: const Icon(Icons.edit),
                                    onPressed: () => _editStore(store),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete, color: Colors.red),
                                    onPressed: () => _deleteStore(store),
                                  ),
                                ],
                              ),
                              isThreeLine: true,
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
