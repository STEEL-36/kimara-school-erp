import 'package:school_erp_app/l10n/app_localizations.dart';

String localizedHeadChefModuleTitle(AppLocalizations l10n, String id) => switch (id) {
      'meal-plans' => l10n.hcModMealPlansTitle,
      'menus' => l10n.hcModMenusTitle,
      'allocation' => l10n.hcModAllocationTitle,
      'diets' => l10n.hcModDietsTitle,
      'inventory' => l10n.hcModInventoryTitle,
      'stock' => l10n.hcModStockTitle,
      'staff' => l10n.hcModStaffTitle,
      'preparation' => l10n.hcModPreparationTitle,
      'hygiene' => l10n.hcModHygieneTitle,
      'equipment' => l10n.hcModEquipmentTitle,
      'service' => l10n.hcModServiceTitle,
      'wastage' => l10n.hcModWastageTitle,
      'comms' => l10n.hcModCommsTitle,
      'reports' => l10n.hcModReportsTitle,
      _ => id,
    };

String localizedHeadChefModuleSubtitle(AppLocalizations l10n, String id) => switch (id) {
      'meal-plans' => l10n.hcModMealPlansSubtitle,
      'menus' => l10n.hcModMenusSubtitle,
      'allocation' => l10n.hcModAllocationSubtitle,
      'diets' => l10n.hcModDietsSubtitle,
      'inventory' => l10n.hcModInventorySubtitle,
      'stock' => l10n.hcModStockSubtitle,
      'staff' => l10n.hcModStaffSubtitle,
      'preparation' => l10n.hcModPreparationSubtitle,
      'hygiene' => l10n.hcModHygieneSubtitle,
      'equipment' => l10n.hcModEquipmentSubtitle,
      'service' => l10n.hcModServiceSubtitle,
      'wastage' => l10n.hcModWastageSubtitle,
      'comms' => l10n.hcModCommsSubtitle,
      'reports' => l10n.hcModReportsSubtitle,
      _ => '',
    };
