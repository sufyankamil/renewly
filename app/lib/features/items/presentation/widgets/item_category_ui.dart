import 'package:material_ui/material_ui.dart';
import 'package:renewly/features/items/domain/item.dart';
import 'package:renewly/l10n/gen/app_localizations.dart';

/// How a document category is shown: its name and icon.
extension ItemCategoryUi on ItemCategory {
  String label(AppLocalizations l10n) => switch (this) {
    ItemCategory.identity => l10n.catIdentity,
    ItemCategory.vehicle => l10n.catVehicle,
    ItemCategory.insurance => l10n.catInsurance,
    ItemCategory.warranty => l10n.catWarranty,
    ItemCategory.home => l10n.catHome,
    ItemCategory.health => l10n.catHealth,
    ItemCategory.other => l10n.catOther,
  };

  IconData get icon => switch (this) {
    ItemCategory.identity => Icons.badge_outlined,
    ItemCategory.vehicle => Icons.directions_car_outlined,
    ItemCategory.insurance => Icons.shield_outlined,
    ItemCategory.warranty => Icons.receipt_long_outlined,
    ItemCategory.home => Icons.home_outlined,
    ItemCategory.health => Icons.health_and_safety_outlined,
    ItemCategory.other => Icons.folder_outlined,
  };
}
