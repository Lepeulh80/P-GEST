import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../models/activity_model.dart';

/// 📝 Widget d'Activité Récente - Affiche une transaction dans la timeline
/// Utilisé dans le Dashboard pour l'historique des opérations
class RecentActivityWidget extends StatelessWidget {
  final ActivityModel activity;

  const RecentActivityWidget({
    super.key,
    required this.activity,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        boxShadow: AppShadows.card,
      ),
      child: Row(
        children: [
          // Icône avec fond coloré
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: _getActivityColor(activity.type).withOpacity(0.1),
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Icon(
              _getActivityIcon(activity.type),
              color: _getActivityColor(activity.type),
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          // Détails de l'activité
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  activity.title,
                  style: AppTypography.h4.copyWith(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  activity.subtitle,
                  style: AppTypography.body.copyWith(
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          // Montant et statut
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                activity.amount != null 
                    ? _formatAmount(activity.amount!) 
                    : '',
                style: AppTypography.h4.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: activity.isPositive 
                      ? AppColors.success 
                      : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: _getStatusColor(activity.status).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Text(
                  _getStatusText(activity.status),
                  style: TextStyle(
                    color: _getStatusColor(activity.status),
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getActivityIcon(String type) {
    switch (type) {
      case 'sale':
        return Icons.shopping_cart;
      case 'payment':
        return Icons.payment;
      case 'stock':
        return Icons.inventory;
      case 'invoice':
        return Icons.receipt_long;
      case 'customer':
        return Icons.person_add;
      default:
        return Icons.info_outline;
    }
  }

  Color _getActivityColor(String type) {
    switch (type) {
      case 'sale':
        return AppColors.primary;
      case 'payment':
        return AppColors.success;
      case 'stock':
        return AppColors.secondary;
      case 'invoice':
        return AppColors.warning;
      case 'customer':
        return AppColors.accent;
      default:
        return AppColors.textSecondary;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
      case 'payé':
      case 'validé':
        return AppColors.success;
      case 'pending':
      case 'en attente':
      case 'partiel':
        return AppColors.warning;
      case 'cancelled':
      case 'annulé':
        return AppColors.error;
      default:
        return AppColors.info;
    }
  }

  String _getStatusText(String status) {
    switch (status.toLowerCase()) {
      case 'completed':
        return 'Complété';
      case 'pending':
        return 'En attente';
      case 'cancelled':
        return 'Annulé';
      case 'payé':
        return 'Payé';
      case 'partiel':
        return 'Partiel';
      case 'validé':
        return 'Validé';
      case 'annulé':
        return 'Annulé';
      default:
        return status;
    }
  }

  String _formatAmount(double amount) {
    if (amount >= 1000) {
      return '${(amount / 1000).toStringAsFixed(1)}k \$';
    }
    return '${amount.toStringAsFixed(0)} \$';
  }
}
